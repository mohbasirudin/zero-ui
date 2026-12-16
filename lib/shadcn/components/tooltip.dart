import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_portal.dart';

export '../utils/shad_portal.dart' show ShadAlign, ShadSide;

class _ShadTooltipProviderScope extends InheritedWidget {
  const _ShadTooltipProviderScope({
    required this.state,
    required this.delayDuration,
    required this.skipDelayDuration,
    required super.child,
  });

  final _ShadTooltipProviderState state;
  final Duration delayDuration;
  final Duration skipDelayDuration;

  static _ShadTooltipProviderScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadTooltipProviderScope>();
  }

  @override
  bool updateShouldNotify(_ShadTooltipProviderScope oldWidget) {
    return delayDuration != oldWidget.delayDuration ||
        skipDelayDuration != oldWidget.skipDelayDuration;
  }
}

/// Configures shared tooltip hover delay and skip-delay timing for descendant
/// [ShadTooltip] widgets, matching shadcn/ui `TooltipProvider`.
class ShadTooltipProvider extends StatefulWidget {
  const ShadTooltipProvider({
    super.key,
    this.delayDuration = const Duration(milliseconds: 300),
    this.skipDelayDuration = const Duration(milliseconds: 300),
    required this.child,
  });

  /// Delay before a hovered tooltip opens. Defaults to `300ms`.
  final Duration delayDuration;

  /// Window after closing a tooltip during which hovering another tooltip opens
  /// immediately without waiting for [delayDuration]. Defaults to `300ms`.
  final Duration skipDelayDuration;

  final Widget child;

  @override
  State<ShadTooltipProvider> createState() => _ShadTooltipProviderState();
}

class _ShadTooltipProviderState extends State<ShadTooltipProvider> {
  Timer? _skipTimer;
  bool _skipDelayActive = false;

  bool get isSkipDelayActive => _skipDelayActive;

  void notifyTooltipOpened() {
    _skipTimer?.cancel();
    _skipTimer = null;
    _skipDelayActive = true;
  }

  void notifyTooltipClosed() {
    _skipTimer?.cancel();
    if (widget.skipDelayDuration <= Duration.zero) {
      _skipDelayActive = false;
      return;
    }
    _skipDelayActive = true;
    _skipTimer = Timer(widget.skipDelayDuration, () {
      _skipDelayActive = false;
      _skipTimer = null;
    });
  }

  @override
  void dispose() {
    _skipTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ShadTooltipProviderScope(
      state: this,
      delayDuration: widget.delayDuration,
      skipDelayDuration: widget.skipDelayDuration,
      child: widget.child,
    );
  }
}

class _ShadTooltipRenderScope extends InheritedWidget {
  const _ShadTooltipRenderScope({
    required this.side,
    required this.align,
    required this.showArrow,
    required super.child,
  });

  final ShadSide side;
  final ShadAlign align;
  final bool showArrow;

  static _ShadTooltipRenderScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadTooltipRenderScope>();
  }

  @override
  bool updateShouldNotify(_ShadTooltipRenderScope oldWidget) {
    return side != oldWidget.side ||
        align != oldWidget.align ||
        showArrow != oldWidget.showArrow;
  }
}

/// A popup that displays information related to an element when the element
/// receives keyboard focus or mouse hover, matching the shadcn/ui `Tooltip`
/// component.
///
/// Built on [ShadPortal] with directional arrow indicators, hover delay &
/// [ShadTooltipProvider] skip-delay support, keyboard focus activation,
/// Escape key dismissal, and RTL alignment mirroring.
class ShadTooltip extends StatefulWidget {
  const ShadTooltip({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.delayDuration,
    this.side = ShadSide.top,
    this.align = ShadAlign.center,
    this.sideOffset = 6.0,
    this.alignOffset = 0.0,
    this.showArrow = true,
    this.trigger,
    this.content,
    this.message,
    this.child,
    this.children,
  });

  /// Controlled open state.
  final bool? open;

  /// Initial open state for uncontrolled mode. Defaults to `false`.
  final bool defaultOpen;

  /// Callback notified whenever the tooltip open state changes.
  final ValueChanged<bool>? onOpenChange;

  /// Hover delay override. Falls back to enclosing [ShadTooltipProvider] or
  /// `300ms`.
  final Duration? delayDuration;

  /// Side relative to the trigger. Defaults to [ShadSide.top]. Can be
  /// overridden on [ShadTooltipContent].
  final ShadSide side;

  /// Cross-axis alignment relative to the trigger. Defaults to
  /// [ShadAlign.center]. Can be overridden on [ShadTooltipContent].
  final ShadAlign align;

  /// Distance between trigger and tooltip. Defaults to `6.0`.
  final double sideOffset;

  /// Cross-axis offset in logical pixels. Defaults to `0.0`.
  final double alignOffset;

  /// Displays a directional arrow pointing toward the trigger when `true`.
  /// Defaults to `true`.
  final bool showArrow;

  /// Trigger widget anchored to the tooltip.
  final Widget? trigger;

  /// Tooltip content widget (typically [ShadTooltipContent]).
  final Widget? content;

  /// Convenience plain-text tooltip message alternative to [content].
  final String? message;

  /// Convenience alias for [trigger].
  final Widget? child;

  /// Optional shadcn-style children (`[ShadTooltipTrigger,
  /// ShadTooltipContent]`).
  final List<Widget>? children;

  @override
  State<ShadTooltip> createState() => _ShadTooltipState();
}

class _ShadTooltipState extends State<ShadTooltip> {
  late bool _uncontrolledOpen;
  Timer? _openTimer;
  bool _triggerHovered = false;
  bool _contentHovered = false;
  bool _triggerFocused = false;
  bool _escapeHandlerRegistered = false;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.defaultOpen;
    if (_isOpen) {
      _registerEscapeHandler();
    }
  }

  @override
  void didUpdateWidget(ShadTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasOpen = oldWidget.open ?? _uncontrolledOpen;
    final nowOpen = _isOpen;
    if (nowOpen && !_escapeHandlerRegistered) {
      _registerEscapeHandler();
    } else if (!nowOpen && _escapeHandlerRegistered) {
      _unregisterEscapeHandler();
    }
    if (widget.open != null && wasOpen != nowOpen) {
      final providerScope = _ShadTooltipProviderScope.maybeOf(context);
      if (nowOpen) {
        providerScope?.state.notifyTooltipOpened();
      } else {
        providerScope?.state.notifyTooltipClosed();
      }
    }
  }

  void _registerEscapeHandler() {
    if (_escapeHandlerRegistered) return;
    HardwareKeyboard.instance.addHandler(_handleGlobalKeyEvent);
    _escapeHandlerRegistered = true;
  }

  void _unregisterEscapeHandler() {
    if (!_escapeHandlerRegistered) return;
    HardwareKeyboard.instance.removeHandler(_handleGlobalKeyEvent);
    _escapeHandlerRegistered = false;
  }

  bool _handleGlobalKeyEvent(KeyEvent event) {
    if (!_isOpen) return false;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _cancelTimer();
      _setOpen(false);
      return true;
    }
    return false;
  }

  void _cancelTimer() {
    _openTimer?.cancel();
    _openTimer = null;
  }

  Duration _effectiveDelay(BuildContext context) {
    final providerScope = _ShadTooltipProviderScope.maybeOf(context);
    if (providerScope != null && providerScope.state.isSkipDelayActive) {
      return Duration.zero;
    }
    return widget.delayDuration ??
        providerScope?.delayDuration ??
        const Duration(milliseconds: 300);
  }

  void _setOpen(bool next) {
    if (_isOpen == next) return;
    if (widget.open == null) {
      final providerScope = _ShadTooltipProviderScope.maybeOf(context);
      if (next) {
        providerScope?.state.notifyTooltipOpened();
        _registerEscapeHandler();
      } else {
        providerScope?.state.notifyTooltipClosed();
        _unregisterEscapeHandler();
      }
      setState(() => _uncontrolledOpen = next);
    }
    widget.onOpenChange?.call(next);
  }

  void _handleTriggerHoverEnter() {
    _triggerHovered = true;
    _cancelTimer();
    final delay = _effectiveDelay(context);
    if (delay <= Duration.zero) {
      _setOpen(true);
    } else {
      _openTimer = Timer(delay, () {
        if (mounted && _triggerHovered) {
          _setOpen(true);
        }
      });
    }
  }

  void _handleTriggerHoverExit() {
    _triggerHovered = false;
    _cancelTimer();
    if (!_contentHovered && !_triggerFocused) {
      _setOpen(false);
    }
  }

  void _handleContentHoverEnter() {
    _contentHovered = true;
  }

  void _handleContentHoverExit() {
    _contentHovered = false;
    if (!_triggerHovered && !_triggerFocused) {
      _setOpen(false);
    }
  }

  void _handleFocusChange(bool hasFocus) {
    _triggerFocused = hasFocus;
    _cancelTimer();
    if (hasFocus) {
      _setOpen(true);
    } else if (!_triggerHovered && !_contentHovered) {
      _setOpen(false);
    }
  }

  @override
  void dispose() {
    _cancelTimer();
    _unregisterEscapeHandler();
    super.dispose();
  }

  Widget _resolveTrigger() {
    final raw = widget.trigger ?? widget.child;
    if (raw != null) return raw;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadTooltipTrigger) return item;
      }
      for (final item in widget.children!) {
        if (item is! ShadTooltipContent) return item;
      }
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadTooltipContent) return item;
      }
      if (widget.children!.length > 1) {
        return widget.children![1];
      }
    }
    if (widget.message != null) {
      return ShadTooltipContent(child: Text(widget.message!));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    final contentConfig =
        contentWidget is ShadTooltipContent ? contentWidget : null;

    final effectiveSide = contentConfig?.side ?? widget.side;
    final effectiveAlign = contentConfig?.align ?? widget.align;
    final effectiveSideOffset = contentConfig?.sideOffset ?? widget.sideOffset;
    final effectiveAlignOffset =
        contentConfig?.alignOffset ?? widget.alignOffset;
    final effectiveShowArrow = contentConfig?.showArrow ?? widget.showArrow;

    Widget wrappedTrigger = MouseRegion(
      onEnter: (_) => _handleTriggerHoverEnter(),
      onExit: (_) => _handleTriggerHoverExit(),
      child: Focus(
        skipTraversal: true,
        canRequestFocus: false,
        onFocusChange: _handleFocusChange,
        child: triggerWidget,
      ),
    );

    if (widget.message != null) {
      wrappedTrigger = Semantics(
        tooltip: widget.message,
        child: wrappedTrigger,
      );
    }

    return ShadPortal(
      open: _isOpen && contentWidget != null,
      side: effectiveSide,
      align: effectiveAlign,
      sideOffset: effectiveSideOffset,
      alignOffset: effectiveAlignOffset,
      dismissOnTapOutside: false,
      dismissOnEscape: false,
      overlayBuilder: (overlayContext) {
        return MouseRegion(
          onEnter: (_) => _handleContentHoverEnter(),
          onExit: (_) => _handleContentHoverExit(),
          child: _ShadTooltipRenderScope(
            side: effectiveSide,
            align: effectiveAlign,
            showArrow: effectiveShowArrow,
            child: contentWidget ?? const SizedBox.shrink(),
          ),
        );
      },
      child: wrappedTrigger,
    );
  }
}

/// Semantic wrapper around a trigger widget inside [ShadTooltip], matching
/// shadcn/ui `TooltipTrigger`.
class ShadTooltipTrigger extends StatelessWidget {
  const ShadTooltipTrigger({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Directional arrow indicator painted alongside [ShadTooltipContent].
class ShadTooltipArrow extends StatelessWidget {
  const ShadTooltipArrow({
    super.key,
    required this.side,
    required this.color,
    this.width = 10.0,
    this.height = 5.0,
  });

  final ShadSide side;
  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isVertical = side == ShadSide.top || side == ShadSide.bottom;
    return SizedBox(
      width: isVertical ? width : height,
      height: isVertical ? height : width,
      child: CustomPaint(
        painter: _ShadTooltipArrowPainter(side: side, color: color),
      ),
    );
  }
}

class _ShadTooltipArrowPainter extends CustomPainter {
  const _ShadTooltipArrowPainter({
    required this.side,
    required this.color,
  });

  final ShadSide side;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    switch (side) {
      case ShadSide.top:
        // Bubble is above trigger -> arrow points down.
        path
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width / 2, size.height)
          ..close();
      case ShadSide.bottom:
        // Bubble is below trigger -> arrow points up.
        path
          ..moveTo(size.width / 2, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
      case ShadSide.left:
        // Bubble is left of trigger -> arrow points right.
        path
          ..moveTo(0, 0)
          ..lineTo(size.width, size.height / 2)
          ..lineTo(0, size.height)
          ..close();
      case ShadSide.right:
        // Bubble is right of trigger -> arrow points left.
        path
          ..moveTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height / 2)
          ..close();
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ShadTooltipArrowPainter oldDelegate) {
    return oldDelegate.side != side || oldDelegate.color != color;
  }
}

/// Styled floating tooltip bubble with directional arrow indicator, matching
/// shadcn/ui `TooltipContent`.
class ShadTooltipContent extends StatelessWidget {
  const ShadTooltipContent({
    super.key,
    required this.child,
    this.side,
    this.align,
    this.sideOffset,
    this.alignOffset,
    this.showArrow,
    this.padding = const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
    this.maxWidth = 320.0,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
  });

  final Widget child;

  /// Optional placement side override read by [ShadTooltip].
  final ShadSide? side;

  /// Optional cross-axis alignment override read by [ShadTooltip].
  final ShadAlign? align;

  /// Optional side offset override read by [ShadTooltip].
  final double? sideOffset;

  /// Optional cross-axis offset override read by [ShadTooltip].
  final double? alignOffset;

  /// Optional arrow visibility override read by [ShadTooltip].
  final bool? showArrow;

  final EdgeInsetsGeometry padding;
  final double maxWidth;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final renderScope = _ShadTooltipRenderScope.maybeOf(context);
    final resolvedSide = renderScope?.side ?? side ?? ShadSide.top;
    final resolvedAlign = renderScope?.align ?? align ?? ShadAlign.center;
    final resolvedShowArrow = renderScope?.showArrow ?? showArrow ?? true;

    final effectiveBg = backgroundColor ?? colors.foreground;
    final effectiveFg = foregroundColor ?? colors.background;
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;

    final bubble = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: effectiveRadius,
          boxShadow: theme.shadows.sm,
        ),
        child: Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: theme.typography.resolve(
              const TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
              color: effectiveFg,
            ),
            child: IconTheme(
              data: IconThemeData(color: effectiveFg, size: 12.0),
              child: child,
            ),
          ),
        ),
      ),
    );

    Widget result = bubble;
    if (resolvedShowArrow) {
      final arrow = Padding(
        padding: (resolvedSide == ShadSide.top ||
                resolvedSide == ShadSide.bottom)
            ? const EdgeInsets.symmetric(horizontal: 10.0)
            : const EdgeInsets.symmetric(vertical: 8.0),
        child: ShadTooltipArrow(
          side: resolvedSide,
          color: effectiveBg,
        ),
      );

      final crossAlignment = switch (resolvedAlign) {
        ShadAlign.start => CrossAxisAlignment.start,
        ShadAlign.center => CrossAxisAlignment.center,
        ShadAlign.end => CrossAxisAlignment.end,
      };

      result = switch (resolvedSide) {
        ShadSide.top => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossAlignment,
            children: [bubble, arrow],
          ),
        ShadSide.bottom => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossAlignment,
            children: [arrow, bubble],
          ),
        ShadSide.left => Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossAlignment,
            textDirection: TextDirection.ltr,
            children: [bubble, arrow],
          ),
        ShadSide.right => Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossAlignment,
            textDirection: TextDirection.ltr,
            children: [arrow, bubble],
          ),
      };
    }

    return Semantics(
      container: true,
      liveRegion: true,
      child: result,
    );
  }
}
