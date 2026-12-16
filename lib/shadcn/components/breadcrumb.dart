import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';

/// Root navigation landmark for displaying a hierarchical path of links,
/// matching the shadcn/ui `Breadcrumb` component.
///
/// Compose with [ShadBreadcrumbList], [ShadBreadcrumbItem],
/// [ShadBreadcrumbLink], [ShadBreadcrumbPage], [ShadBreadcrumbSeparator], and
/// [ShadBreadcrumbEllipsis].
class ShadBreadcrumb extends StatelessWidget {
  const ShadBreadcrumb({
    super.key,
    this.child,
    this.children,
    this.semanticLabel = 'Breadcrumb',
    this.textDirection,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  /// Typically a [ShadBreadcrumbList].
  final Widget? child;

  /// Convenience list of breadcrumb items/separators wrapped automatically in
  /// [ShadBreadcrumbList].
  final List<Widget>? children;

  /// Accessible navigation landmark label (defaults to `'Breadcrumb'`).
  final String? semanticLabel;

  /// Optional explicit reading direction override for RTL layouts.
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    Widget content = child ?? ShadBreadcrumbList(children: children!);

    if (textDirection != null) {
      content = Directionality(textDirection: textDirection!, child: content);
    }

    return Semantics(container: true, label: semanticLabel, child: content);
  }
}

/// Ordered wrapping list of [ShadBreadcrumbItem] and [ShadBreadcrumbSeparator]
/// widgets, matching shadcn/ui `BreadcrumbList`.
class ShadBreadcrumbList extends StatelessWidget {
  const ShadBreadcrumbList({
    super.key,
    required this.children,
    this.spacing = 8.0,
    this.runSpacing = 6.0,
    this.alignment = WrapAlignment.start,
    this.crossAxisAlignment = WrapCrossAlignment.center,
    this.style,
  });

  final List<Widget> children;

  /// Horizontal gap between breadcrumb entries (`gap-1.5 sm:gap-2.5`).
  final double spacing;

  /// Vertical gap when items wrap onto multiple lines.
  final double runSpacing;

  final WrapAlignment alignment;
  final WrapCrossAlignment crossAxisAlignment;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final mutedColor = theme.colors.mutedForeground;
    final baseStyle = theme.typography
        .resolve(theme.typography.body, color: mutedColor)
        .merge(style);

    return DefaultTextStyle.merge(
      style: baseStyle,
      child: IconTheme(
        data: IconThemeData(size: 14.0, color: mutedColor),
        child: Wrap(
          alignment: alignment,
          crossAxisAlignment: crossAxisAlignment,
          spacing: spacing,
          runSpacing: runSpacing,
          children: children,
        ),
      ),
    );
  }
}

/// Wraps an individual breadcrumb entry (`inline-flex items-center gap-1.5`),
/// matching shadcn/ui `BreadcrumbItem`.
class ShadBreadcrumbItem extends StatelessWidget {
  const ShadBreadcrumbItem({
    super.key,
    this.child,
    this.children,
    this.gap = 6.0,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (children != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: gap,
        children: children!,
      );
    }
    return child!;
  }
}

/// Clickable link within a [ShadBreadcrumbItem], matching shadcn/ui
/// `BreadcrumbLink`.
///
/// Transitions from `mutedForeground` to `foreground` on hover/focus/press and
/// supports keyboard Enter/Space activation and focus rings.
class ShadBreadcrumbLink extends StatelessWidget {
  const ShadBreadcrumbLink({
    super.key,
    required this.child,
    this.onTap,
    this.disabled = false,
    this.focusNode,
    this.autofocus = false,
    this.cursor,
    this.semanticLabel,
    this.style,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool disabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final MouseCursor? cursor;
  final String? semanticLabel;
  final TextStyle? style;

  bool get _isInteractive => !disabled && onTap != null;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = disableAnimations
        ? Duration.zero
        : theme.animationDuration;

    return Semantics(
      link: true,
      enabled: _isInteractive,
      label: semanticLabel,
      child: ShadInteractive(
        enabled: _isInteractive,
        onTap: onTap,
        focusNode: focusNode,
        autofocus: autofocus,
        cursor:
            cursor ??
            (_isInteractive
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic),
        builder: (context, state) {
          final isHighlighted =
              _isInteractive &&
              (state.hovered || state.focused || state.pressed);
          final textColor = isHighlighted
              ? colors.foreground
              : colors.mutedForeground;
          final resolvedStyle = theme.typography
              .resolve(theme.typography.body, color: textColor)
              .merge(style);

          Widget content = AnimatedContainer(
            duration: duration,
            decoration: BoxDecoration(
              borderRadius: theme.radii.borderRadiusXs,
              boxShadow: shadFocusRingShadows(
                theme,
                focused: _isInteractive && state.focused,
              ),
            ),
            child: DefaultTextStyle.merge(
              style: resolvedStyle,
              child: IconTheme(
                data: IconThemeData(size: 14.0, color: textColor),
                child: child,
              ),
            ),
          );

          if (disabled) {
            content = Opacity(opacity: 0.5, child: content);
          }

          return content;
        },
      ),
    );
  }
}

/// Displays the active/current page at the end of a breadcrumb trail
/// (non-clickable, `aria-current="page"`), matching shadcn/ui `BreadcrumbPage`.
class ShadBreadcrumbPage extends StatelessWidget {
  const ShadBreadcrumbPage({
    super.key,
    required this.child,
    this.style,
    this.semanticLabel,
  });

  final Widget child;
  final TextStyle? style;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolvedStyle = theme.typography
        .resolve(
          theme.typography.body.copyWith(fontWeight: FontWeight.w400),
          color: theme.colors.foreground,
        )
        .merge(style);

    return Semantics(
      selected: true,
      label: semanticLabel,
      child: DefaultTextStyle.merge(
        style: resolvedStyle,
        child: IconTheme(
          data: IconThemeData(size: 14.0, color: theme.colors.foreground),
          child: child,
        ),
      ),
    );
  }
}

/// Visual separator between [ShadBreadcrumbItem] entries, matching shadcn/ui
/// `BreadcrumbSeparator`.
///
/// Renders [ShadIconData.chevronRight] in LTR and mirrors to
/// [ShadIconData.chevronLeft] in RTL unless a custom [child] is provided.
class ShadBreadcrumbSeparator extends StatelessWidget {
  const ShadBreadcrumbSeparator({
    super.key,
    this.child,
    this.size = 14.0,
    this.color,
  });

  /// Custom separator widget overriding the default chevron icon.
  final Widget? child;

  /// Size of the default separator icon (defaults to `14.0` / `size-3.5`).
  final double size;

  /// Color of the separator (defaults to `theme.colors.mutedForeground`).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final effectiveColor = color ?? theme.colors.mutedForeground;

    final separator =
        child ??
        ShadIcon(
          isRtl ? ShadIconData.chevronLeft : ShadIconData.chevronRight,
          size: size,
          color: effectiveColor,
        );

    return ExcludeSemantics(
      child: IconTheme(
        data: IconThemeData(size: size, color: effectiveColor),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: effectiveColor),
          child: separator,
        ),
      ),
    );
  }
}

/// Collapsed overflow indicator for truncated breadcrumb trails, matching
/// shadcn/ui `BreadcrumbEllipsis`.
class ShadBreadcrumbEllipsis extends StatelessWidget {
  const ShadBreadcrumbEllipsis({
    super.key,
    this.size = 24.0,
    this.iconSize = 16.0,
    this.color,
    this.semanticLabel = 'More',
  });

  final double size;
  final double iconSize;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveColor = color ?? theme.colors.mutedForeground;

    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: ShadIcon(
            ShadIconData.moreHorizontal,
            size: iconSize,
            color: effectiveColor,
          ),
        ),
      ),
    );
  }
}
