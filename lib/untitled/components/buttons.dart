import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../theme/uui_color_scheme.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import 'tooltip.dart';

/// Untitled UI button sizes (`xs`, `sm`, `md`, `lg`, `xl`).
enum UuiButtonSize { xs, sm, md, lg, xl }

/// Untitled UI button colors.
enum UuiButtonColor {
  primary,
  secondary,
  tertiary,
  linkGray,
  linkColor,
  primaryDestructive,
  secondaryDestructive,
  tertiaryDestructive,
  linkDestructive;

  bool get isLink =>
      this == linkGray || this == linkColor || this == linkDestructive;
}

/// Resolved colors for a [UuiButtonColor] in a given interaction state.
@immutable
class UuiButtonColors {
  const UuiButtonColors({
    required this.background,
    required this.foreground,
    required this.icon,
    this.ring,
    this.skeuomorphic = false,
    this.highlight = false,
    this.underline,
    required this.outline,
  });

  final Color background;
  final Color foreground;
  final Color icon;
  final Color? ring;
  final bool skeuomorphic;
  final bool highlight;

  /// Underline color for link buttons (transparent when not hovered).
  final Color? underline;

  /// Focus outline color (`outline-brand` / `outline-error`).
  final Color outline;

  /// Resolves the Untitled UI styles for [color].
  static UuiButtonColors resolve(
    UuiColorScheme c,
    UuiButtonColor color, {
    bool hovered = false,
    bool loading = false,
  }) {
    final active = hovered || loading;
    const transparent = Color(0x00000000);
    const white = Color(0xFFFFFFFF);
    switch (color) {
      case UuiButtonColor.primary:
        return UuiButtonColors(
          background: active ? c.bgBrandSolidHover : c.bgBrandSolid,
          foreground: white,
          icon: white.withValues(alpha: hovered ? 0.7 : 0.6),
          skeuomorphic: true,
          highlight: true,
          outline: c.borderBrand,
        );
      case UuiButtonColor.secondary:
        return UuiButtonColors(
          background: active ? c.bgPrimaryHover : c.bgPrimary,
          foreground: hovered ? c.textSecondaryHover : c.textSecondary,
          icon: hovered ? c.fgQuaternaryHover : c.fgQuaternary,
          ring: c.borderPrimary,
          skeuomorphic: true,
          outline: c.borderBrand,
        );
      case UuiButtonColor.tertiary:
        return UuiButtonColors(
          background: active ? c.bgPrimaryHover : transparent,
          foreground: hovered ? c.textTertiaryHover : c.textTertiary,
          icon: hovered ? c.fgQuaternaryHover : c.fgQuaternary,
          outline: c.borderBrand,
        );
      case UuiButtonColor.linkColor:
        return UuiButtonColors(
          background: transparent,
          foreground: hovered
              ? c.textBrandSecondaryHover
              : c.textBrandSecondary,
          icon: hovered ? c.fgBrandSecondaryHover : c.fgBrandSecondaryAlt,
          underline: hovered ? c.fgBrandSecondaryAlt : transparent,
          outline: c.borderBrand,
        );
      case UuiButtonColor.linkGray:
        return UuiButtonColors(
          background: transparent,
          foreground: hovered ? c.textTertiaryHover : c.textTertiary,
          icon: hovered ? c.fgQuaternaryHover : c.fgQuaternary,
          underline: hovered ? c.fgQuaternary : transparent,
          outline: c.borderBrand,
        );
      case UuiButtonColor.primaryDestructive:
        return UuiButtonColors(
          background: active ? c.bgErrorSolidHover : c.bgErrorSolid,
          foreground: white,
          icon: white.withValues(alpha: hovered ? 0.7 : 0.6),
          skeuomorphic: true,
          highlight: true,
          outline: c.borderError,
        );
      case UuiButtonColor.secondaryDestructive:
        return UuiButtonColors(
          background: active ? c.bgErrorPrimary : c.bgPrimary,
          foreground: hovered ? c.textErrorPrimaryHover : c.textErrorPrimary,
          icon: hovered ? c.fgErrorPrimary : c.fgErrorSecondary,
          ring: c.borderErrorSubtle,
          skeuomorphic: true,
          outline: c.borderError,
        );
      case UuiButtonColor.tertiaryDestructive:
        return UuiButtonColors(
          background: active ? c.bgErrorPrimary : transparent,
          foreground: hovered ? c.textErrorPrimaryHover : c.textErrorPrimary,
          icon: hovered ? c.fgErrorPrimary : c.fgErrorSecondary,
          outline: c.borderError,
        );
      case UuiButtonColor.linkDestructive:
        return UuiButtonColors(
          background: transparent,
          foreground: hovered ? c.textErrorPrimaryHover : c.textErrorPrimary,
          icon: hovered ? c.fgErrorPrimary : c.fgErrorSecondary,
          underline: hovered ? c.textErrorPrimaryHover : transparent,
          outline: c.borderError,
        );
    }
  }
}

/// Size metrics for [UuiButtonSize] (`px`, `py`, `gap`, text, and the
/// square `data-icon-only` padding).
@immutable
class UuiButtonMetrics {
  const UuiButtonMetrics({
    required this.padding,
    required this.iconOnlyPadding,
    required this.gap,
    required this.large,
    required this.iconSize,
    required this.iconStroke,
  });

  final EdgeInsets padding;
  final double iconOnlyPadding;
  final double gap;

  /// `text-md` (true) or `text-sm` (false).
  final bool large;
  final double iconSize;
  final double iconStroke;

  static UuiButtonMetrics of(UuiButtonSize size) => switch (size) {
    UuiButtonSize.xs => const UuiButtonMetrics(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      iconOnlyPadding: 8,
      gap: 4,
      large: false,
      iconSize: 16,
      iconStroke: 2.25,
    ),
    UuiButtonSize.sm => const UuiButtonMetrics(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      iconOnlyPadding: 8,
      gap: 4,
      large: false,
      iconSize: 20,
      iconStroke: 2,
    ),
    UuiButtonSize.md => const UuiButtonMetrics(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      iconOnlyPadding: 10,
      gap: 4,
      large: false,
      iconSize: 20,
      iconStroke: 2,
    ),
    UuiButtonSize.lg => const UuiButtonMetrics(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      iconOnlyPadding: 12,
      gap: 6,
      large: true,
      iconSize: 20,
      iconStroke: 2,
    ),
    UuiButtonSize.xl => const UuiButtonMetrics(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      iconOnlyPadding: 14,
      gap: 6,
      large: true,
      iconSize: 20,
      iconStroke: 2,
    ),
  };
}

/// Untitled UI `Button`.
///
/// Supports the nine Untitled UI colors, five sizes, leading/trailing icons,
/// icon-only mode (no [child]), loading and disabled states, keyboard focus
/// outline, and the skeuomorphic shading of filled buttons.
///
/// ```dart
/// UuiButton(
///   color: UuiButtonColor.secondary,
///   iconLeading: const UuiIcon(UuiIcons.plus),
///   onPressed: () {},
///   child: const Text('New project'),
/// )
/// ```
class UuiButton extends StatelessWidget {
  const UuiButton({
    super.key,
    this.child,
    this.onPressed,
    this.size = UuiButtonSize.sm,
    this.color = UuiButtonColor.primary,
    this.iconLeading,
    this.iconTrailing,
    this.isDisabled = false,
    this.isLoading = false,
    this.showTextWhileLoading = false,
    this.noTextPadding = false,
    this.fullWidth = false,
    this.borderRadius,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Button label, usually a [Text]. Omit for an icon-only button.
  final Widget? child;
  final VoidCallback? onPressed;
  final UuiButtonSize size;
  final UuiButtonColor color;

  /// Icon before the label (sized 20px, 16px for `xs`, and colored).
  final Widget? iconLeading;

  /// Icon after the label.
  final Widget? iconTrailing;
  final bool isDisabled;

  /// Shows a spinner and blocks presses.
  final bool isLoading;

  /// Keeps the label visible next to the spinner while loading.
  final bool showTextWhileLoading;

  /// Removes the `px-0.5` padding around the label.
  final bool noTextPadding;

  /// Stretches the button to the available width.
  final bool fullWidth;

  /// Overrides the corner radius (default `rounded-lg`, 8px).
  final BorderRadius? borderRadius;

  /// Accessibility label, required for icon-only buttons.
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  bool get _enabled => !isDisabled && !isLoading && onPressed != null;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final metrics = UuiButtonMetrics.of(size);
    final isLink = color.isLink;
    final iconOnly =
        child == null && (iconLeading != null || iconTrailing != null);
    final radius =
        borderRadius ??
        (isLink ? BorderRadius.circular(4) : BorderRadius.circular(8));

    return ShadInteractive(
      enabled: _enabled,
      onTap: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticButton: true,
      cursor: isDisabled ? SystemMouseCursors.forbidden : null,
      builder: (context, state) {
        final colors = UuiButtonColors.resolve(
          theme.colors,
          color,
          hovered: state.hovered,
          loading: isLoading,
        );
        final textStyle =
            (metrics.large ? theme.typography.md : theme.typography.sm).semibold
                .withColor(colors.foreground);

        Widget? label;
        if (child != null) {
          label = DefaultTextStyle.merge(
            style: textStyle.copyWith(
              decoration: colors.underline != null
                  ? TextDecoration.underline
                  : null,
              decorationColor: colors.underline,
            ),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            child: Padding(
              padding: noTextPadding || isLink
                  ? EdgeInsets.zero
                  : const EdgeInsets.symmetric(horizontal: 2),
              child: child,
            ),
          );
        }

        final spinner = UuiSpinnerIcon(
          size: metrics.iconSize,
          color: colors.foreground,
        );
        final hideContent = isLoading && !showTextWhileLoading;

        final items = <Widget>[
          if (isLoading && showTextWhileLoading) spinner,
          if (iconLeading != null && !(isLoading && showTextWhileLoading))
            iconLeading!,
          if (label != null) Flexible(child: label),
          if (iconTrailing != null && !(isLoading && showTextWhileLoading))
            iconTrailing!,
        ];

        Widget content = IconTheme.merge(
          data: IconThemeData(color: colors.icon, size: metrics.iconSize),
          child: DefaultTextStyle.merge(
            style: textStyle,
            child: Row(
              mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: isLink
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              spacing: metrics.gap,
              children: items,
            ),
          ),
        );

        if (hideContent) {
          content = Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(visible: false, child: content),
              spinner,
            ],
          );
        }

        final padding = isLink
            ? EdgeInsets.zero
            : iconOnly
            ? EdgeInsets.all(metrics.iconOnlyPadding)
            : metrics.padding;

        Widget box = AnimatedContainer(
          duration: theme.animationDuration,
          curve: Curves.linear,
          padding: padding,
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: radius,
            boxShadow: colors.skeuomorphic ? UuiShadows.xs : null,
          ),
          child: content,
        );

        if (colors.skeuomorphic || colors.ring != null) {
          box = CustomPaint(
            foregroundPainter: UuiSurfacePainter(
              borderRadius: radius,
              skeuomorphic: colors.skeuomorphic,
              ringColor: colors.ring,
              highlight: colors.highlight,
            ),
            child: box,
          );
        }

        box = UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: radius,
          color: colors.outline,
          child: box,
        );

        if (isDisabled || (onPressed == null && !isLoading)) {
          box = Opacity(opacity: 0.5, child: box);
        }
        return box;
      },
    );
  }
}

/// Untitled UI `CloseButton` (the "X" utility button).
enum UuiCloseButtonSize { xs, sm, md, lg }

/// Untitled UI close button for dialogs, banners, and notifications.
class UuiCloseButton extends StatelessWidget {
  const UuiCloseButton({
    super.key,
    this.onPressed,
    this.size = UuiCloseButtonSize.sm,
    this.dark = false,
    this.label = 'Close',
  });

  final VoidCallback? onPressed;
  final UuiCloseButtonSize size;

  /// Light icon for dark backgrounds (`theme="dark"`).
  final bool dark;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final (box, icon) = switch (size) {
      UuiCloseButtonSize.xs => (28.0, 16.0),
      UuiCloseButtonSize.sm => (36.0, 20.0),
      UuiCloseButtonSize.md => (40.0, 20.0),
      UuiCloseButtonSize.lg => (44.0, 24.0),
    };
    return ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      semanticLabel: label,
      semanticButton: true,
      builder: (context, state) {
        final hover = state.hovered;
        final bg = dark
            ? (hover ? const Color(0x33FFFFFF) : const Color(0x00000000))
            : (hover ? c.bgPrimaryHover : const Color(0x00000000));
        final fg = dark
            ? (hover ? const Color(0xFFFFFFFF) : const Color(0xB3FFFFFF))
            : (hover ? c.fgQuaternaryHover : c.fgQuaternary);
        final radius = BorderRadius.circular(8);
        return UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: radius,
          color: c.focusRing,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: box,
            height: box,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: bg, borderRadius: radius),
            child: _XIcon(size: icon, color: fg),
          ),
        );
      },
    );
  }
}

class _XIcon extends StatelessWidget {
  const _XIcon({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _XPainter(color));
  }
}

class _XPainter extends CustomPainter {
  _XPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(18 * s, 6 * s), Offset(6 * s, 18 * s), paint);
    canvas.drawLine(Offset(6 * s, 6 * s), Offset(18 * s, 18 * s), paint);
  }

  @override
  bool shouldRepaint(_XPainter old) => old.color != color;
}

/// Untitled UI utility button colors.
enum UuiUtilityButtonColor { secondary, tertiary }

/// Untitled UI utility button sizes (`xs` = 16px icon, `sm` = 20px icon).
enum UuiUtilityButtonSize { xs, sm }

/// Untitled UI `ButtonUtility`: a compact icon-only button with an optional
/// tooltip, used in toolbars, tables, and editors.
class UuiUtilityButton extends StatelessWidget {
  const UuiUtilityButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = UuiUtilityButtonSize.sm,
    this.color = UuiUtilityButtonColor.secondary,
    this.tooltip,
    this.tooltipPlacement = UuiTooltipPlacement.top,
    this.isDisabled = false,
    this.focusNode,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final UuiUtilityButtonSize size;
  final UuiUtilityButtonColor color;

  /// Tooltip text, also used as the accessibility label.
  final String? tooltip;
  final UuiTooltipPlacement tooltipPlacement;
  final bool isDisabled;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final radius = BorderRadius.circular(6);
    final secondary = color == UuiUtilityButtonColor.secondary;
    final enabled = !isDisabled && onPressed != null;
    Widget button = ShadInteractive(
      enabled: enabled,
      onTap: onPressed,
      focusNode: focusNode,
      semanticLabel: tooltip,
      semanticButton: true,
      cursor: isDisabled ? SystemMouseCursors.forbidden : null,
      builder: (context, state) {
        final hovered = state.hovered;
        Widget box = AnimatedContainer(
          duration: theme.animationDuration,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: hovered
                ? c.bgPrimaryHover
                : secondary
                ? c.bgPrimary
                : const Color(0x00000000),
            borderRadius: radius,
            boxShadow: secondary ? UuiShadows.xs : null,
          ),
          child: IconTheme.merge(
            data: IconThemeData(
              size: size == UuiUtilityButtonSize.xs ? 16 : 20,
              color: hovered ? c.fgQuaternaryHover : c.fgQuaternary,
            ),
            child: icon,
          ),
        );
        if (secondary) {
          box = CustomPaint(
            foregroundPainter: UuiSurfacePainter(
              borderRadius: radius,
              skeuomorphic: true,
              ringColor: c.borderPrimary,
            ),
            child: box,
          );
        }
        box = UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: radius,
          color: c.focusRing,
          child: box,
        );
        return enabled ? box : Opacity(opacity: 0.5, child: box);
      },
    );
    if (tooltip != null) {
      button = UuiTooltip(
        title: tooltip!,
        placement: tooltipPlacement,
        isDisabled: isDisabled,
        child: button,
      );
    }
    return button;
  }
}
