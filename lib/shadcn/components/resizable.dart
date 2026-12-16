import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';

/// Axis along which panels inside a [ShadResizablePanelGroup] are arranged and
/// resized.
enum ShadResizableDirection { horizontal, vertical }

/// Optional imperative controller for reading and updating panel sizes inside a
/// [ShadResizablePanelGroup].
class ShadResizableController extends ChangeNotifier {
  List<double> _sizes = const [];
  void Function(List<double> nextSizes)? _applySizes;
  void Function(int panelIndex)? _collapsePanel;
  void Function(int panelIndex)? _expandPanel;
  VoidCallback? _reset;

  /// Current panel sizes as percentages summing to `100.0`.
  List<double> get sizes => List<double>.unmodifiable(_sizes);

  void _attach({
    required List<double> sizes,
    required void Function(List<double>) applySizes,
    required void Function(int) collapsePanel,
    required void Function(int) expandPanel,
    required VoidCallback reset,
  }) {
    _sizes = List<double>.from(sizes);
    _applySizes = applySizes;
    _collapsePanel = collapsePanel;
    _expandPanel = expandPanel;
    _reset = reset;
  }

  void _syncSizes(List<double> sizes, {bool notify = true}) {
    _sizes = List<double>.from(sizes);
    if (notify) {
      notifyListeners();
    }
  }

  void _detach() {
    _applySizes = null;
    _collapsePanel = null;
    _expandPanel = null;
    _reset = null;
  }

  /// Programmatically applies [nextSizes] (percentages summing to ~100).
  void setSizes(List<double> nextSizes) {
    _applySizes?.call(nextSizes);
  }

  /// Collapses the collapsible panel at [panelIndex].
  void collapsePanel(int panelIndex) {
    _collapsePanel?.call(panelIndex);
  }

  /// Expands a previously collapsed panel at [panelIndex].
  void expandPanel(int panelIndex) {
    _expandPanel?.call(panelIndex);
  }

  /// Resets all panels back to their initial [ShadResizablePanel.defaultSize].
  void reset() {
    _reset?.call();
  }
}

class _ShadResizableHandleScope extends InheritedWidget {
  const _ShadResizableHandleScope({
    required this.direction,
    required this.handleIndex,
    required this.leftSize,
    required this.rightSize,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onKeyboardStep,
    required this.onKeyboardHome,
    required this.onKeyboardEnd,
    required this.onKeyboardToggleCollapse,
    required super.child,
  });

  final ShadResizableDirection direction;
  final int handleIndex;
  final double leftSize;
  final double rightSize;
  final VoidCallback onDragStart;
  final ValueChanged<double> onDragUpdate;
  final VoidCallback onDragEnd;
  final ValueChanged<double> onKeyboardStep;
  final VoidCallback onKeyboardHome;
  final VoidCallback onKeyboardEnd;
  final VoidCallback onKeyboardToggleCollapse;

  static _ShadResizableHandleScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadResizableHandleScope>();
  }

  @override
  bool updateShouldNotify(_ShadResizableHandleScope oldWidget) {
    return direction != oldWidget.direction ||
        handleIndex != oldWidget.handleIndex ||
        leftSize != oldWidget.leftSize ||
        rightSize != oldWidget.rightSize;
  }
}

/// Accessible resizable panel layout container supporting horizontal and
/// vertical splits, nested groups, collapsible panels, drag resizing, keyboard
/// arrow resizing, and RTL layouts — matching shadcn/ui `ResizablePanelGroup`.
class ShadResizablePanelGroup extends StatefulWidget {
  const ShadResizablePanelGroup({
    super.key,
    this.direction = ShadResizableDirection.horizontal,
    this.onLayout,
    required this.children,
    this.controller,
    this.keyboardResizeStep = 5.0,
    this.textDirection,
    this.borderRadius,
    this.border,
    this.backgroundColor,
    this.fallbackExtent = 200.0,
  }) : assert(
         keyboardResizeStep > 0.0 && keyboardResizeStep <= 50.0,
         'keyboardResizeStep must be between 0 and 50.',
       );

  /// Axis along which panels are arranged (`horizontal` or `vertical`).
  final ShadResizableDirection direction;

  /// Called with updated panel percentage sizes (summing to `100.0`) whenever
  /// the layout changes.
  final ValueChanged<List<double>>? onLayout;

  /// Alternating [ShadResizablePanel] and [ShadResizableHandle] widgets.
  final List<Widget> children;

  /// Optional controller for imperative reading/updating of panel sizes.
  final ShadResizableController? controller;

  /// Percentage step applied per Arrow key press on a focused handle.
  /// Defaults to `5.0` (doubled when holding Shift).
  final double keyboardResizeStep;

  /// Optional text direction override for horizontal RTL layouts.
  final TextDirection? textDirection;

  /// Optional outer corner radius.
  final BorderRadiusGeometry? borderRadius;

  /// Optional outer border.
  final BoxBorder? border;

  /// Optional outer background color.
  final Color? backgroundColor;

  /// Fallback main-axis extent used only if placed inside completely unbounded
  /// constraints.
  final double fallbackExtent;

  @override
  State<ShadResizablePanelGroup> createState() =>
      _ShadResizablePanelGroupState();
}

class _ShadResizablePanelGroupState extends State<ShadResizablePanelGroup> {
  static const double _eps = 0.001;

  late List<double> _sizes;
  late List<bool> _collapsed;
  List<double>? _dragStartSizes;
  double _dragAccumulatedPx = 0.0;
  double _lastAvailablePanelsExtent = 0.0;

  List<ShadResizablePanel> get _panels => [
    for (final child in widget.children)
      if (child is ShadResizablePanel) child,
  ];

  @override
  void initState() {
    super.initState();
    _initSizesFromPanels();
    _attachController();
  }

  @override
  void didUpdateWidget(ShadResizablePanelGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldPanelCount = oldWidget.children
        .whereType<ShadResizablePanel>()
        .length;
    final newPanelCount = _panels.length;
    if (oldPanelCount != newPanelCount) {
      _initSizesFromPanels();
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach();
      _attachController();
    } else {
      widget.controller?._syncSizes(_sizes, notify: false);
    }
  }

  @override
  void dispose() {
    widget.controller?._detach();
    super.dispose();
  }

  void _attachController() {
    widget.controller?._attach(
      sizes: _sizes,
      applySizes: _applyExternalSizes,
      collapsePanel: _collapsePanelByIndex,
      expandPanel: _expandPanelByIndex,
      reset: _resetSizes,
    );
  }

  void _initSizesFromPanels() {
    final panels = _panels;
    if (panels.isEmpty) {
      _sizes = [];
      _collapsed = [];
      return;
    }

    var specifiedSum = 0.0;
    var unspecifiedCount = 0;
    for (final p in panels) {
      if (p.defaultSize != null) {
        specifiedSum += p.defaultSize!;
      } else {
        unspecifiedCount++;
      }
    }

    final remaining = math.max(0.0, 100.0 - specifiedSum);
    final raw = <double>[
      for (final p in panels)
        p.defaultSize ??
            (unspecifiedCount > 0 ? remaining / unspecifiedCount : 0.0),
    ];

    final sum = raw.fold<double>(0.0, (a, b) => a + b);
    if (sum > _eps) {
      _sizes = [for (final v in raw) (v / sum) * 100.0];
    } else {
      final equal = 100.0 / panels.length;
      _sizes = List<double>.filled(panels.length, equal);
    }

    _collapsed = [
      for (var i = 0; i < panels.length; i++)
        panels[i].collapsible && _sizes[i] <= panels[i].collapsedSize + _eps,
    ];
  }

  void _resetSizes() {
    final prevSizes = List<double>.from(_sizes);
    final prevCollapsed = List<bool>.from(_collapsed);
    setState(_initSizesFromPanels);
    _notifyChanges(prevSizes, prevCollapsed);
  }

  void _applyExternalSizes(List<double> nextSizes) {
    final panels = _panels;
    if (nextSizes.length != panels.length || panels.isEmpty) return;
    final sum = nextSizes.fold<double>(0.0, (a, b) => a + b);
    if (sum <= _eps) return;

    final prevSizes = List<double>.from(_sizes);
    final prevCollapsed = List<bool>.from(_collapsed);
    final normalized = [for (final s in nextSizes) (s / sum) * 100.0];

    setState(() {
      _sizes = normalized;
      _collapsed = [
        for (var i = 0; i < panels.length; i++)
          panels[i].collapsible && _sizes[i] <= panels[i].collapsedSize + _eps,
      ];
    });
    _notifyChanges(prevSizes, prevCollapsed);
  }

  void _collapsePanelByIndex(int panelIndex) {
    final panels = _panels;
    if (panelIndex < 0 || panelIndex >= panels.length) return;
    final panel = panels[panelIndex];
    if (!panel.collapsible || _collapsed[panelIndex]) return;

    final neighborIndex = panelIndex + 1 < panels.length
        ? panelIndex + 1
        : panelIndex - 1;
    if (neighborIndex < 0 || neighborIndex >= panels.length) return;

    final prevSizes = List<double>.from(_sizes);
    final prevCollapsed = List<bool>.from(_collapsed);
    final neighbor = panels[neighborIndex];
    final combined = _sizes[panelIndex] + _sizes[neighborIndex];
    final targetSelf = panel.collapsedSize;
    final targetNeighbor = (combined - targetSelf).clamp(
      neighbor.minSize,
      neighbor.maxSize,
    );
    final actualSelf = combined - targetNeighbor;

    setState(() {
      _sizes[panelIndex] = actualSelf;
      _sizes[neighborIndex] = targetNeighbor;
      _collapsed[panelIndex] = actualSelf <= panel.collapsedSize + _eps;
    });
    _notifyChanges(prevSizes, prevCollapsed);
  }

  void _expandPanelByIndex(int panelIndex) {
    final panels = _panels;
    if (panelIndex < 0 || panelIndex >= panels.length) return;
    final panel = panels[panelIndex];
    if (!panel.collapsible || !_collapsed[panelIndex]) return;

    final neighborIndex = panelIndex + 1 < panels.length
        ? panelIndex + 1
        : panelIndex - 1;
    if (neighborIndex < 0 || neighborIndex >= panels.length) return;

    final prevSizes = List<double>.from(_sizes);
    final prevCollapsed = List<bool>.from(_collapsed);
    final neighbor = panels[neighborIndex];
    final combined = _sizes[panelIndex] + _sizes[neighborIndex];
    final desiredSelf =
        panel.defaultSize != null && panel.defaultSize! >= panel.minSize
        ? panel.defaultSize!
        : math.max(panel.minSize, 10.0);
    final clampedSelf = desiredSelf
        .clamp(
          panel.minSize,
          math.min(panel.maxSize, combined - neighbor.minSize),
        )
        .toDouble();

    setState(() {
      _sizes[panelIndex] = clampedSelf;
      _sizes[neighborIndex] = combined - clampedSelf;
      _collapsed[panelIndex] = false;
    });
    _notifyChanges(prevSizes, prevCollapsed);
  }

  void _notifyChanges(List<double> prevSizes, List<bool> prevCollapsed) {
    final panels = _panels;
    var anyChanged = false;
    for (var i = 0; i < panels.length && i < _sizes.length; i++) {
      if ((_sizes[i] - prevSizes[i]).abs() > _eps) {
        anyChanged = true;
        panels[i].onResize?.call(_sizes[i]);
      }
      if (i < prevCollapsed.length && _collapsed[i] != prevCollapsed[i]) {
        if (_collapsed[i]) {
          panels[i].onCollapse?.call();
        } else {
          panels[i].onExpand?.call();
        }
      }
    }
    if (anyChanged) {
      widget.controller?._syncSizes(_sizes);
      widget.onLayout?.call(List<double>.unmodifiable(_sizes));
    }
  }

  void _resizePair({
    required int leftIndex,
    required int rightIndex,
    required List<double> baseSizes,
    required double deltaPct,
    required bool isKeyboard,
  }) {
    final panels = _panels;
    if (leftIndex < 0 || rightIndex >= panels.length) return;

    final leftPanel = panels[leftIndex];
    final rightPanel = panels[rightIndex];
    final sA = baseSizes[leftIndex];
    final sB = baseSizes[rightIndex];
    final combined = sA + sB;

    var newA = sA + deltaPct;
    var newB = combined - newA;

    final leftCollapseMid = (leftPanel.minSize + leftPanel.collapsedSize) / 2.0;
    final rightCollapseMid =
        (rightPanel.minSize + rightPanel.collapsedSize) / 2.0;

    final leftWasCollapsed =
        leftPanel.collapsible && sA <= leftPanel.collapsedSize + _eps;
    final rightWasCollapsed =
        rightPanel.collapsible && sB <= rightPanel.collapsedSize + _eps;

    if (isKeyboard && leftWasCollapsed && deltaPct > 0) {
      final minExpand = math.max(
        leftPanel.minSize,
        leftPanel.collapsedSize + 1,
      );
      final maxA = math.min(leftPanel.maxSize, combined - rightPanel.minSize);
      newA = minExpand.clamp(leftPanel.collapsedSize, maxA);
      newB = combined - newA;
    } else if (isKeyboard &&
        leftPanel.collapsible &&
        !leftWasCollapsed &&
        sA <= leftPanel.minSize + _eps &&
        deltaPct < 0) {
      final desiredB = (combined - leftPanel.collapsedSize).clamp(
        rightPanel.minSize,
        rightPanel.maxSize,
      );
      newB = desiredB;
      newA = combined - newB;
    } else if (isKeyboard && rightWasCollapsed && deltaPct < 0) {
      final minExpand = math.max(
        rightPanel.minSize,
        rightPanel.collapsedSize + 1,
      );
      final maxB = math.min(rightPanel.maxSize, combined - leftPanel.minSize);
      newB = minExpand.clamp(rightPanel.collapsedSize, maxB);
      newA = combined - newB;
    } else if (isKeyboard &&
        rightPanel.collapsible &&
        !rightWasCollapsed &&
        sB <= rightPanel.minSize + _eps &&
        deltaPct > 0) {
      final desiredA = (combined - rightPanel.collapsedSize).clamp(
        leftPanel.minSize,
        leftPanel.maxSize,
      );
      newA = desiredA;
      newB = combined - newA;
    } else if (leftPanel.collapsible && newA < leftCollapseMid) {
      final targetB = (combined - leftPanel.collapsedSize).clamp(
        rightPanel.minSize,
        rightPanel.maxSize,
      );
      newB = targetB;
      newA = combined - newB;
    } else if (rightPanel.collapsible && newB < rightCollapseMid) {
      final targetA = (combined - rightPanel.collapsedSize).clamp(
        leftPanel.minSize,
        leftPanel.maxSize,
      );
      newA = targetA;
      newB = combined - newA;
    } else {
      final minA = math.max(leftPanel.minSize, combined - rightPanel.maxSize);
      final maxA = math.min(leftPanel.maxSize, combined - rightPanel.minSize);
      if (minA <= maxA) {
        newA = newA.clamp(minA, maxA);
        newB = combined - newA;
      } else {
        return;
      }
    }

    if ((newA - _sizes[leftIndex]).abs() <= _eps &&
        (newB - _sizes[rightIndex]).abs() <= _eps) {
      return;
    }

    final prevSizes = List<double>.from(_sizes);
    final prevCollapsed = List<bool>.from(_collapsed);

    setState(() {
      _sizes[leftIndex] = newA;
      _sizes[rightIndex] = newB;
      _collapsed[leftIndex] =
          leftPanel.collapsible && newA <= leftPanel.collapsedSize + _eps;
      _collapsed[rightIndex] =
          rightPanel.collapsible && newB <= rightPanel.collapsedSize + _eps;
    });

    _notifyChanges(prevSizes, prevCollapsed);
  }

  void _handleDragStart() {
    _dragStartSizes = List<double>.from(_sizes);
    _dragAccumulatedPx = 0.0;
  }

  void _handleDragUpdate(int handleIndex, double deltaPx) {
    final extent = _lastAvailablePanelsExtent;
    if (extent <= _eps) return;
    _dragStartSizes ??= List<double>.from(_sizes);
    _dragAccumulatedPx += deltaPx;
    final deltaPct = (_dragAccumulatedPx / extent) * 100.0;
    _resizePair(
      leftIndex: handleIndex,
      rightIndex: handleIndex + 1,
      baseSizes: _dragStartSizes!,
      deltaPct: deltaPct,
      isKeyboard: false,
    );
  }

  void _handleDragEnd() {
    _dragStartSizes = null;
    _dragAccumulatedPx = 0.0;
  }

  void _handleKeyboardStep(int handleIndex, double deltaPct) {
    _resizePair(
      leftIndex: handleIndex,
      rightIndex: handleIndex + 1,
      baseSizes: List<double>.from(_sizes),
      deltaPct: deltaPct,
      isKeyboard: true,
    );
  }

  void _handleKeyboardEdge(int handleIndex, {required bool minimizeLeft}) {
    final delta = minimizeLeft ? -100.0 : 100.0;
    _resizePair(
      leftIndex: handleIndex,
      rightIndex: handleIndex + 1,
      baseSizes: List<double>.from(_sizes),
      deltaPct: delta,
      isKeyboard: false,
    );
  }

  void _handleKeyboardToggleCollapse(int handleIndex) {
    final panels = _panels;
    final leftIdx = handleIndex;
    final rightIdx = handleIndex + 1;
    if (leftIdx < panels.length && panels[leftIdx].collapsible) {
      if (_collapsed[leftIdx]) {
        _expandPanelByIndex(leftIdx);
      } else {
        _collapsePanelByIndex(leftIdx);
      }
      return;
    }
    if (rightIdx < panels.length && panels[rightIdx].collapsible) {
      if (_collapsed[rightIdx]) {
        _expandPanelByIndex(rightIdx);
      } else {
        _collapsePanelByIndex(rightIdx);
      }
    }
  }

  double _handleThickness(ShadResizableHandle handle) {
    return handle.hitAreaSize ?? (handle.withHandle ? 14.0 : 8.0);
  }

  @override
  Widget build(BuildContext context) {
    final isHorizontal = widget.direction == ShadResizableDirection.horizontal;

    Widget layout = LayoutBuilder(
      builder: (context, constraints) {
        final handles = widget.children.whereType<ShadResizableHandle>();
        final totalHandleExtent = handles.fold<double>(
          0.0,
          (sum, h) => sum + _handleThickness(h),
        );

        final totalMainExtent = isHorizontal
            ? (constraints.hasBoundedWidth
                  ? constraints.maxWidth
                  : widget.fallbackExtent)
            : (constraints.hasBoundedHeight
                  ? constraints.maxHeight
                  : widget.fallbackExtent);

        final panelsExtent = math.max(0.0, totalMainExtent - totalHandleExtent);
        _lastAvailablePanelsExtent = panelsExtent;

        final builtChildren = <Widget>[];
        var panelIdx = 0;
        var handleIdx = 0;

        for (final child in widget.children) {
          if (child is ShadResizablePanel) {
            final idx = panelIdx++;
            final pct = idx < _sizes.length ? _sizes[idx] : 0.0;
            final mainSize = panelsExtent * (pct / 100.0);

            builtChildren.add(
              SizedBox(
                width: isHorizontal
                    ? mainSize
                    : (constraints.hasBoundedWidth
                          ? constraints.maxWidth
                          : null),
                height: isHorizontal
                    ? (constraints.hasBoundedHeight
                          ? constraints.maxHeight
                          : null)
                    : mainSize,
                child: ClipRect(child: child),
              ),
            );
          } else if (child is ShadResizableHandle) {
            final currentHandleIdx = handleIdx++;
            final leftIndex = math.max(0, panelIdx - 1);
            final rightIndex = leftIndex + 1;
            final leftSize = leftIndex < _sizes.length
                ? _sizes[leftIndex]
                : 0.0;
            final rightSize = rightIndex < _sizes.length
                ? _sizes[rightIndex]
                : 0.0;

            builtChildren.add(
              _ShadResizableHandleScope(
                direction: widget.direction,
                handleIndex: currentHandleIdx,
                leftSize: leftSize,
                rightSize: rightSize,
                onDragStart: _handleDragStart,
                onDragUpdate: (deltaPx) =>
                    _handleDragUpdate(leftIndex, deltaPx),
                onDragEnd: _handleDragEnd,
                onKeyboardStep: (multiplier) => _handleKeyboardStep(
                  leftIndex,
                  multiplier * widget.keyboardResizeStep,
                ),
                onKeyboardHome: () =>
                    _handleKeyboardEdge(leftIndex, minimizeLeft: true),
                onKeyboardEnd: () =>
                    _handleKeyboardEdge(leftIndex, minimizeLeft: false),
                onKeyboardToggleCollapse: () =>
                    _handleKeyboardToggleCollapse(leftIndex),
                child: child,
              ),
            );
          } else {
            builtChildren.add(child);
          }
        }

        if (isHorizontal) {
          return Row(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: constraints.hasBoundedHeight
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.center,
            children: builtChildren,
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: constraints.hasBoundedWidth
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.center,
          children: builtChildren,
        );
      },
    );

    if (widget.backgroundColor != null ||
        widget.border != null ||
        widget.borderRadius != null) {
      final radius = widget.borderRadius;
      layout = DecoratedBox(
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          border: widget.border,
          borderRadius: radius,
        ),
        child: radius != null
            ? ClipRRect(borderRadius: radius, child: layout)
            : layout,
      );
    }

    if (widget.textDirection != null) {
      layout = Directionality(
        textDirection: widget.textDirection!,
        child: layout,
      );
    }

    return Semantics(container: true, child: layout);
  }
}

/// Individual resizable panel inside a [ShadResizablePanelGroup], matching
/// shadcn/ui `ResizablePanel`.
class ShadResizablePanel extends StatelessWidget {
  const ShadResizablePanel({
    super.key,
    this.defaultSize,
    this.minSize = 0.0,
    this.maxSize = 100.0,
    this.collapsible = false,
    this.collapsedSize = 0.0,
    this.onCollapse,
    this.onExpand,
    this.onResize,
    required this.child,
  }) : assert(
         defaultSize == null || (defaultSize >= 0.0 && defaultSize <= 100.0),
         'defaultSize must be between 0 and 100.',
       ),
       assert(
         minSize >= 0.0 && minSize <= 100.0,
         'minSize must be between 0 and 100.',
       ),
       assert(
         maxSize >= 0.0 && maxSize <= 100.0 && maxSize >= minSize,
         'maxSize must be between minSize and 100.',
       ),
       assert(
         collapsedSize >= 0.0 && collapsedSize <= minSize,
         'collapsedSize must be between 0 and minSize.',
       );

  /// Initial size as a percentage (`0..100`).
  final double? defaultSize;

  /// Minimum expanded size as a percentage (`0..100`). Defaults to `0.0`.
  final double minSize;

  /// Maximum size as a percentage (`0..100`). Defaults to `100.0`.
  final double maxSize;

  /// Allows the panel to snap down to [collapsedSize] when resized below
  /// [minSize].
  final bool collapsible;

  /// Size percentage used when collapsed (`0..minSize`). Defaults to `0.0`.
  final double collapsedSize;

  /// Called when the panel transitions into its collapsed state.
  final VoidCallback? onCollapse;

  /// Called when the panel transitions out of its collapsed state.
  final VoidCallback? onExpand;

  /// Called whenever the panel's percentage size changes.
  final ValueChanged<double>? onResize;

  /// Content displayed inside the panel.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Interactive drag and keyboard divider placed between two
/// [ShadResizablePanel] widgets, matching shadcn/ui `ResizableHandle`.
class ShadResizableHandle extends StatefulWidget {
  const ShadResizableHandle({
    super.key,
    this.withHandle = false,
    this.disabled = false,
    this.hitAreaSize,
    this.color,
    this.focusNode,
    this.semanticLabel,
  });

  /// Shows a visible grip pill icon centered on the divider when `true`.
  final bool withHandle;

  /// Disables pointer dragging and keyboard resizing when `true`.
  final bool disabled;

  /// Optional interactive strip thickness in logical pixels.
  final double? hitAreaSize;

  /// Optional divider line color override (defaults to `colors.border`).
  final Color? color;

  /// Optional focus node for keyboard resizing.
  final FocusNode? focusNode;

  /// Accessible label for screen readers.
  final String? semanticLabel;

  @override
  State<ShadResizableHandle> createState() => _ShadResizableHandleState();
}

class _ShadResizableHandleState extends State<ShadResizableHandle> {
  bool _hovered = false;
  bool _focused = false;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = _ShadResizableHandleScope.maybeOf(context);
    final direction = scope?.direction ?? ShadResizableDirection.horizontal;
    final isHorizontal = direction == ShadResizableDirection.horizontal;
    final isRtl =
        (Directionality.maybeOf(context) ?? TextDirection.ltr) ==
        TextDirection.rtl;
    final stripThickness =
        widget.hitAreaSize ?? (widget.withHandle ? 14.0 : 8.0);
    final active = !widget.disabled && (_dragging || _focused || _hovered);
    final lineColor = active ? colors.ring : (widget.color ?? colors.border);

    final cursor = widget.disabled
        ? SystemMouseCursors.basic
        : (isHorizontal
              ? SystemMouseCursors.resizeColumn
              : SystemMouseCursors.resizeRow);

    final dividerLine = SizedBox(
      width: isHorizontal ? 1.0 : double.infinity,
      height: isHorizontal ? double.infinity : 1.0,
      child: ColoredBox(color: lineColor),
    );

    Widget? gripBadge;
    if (widget.withHandle) {
      final icon = ShadIcon(
        ShadIconData.gripVertical,
        size: 10.0,
        color: colors.foreground,
      );
      gripBadge = Container(
        width: isHorizontal ? 12.0 : 16.0,
        height: isHorizontal ? 16.0 : 12.0,
        decoration: BoxDecoration(
          color: colors.border,
          borderRadius: BorderRadius.circular(3.0),
          border: Border.all(
            color: _focused ? colors.ring : colors.border,
            width: 1.0,
          ),
          boxShadow: shadFocusRingShadows(
            theme,
            focused: _focused && !widget.disabled,
          ),
        ),
        alignment: Alignment.center,
        child: isHorizontal
            ? icon
            : Transform.rotate(angle: math.pi / 2, child: icon),
      );
    }

    Widget visual = SizedBox(
      width: isHorizontal ? stripThickness : null,
      height: isHorizontal ? null : stripThickness,
      child: Stack(
        alignment: Alignment.center,
        children: [dividerLine, ?gripBadge],
      ),
    );

    if (widget.disabled) {
      visual = Opacity(opacity: 0.5, child: visual);
    }

    Widget interactive = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (!widget.disabled && isHorizontal)
          ? (_) {
              setState(() => _dragging = true);
              scope?.onDragStart();
            }
          : null,
      onHorizontalDragUpdate: (!widget.disabled && isHorizontal)
          ? (details) {
              final dx = isRtl ? -details.delta.dx : details.delta.dx;
              scope?.onDragUpdate(dx);
            }
          : null,
      onHorizontalDragEnd: (!widget.disabled && isHorizontal)
          ? (_) {
              setState(() => _dragging = false);
              scope?.onDragEnd();
            }
          : null,
      onHorizontalDragCancel: (!widget.disabled && isHorizontal)
          ? () {
              setState(() => _dragging = false);
              scope?.onDragEnd();
            }
          : null,
      onVerticalDragStart: (!widget.disabled && !isHorizontal)
          ? (_) {
              setState(() => _dragging = true);
              scope?.onDragStart();
            }
          : null,
      onVerticalDragUpdate: (!widget.disabled && !isHorizontal)
          ? (details) {
              scope?.onDragUpdate(details.delta.dy);
            }
          : null,
      onVerticalDragEnd: (!widget.disabled && !isHorizontal)
          ? (_) {
              setState(() => _dragging = false);
              scope?.onDragEnd();
            }
          : null,
      onVerticalDragCancel: (!widget.disabled && !isHorizontal)
          ? () {
              setState(() => _dragging = false);
              scope?.onDragEnd();
            }
          : null,
      child: MouseRegion(
        cursor: cursor,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: visual,
      ),
    );

    interactive = Focus(
      focusNode: widget.focusNode,
      canRequestFocus: !widget.disabled,
      onFocusChange: (focused) {
        if (_focused != focused) {
          setState(() => _focused = focused);
        }
      },
      onKeyEvent: (node, event) {
        if (widget.disabled ||
            scope == null ||
            (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
          return KeyEventResult.ignored;
        }
        final key = event.logicalKey;
        final isShift = HardwareKeyboard.instance.isShiftPressed;
        final multiplier = isShift ? 2.0 : 1.0;

        if (isHorizontal) {
          if (key == LogicalKeyboardKey.arrowRight) {
            scope.onKeyboardStep(isRtl ? -multiplier : multiplier);
            return KeyEventResult.handled;
          }
          if (key == LogicalKeyboardKey.arrowLeft) {
            scope.onKeyboardStep(isRtl ? multiplier : -multiplier);
            return KeyEventResult.handled;
          }
        } else {
          if (key == LogicalKeyboardKey.arrowDown) {
            scope.onKeyboardStep(multiplier);
            return KeyEventResult.handled;
          }
          if (key == LogicalKeyboardKey.arrowUp) {
            scope.onKeyboardStep(-multiplier);
            return KeyEventResult.handled;
          }
        }

        if (key == LogicalKeyboardKey.home) {
          scope.onKeyboardHome();
          return KeyEventResult.handled;
        }
        if (key == LogicalKeyboardKey.end) {
          scope.onKeyboardEnd();
          return KeyEventResult.handled;
        }
        if (event is KeyDownEvent &&
            (key == LogicalKeyboardKey.enter ||
                key == LogicalKeyboardKey.space)) {
          scope.onKeyboardToggleCollapse();
          return KeyEventResult.handled;
        }

        return KeyEventResult.ignored;
      },
      child: interactive,
    );

    final currentPct = scope?.leftSize.round();
    final canAdjust = !widget.disabled && scope != null;

    return Semantics(
      slider: true,
      enabled: !widget.disabled,
      label: widget.semanticLabel ?? 'Resize handle',
      value: currentPct != null ? '$currentPct%' : null,
      increasedValue: canAdjust && currentPct != null
          ? '${(currentPct + 5).clamp(0, 100)}%'
          : null,
      decreasedValue: canAdjust && currentPct != null
          ? '${(currentPct - 5).clamp(0, 100)}%'
          : null,
      onIncrease: canAdjust ? () => scope.onKeyboardStep(1.0) : null,
      onDecrease: canAdjust ? () => scope.onKeyboardStep(-1.0) : null,
      child: interactive,
    );
  }
}
