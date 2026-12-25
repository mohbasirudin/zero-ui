import 'dart:ui' as ui show lerpDouble;

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';

/// Visual variants for [ShadToggle], matching shadcn/ui `Toggle`.
enum ShadToggleVariant { defaultVariant, outline }

/// Size presets for [ShadToggle], matching shadcn/ui `Toggle`.
enum ShadToggleSize { sm, defaultSize, lg }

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
    TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500, height: 1.2),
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
            decoration: _ShadToggleDecoration._from(style.decoration),
            child: DefaultTextStyle.merge(
              style: style.textStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: IconTheme(
                data: IconThemeData(
                  color: style.foregroundColor,
                  size: style.iconSize,
                ),
                // Shrink-wrap like CSS `inline-flex` instead of filling
                // the available width (Container.alignment would expand).
                child: Align(
                  widthFactor: 1.0,
                  heightFactor: 1.0,
                  child: content,
                ),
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

/// A [BoxDecoration] wrapper whose [lerpFrom]/[lerpTo] keeps non-uniform
/// border sides color-uniform whenever sides transition between
/// [BorderStyle.none] and [BorderStyle.solid], preventing Flutter's
/// `Border.paint` assertion when `borderRadius` is non-zero (e.g. during
/// LTR <-> RTL transitions in grouped outline toggles).
class _ShadToggleDecoration extends BoxDecoration {
  const _ShadToggleDecoration({
    super.color,
    super.image,
    super.border,
    super.borderRadius,
    super.boxShadow,
    super.gradient,
    super.backgroundBlendMode,
    super.shape,
  });

  factory _ShadToggleDecoration._from(BoxDecoration source) {
    return _ShadToggleDecoration(
      color: source.color,
      image: source.image,
      border: source.border,
      borderRadius: source.borderRadius,
      boxShadow: source.boxShadow,
      gradient: source.gradient,
      backgroundBlendMode: source.backgroundBlendMode,
      shape: source.shape,
    );
  }

  @override
  BoxDecoration? lerpFrom(Decoration? a, double t) => switch (a) {
    null => _ShadToggleDecoration._from(scale(t)),
    BoxDecoration() => _lerp(a, this, t),
    _ => super.lerpFrom(a, t),
  };

  @override
  BoxDecoration? lerpTo(Decoration? b, double t) => switch (b) {
    null => _ShadToggleDecoration._from(scale(1.0 - t)),
    BoxDecoration() => _lerp(this, b, t),
    _ => super.lerpTo(b, t),
  };

  static BoxDecoration _lerp(BoxDecoration a, BoxDecoration b, double t) {
    if (identical(a, b)) {
      return a is _ShadToggleDecoration ? a : _ShadToggleDecoration._from(a);
    }
    if (t == 0.0) {
      return a is _ShadToggleDecoration ? a : _ShadToggleDecoration._from(a);
    }
    if (t == 1.0) {
      return b is _ShadToggleDecoration ? b : _ShadToggleDecoration._from(b);
    }
    return _ShadToggleDecoration(
      color: Color.lerp(a.color, b.color, t),
      image: DecorationImage.lerp(a.image, b.image, t),
      border: _lerpBoxBorderSafely(a.border, b.border, t),
      borderRadius: BorderRadiusGeometry.lerp(
        a.borderRadius,
        b.borderRadius,
        t,
      ),
      boxShadow: BoxShadow.lerpList(a.boxShadow, b.boxShadow, t),
      gradient: Gradient.lerp(a.gradient, b.gradient, t),
      shape: t < 0.5 ? a.shape : b.shape,
    );
  }

  static bool _hasVisibleSides(Border border) =>
      border.top.style != BorderStyle.none ||
      border.right.style != BorderStyle.none ||
      border.bottom.style != BorderStyle.none ||
      border.left.style != BorderStyle.none;

  static Color? _singleVisibleBorderColor(Border border) {
    Color? found;
    for (final side in [border.top, border.right, border.bottom, border.left]) {
      if (side.style == BorderStyle.none) continue;
      if (found == null) {
        found = side.color;
      } else if (found != side.color) {
        return null;
      }
    }
    return found;
  }

  static BoxBorder? _lerpBoxBorderSafely(BoxBorder? a, BoxBorder? b, double t) {
    if (identical(a, b)) return a;
    if (a is! Border || b is! Border) {
      return BoxBorder.lerp(a, b, t);
    }
    final hasStyleChange =
        a.top.style != b.top.style ||
        a.right.style != b.right.style ||
        a.bottom.style != b.bottom.style ||
        a.left.style != b.left.style;
    if (!hasStyleChange) {
      return Border.lerp(a, b, t);
    }

    final visibleA = _singleVisibleBorderColor(a);
    final visibleB = _singleVisibleBorderColor(b);
    if ((_hasVisibleSides(a) && visibleA == null) ||
        (_hasVisibleSides(b) && visibleB == null)) {
      return Border.lerp(a, b, t);
    }
    final uniformColor = Color.lerp(
      visibleA ?? visibleB,
      visibleB ?? visibleA,
      t,
    );
    if (uniformColor == null) {
      return Border.lerp(a, b, t);
    }

    BorderSide lerpSide(BorderSide sa, BorderSide sb) {
      if (sa.style == sb.style) {
        if (sa.style == BorderStyle.none) return BorderSide.none;
        final lerped = BorderSide.lerp(sa, sb, t);
        if (lerped.style == BorderStyle.none || lerped.width <= 0.001) {
          return BorderSide.none;
        }
        return lerped.copyWith(color: uniformColor);
      }
      final wa = sa.style == BorderStyle.none ? 0.0 : sa.width;
      final wb = sb.style == BorderStyle.none ? 0.0 : sb.width;
      final width = ui.lerpDouble(wa, wb, t)!;
      if (width <= 0.001) {
        return BorderSide.none;
      }
      final strokeAlign = sa.strokeAlign == sb.strokeAlign
          ? sa.strokeAlign
          : ui.lerpDouble(sa.strokeAlign, sb.strokeAlign, t)!;
      return BorderSide(
        color: uniformColor,
        width: width,
        style: BorderStyle.solid,
        strokeAlign: strokeAlign,
      );
    }

    return Border(
      top: lerpSide(a.top, b.top),
      right: lerpSide(a.right, b.right),
      bottom: lerpSide(a.bottom, b.bottom),
      left: lerpSide(a.left, b.left),
    );
  }
}
