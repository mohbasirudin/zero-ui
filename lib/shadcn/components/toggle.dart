import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';

/// Visual variants for [ShadToggle], matching shadcn/ui `Toggle`.
enum ShadToggleVariant {
  defaultVariant,
  outline,
}

/// Size presets for [ShadToggle], matching shadcn/ui `Toggle`.
enum ShadToggleSize {
  sm,
  defaultSize,
  lg,
}

/// Resolved visual tokens for a [ShadToggle] state.
@immutable
class ShadToggleStyle {
  const ShadToggleStyle({
    required this.decoration,
    required this.textStyle,
    required this.foregroundColor,
    required this.iconSize,
    required this.padding,
    required this.height,
    required this.minWidth,
    required this.gap,
    required this.borderRadius,
  });

  final BoxDecoration decoration;
  final TextStyle textStyle;
  final Color foregroundColor;
  final double iconSize;
  final EdgeInsetsGeometry padding;
  final double height;
  final double minWidth;
  final double gap;
  final BorderRadiusGeometry borderRadius;
}

/// Computes the [ShadToggleStyle] for a given [variant], [size], and state.
ShadToggleStyle shadToggleStyle(
  ShadThemeData theme, {
  ShadToggleVariant variant = ShadToggleVariant.defaultVariant,
  ShadToggleSize size = ShadToggleSize.defaultSize,
  bool pressed = false,
  bool hovered = false,
  bool focused = false,
  bool disabled = false,
  BorderRadiusGeometry? borderRadius,
  BoxBorder? border,
  EdgeInsetsGeometry? padding,
}) {
  final c = theme.colors;
  final isDark = theme.brightness == Brightness.dark;
  final interactive = !disabled;

  Color bg;
  Color fg;
  BoxBorder? resolvedBorder;
  List<BoxShadow>? baseShadows;

  switch (variant) {
    case ShadToggleVariant.defaultVariant:
      if (pressed) {
        bg = c.accent;
        fg = c.accentForeground;
      } else if (interactive && hovered) {
        bg = c.muted;
        fg = c.mutedForeground;
      } else {
        bg = const Color(0x00000000);
        fg = c.foreground;
      }
      resolvedBorder = null;
      baseShadows = null;
    case ShadToggleVariant.outline:
      if (pressed) {
        bg = c.accent;
        fg = c.accentForeground;
      } else if (interactive && hovered) {
        bg = isDark ? c.input.withValues(alpha: 0.5) : c.accent;
        fg = c.accentForeground;
      } else {
        bg = const Color(0x00000000);
        fg = c.foreground;
      }
      resolvedBorder = Border.all(
        color: isDark ? c.input : c.border,
        width: 1.0,
      );
      baseShadows = theme.shadows.xs;
  }

  final double height;
  final double minWidth;
  final EdgeInsetsGeometry defaultPadding;
  final double fontSize;
  final double iconSize;
  final double gap;

  switch (size) {
    case ShadToggleSize.sm:
      height = 32.0;
      minWidth = 32.0;
      defaultPadding = const EdgeInsets.symmetric(horizontal: 8.0);
      fontSize = 13.0;
      iconSize = 14.0;
      gap = 6.0;
    case ShadToggleSize.defaultSize:
      height = 36.0;
      minWidth = 36.0;
      defaultPadding = const EdgeInsets.symmetric(horizontal: 10.0);
      fontSize = 14.0;
      iconSize = 16.0;
      gap = 8.0;
    case ShadToggleSize.lg:
      height = 40.0;
      minWidth = 40.0;
      defaultPadding = const EdgeInsets.symmetric(horizontal: 12.0);
      fontSize = 14.0;
      iconSize = 16.0;
      gap = 8.0;
  }

  final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;
  final effectiveBorder = border ?? resolvedBorder;

  final shadows = shadFocusRingShadows(
    theme,
    focused: interactive && focused,
    baseShadows: baseShadows,
  );

  final decoration = BoxDecoration(
    color: bg,
    borderRadius: effectiveRadius,
    border: effectiveBorder,
    boxShadow: shadows,
  );

  final textStyle = theme.typography.resolve(
    TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      height: 1.2,
    ),
    color: fg,
  );

  return ShadToggleStyle(
    decoration: decoration,
    textStyle: textStyle,
    foregroundColor: fg,
    iconSize: iconSize,
    padding: padding ?? defaultPadding,
    height: height,
    minWidth: minWidth,
    gap: gap,
    borderRadius: effectiveRadius,
  );
}

/// A two-state button that can be toggled on or off, matching the shadcn/ui
/// `Toggle` component.
///
/// Supports controlled ([pressed]) and uncontrolled ([defaultPressed]) state,
/// `defaultVariant` and `outline` variants, `sm` / `defaultSize` / `lg` sizes,
/// [leading] and [trailing] slots, keyboard Enter/Space activation, focus ring,
/// [disabled] state, semantics (`toggled`), and RTL mirroring.
class ShadToggle extends StatefulWidget {
  const ShadToggle({
    super.key,
    this.pressed,
    this.defaultPressed = false,
    this.onPressedChange,
    this.variant = ShadToggleVariant.defaultVariant,
    this.size = ShadToggleSize.defaultSize,
    this.disabled = false,
    this.child,
    this.leading,
    this.trailing,
    this.focusNode,
    this.autofocus = false,
    this.padding,
    this.borderRadius,
    this.border,
    this.width,
    this.height,
    this.cursor,
    this.semanticLabel,
  });

  /// Controlled pressed state. When non-null, [ShadToggle] displays this value
  /// and notifies requests to toggle via [onPressedChange].
  final bool? pressed;

  /// Initial pressed state when uncontrolled (defaults to `false`).
  final bool defaultPressed;

  /// Called with the next pressed state whenever the toggle is activated.
  final ValueChanged<bool>? onPressedChange;

  /// Visual style variant (`defaultVariant` or `outline`).
  final ShadToggleVariant variant;

  /// Size preset (`sm`, `defaultSize`, or `lg`).
  final ShadToggleSize size;

  /// Disables interaction and renders at 50% opacity.
  final bool disabled;

  /// Primary content of the toggle (e.g., [Text] or [ShadIcon]).
  final Widget? child;

  /// Optional widget rendered at inline-start before [child].
  final Widget? leading;

  /// Optional widget rendered at inline-end after [child].
  final Widget? trailing;

  /// Optional focus node for keyboard focus management.
  final FocusNode? focusNode;

  /// Whether this toggle should request focus when mounted.
  final bool autofocus;

  /// Optional inner padding override.
  final EdgeInsetsGeometry? padding;

  /// Optional corner radius override.
  final BorderRadiusGeometry? borderRadius;

  /// Optional border override.
  final BoxBorder? border;

  /// Optional explicit width override.
  final double? width;

  /// Optional explicit height override.
  final double? height;

  /// Optional mouse cursor override.
  final MouseCursor? cursor;

  /// Accessible label for screen readers.
  final String? semanticLabel;

  @override
  State<ShadToggle> createState() => _ShadToggleState();
}

class _ShadToggleState extends State<ShadToggle> {
  late bool _internalPressed;

  bool get _isPressed => widget.pressed ?? _internalPressed;

  @override
  void initState() {
    super.initState();
    _internalPressed = widget.pressed ?? widget.defaultPressed;
  }

  @override
  void didUpdateWidget(ShadToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pressed != null && oldWidget.pressed == null) {
      _internalPressed = widget.pressed!;
    }
  }

  void _handleToggle() {
    if (widget.disabled) return;
    final next = !_isPressed;
    if (widget.pressed == null) {
      setState(() => _internalPressed = next);
    }
    widget.onPressedChange?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isPressed = _isPressed;

    return Semantics(
      toggled: isPressed,
      child: ShadInteractive(
        enabled: !widget.disabled,
        onTap: _handleToggle,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        cursor: widget.cursor,
        semanticLabel: widget.semanticLabel,
        semanticButton: true,
        builder: (context, state) {
          final style = shadToggleStyle(
            theme,
            variant: widget.variant,
            size: widget.size,
            pressed: isPressed,
            hovered: state.hovered,
            focused: state.focused,
            disabled: state.disabled,
            borderRadius: widget.borderRadius,
            border: widget.border,
            padding: widget.padding,
          );

          final items = <Widget>[
            ?widget.leading,
            ?widget.child,
            ?widget.trailing,
          ];
          final spacedItems = <Widget>[];
          for (var i = 0; i < items.length; i++) {
            if (i > 0) {
              spacedItems.add(SizedBox(width: style.gap));
            }
            spacedItems.add(items[i]);
          }

          Widget content = Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: spacedItems,
          );

          final BoxConstraints constraints;
          if (widget.width != null || widget.height != null) {
            constraints = BoxConstraints(
              minWidth: widget.width ?? style.minWidth,
              maxWidth: widget.width ?? double.infinity,
              minHeight: widget.height ?? style.height,
              maxHeight: widget.height ?? style.height,
            );
          } else {
            constraints = BoxConstraints(
              minWidth: style.minWidth,
              minHeight: style.height,
            );
          }

          Widget box = AnimatedContainer(
            duration: theme.animationDuration,
            constraints: constraints,
            padding: style.padding,
            decoration: style.decoration,
            alignment: Alignment.center,
            child: DefaultTextStyle.merge(
              style: style.textStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: IconTheme(
                data: IconThemeData(
                  color: style.foregroundColor,
                  size: style.iconSize,
                ),
                child: content,
              ),
            ),
          );

          if (state.disabled) {
            box = Opacity(opacity: 0.5, child: box);
          }

          return box;
        },
      ),
    );
  }
}
