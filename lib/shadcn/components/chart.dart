import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Visual configuration for a single chart series or category, matching
/// shadcn/ui `ChartConfig[key]`.
///
/// Supports a static [color] or theme-aware [lightColor] / [darkColor] pair
/// that automatically resolves against the ambient [ShadThemeData.brightness].
@immutable
class ShadChartSeriesConfig {
  const ShadChartSeriesConfig({
    this.label,
    this.icon,
    this.color,
    this.lightColor,
    this.darkColor,
  });

  /// Human-readable display label used in tooltips and legends.
  final String? label;

  /// Optional icon widget displayed in legends and tooltips.
  final Widget? icon;

  /// Theme-independent color for this series.
  final Color? color;

  /// Explicit color used in light theme (`Brightness.light`).
  final Color? lightColor;

  /// Explicit color used in dark theme (`Brightness.dark`).
  final Color? darkColor;

  /// Resolves the effective color for [brightness], preferring [lightColor] /
  /// [darkColor] over [color].
  Color? resolveColor(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return darkColor ?? color ?? lightColor;
    }
    return lightColor ?? color ?? darkColor;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShadChartSeriesConfig &&
        other.label == label &&
        other.icon == icon &&
        other.color == color &&
        other.lightColor == lightColor &&
        other.darkColor == darkColor;
  }

  @override
  int get hashCode => Object.hash(label, icon, color, lightColor, darkColor);
}

/// Configuration dictionary mapping series or category keys to their
/// [ShadChartSeriesConfig], matching shadcn/ui `ChartConfig`.
typedef ShadChartConfig = Map<String, ShadChartSeriesConfig>;

/// Indicator shape rendered beside each series row inside
/// [ShadChartTooltipContent].
enum ShadChartTooltipIndicator { dot, line, dashed }

/// Vertical placement for [ShadChartLegendContent].
enum ShadChartLegendAlign { top, bottom }

/// Single category data point for cartesian and pie charts.
@immutable
class ShadChartDataPoint {
  const ShadChartDataPoint({
    required this.label,
    required this.values,
    this.key,
    this.color,
  });

  /// Category label (e.g. `'January'` or `'2024-04-01'`).
  final String label;

  /// Numeric values keyed by series identifier (e.g. `{'desktop': 186, 'mobile': 80}`).
  final Map<String, double> values;

  /// Optional config lookup key for single-series / pie items (e.g. `'chrome'`).
  final String? key;

  /// Optional explicit color override for this data point.
  final Color? color;

  /// Returns the numeric value for [seriesKey], defaulting to `0.0`.
  double valueOf(String seriesKey) => values[seriesKey] ?? 0.0;
}

/// Explicit slice data item for [ShadPieChart].
@immutable
class ShadPieChartSlice {
  const ShadPieChartSlice({
    required this.key,
    required this.value,
    this.label,
    this.color,
  });

  /// Config lookup key (e.g. `'chrome'`).
  final String key;

  /// Numeric slice magnitude.
  final double value;

  /// Optional explicit label overriding `config[key]?.label`.
  final String? label;

  /// Optional explicit color overriding `config[key]` theme resolution.
  final Color? color;
}

/// Single item row passed to [ShadChartTooltipContent].
@immutable
class ShadChartTooltipItem {
  const ShadChartTooltipItem({
    required this.key,
    required this.value,
    this.name,
    this.color,
    this.icon,
  });

  /// Series or slice identifier used for config lookup.
  final String key;

  /// Numeric value displayed on the trailing side of the tooltip row.
  final double value;

  /// Optional explicit display name overriding `config[key]?.label`.
  final String? name;

  /// Optional explicit indicator color overriding `config[key]`.
  final Color? color;

  /// Optional explicit icon widget overriding `config[key]?.icon`.
  final Widget? icon;
}

class _ShadChartScope extends InheritedWidget {
  const _ShadChartScope({required this.config, required super.child});

  final ShadChartConfig config;

  static _ShadChartScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadChartScope>();
  }

  @override
  bool updateShouldNotify(_ShadChartScope oldWidget) =>
      config != oldWidget.config;
}

/// Responsive chart container that supplies [ShadChartConfig] to descendant
/// charts, tooltips, and legends via an [InheritedWidget] — matching shadcn/ui
/// `ChartContainer`.
class ShadChartContainer extends StatelessWidget {
  const ShadChartContainer({
    super.key,
    required this.config,
    required this.child,
    this.aspectRatio,
    this.height,
    this.minHeight,
    this.width,
    this.padding,
    this.textDirection,
    this.semanticLabel,
  });

  /// Series configuration map shared with descendant chart widgets.
  final ShadChartConfig config;

  /// Chart widget subtree.
  final Widget child;

  /// Optional aspect ratio (`width / height`), matching `aspect-video` etc.
  final double? aspectRatio;

  /// Optional explicit height.
  final double? height;

  /// Optional minimum height (matching `min-h-[200px]`).
  final double? minHeight;

  /// Optional explicit width.
  final double? width;

  /// Optional inner padding around [child].
  final EdgeInsetsGeometry? padding;

  /// Optional text direction override (`ltr` / `rtl`).
  final TextDirection? textDirection;

  /// Accessible region label for screen readers.
  final String? semanticLabel;

  /// Returns the closest [ShadChartConfig], or an empty map if none exists.
  static ShadChartConfig of(BuildContext context) {
    return maybeOf(context) ?? const <String, ShadChartSeriesConfig>{};
  }

  /// Returns the closest [ShadChartConfig] or `null` if none is provided.
  static ShadChartConfig? maybeOf(BuildContext context) {
    return _ShadChartScope.maybeOf(context)?.config;
  }

  /// Resolves the theme-aware color for [key] from [config] (or the enclosing
  /// [ShadChartContainer]), falling back to the theme's `chart1..chart5`
  /// palette.
  static Color resolveSeriesColor(
    BuildContext context,
    String key, {
    ShadChartConfig? config,
    int fallbackIndex = 0,
  }) {
    final theme = ShadTheme.of(context);
    final effectiveConfig = config ?? maybeOf(context);
    final configured = effectiveConfig?[key]?.resolveColor(theme.brightness);
    if (configured != null) return configured;
    final palette = theme.colors.chartColors;
    return palette[fallbackIndex % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    Widget content = child;
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    if (height != null) {
      content = SizedBox(width: width, height: height, child: content);
    } else if (aspectRatio != null) {
      content = AspectRatio(aspectRatio: aspectRatio!, child: content);
      if (minHeight != null) {
        content = ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight!),
          child: content,
        );
      }
      if (width != null) {
        content = SizedBox(width: width, child: content);
      }
    } else if (minHeight != null || width != null) {
      final inner = content;
      content = LayoutBuilder(
        builder: (context, constraints) {
          final resolvedHeight = constraints.hasBoundedHeight
              ? null
              : math.max(minHeight ?? 240.0, 200.0);
          return ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: width ?? 0.0,
              maxWidth: width ?? double.infinity,
              minHeight: minHeight ?? 0.0,
            ),
            child: resolvedHeight != null
                ? SizedBox(height: resolvedHeight, child: inner)
                : inner,
          );
        },
      );
    }

    content = _ShadChartScope(config: config, child: content);

    if (textDirection != null) {
      content = Directionality(textDirection: textDirection!, child: content);
    }

    return Semantics(
      container: true,
      label: semanticLabel ?? 'Chart',
      child: content,
    );
  }
}

/// Tooltip wrapper matching shadcn/ui `ChartTooltip`.
class ShadChartTooltip extends StatelessWidget {
  const ShadChartTooltip({
    super.key,
    this.active = true,
    this.content,
    this.hideLabel = false,
    this.hideIndicator = false,
    this.indicator = ShadChartTooltipIndicator.dot,
    this.label,
    this.labelKey,
    this.nameKey,
    this.items = const <ShadChartTooltipItem>[],
    this.formatter,
    this.labelFormatter,
    this.config,
  });

  /// Controls whether the tooltip is visible.
  final bool active;

  /// Optional custom content widget (typically [ShadChartTooltipContent]).
  final Widget? content;

  final bool hideLabel;
  final bool hideIndicator;
  final ShadChartTooltipIndicator indicator;
  final String? label;
  final String? labelKey;
  final String? nameKey;
  final List<ShadChartTooltipItem> items;
  final String Function(String key, double value)? formatter;
  final String Function(String label)? labelFormatter;
  final ShadChartConfig? config;

  @override
  Widget build(BuildContext context) {
    if (!active) return const SizedBox.shrink();
    return content ??
        ShadChartTooltipContent(
          hideLabel: hideLabel,
          hideIndicator: hideIndicator,
          indicator: indicator,
          label: label,
          labelKey: labelKey,
          nameKey: nameKey,
          items: items,
          formatter: formatter,
          labelFormatter: labelFormatter,
          config: config,
        );
  }
}

/// Styled tooltip card displaying a label, color/icon indicators, series names,
/// and tabular numeric values — matching shadcn/ui `ChartTooltipContent`.
class ShadChartTooltipContent extends StatelessWidget {
  const ShadChartTooltipContent({
    super.key,
    this.hideLabel = false,
    this.hideIndicator = false,
    this.indicator = ShadChartTooltipIndicator.dot,
    this.label,
    this.labelKey,
    this.nameKey,
    this.items = const <ShadChartTooltipItem>[],
    this.formatter,
    this.labelFormatter,
    this.config,
    this.minWidth = 128.0,
    this.width,
  });

  /// Hides the header label when `true`.
  final bool hideLabel;

  /// Hides the color swatch / line / dashed indicator when `true`.
  final bool hideIndicator;

  /// Indicator visual style (`dot`, `line`, or `dashed`).
  final ShadChartTooltipIndicator indicator;

  /// Header label displayed at the top of the tooltip.
  final String? label;

  /// Optional config key whose `label` overrides [label].
  final String? labelKey;

  /// Optional config key used to look up row names.
  final String? nameKey;

  /// Data rows rendered inside the tooltip.
  final List<ShadChartTooltipItem> items;

  /// Optional value formatter `(seriesKey, numericValue) => String`.
  final String Function(String key, double value)? formatter;

  /// Optional label formatter `(rawLabel) => String`.
  final String Function(String label)? labelFormatter;

  /// Optional config override (defaults to enclosing [ShadChartContainer]).
  final ShadChartConfig? config;

  /// Minimum tooltip width (defaults to `128.0`, matching `min-w-[8rem]`).
  final double minWidth;

  /// Optional fixed width.
  final double? width;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final effectiveConfig = config ?? ShadChartContainer.of(context);

    String? resolvedLabel;
    if (!hideLabel) {
      final rawLabel =
          (labelKey != null ? effectiveConfig[labelKey]?.label : null) ?? label;
      if (rawLabel != null && rawLabel.isNotEmpty) {
        resolvedLabel = labelFormatter != null
            ? labelFormatter!(rawLabel)
            : rawLabel;
      }
    }

    final nestLabel =
        items.length == 1 && indicator != ShadChartTooltipIndicator.dot;

    final labelStyle = theme.typography.resolve(
      const TextStyle(fontSize: 12.0, fontWeight: FontWeight.w500, height: 1.3),
      color: colors.foreground,
    );

    final nameStyle = theme.typography.resolve(
      const TextStyle(fontSize: 12.0, fontWeight: FontWeight.w400, height: 1.3),
      color: colors.mutedForeground,
    );

    final valueStyle = TextStyle(
      fontFamily: theme.typography.monoFontFamily,
      fontSize: 12.0,
      fontWeight: FontWeight.w500,
      height: 1.3,
      color: colors.foreground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget? headerWidget = resolvedLabel != null
        ? Text(resolvedLabel, style: labelStyle)
        : null;

    final rows = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final seriesCfg =
          effectiveConfig[nameKey ?? item.key] ?? effectiveConfig[item.key];
      final rowName = item.name ?? seriesCfg?.label ?? item.key;
      final rowColor =
          item.color ??
          seriesCfg?.resolveColor(theme.brightness) ??
          colors.chartColors[i % colors.chartColors.length];
      final rowIcon = item.icon ?? seriesCfg?.icon;
      final formattedValue = formatter != null
          ? formatter!(item.key, item.value)
          : _formatChartNumber(item.value);

      Widget? indicatorWidget;
      if (!hideIndicator) {
        if (rowIcon != null) {
          indicatorWidget = IconTheme(
            data: IconThemeData(size: 12.0, color: colors.mutedForeground),
            child: rowIcon,
          );
        } else {
          indicatorWidget = switch (indicator) {
            ShadChartTooltipIndicator.dot => Container(
              width: 10.0,
              height: 10.0,
              decoration: BoxDecoration(
                color: rowColor,
                borderRadius: BorderRadius.circular(2.0),
              ),
            ),
            ShadChartTooltipIndicator.line => Container(
              width: 4.0,
              height: nestLabel ? 28.0 : 14.0,
              decoration: BoxDecoration(
                color: rowColor,
                borderRadius: BorderRadius.circular(2.0),
              ),
            ),
            ShadChartTooltipIndicator.dashed => SizedBox(
              width: 3.0,
              height: nestLabel ? 28.0 : 14.0,
              child: CustomPaint(
                painter: _DashedIndicatorPainter(color: rowColor),
              ),
            ),
          };
        }
      }

      if (i > 0) rows.add(const SizedBox(height: 6.0));
      rows.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (indicatorWidget != null) ...[
              indicatorWidget,
              const SizedBox(width: 8.0),
            ],
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: nestLabel
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (nestLabel && headerWidget != null) ...[
                          headerWidget,
                          const SizedBox(height: 2.0),
                        ],
                        Text(
                          rowName,
                          style: nameStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Text(formattedValue, style: valueStyle),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: width ?? minWidth,
        maxWidth: width ?? 240.0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: theme.radii.borderRadiusMd,
          border: Border.all(
            color: colors.border.withValues(alpha: 0.6),
            width: 1.0,
          ),
          boxShadow: theme.shadows.lg,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!nestLabel && headerWidget != null) ...[
                headerWidget,
                const SizedBox(height: 6.0),
              ],
              ...rows,
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedIndicatorPainter extends CustomPainter {
  const _DashedIndicatorPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    const dash = 3.0;
    const gap = 2.5;
    var y = 0.0;
    final x = size.width / 2.0;
    while (y < size.height) {
      final nextY = math.min(y + dash, size.height);
      canvas.drawLine(Offset(x, y), Offset(x, nextY), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedIndicatorPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Legend wrapper matching shadcn/ui `ChartLegend`.
class ShadChartLegend extends StatelessWidget {
  const ShadChartLegend({
    super.key,
    this.content,
    this.hideIcon = false,
    this.keys,
    this.verticalAlign = ShadChartLegendAlign.bottom,
    this.gap = 16.0,
    this.config,
  });

  final Widget? content;
  final bool hideIcon;
  final List<String>? keys;
  final ShadChartLegendAlign verticalAlign;
  final double gap;
  final ShadChartConfig? config;

  @override
  Widget build(BuildContext context) {
    return content ??
        ShadChartLegendContent(
          hideIcon: hideIcon,
          keys: keys,
          verticalAlign: verticalAlign,
          gap: gap,
          config: config,
        );
  }
}

/// Renders color swatches / icons and labels for each series in the enclosing
/// [ShadChartContainer], matching shadcn/ui `ChartLegendContent`.
class ShadChartLegendContent extends StatelessWidget {
  const ShadChartLegendContent({
    super.key,
    this.hideIcon = false,
    this.keys,
    this.verticalAlign = ShadChartLegendAlign.bottom,
    this.gap = 16.0,
    this.padding,
    this.config,
  });

  /// Hides the swatch/icon indicator next to each label when `true`.
  final bool hideIcon;

  /// Explicit series keys to render. When omitted, displays all keys present
  /// in the ambient [ShadChartConfig].
  final List<String>? keys;

  /// Affects default top/bottom padding (`top` adds bottom padding, `bottom`
  /// adds top padding).
  final ShadChartLegendAlign verticalAlign;

  /// Horizontal spacing between legend entries. Defaults to `16.0`.
  final double gap;

  /// Optional padding override.
  final EdgeInsetsGeometry? padding;

  /// Optional config override.
  final ShadChartConfig? config;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final effectiveConfig = config ?? ShadChartContainer.of(context);
    final effectiveKeys = keys ?? effectiveConfig.keys.toList();

    if (effectiveKeys.isEmpty) return const SizedBox.shrink();

    final effectivePadding =
        padding ??
        (verticalAlign == ShadChartLegendAlign.top
            ? const EdgeInsets.only(bottom: 12.0)
            : const EdgeInsets.only(top: 12.0));

    final labelStyle = theme.typography.resolve(
      const TextStyle(fontSize: 12.0, fontWeight: FontWeight.w400, height: 1.3),
      color: colors.foreground,
    );

    return Padding(
      padding: effectivePadding,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: gap,
        runSpacing: 8.0,
        children: [
          for (var i = 0; i < effectiveKeys.length; i++)
            _buildLegendItem(
              context,
              theme: theme,
              key: effectiveKeys[i],
              index: i,
              seriesConfig: effectiveConfig[effectiveKeys[i]],
              labelStyle: labelStyle,
            ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context, {
    required ShadThemeData theme,
    required String key,
    required int index,
    required ShadChartSeriesConfig? seriesConfig,
    required TextStyle labelStyle,
  }) {
    final label = seriesConfig?.label ?? key;
    final color =
        seriesConfig?.resolveColor(theme.brightness) ??
        theme.colors.chartColors[index % theme.colors.chartColors.length];

    Widget? indicator;
    if (!hideIcon) {
      if (seriesConfig?.icon != null) {
        indicator = IconTheme(
          data: IconThemeData(size: 12.0, color: theme.colors.mutedForeground),
          child: seriesConfig!.icon!,
        );
      } else {
        indicator = Container(
          width: 8.0,
          height: 8.0,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2.0),
          ),
        );
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (indicator != null) ...[indicator, const SizedBox(width: 6.0)],
        Text(label, style: labelStyle),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shared Chart Math & Formatting Utilities
// ---------------------------------------------------------------------------

String _formatChartNumber(double value) {
  if (value.isNaN || value.isInfinite) return '0';
  final isNegative = value < 0;
  final absVal = value.abs();
  final isWhole = (absVal - absVal.roundToDouble()).abs() < 1e-6;
  String formatted;
  if (isWhole) {
    formatted = _insertThousandsSeparators(absVal.round().toString());
  } else {
    final fixed = absVal.toStringAsFixed(2);
    final parts = fixed.split('.');
    final trimmedDec = parts[1].replaceFirst(RegExp(r'0+$'), '');
    final intPart = _insertThousandsSeparators(parts[0]);
    formatted = trimmedDec.isEmpty ? intPart : '$intPart.$trimmedDec';
  }
  return isNegative ? '-$formatted' : formatted;
}

String _formatAxisTick(double value) {
  final absVal = value.abs();
  if (absVal >= 1000000) {
    final m = value / 1000000;
    final clean = (m - m.roundToDouble()).abs() < 0.05
        ? '${m.round()}M'
        : '${m.toStringAsFixed(1)}M';
    return clean;
  }
  if (absVal >= 1000) {
    final k = value / 1000;
    final clean = (k - k.roundToDouble()).abs() < 0.05
        ? '${k.round()}k'
        : '${k.toStringAsFixed(1)}k';
    return clean;
  }
  if ((value - value.roundToDouble()).abs() < 1e-6) {
    return value.round().toString();
  }
  return value.toStringAsFixed(1);
}

String _insertThousandsSeparators(String digits) {
  final buf = StringBuffer();
  final len = digits.length;
  for (var i = 0; i < len; i++) {
    if (i > 0 && (len - i) % 3 == 0) {
      buf.write(',');
    }
    buf.write(digits[i]);
  }
  return buf.toString();
}

List<String> _resolveSeriesKeys(
  List<ShadChartDataPoint> data,
  List<String>? explicitKeys,
) {
  if (explicitKeys != null && explicitKeys.isNotEmpty) {
    return explicitKeys;
  }
  final seen = <String>{};
  final ordered = <String>[];
  for (final point in data) {
    for (final k in point.values.keys) {
      if (seen.add(k)) {
        ordered.add(k);
      }
    }
  }
  return ordered;
}

double _niceMaxValue(double rawMax) {
  if (rawMax <= 0) return 10.0;
  final exponent = (math.log(rawMax) / math.ln10).floor();
  final magnitude = math.pow(10, exponent).toDouble();
  final fraction = rawMax / magnitude;
  double niceFraction;
  if (fraction <= 1.0) {
    niceFraction = 1.0;
  } else if (fraction <= 1.2) {
    niceFraction = 1.2;
  } else if (fraction <= 1.5) {
    niceFraction = 1.5;
  } else if (fraction <= 2.0) {
    niceFraction = 2.0;
  } else if (fraction <= 2.5) {
    niceFraction = 2.5;
  } else if (fraction <= 3.0) {
    niceFraction = 3.0;
  } else if (fraction <= 4.0) {
    niceFraction = 4.0;
  } else if (fraction <= 5.0) {
    niceFraction = 5.0;
  } else if (fraction <= 6.0) {
    niceFraction = 6.0;
  } else if (fraction <= 8.0) {
    niceFraction = 8.0;
  } else {
    niceFraction = 10.0;
  }
  return niceFraction * magnitude;
}

Rect _computeCartesianPlotRect(
  Size size, {
  required bool showXAxis,
  required bool showYAxis,
  required bool horizontal,
  required bool isRtl,
}) {
  const topPad = 12.0;
  final bottomPad = showXAxis ? 28.0 : 12.0;
  final axisWidth = horizontal
      ? (showYAxis ? 68.0 : 12.0)
      : (showYAxis ? 42.0 : 12.0);
  final farPad = 12.0;
  final leftPad = isRtl ? farPad : axisWidth;
  final rightPad = isRtl ? axisWidth : farPad;

  final plotWidth = math.max(1.0, size.width - leftPad - rightPad);
  final plotHeight = math.max(1.0, size.height - topPad - bottomPad);
  return Rect.fromLTWH(leftPad, topPad, plotWidth, plotHeight);
}

void _paintText(
  Canvas canvas,
  String text,
  Offset position,
  TextStyle style, {
  TextDirection textDirection = TextDirection.ltr,
  TextAlign textAlign = TextAlign.center,
  double? maxWidth,
  Alignment anchor = Alignment.center,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: textDirection,
    textAlign: textAlign,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth ?? double.infinity);

  final dx = position.dx - painter.width * (anchor.x + 1.0) / 2.0;
  final dy = position.dy - painter.height * (anchor.y + 1.0) / 2.0;
  painter.paint(canvas, Offset(dx, dy));
}

Path _buildMonotonePath(List<Offset> points, {required bool curved}) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  _appendMonotoneSegments(path, points, curved: curved);
  return path;
}

void _appendMonotoneSegments(
  Path path,
  List<Offset> points, {
  required bool curved,
}) {
  if (points.length <= 1) return;

  if (!curved || points.length == 2) {
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    return;
  }

  final n = points.length;
  final dyList = List<double>.filled(n - 1, 0.0);
  for (var i = 0; i < n - 1; i++) {
    dyList[i] = points[i + 1].dy - points[i].dy;
  }

  final tangents = List<double>.filled(n, 0.0);
  tangents[0] = dyList[0];
  tangents[n - 1] = dyList[n - 2];
  for (var i = 1; i < n - 1; i++) {
    final prev = dyList[i - 1];
    final next = dyList[i];
    if (prev * next <= 0.0) {
      tangents[i] = 0.0;
    } else {
      tangents[i] = (prev + next) / 2.0;
    }
  }

  // Fritsch-Carlson monotonicity clamp.
  for (var i = 0; i < n - 1; i++) {
    final d = dyList[i];
    if (d.abs() < 1e-6) {
      tangents[i] = 0.0;
      tangents[i + 1] = 0.0;
    } else {
      final a = tangents[i] / d;
      final b = tangents[i + 1] / d;
      final h = math.sqrt(a * a + b * b);
      if (h > 3.0) {
        final scale = 3.0 / h;
        tangents[i] = scale * a * d;
        tangents[i + 1] = scale * b * d;
      }
    }
  }

  for (var i = 0; i < n - 1; i++) {
    final p0 = points[i];
    final p1 = points[i + 1];
    final dx = (p1.dx - p0.dx) / 3.0;
    final cp1 = Offset(p0.dx + dx, p0.dy + tangents[i] / 3.0);
    final cp2 = Offset(p1.dx - dx, p1.dy - tangents[i + 1] / 3.0);
    path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p1.dx, p1.dy);
  }
}

Widget _buildCartesianTooltipOverlay({
  required BuildContext context,
  required Size canvasSize,
  required Rect plotRect,
  required Offset anchorPoint,
  required ShadChartDataPoint dataPoint,
  required List<String> seriesKeys,
  required ShadChartConfig? config,
  required ShadChartTooltipIndicator indicator,
  required Widget Function(BuildContext, int, ShadChartDataPoint)?
  tooltipBuilder,
  required int activeIndex,
  String Function(String label)? labelFormatter,
  String Function(String key, double value)? valueFormatter,
}) {
  final items = <ShadChartTooltipItem>[
    for (var i = 0; i < seriesKeys.length; i++)
      ShadChartTooltipItem(
        key: seriesKeys[i],
        value: dataPoint.valueOf(seriesKeys[i]),
        color: seriesKeys.length == 1 && dataPoint.color != null
            ? dataPoint.color
            : null,
      ),
  ];

  final tooltipWidget = tooltipBuilder != null
      ? tooltipBuilder(context, activeIndex, dataPoint)
      : ShadChartTooltipContent(
          label: dataPoint.label,
          indicator: indicator,
          items: items,
          config: config,
          labelFormatter: labelFormatter,
          formatter: valueFormatter,
        );

  final placeOnLeft = anchorPoint.dx > canvasSize.width * 0.55;
  final leftPos = placeOnLeft
      ? math.max(4.0, anchorPoint.dx - 168.0)
      : math.min(
          math.max(4.0, canvasSize.width - 168.0),
          anchorPoint.dx + 12.0,
        );
  final topPos = math.max(
    4.0,
    math.min(plotRect.top + 8.0, canvasSize.height - 80.0),
  );

  return Positioned(
    left: leftPos,
    top: topPos,
    child: IgnorePointer(child: tooltipWidget),
  );
}

// ---------------------------------------------------------------------------
// 1. ShadBarChart
// ---------------------------------------------------------------------------

/// Interactive pure-Flutter [CustomPainter] bar chart supporting grouped,
/// stacked, and horizontal layouts, grid lines, axis labels, RTL mirroring,
/// hover/tap tooltips, and legend integration.
class ShadBarChart extends StatefulWidget {
  const ShadBarChart({
    super.key,
    required this.data,
    this.seriesKeys,
    this.config,
    this.stacked = false,
    this.horizontal = false,
    this.barRadius = 4.0,
    this.showGrid = true,
    this.showXAxis = true,
    this.showYAxis = true,
    this.showTooltip = true,
    this.showLegend = false,
    this.legendAlign = ShadChartLegendAlign.bottom,
    this.tooltipIndicator = ShadChartTooltipIndicator.dot,
    this.xAxisFormatter,
    this.yAxisFormatter,
    this.tooltipLabelFormatter,
    this.tooltipValueFormatter,
    this.tooltipBuilder,
    this.initialActiveIndex,
    this.onActiveIndexChanged,
    this.height,
    this.semanticLabel,
  });

  final List<ShadChartDataPoint> data;
  final List<String>? seriesKeys;
  final ShadChartConfig? config;
  final bool stacked;
  final bool horizontal;
  final double barRadius;
  final bool showGrid;
  final bool showXAxis;
  final bool showYAxis;
  final bool showTooltip;
  final bool showLegend;
  final ShadChartLegendAlign legendAlign;
  final ShadChartTooltipIndicator tooltipIndicator;
  final String Function(String label)? xAxisFormatter;
  final String Function(double value)? yAxisFormatter;
  final String Function(String label)? tooltipLabelFormatter;
  final String Function(String key, double value)? tooltipValueFormatter;
  final Widget Function(
    BuildContext context,
    int index,
    ShadChartDataPoint point,
  )?
  tooltipBuilder;
  final int? initialActiveIndex;
  final ValueChanged<int?>? onActiveIndexChanged;
  final double? height;
  final String? semanticLabel;

  @override
  State<ShadBarChart> createState() => _ShadBarChartState();
}

class _ShadBarChartState extends State<ShadBarChart> {
  int? _hoveredIndex;
  int? _pinnedIndex;

  int? get _activeIndex => _hoveredIndex ?? _pinnedIndex;

  @override
  void initState() {
    super.initState();
    _pinnedIndex = widget.initialActiveIndex;
  }

  @override
  void didUpdateWidget(ShadBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialActiveIndex != oldWidget.initialActiveIndex) {
      _pinnedIndex = widget.initialActiveIndex;
    }
    if (_pinnedIndex != null && _pinnedIndex! >= widget.data.length) {
      _pinnedIndex = null;
    }
    if (_hoveredIndex != null && _hoveredIndex! >= widget.data.length) {
      _hoveredIndex = null;
    }
  }

  int? _hitTestIndex(Offset localPos, Size size, bool isRtl) {
    if (widget.data.isEmpty) return null;
    final plot = _computeCartesianPlotRect(
      size,
      showXAxis: widget.showXAxis,
      showYAxis: widget.showYAxis,
      horizontal: widget.horizontal,
      isRtl: isRtl,
    );
    if (!plot.contains(localPos)) return null;

    if (widget.horizontal) {
      final step = plot.height / widget.data.length;
      final idx = ((localPos.dy - plot.top) / step).floor();
      return idx.clamp(0, widget.data.length - 1);
    } else {
      final step = plot.width / widget.data.length;
      final relX = isRtl
          ? (plot.right - localPos.dx)
          : (localPos.dx - plot.left);
      final idx = (relX / step).floor();
      return idx.clamp(0, widget.data.length - 1);
    }
  }

  Offset _anchorForIndex(int index, Rect plot, bool isRtl) {
    if (widget.horizontal) {
      final step = plot.height / widget.data.length;
      final cy = plot.top + (index + 0.5) * step;
      return Offset(plot.center.dx, cy);
    }
    final step = plot.width / widget.data.length;
    final cx = isRtl
        ? plot.right - (index + 0.5) * step
        : plot.left + (index + 0.5) * step;
    return Offset(cx, plot.top + 16.0);
  }

  void _setHover(int? next) {
    if (_hoveredIndex == next) return;
    setState(() => _hoveredIndex = next);
    widget.onActiveIndexChanged?.call(_activeIndex);
  }

  void _togglePin(int? idx) {
    final next = (_pinnedIndex == idx) ? null : idx;
    setState(() => _pinnedIndex = next);
    widget.onActiveIndexChanged?.call(_activeIndex);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final isRtl = dir == TextDirection.rtl;
    final effectiveConfig = widget.config ?? ShadChartContainer.of(context);
    final keys = _resolveSeriesKeys(widget.data, widget.seriesKeys);
    final seriesColors = <Color>[
      for (var i = 0; i < keys.length; i++)
        ShadChartContainer.resolveSeriesColor(
          context,
          keys[i],
          config: effectiveConfig,
          fallbackIndex: i,
        ),
    ];

    final legend = widget.showLegend
        ? ShadChartLegendContent(
            keys: keys,
            verticalAlign: widget.legendAlign,
            config: effectiveConfig,
          )
        : null;

    Widget chartCanvas = LayoutBuilder(
      builder: (context, constraints) {
        final fallbackHeight =
            widget.height ??
            (constraints.hasBoundedHeight ? constraints.maxHeight : 220.0);
        final resolvedWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 320.0;
        final size = Size(resolvedWidth, fallbackHeight);
        final plot = _computeCartesianPlotRect(
          size,
          showXAxis: widget.showXAxis,
          showYAxis: widget.showYAxis,
          horizontal: widget.horizontal,
          isRtl: isRtl,
        );
        final activeIdx = _activeIndex;

        return SizedBox(
          width: size.width,
          height: size.height,
          child: MouseRegion(
            onHover: (e) =>
                _setHover(_hitTestIndex(e.localPosition, size, isRtl)),
            onExit: (_) => _setHover(null),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) =>
                  _togglePin(_hitTestIndex(d.localPosition, size, isRtl)),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ShadBarChartPainter(
                        data: widget.data,
                        seriesKeys: keys,
                        seriesColors: seriesColors,
                        theme: theme,
                        stacked: widget.stacked,
                        horizontal: widget.horizontal,
                        barRadius: widget.barRadius,
                        showGrid: widget.showGrid,
                        showXAxis: widget.showXAxis,
                        showYAxis: widget.showYAxis,
                        activeIndex: activeIdx,
                        isRtl: isRtl,
                        textDirection: dir,
                        xAxisFormatter: widget.xAxisFormatter,
                        yAxisFormatter: widget.yAxisFormatter,
                      ),
                    ),
                  ),
                  if (widget.showTooltip &&
                      activeIdx != null &&
                      activeIdx < widget.data.length)
                    _buildCartesianTooltipOverlay(
                      context: context,
                      canvasSize: size,
                      plotRect: plot,
                      anchorPoint: _anchorForIndex(activeIdx, plot, isRtl),
                      dataPoint: widget.data[activeIdx],
                      seriesKeys: keys,
                      config: effectiveConfig,
                      indicator: widget.tooltipIndicator,
                      tooltipBuilder: widget.tooltipBuilder,
                      activeIndex: activeIdx,
                      labelFormatter: widget.tooltipLabelFormatter,
                      valueFormatter: widget.tooltipValueFormatter,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (legend == null) {
      return Semantics(
        container: true,
        label: widget.semanticLabel ?? 'Bar chart',
        child: chartCanvas,
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel ?? 'Bar chart',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.legendAlign == ShadChartLegendAlign.top) legend,
          Flexible(child: chartCanvas),
          if (widget.legendAlign == ShadChartLegendAlign.bottom) legend,
        ],
      ),
    );
  }
}

class _ShadBarChartPainter extends CustomPainter {
  const _ShadBarChartPainter({
    required this.data,
    required this.seriesKeys,
    required this.seriesColors,
    required this.theme,
    required this.stacked,
    required this.horizontal,
    required this.barRadius,
    required this.showGrid,
    required this.showXAxis,
    required this.showYAxis,
    required this.activeIndex,
    required this.isRtl,
    required this.textDirection,
    this.xAxisFormatter,
    this.yAxisFormatter,
  });

  final List<ShadChartDataPoint> data;
  final List<String> seriesKeys;
  final List<Color> seriesColors;
  final ShadThemeData theme;
  final bool stacked;
  final bool horizontal;
  final double barRadius;
  final bool showGrid;
  final bool showXAxis;
  final bool showYAxis;
  final int? activeIndex;
  final bool isRtl;
  final TextDirection textDirection;
  final String Function(String label)? xAxisFormatter;
  final String Function(double value)? yAxisFormatter;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty || seriesKeys.isEmpty) return;

    final colors = theme.colors;
    final plot = _computeCartesianPlotRect(
      size,
      showXAxis: showXAxis,
      showYAxis: showYAxis,
      horizontal: horizontal,
      isRtl: isRtl,
    );

    var rawMax = 0.0;
    for (final pt in data) {
      if (stacked) {
        var sum = 0.0;
        for (final k in seriesKeys) {
          sum += math.max(0.0, pt.valueOf(k));
        }
        if (sum > rawMax) rawMax = sum;
      } else {
        for (final k in seriesKeys) {
          final v = math.max(0.0, pt.valueOf(k));
          if (v > rawMax) rawMax = v;
        }
      }
    }
    final maxVal = _niceMaxValue(rawMax);
    const tickCount = 4;

    final gridPaint = Paint()
      ..color = colors.border.withValues(alpha: 0.7)
      ..strokeWidth = 1.0;

    final axisStyle = theme.typography.resolve(
      const TextStyle(fontSize: 11.0, fontWeight: FontWeight.w400),
      color: colors.mutedForeground,
    );

    // Grid & numeric axis ticks.
    for (var t = 0; t <= tickCount; t++) {
      final ratio = t / tickCount;
      final tickVal = maxVal * ratio;
      final tickText = yAxisFormatter != null
          ? yAxisFormatter!(tickVal)
          : _formatAxisTick(tickVal);

      if (horizontal) {
        final x = isRtl
            ? plot.right - plot.width * ratio
            : plot.left + plot.width * ratio;
        if (showGrid) {
          canvas.drawLine(
            Offset(x, plot.top),
            Offset(x, plot.bottom),
            gridPaint,
          );
        }
        if (showXAxis) {
          _paintText(
            canvas,
            tickText,
            Offset(x, plot.bottom + 14.0),
            axisStyle,
            textDirection: textDirection,
          );
        }
      } else {
        final y = plot.bottom - plot.height * ratio;
        if (showGrid) {
          canvas.drawLine(
            Offset(plot.left, y),
            Offset(plot.right, y),
            gridPaint,
          );
        }
        if (showYAxis) {
          _paintText(
            canvas,
            tickText,
            Offset(isRtl ? plot.right + 6.0 : plot.left - 6.0, y),
            axisStyle,
            textDirection: textDirection,
            anchor: isRtl ? Alignment.centerLeft : Alignment.centerRight,
          );
        }
      }
    }

    final n = data.length;
    final sCount = seriesKeys.length;
    final slotExtent = (horizontal ? plot.height : plot.width) / n;

    // Active highlight backdrop band.
    if (activeIndex != null && activeIndex! >= 0 && activeIndex! < n) {
      final bandPaint = Paint()..color = colors.muted.withValues(alpha: 0.6);
      if (horizontal) {
        final y = plot.top + activeIndex! * slotExtent;
        canvas.drawRect(
          Rect.fromLTWH(plot.left, y, plot.width, slotExtent),
          bandPaint,
        );
      } else {
        final x = isRtl
            ? plot.right - (activeIndex! + 1) * slotExtent
            : plot.left + activeIndex! * slotExtent;
        canvas.drawRect(
          Rect.fromLTWH(x, plot.top, slotExtent, plot.height),
          bandPaint,
        );
      }
    }

    // Bars & category labels.
    for (var i = 0; i < n; i++) {
      final pt = data[i];
      final rawLabel = pt.label;
      final labelText = xAxisFormatter != null
          ? xAxisFormatter!(rawLabel)
          : rawLabel;

      if (horizontal) {
        final slotTop = plot.top + i * slotExtent;
        if (showYAxis) {
          _paintText(
            canvas,
            labelText,
            Offset(
              isRtl ? plot.right + 6.0 : plot.left - 6.0,
              slotTop + slotExtent / 2.0,
            ),
            axisStyle,
            textDirection: textDirection,
            maxWidth: 60.0,
            anchor: isRtl ? Alignment.centerLeft : Alignment.centerRight,
          );
        }

        final groupHeight = slotExtent * 0.68;
        final groupTop = slotTop + (slotExtent - groupHeight) / 2.0;

        if (stacked) {
          var accum = 0.0;
          for (var s = 0; s < sCount; s++) {
            final v = math.max(0.0, pt.valueOf(seriesKeys[s]));
            final segW = (v / maxVal) * plot.width;
            final leftX = isRtl ? plot.right - accum - segW : plot.left + accum;
            accum += segW;
            final rect = Rect.fromLTWH(leftX, groupTop, segW, groupHeight);
            final r = Radius.circular(barRadius);
            final isLast = s == sCount - 1;
            final rrect = isLast
                ? RRect.fromRectAndCorners(
                    rect,
                    topRight: isRtl ? Radius.zero : r,
                    bottomRight: isRtl ? Radius.zero : r,
                    topLeft: isRtl ? r : Radius.zero,
                    bottomLeft: isRtl ? r : Radius.zero,
                  )
                : RRect.fromRectAndRadius(rect, Radius.zero);
            final paint = Paint()
              ..color = (sCount == 1 && pt.color != null)
                  ? pt.color!
                  : seriesColors[s];
            canvas.drawRRect(rrect, paint);
          }
        } else {
          final innerGap = sCount > 1 ? 3.0 : 0.0;
          final barH = math.max(
            2.0,
            (groupHeight - innerGap * (sCount - 1)) / sCount,
          );
          for (var s = 0; s < sCount; s++) {
            final v = math.max(0.0, pt.valueOf(seriesKeys[s]));
            final barW = (v / maxVal) * plot.width;
            final barTop = groupTop + s * (barH + innerGap);
            final leftX = isRtl ? plot.right - barW : plot.left;
            final rect = Rect.fromLTWH(leftX, barTop, barW, barH);
            final r = Radius.circular(math.min(barRadius, barH / 2.0));
            final paint = Paint()
              ..color = (sCount == 1 && pt.color != null)
                  ? pt.color!
                  : seriesColors[s];
            canvas.drawRRect(
              RRect.fromRectAndCorners(
                rect,
                topRight: isRtl ? Radius.zero : r,
                bottomRight: isRtl ? Radius.zero : r,
                topLeft: isRtl ? r : Radius.zero,
                bottomLeft: isRtl ? r : Radius.zero,
              ),
              paint,
            );
          }
        }
      } else {
        final slotLeft = isRtl
            ? plot.right - (i + 1) * slotExtent
            : plot.left + i * slotExtent;
        if (showXAxis) {
          _paintText(
            canvas,
            labelText,
            Offset(slotLeft + slotExtent / 2.0, plot.bottom + 14.0),
            axisStyle,
            textDirection: textDirection,
            maxWidth: math.max(24.0, slotExtent - 4.0),
          );
        }

        final groupWidth = slotExtent * 0.68;
        final groupLeft = slotLeft + (slotExtent - groupWidth) / 2.0;

        if (stacked) {
          var accum = 0.0;
          for (var s = 0; s < sCount; s++) {
            final v = math.max(0.0, pt.valueOf(seriesKeys[s]));
            final segH = (v / maxVal) * plot.height;
            final topY = plot.bottom - accum - segH;
            accum += segH;
            final rect = Rect.fromLTWH(groupLeft, topY, groupWidth, segH);
            final r = Radius.circular(barRadius);
            final isTop = s == sCount - 1;
            final rrect = isTop
                ? RRect.fromRectAndCorners(rect, topLeft: r, topRight: r)
                : RRect.fromRectAndRadius(rect, Radius.zero);
            final paint = Paint()
              ..color = (sCount == 1 && pt.color != null)
                  ? pt.color!
                  : seriesColors[s];
            canvas.drawRRect(rrect, paint);
          }
        } else {
          final innerGap = sCount > 1 ? 3.0 : 0.0;
          final barW = math.max(
            2.0,
            (groupWidth - innerGap * (sCount - 1)) / sCount,
          );
          for (var s = 0; s < sCount; s++) {
            final v = math.max(0.0, pt.valueOf(seriesKeys[s]));
            final barH = (v / maxVal) * plot.height;
            final barLeft = groupLeft + s * (barW + innerGap);
            final rect = Rect.fromLTWH(barLeft, plot.bottom - barH, barW, barH);
            final r = Radius.circular(math.min(barRadius, barW / 2.0));
            final paint = Paint()
              ..color = (sCount == 1 && pt.color != null)
                  ? pt.color!
                  : seriesColors[s];
            canvas.drawRRect(
              RRect.fromRectAndCorners(rect, topLeft: r, topRight: r),
              paint,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ShadBarChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.seriesKeys != seriesKeys ||
        oldDelegate.seriesColors != seriesColors ||
        oldDelegate.theme != theme ||
        oldDelegate.stacked != stacked ||
        oldDelegate.horizontal != horizontal ||
        oldDelegate.barRadius != barRadius ||
        oldDelegate.showGrid != showGrid ||
        oldDelegate.showXAxis != showXAxis ||
        oldDelegate.showYAxis != showYAxis ||
        oldDelegate.activeIndex != activeIndex ||
        oldDelegate.isRtl != isRtl;
  }
}

// ---------------------------------------------------------------------------
// 2. ShadLineChart
// ---------------------------------------------------------------------------

/// Interactive pure-Flutter [CustomPainter] multi-series line chart supporting
/// monotone smooth curves or linear segments, dots, grid lines, axes, RTL
/// directionality, tooltips, and legends.
class ShadLineChart extends StatefulWidget {
  const ShadLineChart({
    super.key,
    required this.data,
    this.seriesKeys,
    this.config,
    this.curved = true,
    this.showDots = true,
    this.strokeWidth = 2.0,
    this.showGrid = true,
    this.showXAxis = true,
    this.showYAxis = true,
    this.showTooltip = true,
    this.showLegend = false,
    this.legendAlign = ShadChartLegendAlign.bottom,
    this.tooltipIndicator = ShadChartTooltipIndicator.dot,
    this.xAxisFormatter,
    this.yAxisFormatter,
    this.tooltipLabelFormatter,
    this.tooltipValueFormatter,
    this.tooltipBuilder,
    this.initialActiveIndex,
    this.onActiveIndexChanged,
    this.height,
    this.semanticLabel,
  });

  final List<ShadChartDataPoint> data;
  final List<String>? seriesKeys;
  final ShadChartConfig? config;
  final bool curved;
  final bool showDots;
  final double strokeWidth;
  final bool showGrid;
  final bool showXAxis;
  final bool showYAxis;
  final bool showTooltip;
  final bool showLegend;
  final ShadChartLegendAlign legendAlign;
  final ShadChartTooltipIndicator tooltipIndicator;
  final String Function(String label)? xAxisFormatter;
  final String Function(double value)? yAxisFormatter;
  final String Function(String label)? tooltipLabelFormatter;
  final String Function(String key, double value)? tooltipValueFormatter;
  final Widget Function(
    BuildContext context,
    int index,
    ShadChartDataPoint point,
  )?
  tooltipBuilder;
  final int? initialActiveIndex;
  final ValueChanged<int?>? onActiveIndexChanged;
  final double? height;
  final String? semanticLabel;

  @override
  State<ShadLineChart> createState() => _ShadLineChartState();
}

class _ShadLineChartState extends State<ShadLineChart> {
  int? _hoveredIndex;
  int? _pinnedIndex;

  int? get _activeIndex => _hoveredIndex ?? _pinnedIndex;

  @override
  void initState() {
    super.initState();
    _pinnedIndex = widget.initialActiveIndex;
  }

  @override
  void didUpdateWidget(ShadLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialActiveIndex != oldWidget.initialActiveIndex) {
      _pinnedIndex = widget.initialActiveIndex;
    }
    if (_pinnedIndex != null && _pinnedIndex! >= widget.data.length) {
      _pinnedIndex = null;
    }
    if (_hoveredIndex != null && _hoveredIndex! >= widget.data.length) {
      _hoveredIndex = null;
    }
  }

  int? _hitTestIndex(Offset localPos, Size size, bool isRtl) {
    if (widget.data.isEmpty) return null;
    final plot = _computeCartesianPlotRect(
      size,
      showXAxis: widget.showXAxis,
      showYAxis: widget.showYAxis,
      horizontal: false,
      isRtl: isRtl,
    );
    if (!plot.inflate(8.0).contains(localPos)) return null;
    if (widget.data.length == 1) return 0;

    final relX = isRtl ? (plot.right - localPos.dx) : (localPos.dx - plot.left);
    final t = (relX / plot.width).clamp(0.0, 1.0);
    return (t * (widget.data.length - 1)).round().clamp(
      0,
      widget.data.length - 1,
    );
  }

  Offset _anchorForIndex(int index, Rect plot, bool isRtl) {
    if (widget.data.length <= 1) {
      return Offset(plot.center.dx, plot.top + 16.0);
    }
    final ratio = index / (widget.data.length - 1);
    final x = isRtl
        ? plot.right - ratio * plot.width
        : plot.left + ratio * plot.width;
    return Offset(x, plot.top + 16.0);
  }

  void _setHover(int? next) {
    if (_hoveredIndex == next) return;
    setState(() => _hoveredIndex = next);
    widget.onActiveIndexChanged?.call(_activeIndex);
  }

  void _togglePin(int? idx) {
    final next = (_pinnedIndex == idx) ? null : idx;
    setState(() => _pinnedIndex = next);
    widget.onActiveIndexChanged?.call(_activeIndex);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final isRtl = dir == TextDirection.rtl;
    final effectiveConfig = widget.config ?? ShadChartContainer.of(context);
    final keys = _resolveSeriesKeys(widget.data, widget.seriesKeys);
    final seriesColors = <Color>[
      for (var i = 0; i < keys.length; i++)
        ShadChartContainer.resolveSeriesColor(
          context,
          keys[i],
          config: effectiveConfig,
          fallbackIndex: i,
        ),
    ];

    final legend = widget.showLegend
        ? ShadChartLegendContent(
            keys: keys,
            verticalAlign: widget.legendAlign,
            config: effectiveConfig,
          )
        : null;

    Widget chartCanvas = LayoutBuilder(
      builder: (context, constraints) {
        final fallbackHeight =
            widget.height ??
            (constraints.hasBoundedHeight ? constraints.maxHeight : 220.0);
        final resolvedWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 320.0;
        final size = Size(resolvedWidth, fallbackHeight);
        final plot = _computeCartesianPlotRect(
          size,
          showXAxis: widget.showXAxis,
          showYAxis: widget.showYAxis,
          horizontal: false,
          isRtl: isRtl,
        );
        final activeIdx = _activeIndex;

        return SizedBox(
          width: size.width,
          height: size.height,
          child: MouseRegion(
            onHover: (e) =>
                _setHover(_hitTestIndex(e.localPosition, size, isRtl)),
            onExit: (_) => _setHover(null),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) =>
                  _togglePin(_hitTestIndex(d.localPosition, size, isRtl)),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ShadLineAreaChartPainter(
                        data: widget.data,
                        seriesKeys: keys,
                        seriesColors: seriesColors,
                        theme: theme,
                        curved: widget.curved,
                        showDots: widget.showDots,
                        strokeWidth: widget.strokeWidth,
                        fillArea: false,
                        stacked: false,
                        fillOpacity: 0.0,
                        showGrid: widget.showGrid,
                        showXAxis: widget.showXAxis,
                        showYAxis: widget.showYAxis,
                        activeIndex: activeIdx,
                        isRtl: isRtl,
                        textDirection: dir,
                        xAxisFormatter: widget.xAxisFormatter,
                        yAxisFormatter: widget.yAxisFormatter,
                      ),
                    ),
                  ),
                  if (widget.showTooltip &&
                      activeIdx != null &&
                      activeIdx < widget.data.length)
                    _buildCartesianTooltipOverlay(
                      context: context,
                      canvasSize: size,
                      plotRect: plot,
                      anchorPoint: _anchorForIndex(activeIdx, plot, isRtl),
                      dataPoint: widget.data[activeIdx],
                      seriesKeys: keys,
                      config: effectiveConfig,
                      indicator: widget.tooltipIndicator,
                      tooltipBuilder: widget.tooltipBuilder,
                      activeIndex: activeIdx,
                      labelFormatter: widget.tooltipLabelFormatter,
                      valueFormatter: widget.tooltipValueFormatter,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (legend == null) {
      return Semantics(
        container: true,
        label: widget.semanticLabel ?? 'Line chart',
        child: chartCanvas,
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel ?? 'Line chart',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.legendAlign == ShadChartLegendAlign.top) legend,
          Flexible(child: chartCanvas),
          if (widget.legendAlign == ShadChartLegendAlign.bottom) legend,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. ShadAreaChart
// ---------------------------------------------------------------------------

/// Interactive pure-Flutter [CustomPainter] multi-series area chart supporting
/// stacked or overlapping translucent fills, monotone curves, grid lines, axes,
/// RTL mirroring, hover/tap tooltips, and legends.
class ShadAreaChart extends StatefulWidget {
  const ShadAreaChart({
    super.key,
    required this.data,
    this.seriesKeys,
    this.config,
    this.stacked = false,
    this.curved = true,
    this.fillOpacity = 0.35,
    this.strokeWidth = 2.0,
    this.showDots = false,
    this.showGrid = true,
    this.showXAxis = true,
    this.showYAxis = true,
    this.showTooltip = true,
    this.showLegend = false,
    this.legendAlign = ShadChartLegendAlign.bottom,
    this.tooltipIndicator = ShadChartTooltipIndicator.dot,
    this.xAxisFormatter,
    this.yAxisFormatter,
    this.tooltipLabelFormatter,
    this.tooltipValueFormatter,
    this.tooltipBuilder,
    this.initialActiveIndex,
    this.onActiveIndexChanged,
    this.height,
    this.semanticLabel,
  }) : assert(
         fillOpacity >= 0.0 && fillOpacity <= 1.0,
         'fillOpacity must be between 0.0 and 1.0.',
       );

  final List<ShadChartDataPoint> data;
  final List<String>? seriesKeys;
  final ShadChartConfig? config;
  final bool stacked;
  final bool curved;
  final double fillOpacity;
  final double strokeWidth;
  final bool showDots;
  final bool showGrid;
  final bool showXAxis;
  final bool showYAxis;
  final bool showTooltip;
  final bool showLegend;
  final ShadChartLegendAlign legendAlign;
  final ShadChartTooltipIndicator tooltipIndicator;
  final String Function(String label)? xAxisFormatter;
  final String Function(double value)? yAxisFormatter;
  final String Function(String label)? tooltipLabelFormatter;
  final String Function(String key, double value)? tooltipValueFormatter;
  final Widget Function(
    BuildContext context,
    int index,
    ShadChartDataPoint point,
  )?
  tooltipBuilder;
  final int? initialActiveIndex;
  final ValueChanged<int?>? onActiveIndexChanged;
  final double? height;
  final String? semanticLabel;

  @override
  State<ShadAreaChart> createState() => _ShadAreaChartState();
}

class _ShadAreaChartState extends State<ShadAreaChart> {
  int? _hoveredIndex;
  int? _pinnedIndex;

  int? get _activeIndex => _hoveredIndex ?? _pinnedIndex;

  @override
  void initState() {
    super.initState();
    _pinnedIndex = widget.initialActiveIndex;
  }

  @override
  void didUpdateWidget(ShadAreaChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialActiveIndex != oldWidget.initialActiveIndex) {
      _pinnedIndex = widget.initialActiveIndex;
    }
    if (_pinnedIndex != null && _pinnedIndex! >= widget.data.length) {
      _pinnedIndex = null;
    }
    if (_hoveredIndex != null && _hoveredIndex! >= widget.data.length) {
      _hoveredIndex = null;
    }
  }

  int? _hitTestIndex(Offset localPos, Size size, bool isRtl) {
    if (widget.data.isEmpty) return null;
    final plot = _computeCartesianPlotRect(
      size,
      showXAxis: widget.showXAxis,
      showYAxis: widget.showYAxis,
      horizontal: false,
      isRtl: isRtl,
    );
    if (!plot.inflate(8.0).contains(localPos)) return null;
    if (widget.data.length == 1) return 0;

    final relX = isRtl ? (plot.right - localPos.dx) : (localPos.dx - plot.left);
    final t = (relX / plot.width).clamp(0.0, 1.0);
    return (t * (widget.data.length - 1)).round().clamp(
      0,
      widget.data.length - 1,
    );
  }

  Offset _anchorForIndex(int index, Rect plot, bool isRtl) {
    if (widget.data.length <= 1) {
      return Offset(plot.center.dx, plot.top + 16.0);
    }
    final ratio = index / (widget.data.length - 1);
    final x = isRtl
        ? plot.right - ratio * plot.width
        : plot.left + ratio * plot.width;
    return Offset(x, plot.top + 16.0);
  }

  void _setHover(int? next) {
    if (_hoveredIndex == next) return;
    setState(() => _hoveredIndex = next);
    widget.onActiveIndexChanged?.call(_activeIndex);
  }

  void _togglePin(int? idx) {
    final next = (_pinnedIndex == idx) ? null : idx;
    setState(() => _pinnedIndex = next);
    widget.onActiveIndexChanged?.call(_activeIndex);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final isRtl = dir == TextDirection.rtl;
    final effectiveConfig = widget.config ?? ShadChartContainer.of(context);
    final keys = _resolveSeriesKeys(widget.data, widget.seriesKeys);
    final seriesColors = <Color>[
      for (var i = 0; i < keys.length; i++)
        ShadChartContainer.resolveSeriesColor(
          context,
          keys[i],
          config: effectiveConfig,
          fallbackIndex: i,
        ),
    ];

    final legend = widget.showLegend
        ? ShadChartLegendContent(
            keys: keys,
            verticalAlign: widget.legendAlign,
            config: effectiveConfig,
          )
        : null;

    Widget chartCanvas = LayoutBuilder(
      builder: (context, constraints) {
        final fallbackHeight =
            widget.height ??
            (constraints.hasBoundedHeight ? constraints.maxHeight : 220.0);
        final resolvedWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 320.0;
        final size = Size(resolvedWidth, fallbackHeight);
        final plot = _computeCartesianPlotRect(
          size,
          showXAxis: widget.showXAxis,
          showYAxis: widget.showYAxis,
          horizontal: false,
          isRtl: isRtl,
        );
        final activeIdx = _activeIndex;

        return SizedBox(
          width: size.width,
          height: size.height,
          child: MouseRegion(
            onHover: (e) =>
                _setHover(_hitTestIndex(e.localPosition, size, isRtl)),
            onExit: (_) => _setHover(null),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) =>
                  _togglePin(_hitTestIndex(d.localPosition, size, isRtl)),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ShadLineAreaChartPainter(
                        data: widget.data,
                        seriesKeys: keys,
                        seriesColors: seriesColors,
                        theme: theme,
                        curved: widget.curved,
                        showDots: widget.showDots,
                        strokeWidth: widget.strokeWidth,
                        fillArea: true,
                        stacked: widget.stacked,
                        fillOpacity: widget.fillOpacity,
                        showGrid: widget.showGrid,
                        showXAxis: widget.showXAxis,
                        showYAxis: widget.showYAxis,
                        activeIndex: activeIdx,
                        isRtl: isRtl,
                        textDirection: dir,
                        xAxisFormatter: widget.xAxisFormatter,
                        yAxisFormatter: widget.yAxisFormatter,
                      ),
                    ),
                  ),
                  if (widget.showTooltip &&
                      activeIdx != null &&
                      activeIdx < widget.data.length)
                    _buildCartesianTooltipOverlay(
                      context: context,
                      canvasSize: size,
                      plotRect: plot,
                      anchorPoint: _anchorForIndex(activeIdx, plot, isRtl),
                      dataPoint: widget.data[activeIdx],
                      seriesKeys: keys,
                      config: effectiveConfig,
                      indicator: widget.tooltipIndicator,
                      tooltipBuilder: widget.tooltipBuilder,
                      activeIndex: activeIdx,
                      labelFormatter: widget.tooltipLabelFormatter,
                      valueFormatter: widget.tooltipValueFormatter,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (legend == null) {
      return Semantics(
        container: true,
        label: widget.semanticLabel ?? 'Area chart',
        child: chartCanvas,
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel ?? 'Area chart',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.legendAlign == ShadChartLegendAlign.top) legend,
          Flexible(child: chartCanvas),
          if (widget.legendAlign == ShadChartLegendAlign.bottom) legend,
        ],
      ),
    );
  }
}

class _ShadLineAreaChartPainter extends CustomPainter {
  const _ShadLineAreaChartPainter({
    required this.data,
    required this.seriesKeys,
    required this.seriesColors,
    required this.theme,
    required this.curved,
    required this.showDots,
    required this.strokeWidth,
    required this.fillArea,
    required this.stacked,
    required this.fillOpacity,
    required this.showGrid,
    required this.showXAxis,
    required this.showYAxis,
    required this.activeIndex,
    required this.isRtl,
    required this.textDirection,
    this.xAxisFormatter,
    this.yAxisFormatter,
  });

  final List<ShadChartDataPoint> data;
  final List<String> seriesKeys;
  final List<Color> seriesColors;
  final ShadThemeData theme;
  final bool curved;
  final bool showDots;
  final double strokeWidth;
  final bool fillArea;
  final bool stacked;
  final double fillOpacity;
  final bool showGrid;
  final bool showXAxis;
  final bool showYAxis;
  final int? activeIndex;
  final bool isRtl;
  final TextDirection textDirection;
  final String Function(String label)? xAxisFormatter;
  final String Function(double value)? yAxisFormatter;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty || seriesKeys.isEmpty) return;

    final colors = theme.colors;
    final plot = _computeCartesianPlotRect(
      size,
      showXAxis: showXAxis,
      showYAxis: showYAxis,
      horizontal: false,
      isRtl: isRtl,
    );

    var rawMax = 0.0;
    for (final pt in data) {
      if (stacked) {
        var sum = 0.0;
        for (final k in seriesKeys) {
          sum += math.max(0.0, pt.valueOf(k));
        }
        if (sum > rawMax) rawMax = sum;
      } else {
        for (final k in seriesKeys) {
          final v = math.max(0.0, pt.valueOf(k));
          if (v > rawMax) rawMax = v;
        }
      }
    }
    final maxVal = _niceMaxValue(rawMax);
    const tickCount = 4;

    final gridPaint = Paint()
      ..color = colors.border.withValues(alpha: 0.7)
      ..strokeWidth = 1.0;

    final axisStyle = theme.typography.resolve(
      const TextStyle(fontSize: 11.0, fontWeight: FontWeight.w400),
      color: colors.mutedForeground,
    );

    for (var t = 0; t <= tickCount; t++) {
      final ratio = t / tickCount;
      final y = plot.bottom - plot.height * ratio;
      if (showGrid) {
        canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      }
      if (showYAxis) {
        final tickVal = maxVal * ratio;
        final label = yAxisFormatter != null
            ? yAxisFormatter!(tickVal)
            : _formatAxisTick(tickVal);
        _paintText(
          canvas,
          label,
          Offset(isRtl ? plot.right + 6.0 : plot.left - 6.0, y),
          axisStyle,
          textDirection: textDirection,
          anchor: isRtl ? Alignment.centerLeft : Alignment.centerRight,
        );
      }
    }

    final n = data.length;
    final xCoords = List<double>.generate(n, (i) {
      if (n == 1) return plot.center.dx;
      final ratio = i / (n - 1);
      return isRtl
          ? plot.right - ratio * plot.width
          : plot.left + ratio * plot.width;
    });

    if (showXAxis) {
      for (var i = 0; i < n; i++) {
        final label = xAxisFormatter != null
            ? xAxisFormatter!(data[i].label)
            : data[i].label;
        _paintText(
          canvas,
          label,
          Offset(xCoords[i], plot.bottom + 14.0),
          axisStyle,
          textDirection: textDirection,
          maxWidth: n > 1 ? math.max(32.0, plot.width / n) : plot.width,
        );
      }
    }

    // Active crosshair vertical guideline.
    if (activeIndex != null && activeIndex! >= 0 && activeIndex! < n) {
      final gx = xCoords[activeIndex!];
      final guidePaint = Paint()
        ..color = colors.border
        ..strokeWidth = 1.0;
      canvas.drawLine(
        Offset(gx, plot.top),
        Offset(gx, plot.bottom),
        guidePaint,
      );
    }

    final cumulative = List<double>.filled(n, 0.0);
    final allSeriesPoints = <List<Offset>>[];

    for (var s = 0; s < seriesKeys.length; s++) {
      final key = seriesKeys[s];
      final color = seriesColors[s];

      final bottomPts = <Offset>[];
      final topPts = <Offset>[];
      for (var i = 0; i < n; i++) {
        final val = math.max(0.0, data[i].valueOf(key));
        final baseVal = stacked ? cumulative[i] : 0.0;
        final topVal = baseVal + val;
        if (stacked) {
          cumulative[i] = topVal;
        }
        bottomPts.add(
          Offset(xCoords[i], plot.bottom - (baseVal / maxVal) * plot.height),
        );
        topPts.add(
          Offset(xCoords[i], plot.bottom - (topVal / maxVal) * plot.height),
        );
      }
      allSeriesPoints.add(topPts);

      final topPath = _buildMonotonePath(topPts, curved: curved);

      if (fillArea && n >= 2) {
        final areaPath = Path.from(topPath);
        if (stacked && s > 0) {
          final reversedBottom = bottomPts.reversed.toList();
          areaPath.lineTo(reversedBottom.first.dx, reversedBottom.first.dy);
          _appendMonotoneSegments(areaPath, reversedBottom, curved: curved);
        } else {
          areaPath
            ..lineTo(topPts.last.dx, plot.bottom)
            ..lineTo(topPts.first.dx, plot.bottom);
        }
        areaPath.close();

        final fillPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: fillOpacity),
              color.withValues(alpha: fillOpacity * 0.12),
            ],
          ).createShader(plot)
          ..style = PaintingStyle.fill;
        canvas.drawPath(areaPath, fillPaint);
      }

      final linePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      if (n >= 2) {
        canvas.drawPath(topPath, linePaint);
      }
    }

    // Draw dots & active highlight rings on top of all strokes.
    for (var s = 0; s < allSeriesPoints.length; s++) {
      final pts = allSeriesPoints[s];
      final color = seriesColors[s];
      final fillPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      final ringPaint = Paint()
        ..color = colors.background
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      for (var i = 0; i < pts.length; i++) {
        final isActive = activeIndex == i;
        if (showDots || isActive || pts.length == 1) {
          final r = isActive ? 5.0 : 3.5;
          canvas.drawCircle(pts[i], r, fillPaint);
          if (isActive) {
            canvas.drawCircle(pts[i], r, ringPaint);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ShadLineAreaChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.seriesKeys != seriesKeys ||
        oldDelegate.seriesColors != seriesColors ||
        oldDelegate.theme != theme ||
        oldDelegate.curved != curved ||
        oldDelegate.showDots != showDots ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.fillArea != fillArea ||
        oldDelegate.stacked != stacked ||
        oldDelegate.fillOpacity != fillOpacity ||
        oldDelegate.showGrid != showGrid ||
        oldDelegate.showXAxis != showXAxis ||
        oldDelegate.showYAxis != showYAxis ||
        oldDelegate.activeIndex != activeIndex ||
        oldDelegate.isRtl != isRtl;
  }
}

// ---------------------------------------------------------------------------
// 4. ShadPieChart
// ---------------------------------------------------------------------------

/// Interactive pure-Flutter [CustomPainter] pie and donut chart supporting
/// [slices] or [data], [innerRadiusRatio] for donut rings, [centerTitle] /
/// [centerSubtitle], hover/tap slice tooltips, and legends.
class ShadPieChart extends StatefulWidget {
  const ShadPieChart({
    super.key,
    this.slices,
    this.data,
    this.valueKey,
    this.config,
    this.innerRadiusRatio = 0.0,
    this.centerTitle,
    this.centerSubtitle,
    this.padAngle = 0.02,
    this.showTooltip = true,
    this.showLegend = false,
    this.legendAlign = ShadChartLegendAlign.bottom,
    this.tooltipIndicator = ShadChartTooltipIndicator.dot,
    this.tooltipValueFormatter,
    this.initialActiveIndex,
    this.onActiveIndexChanged,
    this.height,
    this.semanticLabel,
  }) : assert(
         slices != null || data != null,
         'Either slices or data must be provided.',
       ),
       assert(
         innerRadiusRatio >= 0.0 && innerRadiusRatio < 0.95,
         'innerRadiusRatio must be in [0.0, 0.95).',
       );

  /// Explicit pie slices.
  final List<ShadPieChartSlice>? slices;

  /// Alternative [ShadChartDataPoint] list converted automatically to slices.
  final List<ShadChartDataPoint>? data;

  /// Optional value key when deriving slices from [data].
  final String? valueKey;

  /// Optional config override (defaults to enclosing [ShadChartContainer]).
  final ShadChartConfig? config;

  /// Ratio of inner hole radius to outer radius (`0.0` = solid pie, e.g.
  /// `0.6` = donut chart).
  final double innerRadiusRatio;

  /// Primary text displayed centered inside a donut chart.
  final String? centerTitle;

  /// Secondary subtitle displayed beneath [centerTitle].
  final String? centerSubtitle;

  /// Angular gap between adjacent slices in radians.
  final double padAngle;

  final bool showTooltip;
  final bool showLegend;
  final ShadChartLegendAlign legendAlign;
  final ShadChartTooltipIndicator tooltipIndicator;
  final String Function(String key, double value)? tooltipValueFormatter;
  final int? initialActiveIndex;
  final ValueChanged<int?>? onActiveIndexChanged;
  final double? height;
  final String? semanticLabel;

  @override
  State<ShadPieChart> createState() => _ShadPieChartState();
}

class _ShadPieChartState extends State<ShadPieChart> {
  int? _hoveredIndex;
  int? _pinnedIndex;

  int? get _activeIndex => _hoveredIndex ?? _pinnedIndex;

  @override
  void initState() {
    super.initState();
    _pinnedIndex = widget.initialActiveIndex;
  }

  List<ShadPieChartSlice> _resolveSlices() {
    if (widget.slices != null) return widget.slices!;
    final data = widget.data ?? const <ShadChartDataPoint>[];
    if (data.isEmpty) return const [];
    if (data.length == 1 &&
        data.first.values.length > 1 &&
        widget.valueKey == null) {
      return [
        for (final entry in data.first.values.entries)
          ShadPieChartSlice(key: entry.key, value: entry.value),
      ];
    }
    return [
      for (final pt in data)
        ShadPieChartSlice(
          key: pt.key ?? pt.label,
          label: pt.label,
          color: pt.color,
          value: widget.valueKey != null
              ? pt.valueOf(widget.valueKey!)
              : (pt.values.values.isNotEmpty ? pt.values.values.first : 0.0),
        ),
    ];
  }

  int? _hitTestSlice(
    Offset localPos,
    Size size,
    List<ShadPieChartSlice> slices,
  ) {
    final total = slices.fold<double>(
      0.0,
      (s, item) => s + math.max(0.0, item.value),
    );
    if (total <= 0) return null;

    final center = Offset(size.width / 2.0, size.height / 2.0);
    final outerRadius = math.max(
      1.0,
      math.min(size.width, size.height) / 2.0 - 10.0,
    );
    final innerRadius = outerRadius * widget.innerRadiusRatio;

    final dx = localPos.dx - center.dx;
    final dy = localPos.dy - center.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist > outerRadius + 4.0 || dist < innerRadius) return null;

    var angle = math.atan2(dy, dx) + math.pi / 2.0;
    if (angle < 0) angle += 2.0 * math.pi;

    var start = 0.0;
    for (var i = 0; i < slices.length; i++) {
      final sweep = (math.max(0.0, slices[i].value) / total) * 2.0 * math.pi;
      if (angle >= start && angle <= start + sweep) {
        return i;
      }
      start += sweep;
    }
    return slices.length - 1;
  }

  void _setHover(int? next) {
    if (_hoveredIndex == next) return;
    setState(() => _hoveredIndex = next);
    widget.onActiveIndexChanged?.call(_activeIndex);
  }

  void _togglePin(int? idx) {
    final next = (_pinnedIndex == idx) ? null : idx;
    setState(() => _pinnedIndex = next);
    widget.onActiveIndexChanged?.call(_activeIndex);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final effectiveConfig = widget.config ?? ShadChartContainer.of(context);
    final resolvedSlices = _resolveSlices();
    final sliceColors = <Color>[
      for (var i = 0; i < resolvedSlices.length; i++)
        resolvedSlices[i].color ??
            ShadChartContainer.resolveSeriesColor(
              context,
              resolvedSlices[i].key,
              config: effectiveConfig,
              fallbackIndex: i,
            ),
    ];

    final legendKeys = [for (final s in resolvedSlices) s.key];
    final legend = widget.showLegend
        ? ShadChartLegendContent(
            keys: legendKeys,
            verticalAlign: widget.legendAlign,
            config: {
              for (var i = 0; i < resolvedSlices.length; i++)
                resolvedSlices[i].key:
                    effectiveConfig[resolvedSlices[i].key] ??
                    ShadChartSeriesConfig(
                      label: resolvedSlices[i].label ?? resolvedSlices[i].key,
                      color: sliceColors[i],
                    ),
            },
          )
        : null;

    Widget chartCanvas = LayoutBuilder(
      builder: (context, constraints) {
        final fallbackHeight =
            widget.height ??
            (constraints.hasBoundedHeight ? constraints.maxHeight : 220.0);
        final resolvedWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 240.0;
        final size = Size(resolvedWidth, fallbackHeight);
        final activeIdx = _activeIndex;

        ShadPieChartSlice? activeSlice;
        if (activeIdx != null &&
            activeIdx >= 0 &&
            activeIdx < resolvedSlices.length) {
          activeSlice = resolvedSlices[activeIdx];
        }

        return SizedBox(
          width: size.width,
          height: size.height,
          child: MouseRegion(
            onHover: (e) =>
                _setHover(_hitTestSlice(e.localPosition, size, resolvedSlices)),
            onExit: (_) => _setHover(null),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _togglePin(
                _hitTestSlice(d.localPosition, size, resolvedSlices),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ShadPieChartPainter(
                        slices: resolvedSlices,
                        sliceColors: sliceColors,
                        innerRadiusRatio: widget.innerRadiusRatio,
                        padAngle: widget.padAngle,
                        activeIndex: activeIdx,
                        backgroundColor: colors.background,
                      ),
                    ),
                  ),
                  if (widget.centerTitle != null ||
                      widget.centerSubtitle != null)
                    IgnorePointer(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.centerTitle != null)
                            Text(
                              widget.centerTitle!,
                              style: theme.typography.resolve(
                                const TextStyle(
                                  fontSize: 22.0,
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                ),
                                color: colors.foreground,
                              ),
                            ),
                          if (widget.centerSubtitle != null)
                            Text(
                              widget.centerSubtitle!,
                              style: theme.typography.resolve(
                                const TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w400,
                                  height: 1.3,
                                ),
                                color: colors.mutedForeground,
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (widget.showTooltip && activeSlice != null)
                    Positioned(
                      top: 8.0,
                      right: 8.0,
                      child: IgnorePointer(
                        child: ShadChartTooltipContent(
                          hideLabel: true,
                          indicator: widget.tooltipIndicator,
                          config: effectiveConfig,
                          formatter: widget.tooltipValueFormatter,
                          items: [
                            ShadChartTooltipItem(
                              key: activeSlice.key,
                              name:
                                  effectiveConfig[activeSlice.key]?.label ??
                                  activeSlice.label ??
                                  activeSlice.key,
                              value: activeSlice.value,
                              color: sliceColors[activeIdx!],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (legend == null) {
      return Semantics(
        container: true,
        label: widget.semanticLabel ?? 'Pie chart',
        child: chartCanvas,
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel ?? 'Pie chart',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.legendAlign == ShadChartLegendAlign.top) legend,
          Flexible(child: chartCanvas),
          if (widget.legendAlign == ShadChartLegendAlign.bottom) legend,
        ],
      ),
    );
  }
}

class _ShadPieChartPainter extends CustomPainter {
  const _ShadPieChartPainter({
    required this.slices,
    required this.sliceColors,
    required this.innerRadiusRatio,
    required this.padAngle,
    required this.activeIndex,
    required this.backgroundColor,
  });

  final List<ShadPieChartSlice> slices;
  final List<Color> sliceColors;
  final double innerRadiusRatio;
  final double padAngle;
  final int? activeIndex;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<double>(
      0.0,
      (s, item) => s + math.max(0.0, item.value),
    );
    if (total <= 0 || slices.isEmpty) return;

    final center = Offset(size.width / 2.0, size.height / 2.0);
    final baseOuter = math.max(
      1.0,
      math.min(size.width, size.height) / 2.0 - 10.0,
    );
    final innerRadius = baseOuter * innerRadiusRatio;

    var startAngle = -math.pi / 2.0;
    final effectivePad = slices.length > 1 ? padAngle : 0.0;

    for (var i = 0; i < slices.length; i++) {
      final val = math.max(0.0, slices[i].value);
      final rawSweep = (val / total) * 2.0 * math.pi;
      final sweep = math.max(0.0, rawSweep - effectivePad);
      final isActive = activeIndex == i;
      final outerRadius = isActive ? baseOuter + 4.0 : baseOuter;

      if (sweep > 0) {
        final path = Path();
        final arcStart = startAngle + effectivePad / 2.0;
        if (innerRadius > 0) {
          path
            ..arcTo(
              Rect.fromCircle(center: center, radius: outerRadius),
              arcStart,
              sweep,
              false,
            )
            ..arcTo(
              Rect.fromCircle(center: center, radius: innerRadius),
              arcStart + sweep,
              -sweep,
              false,
            )
            ..close();
        } else {
          path
            ..moveTo(center.dx, center.dy)
            ..arcTo(
              Rect.fromCircle(center: center, radius: outerRadius),
              arcStart,
              sweep,
              false,
            )
            ..close();
        }

        final paint = Paint()
          ..color = sliceColors[i]
          ..style = PaintingStyle.fill;
        canvas.drawPath(path, paint);
      }

      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(_ShadPieChartPainter oldDelegate) {
    return oldDelegate.slices != slices ||
        oldDelegate.sliceColors != sliceColors ||
        oldDelegate.innerRadiusRatio != innerRadiusRatio ||
        oldDelegate.padAngle != padAngle ||
        oldDelegate.activeIndex != activeIndex ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
