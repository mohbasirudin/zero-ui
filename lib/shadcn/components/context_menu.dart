import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_portal.dart';
import 'separator.dart';

export '../utils/shad_portal.dart' show ShadAlign, ShadSide;

/// Visual style variants for [ShadContextMenuItem].
enum ShadContextMenuItemVariant { defaultVariant, destructive }

/// Controller scope exposed via [ShadContextMenu.of] /
/// [ShadContextMenu.maybeOf] for inspecting or controlling a context menu.
class ShadContextMenuScope extends InheritedWidget {
  const ShadContextMenuScope({
    super.key,
    required this.isOpen,
    required this.openAt,
    required this.close,
    required this.groupId,
    required super.child,
  });

  final bool isOpen;
  final ValueChanged<Offset> openAt;
  final VoidCallback close;
  final Object groupId;

  static ShadContextMenuScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadContextMenuScope>();
  }

  static ShadContextMenuScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadContextMenuScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadContextMenuScope oldWidget) {
    return isOpen != oldWidget.isOpen || groupId != oldWidget.groupId;
  }
}

class _ContextMenuFocusEntry {
  _ContextMenuFocusEntry({required this.focusNode, required this.isDisabled});

  FocusNode focusNode;
  bool isDisabled;
}

class _ContextMenuListScope extends InheritedWidget {
  const _ContextMenuListScope({
    required this.registerEntry,
    required this.unregisterEntry,
    required this.stepFocus,
    required this.focusEdge,
    required this.notifyItemHover,
    required this.registerOpenSubmenu,
    required this.unregisterOpenSubmenu,
    this.onCloseSubmenu,
    required super.child,
  });

  final void Function(_ContextMenuFocusEntry entry) registerEntry;
  final void Function(_ContextMenuFocusEntry entry) unregisterEntry;
  final void Function(_ContextMenuFocusEntry? current, int delta) stepFocus;
  final void Function({required bool first}) focusEdge;
  final void Function(Object? activeSubmenuId) notifyItemHover;
  final void Function(Object id, VoidCallback close) registerOpenSubmenu;
  final void Function(Object id) unregisterOpenSubmenu;
  final VoidCallback? onCloseSubmenu;

  static _ContextMenuListScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ContextMenuListScope>();
  }

  @override
  bool updateShouldNotify(_ContextMenuListScope oldWidget) {
    return onCloseSubmenu != oldWidget.onCloseSubmenu;
  }
}

class _ContextMenuListHost extends StatefulWidget {
  const _ContextMenuListHost({required this.child, this.onCloseSubmenu});

  final Widget child;
  final VoidCallback? onCloseSubmenu;

  @override
  State<_ContextMenuListHost> createState() => _ContextMenuListHostState();
}

class _ContextMenuListHostState extends State<_ContextMenuListHost> {
  final List<_ContextMenuFocusEntry> _entries = [];
  final FocusNode _containerFocusNode = FocusNode();
  Object? _activeSubmenuId;
  VoidCallback? _activeSubmenuClose;

  @override
  void dispose() {
    _containerFocusNode.dispose();
    super.dispose();
  }

  void _registerEntry(_ContextMenuFocusEntry entry) {
    if (!_entries.contains(entry)) {
      _entries.add(entry);
    }
  }

  void _unregisterEntry(_ContextMenuFocusEntry entry) {
    _entries.remove(entry);
  }

  void _stepFocus(_ContextMenuFocusEntry? current, int delta) {
    final enabled = _entries.where((e) => !e.isDisabled).toList();
    if (enabled.isEmpty) return;
    if (current == null) {
      (delta >= 0 ? enabled.first : enabled.last).focusNode.requestFocus();
      return;
    }
    final idx = enabled.indexOf(current);
    final nextIdx = idx < 0 ? 0 : (idx + delta) % enabled.length;
    final target = enabled[nextIdx < 0 ? nextIdx + enabled.length : nextIdx];
    target.focusNode.requestFocus();
  }

  void _focusEdge({required bool first}) {
    final enabled = _entries.where((e) => !e.isDisabled).toList();
    if (enabled.isEmpty) return;
    (first ? enabled.first : enabled.last).focusNode.requestFocus();
  }

  void _notifyItemHover(Object? submenuId) {
    if (_activeSubmenuId != null && _activeSubmenuId != submenuId) {
      final close = _activeSubmenuClose;
      _activeSubmenuId = null;
      _activeSubmenuClose = null;
      close?.call();
    }
  }

  void _registerOpenSubmenu(Object id, VoidCallback close) {
    if (_activeSubmenuId != null && _activeSubmenuId != id) {
      _activeSubmenuClose?.call();
    }
    _activeSubmenuId = id;
    _activeSubmenuClose = close;
  }

  void _unregisterOpenSubmenu(Object id) {
    if (_activeSubmenuId == id) {
      _activeSubmenuId = null;
      _activeSubmenuClose = null;
    }
  }

  KeyEventResult _handleKeyEvent(BuildContext context, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;

    if (key == LogicalKeyboardKey.arrowDown) {
      _stepFocus(null, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _stepFocus(null, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _focusEdge(first: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _focusEdge(first: false);
      return KeyEventResult.handled;
    }
    if (widget.onCloseSubmenu != null &&
        ((!isRtl && key == LogicalKeyboardKey.arrowLeft) ||
            (isRtl && key == LogicalKeyboardKey.arrowRight))) {
      widget.onCloseSubmenu!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _containerFocusNode,
      autofocus: true,
      onKeyEvent: (_, event) => _handleKeyEvent(context, event),
      child: _ContextMenuListScope(
        registerEntry: _registerEntry,
        unregisterEntry: _unregisterEntry,
        stepFocus: _stepFocus,
        focusEdge: _focusEdge,
        notifyItemHover: _notifyItemHover,
        registerOpenSubmenu: _registerOpenSubmenu,
        unregisterOpenSubmenu: _unregisterOpenSubmenu,
        onCloseSubmenu: widget.onCloseSubmenu,
        child: widget.child,
      ),
    );
  }
}

class _ContextMenuRadioScope extends InheritedWidget {
  const _ContextMenuRadioScope({
    required this.groupValue,
    required this.onSelect,
    required super.child,
  });

  final Object? groupValue;
  final ValueChanged<Object?> onSelect;

  static _ContextMenuRadioScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ContextMenuRadioScope>();
  }

  @override
  bool updateShouldNotify(_ContextMenuRadioScope oldWidget) {
    return groupValue != oldWidget.groupValue;
  }
}

class _ContextMenuSubScope extends InheritedWidget {
  const _ContextMenuSubScope({
    required this.isOpen,
    required this.submenuId,
    required this.open,
    required this.close,
    required this.onTriggerTap,
    required this.onTriggerHoverChange,
    required this.triggerFocusNode,
    required super.child,
  });

  final bool isOpen;
  final Object submenuId;
  final VoidCallback open;
  final VoidCallback close;
  final VoidCallback onTriggerTap;
  final ValueChanged<bool> onTriggerHoverChange;
  final FocusNode triggerFocusNode;

  static _ContextMenuSubScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ContextMenuSubScope>();
  }

  @override
  bool updateShouldNotify(_ContextMenuSubScope oldWidget) {
    return isOpen != oldWidget.isOpen || submenuId != oldWidget.submenuId;
  }
}

class _ContextMenuPositionDelegate extends SingleChildLayoutDelegate {
  const _ContextMenuPositionDelegate({
    required this.anchor,
    required this.side,
    required this.align,
    required this.sideOffset,
    required this.alignOffset,
    required this.textDirection,
  });

  static const double _edgePadding = 8.0;

  final Offset anchor;
  final ShadSide? side;
  final ShadAlign align;
  final double sideOffset;
  final double alignOffset;
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints.loose(constraints.biggest);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final isRtl = textDirection == TextDirection.rtl;
    double dx;
    double dy;

    switch (side) {
      case ShadSide.top:
        dx =
            _alignedHorizontal(anchor.dx, childSize.width, isRtl) + alignOffset;
        dy = anchor.dy - childSize.height - sideOffset;
      case ShadSide.bottom:
        dx =
            _alignedHorizontal(anchor.dx, childSize.width, isRtl) + alignOffset;
        dy = anchor.dy + sideOffset;
      case ShadSide.left:
        dx = anchor.dx - childSize.width - sideOffset;
        dy = _alignedVertical(anchor.dy, childSize.height) + alignOffset;
      case ShadSide.right:
        dx = anchor.dx + sideOffset;
        dy = _alignedVertical(anchor.dy, childSize.height) + alignOffset;
      case null:
        dx = isRtl
            ? anchor.dx - childSize.width - alignOffset
            : anchor.dx + alignOffset;
        dy = anchor.dy + sideOffset;
    }

    final maxX = math.max(
      _edgePadding,
      size.width - childSize.width - _edgePadding,
    );
    final maxY = math.max(
      _edgePadding,
      size.height - childSize.height - _edgePadding,
    );
    dx = dx.clamp(_edgePadding, maxX);
    dy = dy.clamp(_edgePadding, maxY);

    return Offset(dx, dy);
  }

  double _alignedHorizontal(double x, double width, bool isRtl) {
    switch (align) {
      case ShadAlign.start:
        return isRtl ? x - width : x;
      case ShadAlign.center:
        return x - width / 2;
      case ShadAlign.end:
        return isRtl ? x : x - width;
    }
  }

  double _alignedVertical(double y, double height) {
    switch (align) {
      case ShadAlign.start:
        return y;
      case ShadAlign.center:
        return y - height / 2;
      case ShadAlign.end:
        return y - height;
    }
  }

  @override
  bool shouldRelayout(_ContextMenuPositionDelegate oldDelegate) {
    return anchor != oldDelegate.anchor ||
        side != oldDelegate.side ||
        align != oldDelegate.align ||
        sideOffset != oldDelegate.sideOffset ||
        alignOffset != oldDelegate.alignOffset ||
        textDirection != oldDelegate.textDirection;
  }
}

/// Displays a pointer-positioned menu of actions triggered by a right-click
/// (secondary tap) or long press, matching the shadcn/ui `ContextMenu`
/// component.
///
/// Renders into the root [Overlay] via [OverlayPortal] at the pointer's global
/// position (clamped safely within viewport bounds), supporting Escape and
/// outside-tap dismissal, checkboxes, radio groups, nested submenus, and RTL
/// mirroring.
class ShadContextMenu extends StatefulWidget {
  const ShadContextMenu({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.side,
    this.align = ShadAlign.start,
    this.sideOffset = 2.0,
    this.alignOffset = 0.0,
    this.dismissOnTapOutside = true,
    this.dismissOnEscape = true,
    this.trigger,
    this.content,
    this.child,
    this.children,
    this.textDirection,
  });

  /// Controlled open state.
  final bool? open;

  /// Initial open state for uncontrolled mode (defaults to `false`).
  final bool defaultOpen;

  /// Called whenever the context menu requests an open state change.
  final ValueChanged<bool>? onOpenChange;

  /// Optional preferred side relative to the pointer anchor.
  final ShadSide? side;

  /// Cross-axis alignment relative to the pointer anchor.
  final ShadAlign align;

  /// Offset from the pointer anchor along the side axis.
  final double sideOffset;

  /// Cross-axis offset in logical pixels.
  final double alignOffset;

  /// Dismisses the context menu when tapping outside the menu tree.
  final bool dismissOnTapOutside;

  /// Dismisses the context menu when pressing Escape.
  final bool dismissOnEscape;

  /// Trigger region responding to secondary click and long press.
  final Widget? trigger;

  /// Menu surface (typically [ShadContextMenuContent]).
  final Widget? content;

  /// Convenience alias for [trigger].
  final Widget? child;

  /// Optional shadcn-style children (`[ShadContextMenuTrigger,
  /// ShadContextMenuContent]`).
  final List<Widget>? children;

  /// Optional explicit reading direction override.
  final TextDirection? textDirection;

  static ShadContextMenuScope of(BuildContext context) =>
      ShadContextMenuScope.of(context);

  static ShadContextMenuScope? maybeOf(BuildContext context) =>
      ShadContextMenuScope.maybeOf(context);

  @override
  State<ShadContextMenu> createState() => _ShadContextMenuState();
}

class _ShadContextMenuState extends State<ShadContextMenu> {
  final OverlayPortalController _overlayController = OverlayPortalController();
  final GlobalKey _triggerKey = GlobalKey();
  final Object _groupId = Object();
  late bool _uncontrolledOpen;
  Offset? _anchorGlobalPosition;
  bool _escapeRegistered = false;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.defaultOpen;
    _overlayController.show();
    _syncEscapeHandler();
  }

  @override
  void didUpdateWidget(ShadContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncEscapeHandler();
  }

  @override
  void dispose() {
    _unregisterEscapeHandler();
    super.dispose();
  }

  void _syncEscapeHandler() {
    if (_isOpen && widget.dismissOnEscape) {
      if (!_escapeRegistered) {
        HardwareKeyboard.instance.addHandler(_handleGlobalKeyEvent);
        _escapeRegistered = true;
      }
    } else {
      _unregisterEscapeHandler();
    }
  }

  void _unregisterEscapeHandler() {
    if (_escapeRegistered) {
      HardwareKeyboard.instance.removeHandler(_handleGlobalKeyEvent);
      _escapeRegistered = false;
    }
  }

  bool _handleGlobalKeyEvent(KeyEvent event) {
    if (!_isOpen || !widget.dismissOnEscape) return false;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _close();
      return true;
    }
    return false;
  }

  void _openAt(Offset globalPosition) {
    final wasOpen = _isOpen;
    setState(() {
      _anchorGlobalPosition = globalPosition;
      if (widget.open == null) {
        _uncontrolledOpen = true;
      }
    });
    _syncEscapeHandler();
    if (!wasOpen) {
      widget.onOpenChange?.call(true);
    }
  }

  void _close() {
    if (!_isOpen) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = false);
      _syncEscapeHandler();
    }
    widget.onOpenChange?.call(false);
  }

  bool _isPointInsideTrigger(Offset globalPosition) {
    final box = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return false;
    final topLeft = box.localToGlobal(Offset.zero);
    return (topLeft & box.size).contains(globalPosition);
  }

  Offset _resolveAnchorLocal(BuildContext overlayContext) {
    Offset globalPos;
    if (_anchorGlobalPosition != null) {
      globalPos = _anchorGlobalPosition!;
    } else {
      final box = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        globalPos = box.localToGlobal(box.size.center(Offset.zero));
      } else {
        globalPos = const Offset(16.0, 16.0);
      }
    }

    final overlayBox =
        Overlay.maybeOf(overlayContext)?.context.findRenderObject()
            as RenderBox?;
    if (overlayBox != null && overlayBox.hasSize) {
      return overlayBox.globalToLocal(globalPos);
    }
    return globalPos;
  }

  Widget _resolveTrigger() {
    final raw = widget.trigger ?? widget.child;
    if (raw != null) {
      return raw is ShadContextMenuTrigger
          ? raw
          : ShadContextMenuTrigger(child: raw);
    }
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadContextMenuTrigger) return item;
      }
      for (final item in widget.children!) {
        if (item is! ShadContextMenuContent) {
          return ShadContextMenuTrigger(child: item);
        }
      }
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadContextMenuContent) return item;
      }
      if (widget.children!.length > 1) {
        return widget.children![1];
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    final contentConfig = contentWidget is ShadContextMenuContent
        ? contentWidget
        : null;

    final effectiveSide = contentConfig?.side ?? widget.side;
    final effectiveAlign = contentConfig?.align ?? widget.align;
    final effectiveSideOffset = contentConfig?.sideOffset ?? widget.sideOffset;
    final effectiveAlignOffset =
        contentConfig?.alignOffset ?? widget.alignOffset;
    final effectiveDir =
        contentConfig?.textDirection ??
        widget.textDirection ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;

    Widget root = OverlayPortal(
      controller: _overlayController,
      overlayChildBuilder: (overlayContext) {
        if (!_isOpen || contentWidget == null) {
          return const SizedBox.shrink();
        }

        final anchorLocal = _resolveAnchorLocal(overlayContext);

        Widget menu = ShadContextMenuScope(
          isOpen: _isOpen,
          openAt: _openAt,
          close: _close,
          groupId: _groupId,
          child: _ContextMenuListHost(child: contentWidget),
        );

        if (widget.dismissOnTapOutside) {
          menu = TapRegion(
            groupId: _groupId,
            onTapOutside: (event) {
              if ((event.buttons & kSecondaryMouseButton) != 0 &&
                  _isPointInsideTrigger(event.position)) {
                return;
              }
              _close();
            },
            child: menu,
          );
        } else {
          menu = TapRegion(groupId: _groupId, child: menu);
        }

        menu = Directionality(textDirection: effectiveDir, child: menu);

        return Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: _ContextMenuPositionDelegate(
              anchor: anchorLocal,
              side: effectiveSide,
              align: effectiveAlign,
              sideOffset: effectiveSideOffset,
              alignOffset: effectiveAlignOffset,
              textDirection: effectiveDir,
            ),
            child: menu,
          ),
        );
      },
      child: KeyedSubtree(key: _triggerKey, child: triggerWidget),
    );

    if (widget.textDirection != null) {
      root = Directionality(textDirection: widget.textDirection!, child: root);
    }

    return ShadContextMenuScope(
      isOpen: _isOpen,
      openAt: _openAt,
      close: _close,
      groupId: _groupId,
      child: root,
    );
  }
}

/// Interactive region that opens an enclosing [ShadContextMenu] on right-click
/// (secondary tap) or long press, matching shadcn/ui `ContextMenuTrigger`.
class ShadContextMenuTrigger extends StatelessWidget {
  const ShadContextMenuTrigger({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scope = ShadContextMenuScope.maybeOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onSecondaryTapDown: enabled
          ? (details) => scope?.openAt(details.globalPosition)
          : null,
      onLongPressStart: enabled
          ? (details) => scope?.openAt(details.globalPosition)
          : null,
      child: child,
    );
  }
}

/// Floating menu surface rendered by [ShadContextMenu], matching shadcn/ui
/// `ContextMenuContent`.
class ShadContextMenuContent extends StatelessWidget {
  const ShadContextMenuContent({
    super.key,
    this.child,
    this.children,
    this.side,
    this.align,
    this.sideOffset,
    this.alignOffset,
    this.width,
    this.minWidth = 160.0,
    this.maxWidth = 280.0,
    this.maxHeight,
    this.padding = const EdgeInsets.all(4.0),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.textDirection,
    this.semanticLabel = 'Context menu',
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final ShadSide? side;
  final ShadAlign? align;
  final double? sideOffset;
  final double? alignOffset;
  final double? width;
  final double minWidth;
  final double maxWidth;
  final double? maxHeight;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;
  final TextDirection? textDirection;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return _buildContextMenuSurface(
      context,
      child: child,
      children: children,
      width: width,
      minWidth: minWidth,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      padding: padding,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      borderRadius: borderRadius,
      shadows: shadows,
      textDirection: textDirection,
      semanticLabel: semanticLabel,
    );
  }
}

Widget _buildContextMenuSurface(
  BuildContext context, {
  required Widget? child,
  required List<Widget>? children,
  required double? width,
  required double minWidth,
  required double maxWidth,
  required double? maxHeight,
  required EdgeInsetsGeometry padding,
  required Color? backgroundColor,
  required Color? borderColor,
  required BorderRadiusGeometry? borderRadius,
  required List<BoxShadow>? shadows,
  required TextDirection? textDirection,
  required String? semanticLabel,
}) {
  final theme = ShadTheme.of(context);
  final colors = theme.colors;
  final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;

  Widget body =
      child ??
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children!,
      );

  // Always scrollable so the menu stays usable when the viewport (small
  // phones, landscape, on-screen keyboard) is shorter than its content.
  body = SingleChildScrollView(child: body);
  if (maxHeight != null) {
    body = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: body,
    );
  }

  final BoxConstraints constraints = width != null
      ? BoxConstraints.tightFor(width: width)
      : BoxConstraints(minWidth: minWidth, maxWidth: maxWidth);

  Widget surface = DecoratedBox(
    decoration: BoxDecoration(
      color: backgroundColor ?? colors.popover,
      borderRadius: effectiveRadius,
      border: Border.all(color: borderColor ?? colors.border, width: 1.0),
      boxShadow: shadows ?? theme.shadows.md,
    ),
    child: ClipRRect(
      borderRadius: effectiveRadius,
      child: DefaultTextStyle.merge(
        style: theme.typography.resolve(
          theme.typography.body,
          color: colors.popoverForeground,
        ),
        child: Padding(
          padding: padding,
          child: width != null ? body : IntrinsicWidth(child: body),
        ),
      ),
    ),
  );

  surface = ConstrainedBox(constraints: constraints, child: surface);

  if (textDirection != null) {
    surface = Directionality(textDirection: textDirection, child: surface);
  }

  return Semantics(container: true, label: semanticLabel, child: surface);
}

/// Groups related items inside [ShadContextMenuContent], matching shadcn/ui
/// `ContextMenuGroup`.
class ShadContextMenuGroup extends StatelessWidget {
  const ShadContextMenuGroup({
    super.key,
    this.child,
    this.children,
    this.semanticLabel,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content =
        child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children!,
        );

    return Semantics(container: true, label: semanticLabel, child: content);
  }
}

/// Non-interactive section label inside [ShadContextMenuContent], matching
/// shadcn/ui `ContextMenuLabel`.
class ShadContextMenuLabel extends StatelessWidget {
  const ShadContextMenuLabel({
    super.key,
    required this.child,
    this.inset = false,
    this.style,
  });

  final Widget child;
  final bool inset;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolvedStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w500,
            height: 1.33,
          ),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: inset ? 32.0 : 8.0,
        end: 8.0,
        top: 6.0,
        bottom: 6.0,
      ),
      child: DefaultTextStyle.merge(style: resolvedStyle, child: child),
    );
  }
}

/// Selectable action item inside [ShadContextMenuContent], matching shadcn/ui
/// `ContextMenuItem`.
class ShadContextMenuItem extends StatefulWidget {
  const ShadContextMenuItem({
    super.key,
    this.child,
    this.children,
    this.inset = false,
    this.variant = ShadContextMenuItemVariant.defaultVariant,
    this.disabled = false,
    this.onSelect,
    this.closeOnSelect = true,
    this.leading,
    this.trailing,
    this.shortcut,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final bool inset;
  final ShadContextMenuItemVariant variant;
  final bool disabled;
  final VoidCallback? onSelect;
  final bool closeOnSelect;
  final Widget? leading;
  final Widget? trailing;
  final Widget? shortcut;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  State<ShadContextMenuItem> createState() => _ShadContextMenuItemState();
}

class _ShadContextMenuItemState extends State<ShadContextMenuItem> {
  FocusNode? _internalFocusNode;
  _ContextMenuListScope? _listScope;
  late _ContextMenuFocusEntry _entry;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _entry = _ContextMenuFocusEntry(
      focusNode: _effectiveFocusNode,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = _ContextMenuListScope.maybeOf(context);
    if (nextScope != _listScope) {
      _listScope?.unregisterEntry(_entry);
      _listScope = nextScope;
      _entry
        ..focusNode = _effectiveFocusNode
        ..isDisabled = widget.disabled;
      _listScope?.registerEntry(_entry);
    }
  }

  @override
  void didUpdateWidget(ShadContextMenuItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }
    _entry
      ..focusNode = _effectiveFocusNode
      ..isDisabled = widget.disabled;
  }

  @override
  void dispose() {
    _listScope?.unregisterEntry(_entry);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleSelect() {
    if (widget.disabled) return;
    widget.onSelect?.call();
    if (widget.closeOnSelect) {
      ShadContextMenuScope.maybeOf(context)?.close();
    }
  }

  KeyEventResult _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _listScope?.stepFocus(_entry, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _listScope?.stepFocus(_entry, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _listScope?.focusEdge(first: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _listScope?.focusEdge(first: false);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _buildContentRow(ShadThemeData theme, Color fgColor, Color iconColor) {
    final List<Widget> inlineChildren = [];
    Widget? extractedShortcut = widget.shortcut;

    if (widget.leading != null) {
      inlineChildren.add(widget.leading!);
    }
    if (widget.child != null) {
      inlineChildren.add(widget.child!);
    } else if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadContextMenuShortcut && extractedShortcut == null) {
          extractedShortcut = item;
        } else {
          inlineChildren.add(item);
        }
      }
    }

    final Widget mainContent = inlineChildren.length == 1
        ? inlineChildren.first
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 8.0,
            children: inlineChildren,
          );

    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: IconTheme(
            data: IconThemeData(size: 16.0, color: iconColor),
            child: DefaultTextStyle.merge(
              style: theme.typography.resolve(
                theme.typography.body,
                color: fgColor,
              ),
              child: mainContent,
            ),
          ),
        ),
        if (widget.trailing != null) ...[
          const SizedBox(width: 8.0),
          IconTheme(
            data: IconThemeData(size: 16.0, color: iconColor),
            child: widget.trailing!,
          ),
        ],
        if (extractedShortcut != null) ...[
          const SizedBox(width: 16.0),
          extractedShortcut is ShadContextMenuShortcut
              ? extractedShortcut
              : ShadContextMenuShortcut(child: extractedShortcut),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final isDestructive =
        widget.variant == ShadContextMenuItemVariant.destructive;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _handleKeyEvent(event),
      child: ShadInteractive(
        enabled: !widget.disabled,
        onTap: _handleSelect,
        onHoverChange: (hovered) {
          if (hovered) _listScope?.notifyItemHover(null);
        },
        focusNode: _effectiveFocusNode,
        autofocus: widget.autofocus,
        cursor: widget.disabled
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        semanticLabel: widget.semanticLabel,
        semanticButton: true,
        builder: (context, state) {
          final highlighted =
              !widget.disabled &&
              (state.hovered || state.focused || state.pressed);
          final Color bgColor;
          final Color fgColor;
          final Color iconColor;

          if (isDestructive) {
            bgColor = highlighted
                ? colors.destructive.withValues(alpha: isDark ? 0.2 : 0.1)
                : const Color(0x00000000);
            fgColor = colors.destructive;
            iconColor = colors.destructive;
          } else {
            bgColor = highlighted ? colors.accent : const Color(0x00000000);
            fgColor = highlighted
                ? colors.accentForeground
                : colors.popoverForeground;
            iconColor = highlighted
                ? colors.accentForeground
                : colors.mutedForeground;
          }

          Widget row = Container(
            padding: EdgeInsetsDirectional.only(
              start: widget.inset ? 32.0 : 8.0,
              end: 8.0,
              top: 6.0,
              bottom: 6.0,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: theme.radii.borderRadiusXs,
            ),
            child: _buildContentRow(theme, fgColor, iconColor),
          );

          if (widget.disabled) {
            row = Opacity(opacity: 0.5, child: row);
          }

          return row;
        },
      ),
    );
  }
}

/// Toggleable checkbox item inside [ShadContextMenuContent], matching
/// shadcn/ui `ContextMenuCheckboxItem`.
class ShadContextMenuCheckboxItem extends StatefulWidget {
  const ShadContextMenuCheckboxItem({
    super.key,
    required this.child,
    this.checked,
    this.defaultChecked = false,
    this.onChanged,
    this.disabled = false,
    this.closeOnSelect = false,
    this.leading,
    this.shortcut,
    this.focusNode,
    this.semanticLabel,
  });

  final Widget child;
  final bool? checked;
  final bool defaultChecked;
  final ValueChanged<bool>? onChanged;
  final bool disabled;
  final bool closeOnSelect;
  final Widget? leading;
  final Widget? shortcut;
  final FocusNode? focusNode;
  final String? semanticLabel;

  @override
  State<ShadContextMenuCheckboxItem> createState() =>
      _ShadContextMenuCheckboxItemState();
}

class _ShadContextMenuCheckboxItemState
    extends State<ShadContextMenuCheckboxItem> {
  late bool _internalChecked;
  FocusNode? _internalFocusNode;
  _ContextMenuListScope? _listScope;
  late _ContextMenuFocusEntry _entry;

  bool get _isChecked => widget.checked ?? _internalChecked;
  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    _internalChecked = widget.defaultChecked;
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _entry = _ContextMenuFocusEntry(
      focusNode: _effectiveFocusNode,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = _ContextMenuListScope.maybeOf(context);
    if (nextScope != _listScope) {
      _listScope?.unregisterEntry(_entry);
      _listScope = nextScope;
      _entry
        ..focusNode = _effectiveFocusNode
        ..isDisabled = widget.disabled;
      _listScope?.registerEntry(_entry);
    }
  }

  @override
  void didUpdateWidget(ShadContextMenuCheckboxItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }
    _entry
      ..focusNode = _effectiveFocusNode
      ..isDisabled = widget.disabled;
  }

  @override
  void dispose() {
    _listScope?.unregisterEntry(_entry);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleToggle() {
    if (widget.disabled) return;
    final next = !_isChecked;
    if (widget.checked == null) {
      setState(() => _internalChecked = next);
    }
    widget.onChanged?.call(next);
    if (widget.closeOnSelect) {
      ShadContextMenuScope.maybeOf(context)?.close();
    }
  }

  KeyEventResult _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _listScope?.stepFocus(_entry, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _listScope?.stepFocus(_entry, -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final checked = _isChecked;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _handleKeyEvent(event),
      child: ShadInteractive(
        enabled: !widget.disabled,
        onTap: _handleToggle,
        onHoverChange: (hovered) {
          if (hovered) _listScope?.notifyItemHover(null);
        },
        focusNode: _effectiveFocusNode,
        cursor: widget.disabled
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        semanticLabel: widget.semanticLabel,
        semanticChecked: checked,
        builder: (context, state) {
          final highlighted =
              !widget.disabled &&
              (state.hovered || state.focused || state.pressed);
          final bgColor = highlighted ? colors.accent : const Color(0x00000000);
          final fgColor = highlighted
              ? colors.accentForeground
              : colors.popoverForeground;

          Widget row = Container(
            padding: const EdgeInsetsDirectional.only(
              start: 8.0,
              end: 8.0,
              top: 6.0,
              bottom: 6.0,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: theme.radii.borderRadiusXs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 16.0,
                  height: 16.0,
                  child: checked
                      ? Center(
                          child: ShadIcon(
                            ShadIconData.check,
                            size: 14.0,
                            color: fgColor,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 8.0),
                if (widget.leading != null) ...[
                  IconTheme(
                    data: IconThemeData(size: 16.0, color: fgColor),
                    child: widget.leading!,
                  ),
                  const SizedBox(width: 8.0),
                ],
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: theme.typography.resolve(
                      theme.typography.body,
                      color: fgColor,
                    ),
                    child: widget.child,
                  ),
                ),
                if (widget.shortcut != null) ...[
                  const SizedBox(width: 16.0),
                  widget.shortcut is ShadContextMenuShortcut
                      ? widget.shortcut!
                      : ShadContextMenuShortcut(child: widget.shortcut!),
                ],
              ],
            ),
          );

          if (widget.disabled) {
            row = Opacity(opacity: 0.5, child: row);
          }
          return row;
        },
      ),
    );
  }
}

/// Exclusive single-selection radio group inside [ShadContextMenuContent],
/// matching shadcn/ui `ContextMenuRadioGroup`.
class ShadContextMenuRadioGroup<T> extends StatefulWidget {
  const ShadContextMenuRadioGroup({
    super.key,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.onValueChange,
    this.child,
    this.children,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final T? value;
  final T? defaultValue;
  final ValueChanged<T>? onChanged;
  final ValueChanged<T>? onValueChange;
  final Widget? child;
  final List<Widget>? children;

  @override
  State<ShadContextMenuRadioGroup<T>> createState() =>
      _ShadContextMenuRadioGroupState<T>();
}

class _ShadContextMenuRadioGroupState<T>
    extends State<ShadContextMenuRadioGroup<T>> {
  T? _internalValue;

  bool get _isControlled => widget.value != null;
  T? get _effectiveValue => _isControlled ? widget.value : _internalValue;

  @override
  void initState() {
    super.initState();
    _internalValue = widget.defaultValue;
  }

  @override
  void didUpdateWidget(ShadContextMenuRadioGroup<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != oldWidget.value) {
      _internalValue = widget.value;
    }
  }

  void _handleSelect(Object? raw) {
    if (raw is! T) return;
    if (raw == _effectiveValue) return;
    if (!_isControlled) {
      setState(() => _internalValue = raw);
    }
    widget.onChanged?.call(raw);
    widget.onValueChange?.call(raw);
  }

  @override
  Widget build(BuildContext context) {
    final content =
        widget.child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.children!,
        );

    return _ContextMenuRadioScope(
      groupValue: _effectiveValue,
      onSelect: _handleSelect,
      child: content,
    );
  }
}

/// Individual radio option inside [ShadContextMenuRadioGroup], matching
/// shadcn/ui `ContextMenuRadioItem`.
class ShadContextMenuRadioItem<T> extends StatefulWidget {
  const ShadContextMenuRadioItem({
    super.key,
    required this.value,
    required this.child,
    this.disabled = false,
    this.closeOnSelect = false,
    this.leading,
    this.shortcut,
    this.focusNode,
    this.semanticLabel,
  });

  final T value;
  final Widget child;
  final bool disabled;
  final bool closeOnSelect;
  final Widget? leading;
  final Widget? shortcut;
  final FocusNode? focusNode;
  final String? semanticLabel;

  @override
  State<ShadContextMenuRadioItem<T>> createState() =>
      _ShadContextMenuRadioItemState<T>();
}

class _ShadContextMenuRadioItemState<T>
    extends State<ShadContextMenuRadioItem<T>> {
  FocusNode? _internalFocusNode;
  _ContextMenuListScope? _listScope;
  late _ContextMenuFocusEntry _entry;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _entry = _ContextMenuFocusEntry(
      focusNode: _effectiveFocusNode,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = _ContextMenuListScope.maybeOf(context);
    if (nextScope != _listScope) {
      _listScope?.unregisterEntry(_entry);
      _listScope = nextScope;
      _entry
        ..focusNode = _effectiveFocusNode
        ..isDisabled = widget.disabled;
      _listScope?.registerEntry(_entry);
    }
  }

  @override
  void didUpdateWidget(ShadContextMenuRadioItem<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }
    _entry
      ..focusNode = _effectiveFocusNode
      ..isDisabled = widget.disabled;
  }

  @override
  void dispose() {
    _listScope?.unregisterEntry(_entry);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleSelect() {
    if (widget.disabled) return;
    _ContextMenuRadioScope.maybeOf(context)?.onSelect(widget.value);
    if (widget.closeOnSelect) {
      ShadContextMenuScope.maybeOf(context)?.close();
    }
  }

  KeyEventResult _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _listScope?.stepFocus(_entry, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _listScope?.stepFocus(_entry, -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final radioScope = _ContextMenuRadioScope.maybeOf(context);
    final isSelected =
        radioScope != null && radioScope.groupValue == widget.value;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      enabled: !widget.disabled,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) => _handleKeyEvent(event),
        child: ShadInteractive(
          enabled: !widget.disabled,
          onTap: _handleSelect,
          onHoverChange: (hovered) {
            if (hovered) _listScope?.notifyItemHover(null);
          },
          focusNode: _effectiveFocusNode,
          cursor: widget.disabled
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          semanticLabel: widget.semanticLabel,
          builder: (context, state) {
            final highlighted =
                !widget.disabled &&
                (state.hovered || state.focused || state.pressed);
            final bgColor = highlighted
                ? colors.accent
                : const Color(0x00000000);
            final fgColor = highlighted
                ? colors.accentForeground
                : colors.popoverForeground;

            Widget row = Container(
              padding: const EdgeInsetsDirectional.only(
                start: 8.0,
                end: 8.0,
                top: 6.0,
                bottom: 6.0,
              ),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: theme.radii.borderRadiusXs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16.0,
                    height: 16.0,
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 7.0,
                              height: 7.0,
                              decoration: BoxDecoration(
                                color: fgColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 8.0),
                  if (widget.leading != null) ...[
                    IconTheme(
                      data: IconThemeData(size: 16.0, color: fgColor),
                      child: widget.leading!,
                    ),
                    const SizedBox(width: 8.0),
                  ],
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: theme.typography.resolve(
                        theme.typography.body,
                        color: fgColor,
                      ),
                      child: widget.child,
                    ),
                  ),
                  if (widget.shortcut != null) ...[
                    const SizedBox(width: 16.0),
                    widget.shortcut is ShadContextMenuShortcut
                        ? widget.shortcut!
                        : ShadContextMenuShortcut(child: widget.shortcut!),
                  ],
                ],
              ),
            );

            if (widget.disabled) {
              row = Opacity(opacity: 0.5, child: row);
            }
            return row;
          },
        ),
      ),
    );
  }
}

/// Horizontal divider inside [ShadContextMenuContent], matching shadcn/ui
/// `ContextMenuSeparator`.
class ShadContextMenuSeparator extends StatelessWidget {
  const ShadContextMenuSeparator({
    super.key,
    this.color,
    this.margin = const EdgeInsets.symmetric(vertical: 4.0),
  });

  final Color? color;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return ShadSeparator.horizontal(color: color, margin: margin);
  }
}

/// Keyboard shortcut hint rendered at the trailing edge of a context menu item,
/// matching shadcn/ui `ContextMenuShortcut`.
class ShadContextMenuShortcut extends StatelessWidget {
  const ShadContextMenuShortcut({super.key, this.text, this.child, this.style})
    : assert(
        (text != null) != (child != null),
        'Provide either text or child, but not both.',
      );

  final String? text;
  final Widget? child;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolvedStyle = theme.typography
        .resolve(
          const TextStyle(fontSize: 12.0, letterSpacing: 1.2, height: 1.33),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: resolvedStyle,
      child: child ?? Text(text!),
    );
  }
}

/// Nested submenu container inside [ShadContextMenuContent], matching
/// shadcn/ui `ContextMenuSub`.
class ShadContextMenuSub extends StatefulWidget {
  const ShadContextMenuSub({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.side,
    this.align = ShadAlign.start,
    this.sideOffset = 2.0,
    this.alignOffset = -4.0,
    this.trigger,
    this.content,
    this.children,
  });

  final bool? open;
  final bool defaultOpen;
  final ValueChanged<bool>? onOpenChange;
  final ShadSide? side;
  final ShadAlign align;
  final double sideOffset;
  final double alignOffset;
  final Widget? trigger;
  final Widget? content;
  final List<Widget>? children;

  @override
  State<ShadContextMenuSub> createState() => _ShadContextMenuSubState();
}

class _ShadContextMenuSubState extends State<ShadContextMenuSub> {
  late bool _uncontrolledOpen;
  final Object _submenuId = Object();
  final FocusNode _triggerFocusNode = FocusNode();
  bool _triggerHovered = false;
  bool _contentHovered = false;
  Timer? _closeTimer;
  _ContextMenuListScope? _parentListScope;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.defaultOpen;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _parentListScope = _ContextMenuListScope.maybeOf(context);
  }

  @override
  void dispose() {
    _cancelCloseTimer();
    _parentListScope?.unregisterOpenSubmenu(_submenuId);
    _triggerFocusNode.dispose();
    super.dispose();
  }

  void _cancelCloseTimer() {
    _closeTimer?.cancel();
    _closeTimer = null;
  }

  void _setOpen(bool next) {
    _cancelCloseTimer();
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
    }
    if (next) {
      _parentListScope?.registerOpenSubmenu(_submenuId, _closeImmediate);
    } else {
      _parentListScope?.unregisterOpenSubmenu(_submenuId);
    }
    widget.onOpenChange?.call(next);
  }

  void _closeImmediate() {
    _cancelCloseTimer();
    _setOpen(false);
  }

  void _closeAndReturnFocus() {
    _closeImmediate();
    if (mounted) {
      _triggerFocusNode.requestFocus();
    }
  }

  void _scheduleCloseIfUnhovered() {
    _cancelCloseTimer();
    _closeTimer = Timer(const Duration(milliseconds: 120), () {
      if (mounted && !_triggerHovered && !_contentHovered) {
        _setOpen(false);
      }
    });
  }

  void _handleTriggerTap() {
    if (!_isOpen) {
      _setOpen(true);
    } else if (!_triggerHovered) {
      _setOpen(false);
    }
  }

  void _handleTriggerHoverChange(bool hovered) {
    _triggerHovered = hovered;
    if (hovered) {
      _cancelCloseTimer();
      _setOpen(true);
    } else if (!_contentHovered) {
      _scheduleCloseIfUnhovered();
    }
  }

  Widget _resolveTrigger() {
    if (widget.trigger != null) return widget.trigger!;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadContextMenuSubTrigger) return item;
      }
      if (widget.children!.isNotEmpty) return widget.children!.first;
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadContextMenuSubContent) return item;
      }
      if (widget.children!.length > 1) {
        return widget.children![1];
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final rootScope = ShadContextMenuScope.maybeOf(context);
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    final contentConfig = contentWidget is ShadContextMenuSubContent
        ? contentWidget
        : null;

    final effectiveSide =
        widget.side ??
        contentConfig?.side ??
        (isRtl ? ShadSide.left : ShadSide.right);
    final effectiveAlign = contentConfig?.align ?? widget.align;
    final effectiveSideOffset = contentConfig?.sideOffset ?? widget.sideOffset;
    final effectiveAlignOffset =
        contentConfig?.alignOffset ?? widget.alignOffset;

    return _ContextMenuSubScope(
      isOpen: _isOpen,
      submenuId: _submenuId,
      open: () => _setOpen(true),
      close: _closeImmediate,
      onTriggerTap: _handleTriggerTap,
      onTriggerHoverChange: _handleTriggerHoverChange,
      triggerFocusNode: _triggerFocusNode,
      child: ShadPortal(
        open: _isOpen && contentWidget != null,
        side: effectiveSide,
        align: effectiveAlign,
        sideOffset: effectiveSideOffset,
        alignOffset: effectiveAlignOffset,
        dismissOnTapOutside: false,
        dismissOnEscape: false,
        groupId: rootScope?.groupId,
        overlayBuilder: (overlayContext) {
          Widget overlay = MouseRegion(
            onEnter: (_) {
              _contentHovered = true;
              _cancelCloseTimer();
            },
            onExit: (_) {
              _contentHovered = false;
              if (!_triggerHovered) {
                _scheduleCloseIfUnhovered();
              }
            },
            child: _ContextMenuListHost(
              onCloseSubmenu: _closeAndReturnFocus,
              child: contentWidget ?? const SizedBox.shrink(),
            ),
          );

          if (rootScope != null) {
            overlay = ShadContextMenuScope(
              isOpen: rootScope.isOpen,
              openAt: rootScope.openAt,
              close: rootScope.close,
              groupId: rootScope.groupId,
              child: TapRegion(groupId: rootScope.groupId, child: overlay),
            );
          }

          return overlay;
        },
        child: triggerWidget,
      ),
    );
  }
}

/// Trigger row that opens a [ShadContextMenuSub] on hover, tap, or arrow key,
/// matching shadcn/ui `ContextMenuSubTrigger`.
class ShadContextMenuSubTrigger extends StatefulWidget {
  const ShadContextMenuSubTrigger({
    super.key,
    required this.child,
    this.inset = false,
    this.disabled = false,
    this.leading,
    this.focusNode,
    this.semanticLabel,
  });

  final Widget child;
  final bool inset;
  final bool disabled;
  final Widget? leading;
  final FocusNode? focusNode;
  final String? semanticLabel;

  @override
  State<ShadContextMenuSubTrigger> createState() =>
      _ShadContextMenuSubTriggerState();
}

class _ShadContextMenuSubTriggerState extends State<ShadContextMenuSubTrigger> {
  FocusNode? _fallbackFocusNode;
  _ContextMenuListScope? _listScope;
  _ContextMenuSubScope? _subScope;
  late _ContextMenuFocusEntry _entry;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? _subScope?.triggerFocusNode ?? _fallbackFocusNode!;

  @override
  void initState() {
    super.initState();
    _fallbackFocusNode = FocusNode();
    _entry = _ContextMenuFocusEntry(
      focusNode: _fallbackFocusNode!,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _subScope = _ContextMenuSubScope.maybeOf(context);
    final nextScope = _ContextMenuListScope.maybeOf(context);
    if (nextScope != _listScope) {
      _listScope?.unregisterEntry(_entry);
      _listScope = nextScope;
      _entry
        ..focusNode = _effectiveFocusNode
        ..isDisabled = widget.disabled;
      _listScope?.registerEntry(_entry);
    } else {
      _entry.focusNode = _effectiveFocusNode;
    }
  }

  @override
  void didUpdateWidget(ShadContextMenuSubTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    _entry
      ..focusNode = _effectiveFocusNode
      ..isDisabled = widget.disabled;
  }

  @override
  void dispose() {
    _listScope?.unregisterEntry(_entry);
    _fallbackFocusNode?.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(BuildContext context, KeyEvent event) {
    if (event is! KeyDownEvent || widget.disabled) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;

    if (key == LogicalKeyboardKey.arrowDown) {
      _listScope?.stepFocus(_entry, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _listScope?.stepFocus(_entry, -1);
      return KeyEventResult.handled;
    }
    if ((!isRtl && key == LogicalKeyboardKey.arrowRight) ||
        (isRtl && key == LogicalKeyboardKey.arrowLeft)) {
      _subScope?.open();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final subScope = _ContextMenuSubScope.maybeOf(context);
    final isSubOpen = subScope?.isOpen ?? false;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _handleKeyEvent(context, event),
      child: ShadInteractive(
        enabled: !widget.disabled,
        onTap: () => subScope?.onTriggerTap(),
        onHoverChange: (hovered) {
          if (widget.disabled) return;
          if (hovered) {
            _listScope?.notifyItemHover(subScope?.submenuId);
          }
          subScope?.onTriggerHoverChange(hovered);
        },
        focusNode: _effectiveFocusNode,
        cursor: widget.disabled
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        semanticLabel: widget.semanticLabel,
        semanticButton: true,
        builder: (context, state) {
          final highlighted =
              !widget.disabled && (state.hovered || state.focused || isSubOpen);
          final bgColor = highlighted ? colors.accent : const Color(0x00000000);
          final fgColor = highlighted
              ? colors.accentForeground
              : colors.popoverForeground;

          Widget row = Container(
            padding: EdgeInsetsDirectional.only(
              start: widget.inset ? 32.0 : 8.0,
              end: 8.0,
              top: 6.0,
              bottom: 6.0,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: theme.radii.borderRadiusXs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (widget.leading != null) ...[
                  IconTheme(
                    data: IconThemeData(size: 16.0, color: fgColor),
                    child: widget.leading!,
                  ),
                  const SizedBox(width: 8.0),
                ],
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: theme.typography.resolve(
                      theme.typography.body,
                      color: fgColor,
                    ),
                    child: widget.child,
                  ),
                ),
                const SizedBox(width: 12.0),
                ShadIcon(
                  isRtl ? ShadIconData.chevronLeft : ShadIconData.chevronRight,
                  size: 14.0,
                  color: colors.mutedForeground,
                ),
              ],
            ),
          );

          if (widget.disabled) {
            row = Opacity(opacity: 0.5, child: row);
          }
          return row;
        },
      ),
    );
  }
}

/// Floating submenu surface rendered by [ShadContextMenuSub], matching
/// shadcn/ui `ContextMenuSubContent`.
class ShadContextMenuSubContent extends StatelessWidget {
  const ShadContextMenuSubContent({
    super.key,
    this.child,
    this.children,
    this.side,
    this.align,
    this.sideOffset,
    this.alignOffset,
    this.width,
    this.minWidth = 144.0,
    this.maxWidth = 280.0,
    this.maxHeight,
    this.padding = const EdgeInsets.all(4.0),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.textDirection,
    this.semanticLabel = 'Submenu',
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final ShadSide? side;
  final ShadAlign? align;
  final double? sideOffset;
  final double? alignOffset;
  final double? width;
  final double minWidth;
  final double maxWidth;
  final double? maxHeight;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;
  final TextDirection? textDirection;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return _buildContextMenuSurface(
      context,
      child: child,
      children: children,
      width: width,
      minWidth: minWidth,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      padding: padding,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      borderRadius: borderRadius,
      shadows: shadows,
      textDirection: textDirection,
      semanticLabel: semanticLabel,
    );
  }
}
