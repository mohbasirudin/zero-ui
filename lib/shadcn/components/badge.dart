import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';

/// Visual variants for [ShadBadge], matching shadcn/ui `Badge`.
enum ShadBadgeVariant {
  defaultVariant,
  secondary,
  destructive,
  outline,
  ghost,
  link,
}

/// Displays a compact status pill or interactive badge, matching the shadcn/ui
/// `Badge` component.
///
/// Supports all 6 variants (`defaultVariant`, `secondary`, `destructive`,
/// `outline`, `ghost`, `link`), inline-start [leading] and inline-end
/// [trailing] icons/spinners (automatically mirrored in RTL), optional [onTap]
/// interactivity with keyboard focus ring, and custom colors/radius.
class ShadBadge extends StatelessWidget {
  const ShadBadge({
    super.key,
    required this.child,
    this.variant = ShadBadgeVariant.defaultVariant,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderRadius,
    this.padding,
    this.gap = 4.0,
    this.focusNode,
    this.semanticLabel,
  });

  /// Primary content displayed inside the badge (typically a [Text] widget).
  final Widget child;

  /// Visual style variant of the badge.
  final ShadBadgeVariant variant;

  /// Optional widget (e.g., [ShadIcon] or spinner) placed at inline-start.
  final Widget? leading;

  /// Optional widget (e.g., [ShadIcon] or spinner) placed at inline-end.
  final Widget? trailing;

  /// Optional tap callback. When provided, the badge becomes keyboard-focusable
  /// and interactive with hover/press styling and focus ring.
  final VoidCallback? onTap;

  /// Optional long-press callback when interactive.
  final VoidCallback? onLongPress;

  /// Optional background color override.
  final Color? backgroundColor;

  /// Optional text and icon color override.
  final Color? foregroundColor;

  /// Optional border color override.
  final Color? borderColor;

  /// Optional corner radius override. Defaults to a full pill radius.
  final BorderRadiusGeometry? borderRadius;

  /// Optional inner padding override.
  final EdgeInsetsGeometry? padding;

  /// Spacing between [leading], [child], and [trailing]. Defaults to `4.0`.
  final double gap;

  /// Optional focus node used when [onTap] is provided.
  final FocusNode? focusNode;

  /// Optional semantic label for accessibility.
  final String? semanticLabel;

  _BadgeColors _resolveColors(
    ShadThemeData theme, {
    required bool interactive,
    required bool hovered,
    required bool pressed,
  }) {
    final c = theme.colors;
    final activeHover = interactive && (hovered || pressed);

    Color bg;
    Color fg;
    Color? border;

    switch (variant) {
      case ShadBadgeVariant.defaultVariant:
        bg = activeHover
            ? c.primary.withValues(alpha: pressed ? 0.8 : 0.9)
            : c.primary;
        fg = c.primaryForeground;
        border = null;
      case ShadBadgeVariant.secondary:
        bg = activeHover
            ? c.secondary.withValues(alpha: pressed ? 0.7 : 0.8)
            : c.secondary;
        fg = c.secondaryForeground;
        border = null;
      case ShadBadgeVariant.destructive:
        bg = activeHover
            ? c.destructive.withValues(alpha: pressed ? 0.8 : 0.9)
            : c.destructive;
        fg = c.destructiveForeground;
        border = null;
      case ShadBadgeVariant.outline:
        bg = activeHover ? c.accent : const Color(0x00000000);
        fg = activeHover ? c.accentForeground : c.foreground;
        border = c.border;
      case ShadBadgeVariant.ghost:
        bg = activeHover ? c.accent : const Color(0x00000000);
        fg = activeHover ? c.accentForeground : c.foreground;
        border = null;
      case ShadBadgeVariant.link:
        bg = const Color(0x00000000);
        fg = c.primary;
        border = null;
    }

    return _BadgeColors(
      background: backgroundColor ?? bg,
      foreground: foregroundColor ?? fg,
      border: borderColor ?? border,
    );
  }

  Widget _buildSurface(
    BuildContext context,
    ShadThemeData theme, {
    required bool interactive,
    required bool hovered,
    required bool focused,
    required bool pressed,
  }) {
    final resolved = _resolveColors(
      theme,
      interactive: interactive,
      hovered: hovered,
      pressed: pressed,
    );

    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusFull;
    final effectivePadding =
        padding ?? const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0);
    final isLinkUnderline =
        variant == ShadBadgeVariant.link && (hovered || pressed);

    final textStyle = theme.typography
        .resolve(theme.typography.bodyXs, color: resolved.foreground)
        .copyWith(
          fontWeight: FontWeight.w500,
          decoration: isLinkUnderline
              ? TextDecoration.underline
              : TextDecoration.none,
          decorationColor: resolved.foreground,
        );

    final rowChildren = <Widget>[
      if (leading != null) ...[leading!, SizedBox(width: gap)],
      // Truncate long labels instead of overflowing narrow containers.
      Flexible(child: child),
      if (trailing != null) ...[SizedBox(width: gap), trailing!],
    ];

    final shadows = shadFocusRingShadows(
      theme,
      focused: focused,
      invalid: focused && variant == ShadBadgeVariant.destructive,
    );

    return AnimatedContainer(
      duration: theme.animationDuration,
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: resolved.background,
        borderRadius: effectiveRadius,
        border: resolved.border != null
            ? Border.all(color: resolved.border!, width: 1.0)
            : Border.all(color: const Color(0x00000000), width: 1.0),
        boxShadow: shadows,
      ),
      child: DefaultTextStyle.merge(
        style: textStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: IconTheme(
          data: IconThemeData(color: resolved.foreground, size: 12.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: rowChildren,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final interactive = onTap != null || onLongPress != null;

    if (!interactive) {
      final surface = _buildSurface(
        context,
        theme,
        interactive: false,
        hovered: false,
        focused: false,
        pressed: false,
      );
      if (semanticLabel != null) {
        return Semantics(label: semanticLabel, child: surface);
      }
      return surface;
    }

    Widget result = ShadInteractive(
      onTap: onTap,
      onLongPress: onLongPress,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      semanticButton: variant != ShadBadgeVariant.link,
      activateOnEnter: false,
      activateOnSpace: false,
      builder: (context, state) {
        Widget surface = _buildSurface(
          context,
          theme,
          interactive: true,
          hovered: state.hovered,
          focused: state.focused,
          pressed: state.pressed,
        );
        if (variant == ShadBadgeVariant.link) {
          surface = Semantics(link: true, child: surface);
        }
        return surface;
      },
    );

    if (onTap != null) {
      result = CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.enter): onTap!,
          const SingleActivator(LogicalKeyboardKey.space): onTap!,
        },
        child: result,
      );
    }

    return result;
  }
}

class _BadgeColors {
  const _BadgeColors({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;
}
