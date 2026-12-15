import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Visual variant for [ShadEmptyMedia].
enum ShadEmptyMediaVariant {
  /// Transparent wrapper for avatars, illustrations, or custom media.
  defaultVariant,

  /// Muted rounded square container (`40x40`) for an icon or spinner.
  icon,
}

/// Root container for displaying an empty state, matching shadcn/ui `Empty`.
///
/// Compose with [ShadEmptyHeader], [ShadEmptyMedia], [ShadEmptyTitle],
/// [ShadEmptyDescription], and [ShadEmptyContent].
class ShadEmpty extends StatelessWidget {
  const ShadEmpty({
    super.key,
    this.children,
    this.child,
    this.bordered = false,
    this.dashed = false,
    this.borderColor,
    this.backgroundColor,
    this.gradient,
    this.borderRadius,
    this.padding = const EdgeInsets.all(24.0),
    this.gap = 24.0,
    this.width,
    this.height,
    this.mainAxisSize = MainAxisSize.min,
    this.semanticLabel,
  }) : assert(
          (child != null) != (children != null),
          'Provide either child or children, but not both.',
        );

  final List<Widget>? children;
  final Widget? child;

  /// Draws a 1px outline border around the empty state container.
  final bool bordered;

  /// Draws a 1px dashed outline border around the empty state container.
  final bool dashed;

  final Color? borderColor;
  final Color? backgroundColor;
  final Gradient? gradient;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry padding;

  /// Vertical spacing between direct [children] (`gap-6` = 24px).
  final double gap;

  final double? width;
  final double? height;
  final MainAxisSize mainAxisSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusLg;
    final resolvedRadius = effectiveRadius.resolve(textDirection);
    final effectiveBorderColor = borderColor ?? theme.colors.border;

    final content = child ??
        Column(
          mainAxisSize: mainAxisSize,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: gap,
          children: children!,
        );

    Widget box = Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? backgroundColor : null,
        gradient: gradient,
        borderRadius: effectiveRadius,
        border: (bordered && !dashed)
            ? Border.all(color: effectiveBorderColor)
            : null,
      ),
      child: DefaultTextStyle.merge(
        textAlign: TextAlign.center,
        style: theme.typography.resolve(
          theme.typography.body,
          color: theme.colors.foreground,
        ),
        child: content,
      ),
    );

    if (dashed) {
      box = CustomPaint(
        foregroundPainter: _ShadDashedBorderPainter(
          color: effectiveBorderColor,
          borderRadius: resolvedRadius,
        ),
        child: box,
      );
    }

    if (semanticLabel != null) {
      box = Semantics(
        container: true,
        label: semanticLabel,
        child: box,
      );
    }

    return box;
  }
}

/// Groups [ShadEmptyMedia], [ShadEmptyTitle], and [ShadEmptyDescription]
/// within a centered header column (`max-w-sm`).
class ShadEmptyHeader extends StatelessWidget {
  const ShadEmptyHeader({
    super.key,
    this.children,
    this.child,
    this.maxWidth = 384.0,
    this.gap = 8.0,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  }) : assert(
          (child != null) != (children != null),
          'Provide either child or children, but not both.',
        );

  final List<Widget>? children;
  final Widget? child;
  final double maxWidth;
  final double gap;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final content = child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: crossAxisAlignment,
          spacing: gap,
          children: children!,
        );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: content,
    );
  }
}

/// Displays the visual media (icon, spinner, avatar, or custom widget) in a
/// [ShadEmptyHeader].
class ShadEmptyMedia extends StatelessWidget {
  const ShadEmptyMedia({
    super.key,
    required this.child,
    this.variant = ShadEmptyMediaVariant.defaultVariant,
    this.size,
    this.iconSize = 24.0,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
    this.margin = const EdgeInsets.only(bottom: 8.0),
  });

  final Widget child;
  final ShadEmptyMediaVariant variant;
  final double? size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isIcon = variant == ShadEmptyMediaVariant.icon;
    final effectiveForeground = foregroundColor ?? theme.colors.foreground;

    Widget content = IconTheme(
      data: IconThemeData(
        color: effectiveForeground,
        size: isIcon ? iconSize : null,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: effectiveForeground),
        child: child,
      ),
    );

    if (isIcon) {
      final boxSize = size ?? 40.0;
      content = Container(
        width: boxSize,
        height: boxSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor ?? theme.colors.muted,
          borderRadius: borderRadius ?? theme.radii.borderRadiusLg,
        ),
        child: content,
      );
    } else if (backgroundColor != null || size != null) {
      content = Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
        ),
        child: content,
      );
    }

    if (margin != EdgeInsets.zero) {
      content = Padding(padding: margin, child: content);
    }

    return content;
  }
}

/// Displays the title of an empty state (`text-lg font-medium tracking-tight`).
class ShadEmptyTitle extends StatelessWidget {
  const ShadEmptyTitle({
    super.key,
    this.text,
    this.child,
    this.style,
    this.textAlign = TextAlign.center,
  }) : assert(
          (text != null) != (child != null),
          'Provide either text or child, but not both.',
        );

  final String? text;
  final Widget? child;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final baseStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.45,
            height: 1.35,
          ),
          color: theme.colors.foreground,
        )
        .merge(style);

    return Semantics(
      header: true,
      child: DefaultTextStyle.merge(
        style: baseStyle,
        textAlign: textAlign,
        child: child ?? Text(text!, textAlign: textAlign),
      ),
    );
  }
}

/// Displays the descriptive copy of an empty state (`text-sm text-muted-foreground`).
class ShadEmptyDescription extends StatelessWidget {
  const ShadEmptyDescription({
    super.key,
    this.text,
    this.child,
    this.style,
    this.textAlign = TextAlign.center,
    this.maxWidth,
  }) : assert(
          (text != null) != (child != null),
          'Provide either text or child, but not both.',
        );

  final String? text;
  final Widget? child;
  final TextStyle? style;
  final TextAlign textAlign;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final baseStyle = theme.typography
        .resolve(
          theme.typography.body.copyWith(height: 1.625),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    Widget content = DefaultTextStyle.merge(
      style: baseStyle,
      textAlign: textAlign,
      child: child ?? Text(text!, textAlign: textAlign),
    );

    if (maxWidth != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth!),
        child: content,
      );
    }

    return content;
  }
}

/// Displays actions, inputs, or secondary content inside a [ShadEmpty] state.
class ShadEmptyContent extends StatelessWidget {
  const ShadEmptyContent({
    super.key,
    this.children,
    this.child,
    this.direction = Axis.vertical,
    this.gap,
    this.maxWidth = 384.0,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.wrap = true,
  }) : assert(
          (child != null) != (children != null),
          'Provide either child or children, but not both.',
        );

  final List<Widget>? children;
  final Widget? child;
  final Axis direction;
  final double? gap;
  final double maxWidth;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveGap = gap ?? (direction == Axis.horizontal ? 8.0 : 16.0);

    Widget content;
    if (child != null) {
      content = child!;
    } else if (direction == Axis.horizontal && wrap) {
      content = Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: effectiveGap,
        runSpacing: effectiveGap,
        children: children!,
      );
    } else if (direction == Axis.horizontal) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        spacing: effectiveGap,
        children: children!,
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        spacing: effectiveGap,
        children: children!,
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: DefaultTextStyle.merge(
        style: theme.typography.resolve(
          theme.typography.body,
          color: theme.colors.foreground,
        ),
        child: content,
      ),
    );
  }
}

class _ShadDashedBorderPainter extends CustomPainter {
  const _ShadDashedBorderPainter({
    required this.color,
    required this.borderRadius,
  });

  static const double _strokeWidth = 1.0;
  static const double _dashWidth = 5.0;
  static const double _dashGap = 4.0;

  final Color color;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = _strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      (size.width - _strokeWidth).clamp(0.0, double.infinity),
      (size.height - _strokeWidth).clamp(0.0, double.infinity),
    );
    final rrect = borderRadius.toRRect(rect);
    final path = Path()..addRRect(rrect);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + _dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += _dashWidth + _dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(_ShadDashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
