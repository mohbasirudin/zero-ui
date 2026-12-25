import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_responsive_layout.dart';
import 'button.dart';

/// Edge direction from which a [ShadDrawer] slides into view.
enum ShadDrawerDirection { bottom, top, left, right }

/// Controller interface exposed via [ShadDrawer.of] / [ShadDrawer.maybeOf].
class ShadDrawerScope extends InheritedWidget {
  const ShadDrawerScope({
    super.key,
    required this.isOpen,
    required this.open,
    required this.close,
    required this.direction,
    required this.showHandle,
    this.snapPoints,
    this.activeSnapPoint,
    this.onSnapPointSelect,
    required super.child,
  });

  final bool isOpen;
  final VoidCallback open;
  final void Function([Object? result]) close;
  final ShadDrawerDirection direction;
  final bool showHandle;
  final List<double>? snapPoints;
  final double? activeSnapPoint;
  final ValueChanged<double>? onSnapPointSelect;

  static ShadDrawerScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadDrawerScope>();
  }

  static ShadDrawerScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadDrawerScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadDrawerScope oldWidget) {
    return isOpen != oldWidget.isOpen ||
        direction != oldWidget.direction ||
        showHandle != oldWidget.showHandle ||
        activeSnapPoint != oldWidget.activeSnapPoint ||
        snapPoints != oldWidget.snapPoints;
  }
}

/// Imperatively presents a shadcn/ui drawer using [showGeneralDialog] with
/// drag-to-dismiss gestures, optional [snapPoints], and directional slide
/// transitions.
Future<T?> showShadDrawer<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  ShadDrawerDirection direction = ShadDrawerDirection.bottom,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
  bool dismissible = true,
  bool dismissOnEscape = true,
  bool showHandle = true,
  List<double>? snapPoints,
  double? activeSnapPoint,
  ValueChanged<double>? onSnapPointChange,
  Color? barrierColor,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Duration transitionDuration = const Duration(milliseconds: 250),
}) {
  final theme = ShadTheme.of(context);
  final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible && dismissible,
    barrierLabel: (barrierDismissible && dismissible) ? barrierLabel : null,
    barrierColor: barrierColor ?? const Color(0x80000000),
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    transitionDuration: transitionDuration,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      void handleClose([Object? result]) {
        final navigator = Navigator.of(
          dialogContext,
          rootNavigator: useRootNavigator,
        );
        if (navigator.canPop()) {
          navigator.pop(result);
        }
      }

      return ShadTheme(
        data: theme,
        child: Directionality(
          textDirection: textDirection,
          child: _ShadDrawerInteractivePanel(
            direction: direction,
            animation: animation,
            isOpen: true,
            modal: true,
            renderBackdrop: false,
            barrierColor: const Color(0x00000000),
            barrierDismissible: barrierDismissible,
            dismissible: dismissible,
            dismissOnEscape: dismissOnEscape,
            showHandle: showHandle,
            snapPoints: snapPoints,
            activeSnapPoint: activeSnapPoint,
            onSnapPointChange: onSnapPointChange,
            onOpen: () {},
            onClose: handleClose,
            contentBuilder: builder,
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) => child,
  );
}

/// A slide-in drawer supporting drag-to-dismiss, vertical [snapPoints], modal
/// and non-modal modes, nested drawers, and directional edges, matching the
/// shadcn/ui `Drawer` component.
class ShadDrawer extends StatefulWidget {
  const ShadDrawer({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.direction = ShadDrawerDirection.bottom,
    this.modal = true,
    this.snapPoints,
    this.activeSnapPoint,
    this.onSnapPointChange,
    this.showHandle = true,
    this.dismissible = true,
    this.disablePointerDismissal = false,
    this.dismissOnEscape = true,
    this.trigger,
    this.content,
    this.children,
    this.barrierColor,
    this.transitionDuration = const Duration(milliseconds: 250),
  });

  /// Controlled open state.
  final bool? open;

  /// Initial open state for uncontrolled mode. Defaults to `false`.
  final bool defaultOpen;

  /// Callback notified whenever the drawer requests an open state change.
  final ValueChanged<bool>? onOpenChange;

  /// Edge from which the drawer appears (`bottom`, `top`, `left`, `right`).
  /// Defaults to [ShadDrawerDirection.bottom].
  final ShadDrawerDirection direction;

  /// When `true` (default), renders a dimmed modal backdrop that blocks
  /// interaction with underlying content. When `false`, underlying content
  /// remains interactive while the drawer is open.
  final bool modal;

  /// Optional preset snap points for vertical drawers (`bottom` / `top`).
  /// Values in `(0, 1]` represent viewport height fractions; values `> 1`
  /// represent logical pixels.
  final List<double>? snapPoints;

  /// Controlled active snap point from [snapPoints].
  final double? activeSnapPoint;

  /// Called when the active snap point changes via dragging or programmatic
  /// selection.
  final ValueChanged<double>? onSnapPointChange;

  /// Renders a drag handle indicator inside [ShadDrawerContent] when `true`.
  /// Defaults to `true`.
  final bool showHandle;

  /// Whether dragging or tapping outside can dismiss the drawer. Defaults to
  /// `true`.
  final bool dismissible;

  /// Prevents closing when tapping outside the drawer surface while still
  /// allowing close buttons and swipe dismissal.
  final bool disablePointerDismissal;

  /// Whether pressing Escape dismisses the drawer. Defaults to `true`.
  final bool dismissOnEscape;

  /// Trigger widget that opens the drawer when activated.
  final Widget? trigger;

  /// Drawer content widget (typically [ShadDrawerContent]).
  final Widget? content;

  /// Optional shadcn-style children (`[ShadDrawerTrigger, ShadDrawerContent]`).
  final List<Widget>? children;

  /// Optional backdrop scrim color (defaults to 50% black).
  final Color? barrierColor;

  /// Duration of open/close slide animations.
  final Duration transitionDuration;

  static ShadDrawerScope of(BuildContext context) =>
      ShadDrawerScope.of(context);

  static ShadDrawerScope? maybeOf(BuildContext context) =>
      ShadDrawerScope.maybeOf(context);

  @override
  State<ShadDrawer> createState() => _ShadDrawerState();
}

class _ShadDrawerState extends State<ShadDrawer>
    with SingleTickerProviderStateMixin {
  final OverlayPortalController _portalController = OverlayPortalController();
  late final AnimationController _animationController;
  late bool _uncontrolledOpen;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.defaultOpen;
    _animationController = AnimationController(
      vsync: this,
      duration: widget.transitionDuration,
      value: _isOpen ? 1.0 : 0.0,
    )..addStatusListener(_handleAnimationStatus);
    _portalController.show();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(ShadDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transitionDuration != widget.transitionDuration) {
      _animationController.duration = widget.transitionDuration;
    }
    final wasOpen = oldWidget.open ?? _uncontrolledOpen;
    final nowOpen = _isOpen;
    if (wasOpen != nowOpen) {
      _animateTo(nowOpen);
    }
  }

  void _animateTo(bool open) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _animationController.value = open ? 1.0 : 0.0;
      if (mounted) setState(() {});
      return;
    }
    if (open) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  void _setOpen(bool next) {
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
      _animateTo(next);
    }
    widget.onOpenChange?.call(next);
  }

  void _handleOpen() => _setOpen(true);

  void _handleClose([Object? result]) => _setOpen(false);

  @override
  void dispose() {
    _animationController.removeStatusListener(_handleAnimationStatus);
    _animationController.dispose();
    super.dispose();
  }

  Widget _resolveTrigger() {
    if (widget.trigger != null) {
      return widget.trigger is ShadDrawerTrigger
          ? widget.trigger!
          : ShadDrawerTrigger(child: widget.trigger!);
    }
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadDrawerTrigger) return item;
      }
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadDrawerContent) return item;
      }
      for (final item in widget.children!) {
        if (item is! ShadDrawerTrigger) return item;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    final scrimColor = widget.barrierColor ?? const Color(0x80000000);

    return ShadDrawerScope(
      isOpen: _isOpen,
      open: _handleOpen,
      close: _handleClose,
      direction: widget.direction,
      showHandle: widget.showHandle,
      snapPoints: widget.snapPoints,
      activeSnapPoint: widget.activeSnapPoint,
      onSnapPointSelect: widget.onSnapPointChange,
      child: OverlayPortal(
        controller: _portalController,
        overlayChildBuilder: (overlayContext) {
          if (!_isOpen && _animationController.isDismissed) {
            return const SizedBox.shrink();
          }
          if (contentWidget == null) {
            return const SizedBox.shrink();
          }

          return _ShadDrawerInteractivePanel(
            direction: widget.direction,
            animation: _animationController,
            isOpen: _isOpen,
            modal: widget.modal,
            renderBackdrop: widget.modal,
            barrierColor: scrimColor,
            barrierDismissible:
                widget.dismissible && !widget.disablePointerDismissal,
            dismissible: widget.dismissible,
            dismissOnEscape: widget.dismissOnEscape,
            showHandle: widget.showHandle,
            snapPoints: widget.snapPoints,
            activeSnapPoint: widget.activeSnapPoint,
            onSnapPointChange: widget.onSnapPointChange,
            onOpen: _handleOpen,
            onClose: _handleClose,
            contentBuilder: (_) => contentWidget,
          );
        },
        child: triggerWidget,
      ),
    );
  }
}

class _ShadDrawerInteractivePanel extends StatefulWidget {
  const _ShadDrawerInteractivePanel({
    required this.direction,
    required this.animation,
    required this.isOpen,
    required this.modal,
    required this.renderBackdrop,
    required this.barrierColor,
    required this.barrierDismissible,
    required this.dismissible,
    required this.dismissOnEscape,
    required this.showHandle,
    required this.snapPoints,
    required this.activeSnapPoint,
    required this.onSnapPointChange,
    required this.onOpen,
    required this.onClose,
    required this.contentBuilder,
  });

  final ShadDrawerDirection direction;
  final Animation<double> animation;
  final bool isOpen;
  final bool modal;
  final bool renderBackdrop;
  final Color barrierColor;
  final bool barrierDismissible;
  final bool dismissible;
  final bool dismissOnEscape;
  final bool showHandle;
  final List<double>? snapPoints;
  final double? activeSnapPoint;
  final ValueChanged<double>? onSnapPointChange;
  final VoidCallback onOpen;
  final void Function([Object? result]) onClose;
  final WidgetBuilder contentBuilder;

  @override
  State<_ShadDrawerInteractivePanel> createState() =>
      _ShadDrawerInteractivePanelState();
}

class _ShadDrawerInteractivePanelState
    extends State<_ShadDrawerInteractivePanel>
    with SingleTickerProviderStateMixin {
  final GlobalKey _surfaceKey = GlobalKey();
  late final AnimationController _reboundController;
  double _dragOffset = 0.0;
  double _reboundStartOffset = 0.0;
  double _snapDragDelta = 0.0;
  double? _uncontrolledSnapPoint;
  bool _isDragging = false;

  bool get _isVertical =>
      widget.direction == ShadDrawerDirection.bottom ||
      widget.direction == ShadDrawerDirection.top;

  bool get _hasSnapPoints =>
      _isVertical && widget.snapPoints != null && widget.snapPoints!.isNotEmpty;

  double? get _effectiveSnapPoint {
    if (!_hasSnapPoints) return null;
    return widget.activeSnapPoint ??
        _uncontrolledSnapPoint ??
        widget.snapPoints!.first;
  }

  @override
  void initState() {
    super.initState();
    if (_hasSnapPoints) {
      _uncontrolledSnapPoint =
          widget.activeSnapPoint ?? widget.snapPoints!.first;
    }
    _reboundController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 180),
        )..addListener(() {
          if (!_isDragging && mounted) {
            setState(() {
              final t = Curves.easeOutCubic.transform(_reboundController.value);
              _dragOffset = _reboundStartOffset * (1.0 - t);
            });
          }
        });
  }

  @override
  void didUpdateWidget(_ShadDrawerInteractivePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen && !oldWidget.isOpen) {
      _dragOffset = 0.0;
      _snapDragDelta = 0.0;
      if (_hasSnapPoints && widget.activeSnapPoint == null) {
        _uncontrolledSnapPoint = widget.snapPoints!.first;
      }
    }
    if (widget.activeSnapPoint != null &&
        widget.activeSnapPoint != oldWidget.activeSnapPoint) {
      _uncontrolledSnapPoint = widget.activeSnapPoint;
      _snapDragDelta = 0.0;
    }
  }

  @override
  void dispose() {
    _reboundController.dispose();
    super.dispose();
  }

  double _resolveSnapHeight(double snap, double viewportHeight) {
    if (snap > 0.0 && snap <= 1.0) {
      return snap * viewportHeight;
    }
    return snap.clamp(0.0, viewportHeight);
  }

  List<double> _sortedSnapPoints(double viewportHeight) {
    final copy = List<double>.from(widget.snapPoints!);
    copy.sort(
      (a, b) => _resolveSnapHeight(
        a,
        viewportHeight,
      ).compareTo(_resolveSnapHeight(b, viewportHeight)),
    );
    return copy;
  }

  double _surfacePrimaryExtent(double viewportExtent) {
    final renderBox =
        _surfaceKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.hasSize) {
      return _isVertical ? renderBox.size.height : renderBox.size.width;
    }
    return viewportExtent * 0.5;
  }

  void _selectSnapPoint(double next) {
    final current = _effectiveSnapPoint;
    if (widget.activeSnapPoint == null) {
      setState(() {
        _uncontrolledSnapPoint = next;
        _snapDragDelta = 0.0;
        _dragOffset = 0.0;
      });
    } else {
      setState(() {
        _snapDragDelta = 0.0;
        _dragOffset = 0.0;
      });
    }
    if (current != next) {
      widget.onSnapPointChange?.call(next);
    }
  }

  void _onDragStart(DragStartDetails details) {
    _reboundController.stop();
    setState(() {
      _isDragging = true;
    });
  }

  void _onDragUpdate(DragUpdateDetails details, double viewportHeight) {
    final primaryDelta = _isVertical ? details.delta.dy : details.delta.dx;
    if (_hasSnapPoints) {
      // Positive delta means expanding drawer height.
      final expandDelta = widget.direction == ShadDrawerDirection.bottom
          ? -primaryDelta
          : primaryDelta;
      setState(() {
        _snapDragDelta += expandDelta;
      });
      return;
    }

    // Positive dismissDelta moves drawer toward closing.
    final dismissDelta = switch (widget.direction) {
      ShadDrawerDirection.bottom => primaryDelta,
      ShadDrawerDirection.top => -primaryDelta,
      ShadDrawerDirection.left => -primaryDelta,
      ShadDrawerDirection.right => primaryDelta,
    };

    setState(() {
      final next = _dragOffset + dismissDelta;
      _dragOffset = math.max(0.0, next);
    });
  }

  void _onDragEnd(DragEndDetails details, double viewportExtent) {
    _isDragging = false;
    final rawVelocity = details.primaryVelocity ?? 0.0;

    if (_hasSnapPoints) {
      final sorted = _sortedSnapPoints(viewportExtent);
      final currentSnap = _effectiveSnapPoint ?? sorted.first;
      final baseHeight = _resolveSnapHeight(currentSnap, viewportExtent);
      final minHeight = _resolveSnapHeight(sorted.first, viewportExtent);
      final projectedHeight = baseHeight + _snapDragDelta;

      // Positive dismissVelocity = fling toward closing.
      final dismissVelocity = widget.direction == ShadDrawerDirection.bottom
          ? rawVelocity
          : -rawVelocity;

      final currentIndex = sorted.indexOf(currentSnap);

      if (widget.dismissible &&
          (projectedHeight < minHeight * 0.65 ||
              (currentIndex <= 0 && dismissVelocity > 450.0))) {
        setState(() {
          _snapDragDelta = 0.0;
        });
        widget.onClose();
        return;
      }

      double chosen = sorted.first;
      if (dismissVelocity < -400.0 && currentIndex < sorted.length - 1) {
        chosen = sorted[math.max(0, currentIndex) + 1];
      } else if (dismissVelocity > 400.0 && currentIndex > 0) {
        chosen = sorted[currentIndex - 1];
      } else {
        var bestDist = double.infinity;
        for (final sp in sorted) {
          final dist =
              (_resolveSnapHeight(sp, viewportExtent) - projectedHeight).abs();
          if (dist < bestDist) {
            bestDist = dist;
            chosen = sp;
          }
        }
      }

      _selectSnapPoint(chosen);
      return;
    }

    final dismissVelocity = switch (widget.direction) {
      ShadDrawerDirection.bottom => rawVelocity,
      ShadDrawerDirection.top => -rawVelocity,
      ShadDrawerDirection.left => -rawVelocity,
      ShadDrawerDirection.right => rawVelocity,
    };

    final extent = _surfacePrimaryExtent(viewportExtent);
    final threshold = math.max(60.0, extent * 0.3);

    if (widget.dismissible &&
        (_dragOffset >= threshold || dismissVelocity > 450.0)) {
      widget.onClose();
      return;
    }

    _reboundStartOffset = _dragOffset;
    if (_reboundStartOffset > 0.0) {
      _reboundController.forward(from: 0.0);
    } else {
      setState(() => _dragOffset = 0.0);
    }
  }

  Alignment _alignmentForDirection() {
    return switch (widget.direction) {
      ShadDrawerDirection.bottom => Alignment.bottomCenter,
      ShadDrawerDirection.top => Alignment.topCenter,
      ShadDrawerDirection.left => Alignment.centerLeft,
      ShadDrawerDirection.right => Alignment.centerRight,
    };
  }

  Offset _beginSlideOffset() {
    return switch (widget.direction) {
      ShadDrawerDirection.bottom => const Offset(0.0, 1.0),
      ShadDrawerDirection.top => const Offset(0.0, -1.0),
      ShadDrawerDirection.left => const Offset(-1.0, 0.0),
      ShadDrawerDirection.right => const Offset(1.0, 0.0),
    };
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.maybeSizeOf(context) ?? const Size(800, 600);
    final viewportExtent = _isVertical ? size.height : size.width;
    final curved = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    double? snapContainerHeight;
    double extraSnapDismissOffset = 0.0;
    if (_hasSnapPoints) {
      final sorted = _sortedSnapPoints(size.height);
      final minH = _resolveSnapHeight(sorted.first, size.height);
      final maxH = _resolveSnapHeight(sorted.last, size.height);
      final activeH = _resolveSnapHeight(_effectiveSnapPoint!, size.height);
      final targetH = activeH + _snapDragDelta;
      if (targetH < minH) {
        snapContainerHeight = minH;
        extraSnapDismissOffset = minH - targetH;
      } else {
        snapContainerHeight = targetH.clamp(minH, maxH);
      }
    }

    final totalDismissDrag = _hasSnapPoints
        ? extraSnapDismissOffset
        : _dragOffset;
    final dragVector = switch (widget.direction) {
      ShadDrawerDirection.bottom => Offset(0.0, totalDismissDrag),
      ShadDrawerDirection.top => Offset(0.0, -totalDismissDrag),
      ShadDrawerDirection.left => Offset(-totalDismissDrag, 0.0),
      ShadDrawerDirection.right => Offset(totalDismissDrag, 0.0),
    };

    Widget drawerSurface = KeyedSubtree(
      key: _surfaceKey,
      child: widget.contentBuilder(context),
    );

    if (snapContainerHeight != null) {
      drawerSurface = AnimatedContainer(
        duration: _isDragging
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: snapContainerHeight,
        child: drawerSurface,
      );
    }

    drawerSurface = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: _isVertical ? _onDragStart : null,
      onVerticalDragUpdate: _isVertical
          ? (d) => _onDragUpdate(d, size.height)
          : null,
      onVerticalDragEnd: _isVertical ? (d) => _onDragEnd(d, size.height) : null,
      onHorizontalDragStart: !_isVertical ? _onDragStart : null,
      onHorizontalDragUpdate: !_isVertical
          ? (d) => _onDragUpdate(d, size.width)
          : null,
      onHorizontalDragEnd: !_isVertical
          ? (d) => _onDragEnd(d, size.width)
          : null,
      child: Transform.translate(
        offset: dragVector,
        child: SlideTransition(
          textDirection: TextDirection.ltr,
          position: Tween<Offset>(
            begin: _beginSlideOffset(),
            end: Offset.zero,
          ).animate(curved),
          child: drawerSurface,
        ),
      ),
    );

    // Lifts the panel above the on-screen keyboard on mobile platforms.
    Widget positionedPanel = ShadKeyboardInsets(
      child: Align(alignment: _alignmentForDirection(), child: drawerSurface),
    );

    if (widget.modal) {
      positionedPanel = FocusScope(
        autofocus: true,
        child: Focus(
          autofocus: true,
          canRequestFocus: true,
          child: positionedPanel,
        ),
      );
    } else {
      positionedPanel = Focus(
        autofocus: false,
        canRequestFocus: true,
        child: positionedPanel,
      );
    }

    if (widget.dismissOnEscape) {
      positionedPanel = CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
        },
        child: positionedPanel,
      );
    }

    Widget overlayContent;
    if (widget.renderBackdrop) {
      final dragFade = viewportExtent > 0
          ? (1.0 - (totalDismissDrag / (viewportExtent * 0.5)).clamp(0.0, 1.0))
          : 1.0;
      overlayContent = Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: curved,
              builder: (context, child) {
                return Opacity(
                  opacity: (curved.value * dragFade).clamp(0.0, 1.0),
                  child: child,
                );
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.barrierDismissible ? widget.onClose : () {},
                child: ColoredBox(color: widget.barrierColor),
              ),
            ),
          ),
          Positioned.fill(child: positionedPanel),
        ],
      );
    } else {
      overlayContent = positionedPanel;
    }

    return ShadDrawerScope(
      isOpen: widget.isOpen,
      open: widget.onOpen,
      close: widget.onClose,
      direction: widget.direction,
      showHandle: widget.showHandle,
      snapPoints: widget.snapPoints,
      activeSnapPoint: _effectiveSnapPoint,
      onSnapPointSelect: _selectSnapPoint,
      child: widget.renderBackdrop
          ? Positioned.fill(
              child: IgnorePointer(
                ignoring: !widget.isOpen,
                child: overlayContent,
              ),
            )
          : IgnorePointer(ignoring: !widget.isOpen, child: overlayContent),
    );
  }
}

/// Visual drag handle pill rendered inside [ShadDrawerContent].
class ShadDrawerHandle extends StatelessWidget {
  const ShadDrawerHandle({super.key, this.direction, this.color});

  final ShadDrawerDirection? direction;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveDirection =
        direction ??
        ShadDrawerScope.maybeOf(context)?.direction ??
        ShadDrawerDirection.bottom;
    final isVertical =
        effectiveDirection == ShadDrawerDirection.bottom ||
        effectiveDirection == ShadDrawerDirection.top;
    final pillColor =
        color ?? theme.colors.mutedForeground.withValues(alpha: 0.3);

    return Center(
      child: Padding(
        padding: isVertical
            ? const EdgeInsets.symmetric(vertical: 10.0)
            : const EdgeInsets.symmetric(horizontal: 10.0),
        child: Container(
          width: isVertical ? 48.0 : 5.0,
          height: isVertical ? 5.0 : 48.0,
          decoration: BoxDecoration(
            color: pillColor,
            borderRadius: BorderRadius.circular(999.0),
          ),
        ),
      ),
    );
  }
}

/// Trigger element that opens an enclosing [ShadDrawer] when activated.
class ShadDrawerTrigger extends StatelessWidget {
  const ShadDrawerTrigger({
    super.key,
    this.child,
    this.builder,
    this.enabled = true,
    this.onTap,
  }) : assert(
         child != null || builder != null,
         'Either child or builder must be provided.',
       );

  final Widget? child;
  final Widget Function(BuildContext context, VoidCallback open)? builder;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scope = ShadDrawerScope.maybeOf(context);
    void handleOpen() {
      if (!enabled) return;
      onTap?.call();
      scope?.open();
    }

    if (builder != null) {
      return builder!(context, handleOpen);
    }

    return _wrapDrawerButtonOrInteractive(
      child!,
      enabled: enabled,
      onActivate: handleOpen,
    );
  }
}

/// Styled drawer surface matching shadcn/ui `DrawerContent`.
class ShadDrawerContent extends StatelessWidget {
  const ShadDrawerContent({
    super.key,
    this.header,
    this.footer,
    this.child,
    this.children,
    this.showHandle,
    this.width,
    this.maxWidth,
    this.height,
    this.maxHeight,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.semanticLabel,
  });

  final Widget? header;
  final Widget? footer;
  final Widget? child;
  final List<Widget>? children;

  /// Overrides [ShadDrawer.showHandle] for this surface.
  final bool? showHandle;

  final double? width;
  final double? maxWidth;
  final double? height;
  final double? maxHeight;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadDrawerScope.maybeOf(context);
    final direction = scope?.direction ?? ShadDrawerDirection.bottom;
    final effectiveShowHandle = showHandle ?? scope?.showHandle ?? true;
    final hasSnapPoints =
        scope?.snapPoints != null && scope!.snapPoints!.isNotEmpty;
    final viewport = MediaQuery.maybeSizeOf(context) ?? const Size(800, 600);

    final isVertical =
        direction == ShadDrawerDirection.bottom ||
        direction == ShadDrawerDirection.top;

    final BorderRadiusGeometry effectiveRadius =
        borderRadius ??
        switch (direction) {
          ShadDrawerDirection.bottom => BorderRadius.only(
            topLeft: Radius.circular(theme.radii.xl),
            topRight: Radius.circular(theme.radii.xl),
          ),
          ShadDrawerDirection.top => BorderRadius.only(
            bottomLeft: Radius.circular(theme.radii.xl),
            bottomRight: Radius.circular(theme.radii.xl),
          ),
          ShadDrawerDirection.left => BorderRadius.only(
            topRight: Radius.circular(theme.radii.xl),
            bottomRight: Radius.circular(theme.radii.xl),
          ),
          ShadDrawerDirection.right => BorderRadius.only(
            topLeft: Radius.circular(theme.radii.xl),
            bottomLeft: Radius.circular(theme.radii.xl),
          ),
        };

    final sideBorder = BorderSide(
      color: borderColor ?? colors.border,
      width: 1.0,
    );
    final border = switch (direction) {
      ShadDrawerDirection.bottom => Border(top: sideBorder),
      ShadDrawerDirection.top => Border(bottom: sideBorder),
      ShadDrawerDirection.left => Border(right: sideBorder),
      ShadDrawerDirection.right => Border(left: sideBorder),
    };

    final items = <Widget>[?header, ?child, ...?children, ?footer];

    final hasFlexChild = items.any((w) => w is Flexible);
    final columnChildren = <Widget>[];
    if (isVertical &&
        direction == ShadDrawerDirection.bottom &&
        effectiveShowHandle) {
      columnChildren.add(ShadDrawerHandle(direction: direction));
    }

    if (hasFlexChild) {
      columnChildren.addAll(items);
    } else {
      // Sticky header & footer with a scrollable middle so long content
      // never overflows on short screens (landscape phones, split-screen
      // windows, or with the on-screen keyboard open). The scroll view only
      // claims drag gestures when its content actually overflows, so drag to
      // dismiss keeps working for content that fits.
      final leading = <Widget>[];
      final middle = <Widget>[];
      final trailing = <Widget>[];
      for (final item in items) {
        if (trailing.isEmpty &&
            middle.isEmpty &&
            (identical(item, header) || item is ShadDrawerHeader)) {
          leading.add(item);
        } else if (identical(item, footer) || item is ShadDrawerFooter) {
          trailing.add(item);
        } else {
          middle.add(item);
        }
      }
      columnChildren.addAll(leading);
      final scrollBody = SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: middle,
        ),
      );
      if (!isVertical || hasSnapPoints) {
        // Fills the panel so the footer stays pinned to its edge.
        columnChildren.add(Expanded(child: scrollBody));
      } else if (middle.isNotEmpty) {
        columnChildren.add(Flexible(child: scrollBody));
      }
      columnChildren.addAll(trailing);
    }

    if (isVertical &&
        direction == ShadDrawerDirection.top &&
        effectiveShowHandle) {
      columnChildren.add(ShadDrawerHandle(direction: direction));
    }

    Widget content = Column(
      mainAxisSize: (isVertical && !hasSnapPoints)
          ? MainAxisSize.min
          : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: columnChildren,
    );

    if (!isVertical && effectiveShowHandle) {
      final handle = ShadDrawerHandle(direction: direction);
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: direction == ShadDrawerDirection.left
            ? [Expanded(child: content), handle]
            : [handle, Expanded(child: content)],
      );
    }

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    final BoxConstraints constraints;
    if (isVertical) {
      final resolvedMaxH = maxHeight ?? math.max(120.0, viewport.height - 96.0);
      constraints = BoxConstraints(
        minWidth: width ?? viewport.width,
        maxWidth: maxWidth ?? viewport.width,
        minHeight: height ?? 0.0,
        maxHeight: hasSnapPoints ? double.infinity : (height ?? resolvedMaxH),
      );
    } else {
      final defaultW = math.min(viewport.width * 0.75, 384.0);
      final resolvedW =
          width ??
          (maxWidth != null ? math.min(defaultW, maxWidth!) : defaultW);
      constraints = BoxConstraints(
        minWidth: resolvedW,
        maxWidth: maxWidth ?? resolvedW,
        minHeight: viewport.height,
        maxHeight: viewport.height,
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      scopesRoute: true,
      namesRoute: semanticLabel != null,
      label: semanticLabel,
      child: ConstrainedBox(
        constraints: constraints,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor ?? colors.background,
            borderRadius: effectiveRadius,
            border: border,
            boxShadow: shadows ?? theme.shadows.lg,
          ),
          child: ClipRRect(
            borderRadius: effectiveRadius,
            child: DefaultTextStyle.merge(
              style: theme.typography.resolve(
                theme.typography.body,
                color: colors.foreground,
              ),
              child: SafeArea(
                top: direction == ShadDrawerDirection.top || !isVertical,
                bottom: direction == ShadDrawerDirection.bottom || !isVertical,
                left: direction == ShadDrawerDirection.left || isVertical,
                right: direction == ShadDrawerDirection.right || isVertical,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header section of [ShadDrawerContent], matching shadcn/ui `DrawerHeader`.
class ShadDrawerHeader extends StatelessWidget {
  const ShadDrawerHeader({
    super.key,
    this.title,
    this.description,
    this.children,
    this.padding = const EdgeInsets.all(16.0),
    this.gap = 6.0,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final Widget? title;
  final Widget? description;
  final List<Widget>? children;
  final EdgeInsetsGeometry padding;
  final double gap;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[?title, ?description, ...?children];
    final spaced = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) spaced.add(SizedBox(height: gap));
      spaced.add(items[i]);
    }
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: spaced,
      ),
    );
  }
}

/// Title inside [ShadDrawerHeader], matching shadcn/ui `DrawerTitle`.
class ShadDrawerTitle extends StatelessWidget {
  const ShadDrawerTitle({
    super.key,
    required this.child,
    this.style,
    this.textAlign,
  });

  final Widget child;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            height: 1.3,
            letterSpacing: -0.2,
          ),
          color: theme.colors.foreground,
        )
        .merge(style);

    return Semantics(
      header: true,
      child: DefaultTextStyle.merge(
        style: effectiveStyle,
        textAlign: textAlign ?? TextAlign.start,
        child: child,
      ),
    );
  }
}

/// Description inside [ShadDrawerHeader], matching shadcn/ui
/// `DrawerDescription`.
class ShadDrawerDescription extends StatelessWidget {
  const ShadDrawerDescription({
    super.key,
    required this.child,
    this.style,
    this.textAlign,
  });

  final Widget child;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(theme.typography.muted, color: theme.colors.mutedForeground)
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      textAlign: textAlign ?? TextAlign.start,
      child: child,
    );
  }
}

/// Footer section of [ShadDrawerContent], matching shadcn/ui `DrawerFooter`.
class ShadDrawerFooter extends StatelessWidget {
  const ShadDrawerFooter({
    super.key,
    this.children,
    this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.gap = 8.0,
    this.direction = Axis.vertical,
    this.mainAxisAlignment = MainAxisAlignment.end,
  });

  final List<Widget>? children;
  final Widget? child;
  final EdgeInsetsGeometry padding;
  final double gap;
  final Axis direction;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (children != null) {
      final spaced = <Widget>[];
      for (var i = 0; i < children!.length; i++) {
        if (i > 0) {
          spaced.add(
            direction == Axis.vertical
                ? SizedBox(height: gap)
                : SizedBox(width: gap),
          );
        }
        spaced.add(children![i]);
      }
      body = direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: spaced,
            )
          : Row(
              mainAxisAlignment: mainAxisAlignment,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: spaced,
            );
    } else {
      body = child ?? const SizedBox.shrink();
    }

    return Padding(padding: padding, child: body);
  }
}

/// Wraps a button or interactive element to close the enclosing [ShadDrawer]
/// when activated, matching shadcn/ui `DrawerClose`.
class ShadDrawerClose extends StatelessWidget {
  const ShadDrawerClose({
    super.key,
    this.child,
    this.builder,
    this.onPressed,
    this.result,
    this.enabled = true,
  }) : assert(
         child != null || builder != null,
         'Either child or builder must be provided.',
       );

  final Widget? child;
  final Widget Function(BuildContext context, VoidCallback close)? builder;
  final VoidCallback? onPressed;
  final Object? result;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scope = ShadDrawerScope.maybeOf(context);
    void handleClose() {
      if (!enabled) return;
      onPressed?.call();
      scope?.close(result);
    }

    if (builder != null) {
      return builder!(context, handleClose);
    }

    return _wrapDrawerButtonOrInteractive(
      child!,
      enabled: enabled,
      onActivate: handleClose,
    );
  }
}

Widget _wrapDrawerButtonOrInteractive(
  Widget child, {
  required bool enabled,
  required VoidCallback onActivate,
}) {
  if (child is ShadButton) {
    final buttonEnabled = enabled && !child.disabled && !child.loading;
    return ShadButton(
      key: child.key,
      variant: child.variant,
      size: child.size,
      leading: child.leading,
      trailing: child.trailing,
      disabled: !buttonEnabled,
      loading: child.loading,
      loadingIndicator: child.loadingIndicator,
      rounded: child.rounded,
      borderRadius: child.borderRadius,
      backgroundColor: child.backgroundColor,
      foregroundColor: child.foregroundColor,
      borderColor: child.borderColor,
      padding: child.padding,
      width: child.width,
      height: child.height,
      fullWidth: child.fullWidth,
      focusNode: child.focusNode,
      autofocus: child.autofocus,
      cursor: child.cursor,
      semanticLabel: child.semanticLabel,
      onLongPress: child.onLongPress,
      onPressed: buttonEnabled
          ? () {
              child.onPressed?.call();
              onActivate();
            }
          : null,
      child: child.child,
    );
  }

  return ShadInteractive(
    enabled: enabled,
    onTap: onActivate,
    semanticButton: true,
    builder: (context, _) => child,
  );
}
