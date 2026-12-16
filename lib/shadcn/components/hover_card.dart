import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_portal.dart';

export '../utils/shad_portal.dart' show ShadAlign, ShadSide;

/// Displays a rich preview card anchored to a trigger when hovered, matching
/// the shadcn/ui `HoverCard` component.
///
/// Built on [ShadPortal] with configurable [openDelay] (default `300ms`) and
/// [closeDelay] (default `200ms`), hover-bridge persistence (stays open while
/// hovering either the trigger or popup content), Escape key dismissal,
/// outside-tap dismissal, and RTL alignment mirroring.
class ShadHoverCard extends StatefulWidget {
  const ShadHoverCard({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.openDelay = const Duration(milliseconds: 300),
    this.closeDelay = const Duration(milliseconds: 200),
    this.side = ShadSide.bottom,
    this.align = ShadAlign.center,
    this.sideOffset = 4.0,
    this.alignOffset = 0.0,
    this.trigger,
    this.content,
    this.child,
    this.children,
  });

  /// Controlled open state.
  final bool? open;

  /// Initial open state in uncontrolled mode. Defaults to `false`.
  final bool defaultOpen;

  /// Called whenever the hover card requests an open state change.
  final ValueChanged<bool>? onOpenChange;

  /// Delay before opening after hovering the trigger. Defaults to `300ms`.
  /// Can be overridden on [ShadHoverCardTrigger].
  final Duration openDelay;

  /// Delay before closing after pointer leaves both trigger and content.
  /// Defaults to `200ms`. Can be overridden on [ShadHoverCardTrigger].
  final Duration closeDelay;

  /// Preferred side of the trigger on which to show the card. Defaults to
  /// [ShadSide.bottom]. Can be overridden on [ShadHoverCardContent].
  final ShadSide side;

  /// Cross-axis alignment relative to the trigger. Defaults to
  /// [ShadAlign.center]. Can be overridden on [ShadHoverCardContent].
  final ShadAlign align;

  /// Distance in logical pixels between trigger and card. Defaults to `4.0`.
  final double sideOffset;

  /// Cross-axis offset in logical pixels. Defaults to `0.0`.
  final double alignOffset;

  /// Trigger widget anchored to the hover card.
  final Widget? trigger;

  /// Content widget rendered inside the floating portal (typically
  /// [ShadHoverCardContent]).
  final Widget? content;

  /// Convenience alias for [trigger].
  final Widget? child;

  /// Optional shadcn-style composition children
  /// (`[ShadHoverCardTrigger, ShadHoverCardContent]`).
  final List<Widget>? children;

  @override
  State<ShadHoverCard> createState() => _ShadHoverCardState();
}

class _ShadHoverCardState extends State<ShadHoverCard> {
  late bool _uncontrolledOpen;
  Timer? _openTimer;
  Timer? _closeTimer;
  bool _triggerHovered = false;
  bool _contentHovered = false;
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
  void didUpdateWidget(ShadHoverCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nowOpen = _isOpen;
    if (nowOpen && !_escapeHandlerRegistered) {
      _registerEscapeHandler();
    } else if (!nowOpen && _escapeHandlerRegistered) {
      _unregisterEscapeHandler();
    }
  }

  @override
  void dispose() {
    _cancelTimers();
    _unregisterEscapeHandler();
    super.dispose();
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
      _closeImmediately();
      return true;
    }
    return false;
  }

  void _cancelOpenTimer() {
    _openTimer?.cancel();
    _openTimer = null;
  }

  void _cancelCloseTimer() {
    _closeTimer?.cancel();
    _closeTimer = null;
  }

  void _cancelTimers() {
    _cancelOpenTimer();
    _cancelCloseTimer();
  }

  void _setOpen(bool next) {
    if (_isOpen == next) return;
    if (widget.open == null) {
      if (next) {
        _registerEscapeHandler();
      } else {
        _unregisterEscapeHandler();
      }
      setState(() => _uncontrolledOpen = next);
    }
    widget.onOpenChange?.call(next);
  }

  void _closeImmediately() {
    _cancelTimers();
    _triggerHovered = false;
    _contentHovered = false;
    _setOpen(false);
  }

  void _scheduleOpen(Duration delay) {
    _cancelCloseTimer();
    if (_isOpen) return;
    _cancelOpenTimer();
    if (delay <= Duration.zero) {
      _setOpen(true);
    } else {
      _openTimer = Timer(delay, () {
        _openTimer = null;
        if (mounted && _triggerHovered) {
          _setOpen(true);
        }
      });
    }
  }

  void _scheduleClose(Duration delay) {
    _cancelOpenTimer();
    if (!_isOpen || _triggerHovered || _contentHovered) return;
    _cancelCloseTimer();
    if (delay <= Duration.zero) {
      _setOpen(false);
    } else {
      _closeTimer = Timer(delay, () {
        _closeTimer = null;
        if (mounted && !_triggerHovered && !_contentHovered) {
          _setOpen(false);
        }
      });
    }
  }

  Widget _resolveTrigger() {
    final raw = widget.trigger ?? widget.child;
    if (raw != null) return raw;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadHoverCardTrigger) return item;
      }
      for (final item in widget.children!) {
        if (item is! ShadHoverCardContent) return item;
      }
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadHoverCardContent) return item;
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
    final triggerConfig =
        triggerWidget is ShadHoverCardTrigger ? triggerWidget : null;
    final contentConfig =
        contentWidget is ShadHoverCardContent ? contentWidget : null;

    final effectiveOpenDelay = triggerConfig?.openDelay ?? widget.openDelay;
    final effectiveCloseDelay = triggerConfig?.closeDelay ?? widget.closeDelay;
    final triggerEnabled = triggerConfig?.enabled ?? true;

    final effectiveSide = contentConfig?.side ?? widget.side;
    final effectiveAlign = contentConfig?.align ?? widget.align;
    final effectiveSideOffset = contentConfig?.sideOffset ?? widget.sideOffset;
    final effectiveAlignOffset =
        contentConfig?.alignOffset ?? widget.alignOffset;
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;

    final wrappedTrigger = MouseRegion(
      onEnter: triggerEnabled
          ? (_) {
              _triggerHovered = true;
              _scheduleOpen(effectiveOpenDelay);
            }
          : null,
      onExit: triggerEnabled
          ? (_) {
              _triggerHovered = false;
              _scheduleClose(effectiveCloseDelay);
            }
          : null,
      child: triggerWidget,
    );

    return ShadPortal(
      open: _isOpen && contentWidget != null,
      side: effectiveSide,
      align: effectiveAlign,
      sideOffset: effectiveSideOffset,
      alignOffset: effectiveAlignOffset,
      dismissOnTapOutside: true,
      dismissOnEscape: false,
      onDismiss: _closeImmediately,
      overlayBuilder: (overlayContext) {
        return Directionality(
          textDirection: dir,
          child: MouseRegion(
            onEnter: (_) {
              _contentHovered = true;
              _cancelCloseTimer();
            },
            onExit: (_) {
              _contentHovered = false;
              _scheduleClose(effectiveCloseDelay);
            },
            child: contentWidget ?? const SizedBox.shrink(),
          ),
        );
      },
      child: wrappedTrigger,
    );
  }
}

/// Semantic trigger wrapper inside [ShadHoverCard], matching shadcn/ui
/// `HoverCardTrigger`.
///
/// Optionally overrides [openDelay] and [closeDelay] for this trigger.
class ShadHoverCardTrigger extends StatelessWidget {
  const ShadHoverCardTrigger({
    super.key,
    required this.child,
    this.openDelay,
    this.closeDelay,
    this.enabled = true,
  });

  final Widget child;
  final Duration? openDelay;
  final Duration? closeDelay;
  final bool enabled;

  @override
  Widget build(BuildContext context) => child;
}

/// Floating card surface displayed when a [ShadHoverCard] opens, matching
/// shadcn/ui `HoverCardContent`.
class ShadHoverCardContent extends StatelessWidget {
  const ShadHoverCardContent({
    super.key,
    this.child,
    this.children,
    this.side,
    this.align,
    this.sideOffset,
    this.alignOffset,
    this.width,
    this.maxWidth,
    this.padding = const EdgeInsets.all(16.0),
    this.gap = 8.0,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.textDirection,
    this.semanticLabel,
  }) : assert(
          child != null || children != null,
          'Provide either child or children.',
        );

  final Widget? child;
  final List<Widget>? children;

  /// Optional placement side override read by [ShadHoverCard].
  final ShadSide? side;

  /// Optional cross-axis alignment override read by [ShadHoverCard].
  final ShadAlign? align;

  /// Optional side offset override read by [ShadHoverCard].
  final double? sideOffset;

  /// Optional cross-axis offset override read by [ShadHoverCard].
  final double? alignOffset;

  /// Optional explicit card width (defaults to `256.0` / `w-64` when both
  /// [width] and [maxWidth] are null).
  final double? width;

  /// Optional maximum width constraint.
  final double? maxWidth;

  final EdgeInsetsGeometry padding;
  final double gap;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;
  final TextDirection? textDirection;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;

    final Widget body = children != null
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: gap,
            children: children!,
          )
        : child!;

    final BoxConstraints constraints;
    if (width != null) {
      constraints = BoxConstraints.tightFor(width: width);
    } else if (maxWidth != null) {
      constraints = BoxConstraints(maxWidth: maxWidth!);
    } else {
      constraints = const BoxConstraints.tightFor(width: 256.0);
    }

    Widget surface = Semantics(
      container: true,
      label: semanticLabel,
      child: ConstrainedBox(
        constraints: constraints,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor ?? colors.popover,
            borderRadius: effectiveRadius,
            border: Border.all(
              color: borderColor ?? colors.border,
              width: 1.0,
            ),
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
                child: body,
              ),
            ),
          ),
        ),
      ),
    );

    if (textDirection != null) {
      surface = Directionality(
        textDirection: textDirection!,
        child: surface,
      );
    }

    return surface;
  }
}
