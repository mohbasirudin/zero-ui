import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_portal.dart';
import 'button.dart';

export '../utils/shad_portal.dart' show ShadAlign, ShadSide;

/// Controller interface exposed via [ShadPopover.of] / [ShadPopover.maybeOf]
/// for programmatically toggling, opening, or closing a popover.
class ShadPopoverScope extends InheritedWidget {
  const ShadPopoverScope({
    super.key,
    required this.isOpen,
    required this.open,
    required this.close,
    required this.toggle,
    required super.child,
  });

  final bool isOpen;
  final VoidCallback open;
  final VoidCallback close;
  final VoidCallback toggle;

  static ShadPopoverScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadPopoverScope>();
  }

  static ShadPopoverScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadPopoverScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadPopoverScope oldWidget) {
    return isOpen != oldWidget.isOpen;
  }
}

/// Displays rich content in an anchored portal triggered by a button or custom
/// widget, matching the shadcn/ui `Popover` component.
///
/// Built on [ShadPortal] for anchored positioning ([side], [align],
/// [sideOffset], [alignOffset]), outside-tap dismissal, Escape key dismissal,
/// and RTL alignment mirroring.
class ShadPopover extends StatefulWidget {
  const ShadPopover({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.side = ShadSide.bottom,
    this.align = ShadAlign.center,
    this.sideOffset = 4.0,
    this.alignOffset = 0.0,
    this.dismissOnTapOutside = true,
    this.dismissOnEscape = true,
    this.matchTargetWidth = false,
    this.trigger,
    this.content,
    this.child,
    this.children,
  });

  /// Controlled open state.
  final bool? open;

  /// Initial open state for uncontrolled mode. Defaults to `false`.
  final bool defaultOpen;

  /// Called whenever the popover requests an open state change.
  final ValueChanged<bool>? onOpenChange;

  /// Preferred side of the anchor on which to display the popover. Defaults to
  /// [ShadSide.bottom]. Can be overridden on [ShadPopoverContent].
  final ShadSide side;

  /// Alignment along the cross axis. Defaults to [ShadAlign.center]. Can be
  /// overridden on [ShadPopoverContent].
  final ShadAlign align;

  /// Distance in logical pixels between the anchor and popover. Defaults to
  /// `4.0`.
  final double sideOffset;

  /// Cross-axis offset in logical pixels. Defaults to `0.0`.
  final double alignOffset;

  /// Whether tapping outside dismisses the popover. Defaults to `true`.
  final bool dismissOnTapOutside;

  /// Whether pressing Escape dismisses the popover. Defaults to `true`.
  final bool dismissOnEscape;

  /// Whether the popover matches at least the width of its trigger anchor.
  final bool matchTargetWidth;

  /// Trigger widget anchored to the popover.
  final Widget? trigger;

  /// Content widget rendered inside the portal (typically [ShadPopoverContent]).
  final Widget? content;

  /// Convenience alias for [trigger].
  final Widget? child;

  /// Optional shadcn-style children (`[ShadPopoverTrigger,
  /// ShadPopoverContent]`).
  final List<Widget>? children;

  static ShadPopoverScope of(BuildContext context) =>
      ShadPopoverScope.of(context);

  static ShadPopoverScope? maybeOf(BuildContext context) =>
      ShadPopoverScope.maybeOf(context);

  @override
  State<ShadPopover> createState() => _ShadPopoverState();
}

class _ShadPopoverState extends State<ShadPopover> {
  late bool _uncontrolledOpen;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.defaultOpen;
  }

  void _setOpen(bool next) {
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
    }
    widget.onOpenChange?.call(next);
  }

  void _handleOpen() => _setOpen(true);

  void _handleClose() => _setOpen(false);

  void _handleToggle() => _setOpen(!_isOpen);

  Widget _resolveTrigger() {
    final raw = widget.trigger ?? widget.child;
    if (raw != null) {
      return raw is ShadPopoverTrigger ? raw : ShadPopoverTrigger(child: raw);
    }
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadPopoverTrigger) return item;
      }
      for (final item in widget.children!) {
        if (item is! ShadPopoverContent) {
          return ShadPopoverTrigger(child: item);
        }
      }
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadPopoverContent) return item;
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

    final contentConfig =
        contentWidget is ShadPopoverContent ? contentWidget : null;
    final effectiveSide = contentConfig?.side ?? widget.side;
    final effectiveAlign = contentConfig?.align ?? widget.align;
    final effectiveSideOffset = contentConfig?.sideOffset ?? widget.sideOffset;
    final effectiveAlignOffset =
        contentConfig?.alignOffset ?? widget.alignOffset;

    return ShadPopoverScope(
      isOpen: _isOpen,
      open: _handleOpen,
      close: _handleClose,
      toggle: _handleToggle,
      child: ShadPortal(
        open: _isOpen && contentWidget != null,
        side: effectiveSide,
        align: effectiveAlign,
        sideOffset: effectiveSideOffset,
        alignOffset: effectiveAlignOffset,
        dismissOnTapOutside: widget.dismissOnTapOutside,
        dismissOnEscape: widget.dismissOnEscape,
        matchTargetWidth: widget.matchTargetWidth,
        onDismiss: _handleClose,
        overlayBuilder: (overlayContext) {
          return ShadPopoverScope(
            isOpen: _isOpen,
            open: _handleOpen,
            close: _handleClose,
            toggle: _handleToggle,
            child: contentWidget ?? const SizedBox.shrink(),
          );
        },
        child: triggerWidget,
      ),
    );
  }
}

/// Trigger element that toggles an enclosing [ShadPopover] when activated.
class ShadPopoverTrigger extends StatelessWidget {
  const ShadPopoverTrigger({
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
  final Widget Function(BuildContext context, VoidCallback toggle)? builder;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scope = ShadPopoverScope.maybeOf(context);
    void handleToggle() {
      if (!enabled) return;
      onTap?.call();
      scope?.toggle();
    }

    if (builder != null) {
      return builder!(context, handleToggle);
    }

    final target = child!;
    if (target is ShadButton) {
      final buttonEnabled = enabled && !target.disabled && !target.loading;
      return ShadButton(
        key: target.key,
        variant: target.variant,
        size: target.size,
        leading: target.leading,
        trailing: target.trailing,
        disabled: !buttonEnabled,
        loading: target.loading,
        loadingIndicator: target.loadingIndicator,
        rounded: target.rounded,
        borderRadius: target.borderRadius,
        backgroundColor: target.backgroundColor,
        foregroundColor: target.foregroundColor,
        borderColor: target.borderColor,
        padding: target.padding,
        width: target.width,
        height: target.height,
        fullWidth: target.fullWidth,
        focusNode: target.focusNode,
        autofocus: target.autofocus,
        cursor: target.cursor,
        semanticLabel: target.semanticLabel,
        onLongPress: target.onLongPress,
        onPressed: buttonEnabled
            ? () {
                target.onPressed?.call();
                handleToggle();
              }
            : null,
        child: target.child,
      );
    }

    return ShadInteractive(
      enabled: enabled,
      onTap: handleToggle,
      semanticButton: true,
      builder: (context, _) => target,
    );
  }
}

/// Styled floating surface rendered inside a [ShadPopover], matching shadcn/ui
/// `PopoverContent`.
class ShadPopoverContent extends StatelessWidget {
  const ShadPopoverContent({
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
    this.gap = 12.0,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.semanticLabel,
  });

  final Widget? child;
  final List<Widget>? children;

  /// Optional placement side override read by [ShadPopover].
  final ShadSide? side;

  /// Optional cross-axis alignment override read by [ShadPopover].
  final ShadAlign? align;

  /// Optional side offset override read by [ShadPopover].
  final double? sideOffset;

  /// Optional cross-axis offset override read by [ShadPopover].
  final double? alignOffset;

  /// Optional explicit width (defaults to `288.0` / `w-72` when omitted and
  /// [maxWidth] is null).
  final double? width;

  /// Optional maximum width constraint.
  final double? maxWidth;

  /// Inner padding. Defaults to `EdgeInsets.all(16.0)`.
  final EdgeInsetsGeometry padding;

  /// Vertical gap when [children] is used. Defaults to `12.0`.
  final double gap;

  /// Background color override (defaults to `colors.popover`).
  final Color? backgroundColor;

  /// Border color override (defaults to `colors.border`).
  final Color? borderColor;

  /// Corner radius override (defaults to `theme.radii.borderRadiusMd`).
  final BorderRadiusGeometry? borderRadius;

  /// Elevation shadows override (defaults to `theme.shadows.md`).
  final List<BoxShadow>? shadows;

  /// Optional accessible label for the popover surface.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;

    Widget contentBody;
    if (children != null) {
      final spaced = <Widget>[];
      for (var i = 0; i < children!.length; i++) {
        if (i > 0) spaced.add(SizedBox(height: gap));
        spaced.add(children![i]);
      }
      contentBody = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: spaced,
      );
    } else {
      contentBody = child ?? const SizedBox.shrink();
    }

    final BoxConstraints constraints;
    if (width != null) {
      constraints = BoxConstraints.tightFor(width: width);
    } else if (maxWidth != null) {
      constraints = BoxConstraints(maxWidth: maxWidth!);
    } else {
      constraints = const BoxConstraints(maxWidth: 288.0);
    }

    return Semantics(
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
                child: contentBody,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header section inside [ShadPopoverContent], matching shadcn/ui
/// `PopoverHeader`.
class ShadPopoverHeader extends StatelessWidget {
  const ShadPopoverHeader({
    super.key,
    this.title,
    this.description,
    this.children,
    this.gap = 4.0,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final Widget? title;
  final Widget? description;
  final List<Widget>? children;
  final double gap;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      ?title,
      ?description,
      ...?children,
    ];
    final spaced = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) spaced.add(SizedBox(height: gap));
      spaced.add(items[i]);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: spaced,
    );
  }
}

/// Title inside [ShadPopoverHeader], matching shadcn/ui `PopoverTitle`.
class ShadPopoverTitle extends StatelessWidget {
  const ShadPopoverTitle({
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
            fontSize: 14.0,
            fontWeight: FontWeight.w500,
            height: 1.25,
          ),
          color: theme.colors.popoverForeground,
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

/// Description inside [ShadPopoverHeader], matching shadcn/ui
/// `PopoverDescription`.
class ShadPopoverDescription extends StatelessWidget {
  const ShadPopoverDescription({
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
          theme.typography.muted,
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      textAlign: textAlign ?? TextAlign.start,
      child: child,
    );
  }
}
