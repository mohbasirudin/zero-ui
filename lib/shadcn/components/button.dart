import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';

/// Visual style variants for [ShadButton], matching shadcn/ui `Button`.
enum ShadButtonVariant {
  defaultVariant,
  outline,
  secondary,
  ghost,
  destructive,
  link,
}

/// Size presets for [ShadButton], matching all 8 shadcn/ui button sizes.
enum ShadButtonSize {
  defaultSize,
  xs,
  sm,
  lg,
  icon,
  iconXs,
  iconSm,
  iconLg;

  /// Returns `true` for square icon-only button sizes.
  bool get isIcon => switch (this) {
    ShadButtonSize.icon ||
    ShadButtonSize.iconXs ||
    ShadButtonSize.iconSm ||
    ShadButtonSize.iconLg => true,
    _ => false,
  };
}

/// Resolved visual tokens for a button state, equivalent to shadcn/ui's
/// `buttonVariants` helper for styling buttons, links, or custom triggers.
@immutable
class ShadButtonStyle {
  const ShadButtonStyle({
    required this.decoration,
    required this.textStyle,
    required this.foregroundColor,
    required this.iconSize,
    required this.padding,
    required this.height,
    this.width,
    required this.gap,
    required this.borderRadius,
  });

  final BoxDecoration decoration;
  final TextStyle textStyle;
  final Color foregroundColor;
  final double iconSize;
  final EdgeInsetsGeometry padding;
  final double height;
  final double? width;
  final double gap;
  final BorderRadiusGeometry borderRadius;
}

/// Computes the complete [ShadButtonStyle] for a given [variant], [size], and
/// interactive state — equivalent to shadcn/ui's `buttonVariants(...)`.
ShadButtonStyle shadButtonStyle(
  ShadThemeData theme, {
  ShadButtonVariant variant = ShadButtonVariant.defaultVariant,
  ShadButtonSize size = ShadButtonSize.defaultSize,
  bool hovered = false,
  bool focused = false,
  bool pressed = false,
  bool disabled = false,
  bool rounded = false,
  BorderRadiusGeometry? borderRadius,
  BoxBorder? border,
  Color? backgroundColor,
  Color? foregroundColor,
  Color? borderColor,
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
    case ShadButtonVariant.defaultVariant:
      bg = interactive && pressed
          ? c.primary.withValues(alpha: 0.8)
          : interactive && hovered
          ? c.primary.withValues(alpha: 0.9)
          : c.primary;
      fg = c.primaryForeground;
      resolvedBorder = null;
      baseShadows = theme.shadows.xs;
    case ShadButtonVariant.destructive:
      final baseDestructive = isDark
          ? c.destructive.withValues(alpha: 0.85)
          : c.destructive;
      bg = interactive && pressed
          ? baseDestructive.withValues(alpha: 0.75)
          : interactive && hovered
          ? baseDestructive.withValues(alpha: 0.9)
          : baseDestructive;
      fg = c.destructiveForeground;
      resolvedBorder = null;
      baseShadows = theme.shadows.xs;
    case ShadButtonVariant.outline:
      bg = interactive && pressed
          ? (isDark
                ? c.input.withValues(alpha: 0.65)
                : c.accent.withValues(alpha: 0.8))
          : interactive && hovered
          ? (isDark ? c.input.withValues(alpha: 0.5) : c.accent)
          : (isDark ? c.input.withValues(alpha: 0.3) : c.background);
      fg = interactive && (hovered || pressed)
          ? c.accentForeground
          : c.foreground;
      resolvedBorder = Border.all(
        color: borderColor ?? (isDark ? c.input : c.border),
        width: 1.0,
      );
      baseShadows = theme.shadows.xs;
    case ShadButtonVariant.secondary:
      bg = interactive && pressed
          ? c.secondary.withValues(alpha: 0.7)
          : interactive && hovered
          ? c.secondary.withValues(alpha: 0.8)
          : c.secondary;
      fg = c.secondaryForeground;
      resolvedBorder = null;
      baseShadows = null;
    case ShadButtonVariant.ghost:
      bg = interactive && pressed
          ? c.accent.withValues(alpha: 0.8)
          : interactive && hovered
          ? (isDark ? c.accent.withValues(alpha: 0.5) : c.accent)
          : const Color(0x00000000);
      fg = interactive && (hovered || pressed)
          ? c.accentForeground
          : c.foreground;
      resolvedBorder = null;
      baseShadows = null;
    case ShadButtonVariant.link:
      bg = const Color(0x00000000);
      fg = c.primary;
      resolvedBorder = null;
      baseShadows = null;
  }

  final effectiveBg = backgroundColor ?? bg;
  final effectiveFg = foregroundColor ?? fg;
  final effectiveBorder =
      border ??
      (borderColor != null
          ? Border.all(color: borderColor, width: 1.0)
          : resolvedBorder);

  final double height;
  final double? width;
  final EdgeInsetsGeometry defaultPadding;
  final double fontSize;
  final double iconSize;
  final double gap;
  final BorderRadiusGeometry defaultRadius;

  switch (size) {
    case ShadButtonSize.defaultSize:
      height = 36.0;
      width = null;
      defaultPadding = const EdgeInsets.symmetric(horizontal: 16.0);
      fontSize = 14.0;
      iconSize = 16.0;
      gap = 8.0;
      defaultRadius = theme.radii.borderRadiusMd;
    case ShadButtonSize.xs:
      height = 24.0;
      width = null;
      defaultPadding = const EdgeInsets.symmetric(horizontal: 8.0);
      fontSize = 12.0;
      iconSize = 12.0;
      gap = 4.0;
      defaultRadius = theme.radii.borderRadiusSm;
    case ShadButtonSize.sm:
      height = 32.0;
      width = null;
      defaultPadding = const EdgeInsets.symmetric(horizontal: 12.0);
      fontSize = 13.0;
      iconSize = 14.0;
      gap = 6.0;
      defaultRadius = theme.radii.borderRadiusMd;
    case ShadButtonSize.lg:
      height = 40.0;
      width = null;
      defaultPadding = const EdgeInsets.symmetric(horizontal: 24.0);
      fontSize = 14.0;
      iconSize = 16.0;
      gap = 8.0;
      defaultRadius = theme.radii.borderRadiusMd;
    case ShadButtonSize.icon:
      height = 36.0;
      width = 36.0;
      defaultPadding = EdgeInsets.zero;
      fontSize = 14.0;
      iconSize = 16.0;
      gap = 0.0;
      defaultRadius = theme.radii.borderRadiusMd;
    case ShadButtonSize.iconXs:
      height = 24.0;
      width = 24.0;
      defaultPadding = EdgeInsets.zero;
      fontSize = 12.0;
      iconSize = 12.0;
      gap = 0.0;
      defaultRadius = theme.radii.borderRadiusSm;
    case ShadButtonSize.iconSm:
      height = 32.0;
      width = 32.0;
      defaultPadding = EdgeInsets.zero;
      fontSize = 13.0;
      iconSize = 14.0;
      gap = 0.0;
      defaultRadius = theme.radii.borderRadiusMd;
    case ShadButtonSize.iconLg:
      height = 40.0;
      width = 40.0;
      defaultPadding = EdgeInsets.zero;
      fontSize = 14.0;
      iconSize = 16.0;
      gap = 0.0;
      defaultRadius = theme.radii.borderRadiusMd;
  }

  final effectiveRadius =
      borderRadius ?? (rounded ? theme.radii.borderRadiusFull : defaultRadius);

  final shadows = shadFocusRingShadows(
    theme,
    focused: interactive && focused,
    invalid: interactive && focused && variant == ShadButtonVariant.destructive,
    baseShadows: baseShadows,
  );

  final decoration = BoxDecoration(
    color: effectiveBg,
    borderRadius: effectiveRadius,
    border: effectiveBorder,
    boxShadow: shadows,
  );

  final isLinkUnderline =
      variant == ShadButtonVariant.link && interactive && (hovered || pressed);

  final textStyle = theme.typography
      .resolve(
        TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500, height: 1.2),
        color: effectiveFg,
      )
      .copyWith(
        decoration: isLinkUnderline
            ? TextDecoration.underline
            : TextDecoration.none,
        decorationColor: effectiveFg,
      );

  return ShadButtonStyle(
    decoration: decoration,
    textStyle: textStyle,
    foregroundColor: effectiveFg,
    iconSize: iconSize,
    padding: padding ?? defaultPadding,
    height: height,
    width: width,
    gap: gap,
    borderRadius: effectiveRadius,
  );
}

/// Returns a [BoxDecoration] matching [ShadButton] for a given [variant],
/// [size], and state — convenient for styling links or custom triggers.
BoxDecoration shadButtonDecoration(
  ShadThemeData theme, {
  ShadButtonVariant variant = ShadButtonVariant.defaultVariant,
  ShadButtonSize size = ShadButtonSize.defaultSize,
  bool hovered = false,
  bool focused = false,
  bool pressed = false,
  bool disabled = false,
  bool rounded = false,
  BorderRadiusGeometry? borderRadius,
  BoxBorder? border,
  Color? backgroundColor,
  Color? borderColor,
}) {
  return shadButtonStyle(
    theme,
    variant: variant,
    size: size,
    hovered: hovered,
    focused: focused,
    pressed: pressed,
    disabled: disabled,
    rounded: rounded,
    borderRadius: borderRadius,
    border: border,
    backgroundColor: backgroundColor,
    borderColor: borderColor,
  ).decoration;
}

/// Inherited configuration allowing button groups (such as `ShadButtonGroup`)
/// to seamlessly customize corner radius and collapsed borders of descendant
/// [ShadButton] widgets without tight coupling.
class ShadButtonGroupScope extends InheritedWidget {
  const ShadButtonGroupScope({
    super.key,
    this.borderRadius,
    this.border,
    this.orientation,
    required super.child,
  });

  /// Corner radius override for this button's position within the group.
  final BorderRadiusGeometry? borderRadius;

  /// Border override (e.g., removing an inner seam border).
  final BoxBorder? border;

  /// Orientation of the enclosing button group (`Axis.horizontal` or
  /// `Axis.vertical`).
  final Axis? orientation;

  static ShadButtonGroupScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadButtonGroupScope>();
  }

  @override
  bool updateShouldNotify(ShadButtonGroupScope oldWidget) {
    return borderRadius != oldWidget.borderRadius ||
        border != oldWidget.border ||
        orientation != oldWidget.orientation;
  }
}

/// Displays a button or button-styled interactive control, matching the
/// shadcn/ui `Button` component.
///
/// Supports all 6 variants (`defaultVariant`, `outline`, `secondary`, `ghost`,
/// `destructive`, `link`), all 8 sizes (`defaultSize`, `xs`, `sm`, `lg`,
/// `icon`, `iconXs`, `iconSm`, `iconLg`), inline-start [leading] and
/// inline-end [trailing] slots, [disabled] and [loading] states, pill
/// [rounded] or custom [borderRadius], keyboard activation (Enter/Space),
/// focus ring, RTL mirroring, and [ShadButtonGroupScope] integration.
class ShadButton extends StatelessWidget {
  const ShadButton({
    super.key,
    this.child,
    this.onPressed,
    this.onLongPress,
    this.variant = ShadButtonVariant.defaultVariant,
    this.size = ShadButtonSize.defaultSize,
    this.leading,
    this.trailing,
    this.disabled = false,
    this.loading = false,
    this.loadingIndicator,
    this.rounded = false,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.padding,
    this.width,
    this.height,
    this.fullWidth = false,
    this.focusNode,
    this.autofocus = false,
    this.cursor,
    this.semanticLabel,
  });

  /// Primary content of the button (e.g., [Text] or [ShadIcon] for icon sizes).
  final Widget? child;

  /// Callback triggered on tap or keyboard Enter/Space activation.
  /// Passing `null` disables the button.
  final VoidCallback? onPressed;

  /// Optional long-press callback when enabled.
  final VoidCallback? onLongPress;

  /// Visual variant of the button.
  final ShadButtonVariant variant;

  /// Size preset of the button.
  final ShadButtonSize size;

  /// Optional widget rendered at inline-start before [child].
  final Widget? leading;

  /// Optional widget rendered at inline-end after [child].
  final Widget? trailing;

  /// Explicitly disables the button even when [onPressed] is non-null.
  final bool disabled;

  /// Displays a loading spinner and disables interaction while `true`.
  final bool loading;

  /// Optional custom spinner widget used when [loading] is `true`.
  final Widget? loadingIndicator;

  /// Renders a pill/circular button (`rounded-full`) when `true`.
  final bool rounded;

  /// Explicit corner radius override.
  final BorderRadiusGeometry? borderRadius;

  /// Optional background color override.
  final Color? backgroundColor;

  /// Optional text and icon color override.
  final Color? foregroundColor;

  /// Optional border color override.
  final Color? borderColor;

  /// Optional inner padding override.
  final EdgeInsetsGeometry? padding;

  /// Optional explicit width.
  final double? width;

  /// Optional explicit height.
  final double? height;

  /// Expands the button horizontally to fill available width when `true`.
  final bool fullWidth;

  /// Optional focus node for keyboard navigation and programmatic focus.
  final FocusNode? focusNode;

  /// Whether this button should request focus when mounted.
  final bool autofocus;

  /// Optional mouse cursor override.
  final MouseCursor? cursor;

  /// Accessible label for screen readers (especially important for icon-only
  /// buttons).
  final String? semanticLabel;

  bool get _isEnabled => !disabled && !loading && onPressed != null;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final groupScope = ShadButtonGroupScope.maybeOf(context);
    final effectiveRadius =
        borderRadius ??
        (rounded ? theme.radii.borderRadiusFull : groupScope?.borderRadius);

    Widget result = ShadInteractive(
      enabled: _isEnabled,
      onTap: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: cursor,
      semanticLabel: semanticLabel,
      semanticButton: true,
      activateOnEnter: false,
      activateOnSpace: false,
      builder: (context, state) {
        final style = shadButtonStyle(
          theme,
          variant: variant,
          size: size,
          hovered: state.hovered,
          focused: state.focused,
          pressed: state.pressed,
          disabled: state.disabled,
          rounded: rounded,
          borderRadius: effectiveRadius,
          border: groupScope?.border,
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          borderColor: borderColor,
          padding: padding,
        );

        final spinner =
            loadingIndicator ??
            _ShadButtonSpinner(
              size: style.iconSize,
              color: style.foregroundColor,
            );

        Widget content;
        if (size.isIcon) {
          content = loading
              ? spinner
              : (child ?? leading ?? trailing ?? const SizedBox.shrink());
        } else {
          final effectiveLeading = loading ? spinner : leading;
          final spacedItems = <Widget>[];
          void addSlot(Widget slot, {bool flexible = false}) {
            if (spacedItems.isNotEmpty) {
              spacedItems.add(SizedBox(width: style.gap));
            }
            spacedItems.add(
              flexible ? Flexible(fit: FlexFit.loose, child: slot) : slot,
            );
          }

          if (effectiveLeading != null) addSlot(effectiveLeading);
          if (child != null) addSlot(child!, flexible: child is! Flexible);
          if (trailing != null) addSlot(trailing!);

          content = Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: spacedItems,
          );
        }

        final effectiveHeight = height ?? style.height;
        final effectiveWidth =
            width ?? (fullWidth ? double.infinity : style.width);

        Widget buttonBox = AnimatedContainer(
          duration: theme.animationDuration,
          width: effectiveWidth,
          height: effectiveHeight,
          padding: style.padding,
          decoration: style.decoration,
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
              child: Align(widthFactor: 1.0, heightFactor: 1.0, child: content),
            ),
          ),
        );

        if (state.disabled) {
          buttonBox = Opacity(opacity: 0.5, child: buttonBox);
        }

        return buttonBox;
      },
    );

    if (_isEnabled && onPressed != null) {
      result = CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.enter): onPressed!,
          const SingleActivator(LogicalKeyboardKey.space): onPressed!,
        },
        child: result,
      );
    }

    return result;
  }
}

class _ShadButtonSpinner extends StatefulWidget {
  const _ShadButtonSpinner({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  State<_ShadButtonSpinner> createState() => _ShadButtonSpinnerState();
}

class _ShadButtonSpinnerState extends State<_ShadButtonSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final icon = ShadIcon(
      ShadIconData.loader,
      size: widget.size,
      color: widget.color,
    );
    if (disableAnimations) {
      return icon;
    }
    return AnimatedBuilder(
      animation: _controller,
      child: icon,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * math.pi,
          child: child,
        );
      },
    );
  }
}
