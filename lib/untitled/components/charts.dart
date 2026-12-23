import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/uui_color_scheme.dart';
import '../theme/uui_color_utils.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';

// ---------------------------------------------------------------------------
// Shared data types and helpers
// ---------------------------------------------------------------------------

/// A named series of values for [UuiLineChart], [UuiBarChart] and
/// [UuiRadarChart]. [values] align with the chart's labels.
@immutable
class UuiChartSeries {
  const UuiChartSeries({
    required this.name,
    required this.values,
    this.color,
    this.fillArea = false,
  });

  final String name;
  final List<double> values;

  /// Series color; defaults to the chart palette.
  final Color? color;

  /// Line charts: fill the area under the line with a fading gradient.
  final bool fillArea;
}

/// A named value for [UuiPieChart] and [UuiActivityGauge].
@immutable
class UuiChartDatum {
  const UuiChartDatum({required this.name, required this.value, this.color});

  final String name;
  final double value;
  final Color? color;
}

/// The default series palette (Untitled UI `utility-brand-*` shades).
List<Color> uuiChartPalette(UuiColorScheme c) => [
  c.utility.shade(UuiColor.brand, 600),
  c.utility.shade(UuiColor.brand, 400),
  c.utility.shade(UuiColor.brand, 700),
  c.utility.shade(UuiColor.brand, 300),
  c.utility.shade(UuiColor.pink, 500),
  c.utility.shade(UuiColor.sky, 500),
  c.utility.shade(UuiColor.gray, 200),
];

Color _seriesColor(UuiColorScheme c, Color? color, int index) {
  if (color != null) return color;
  final palette = uuiChartPalette(c);
  return palette[index % palette.length];
}

String _defaultFormat(double v) {
  final rounded = v.roundToDouble() == v
      ? v.toInt().toString()
      : v.toStringAsFixed(1);
  // Thousands separators, like `toLocaleString()`.
  final parts = rounded.split('.');
  final digits = parts[0].replaceFirst('-', '');
  final buf = StringBuffer(parts[0].startsWith('-') ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
    buf.write(digits[i]);
  }
  if (parts.length > 1) buf.write('.${parts[1]}');
  return buf.toString();
}

/// "Nice" axis ticks from 0 (or [min]) to at least [max], about [count] of
/// them, with steps of 1, 2, 2.5 or 5 × 10ⁿ.
List<double> _niceTicks(double min, double max, {int count = 5}) {
  if (max <= min) max = min + 1;
  final raw = (max - min) / (count - 1);
  final magnitude = math
      .pow(10, (math.log(raw) / math.ln10).floor())
      .toDouble();
  final step = [
    1.0,
    2.0,
    2.5,
    5.0,
    10.0,
  ].map((m) => m * magnitude).firstWhere((s) => s >= raw);
  final start = (min / step).floor() * step;
  final ticks = <double>[];
  for (var v = start; v < max + step * 0.999; v += step) {
    ticks.add(double.parse(v.toStringAsFixed(6)));
  }
  while (ticks.length < 2) {
    ticks.add(ticks.last + step);
  }
  return ticks;
}

TextPainter _text(
  String text,
  TextStyle style, {
  TextAlign align = TextAlign.left,
}) => TextPainter(
  text: TextSpan(text: text, style: style),
  textAlign: align,
  textDirection: TextDirection.ltr,
  maxLines: 1,
)..layout();

/// Monotone cubic path through [points] (d3 `curveMonotoneX`).
Path _monotonePath(List<Offset> points, {Path? into}) {
  final path = into ?? Path();
  if (points.isEmpty) return path;
  if (into == null) {
    path.moveTo(points.first.dx, points.first.dy);
  } else {
    path.lineTo(points.first.dx, points.first.dy);
  }
  if (points.length == 2) {
    path.lineTo(points[1].dx, points[1].dy);
    return path;
  }
  final n = points.length;
  final slopes = List<double>.generate(n - 1, (i) {
    final h = points[i + 1].dx - points[i].dx;
    return h == 0 ? 0 : (points[i + 1].dy - points[i].dy) / h;
  });
  final tangents = List<double>.filled(n, 0);
  for (var i = 1; i < n - 1; i++) {
    final s0 = slopes[i - 1], s1 = slopes[i];
    final h0 = points[i].dx - points[i - 1].dx;
    final h1 = points[i + 1].dx - points[i].dx;
    if (s0 * s1 <= 0) {
      tangents[i] = 0;
    } else {
      final p = (s0 * h1 + s1 * h0) / (h0 + h1);
      tangents[i] =
          (s0.sign + s1.sign) *
          math.min(math.min(s0.abs(), s1.abs()), 0.5 * p.abs());
    }
  }
  tangents[0] = (3 * slopes[0] - tangents[1]) / 2;
  tangents[n - 1] = (3 * slopes[n - 2] - tangents[n - 2]) / 2;
  for (var i = 0; i < n - 1; i++) {
    final h = (points[i + 1].dx - points[i].dx) / 3;
    path.cubicTo(
      points[i].dx + h,
      points[i].dy + tangents[i] * h,
      points[i + 1].dx - h,
      points[i + 1].dy - tangents[i + 1] * h,
      points[i + 1].dx,
      points[i + 1].dy,
    );
  }
  return path;
}

/// Untitled UI `ChartLegendContent`: colored dots with series names.
class UuiChartLegend extends StatelessWidget {
  const UuiChartLegend({
    super.key,
    required this.entries,
    this.direction = Axis.horizontal,
    this.alignment = WrapAlignment.end,
  });

  final List<(String, Color)> entries;
  final Axis direction;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final items = [
      for (final (name, color) in entries)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x1A000000), width: 0.5),
              ),
            ),
            Text(
              name,
              style: theme.typography.sm.copyWith(
                color: theme.colors.textTertiary,
              ),
            ),
          ],
        ),
    ];
    if (direction == Axis.vertical) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(start: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: items,
        ),
      );
    }
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      alignment: alignment,
      children: items,
    );
  }
}

/// Untitled UI `ChartTooltipContent`: a dark bubble with a title and lines.
class UuiChartTooltip extends StatelessWidget {
  const UuiChartTooltip({
    super.key,
    required this.title,
    this.lines = const [],
  });

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: c.bgPrimarySolid,
        borderRadius: BorderRadius.circular(8),
        boxShadow: UuiShadows.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            title,
            style: theme.typography.xs.semibold.copyWith(color: c.fgWhite),
          ),
          for (final l in lines)
            Text(
              l,
              style: theme.typography.xs.copyWith(
                color: c.tooltipSupportingText,
              ),
            ),
        ],
      ),
    );
  }
}

/// Positions a tooltip near [anchor] inside [size], flipping to stay
/// visible.
class _TooltipLayer extends StatelessWidget {
  const _TooltipLayer({required this.anchor, required this.child});

  final Offset anchor;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomSingleChildLayout(
      delegate: _TooltipDelegate(anchor),
      child: child,
    ),
  );
}

class _TooltipDelegate extends SingleChildLayoutDelegate {
  _TooltipDelegate(this.anchor);

  final Offset anchor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    var x = anchor.dx + 12;
    if (x + childSize.width > size.width) x = anchor.dx - 12 - childSize.width;
    var y = anchor.dy - childSize.height / 2;
    y = y.clamp(0, math.max(0, size.height - childSize.height)).toDouble();
    return Offset(
      x.clamp(0, math.max(0, size.width - childSize.width)).toDouble(),
      y,
    );
  }

  @override
  bool shouldRelayout(_TooltipDelegate old) => old.anchor != anchor;
}

/// Tracks the hovered / touched position of a chart.
mixin _HoverState<T extends StatefulWidget> on State<T> {
  Offset? hover;

  Widget hoverDetector(Widget child) => MouseRegion(
    onHover: (e) => setState(() => hover = e.localPosition),
    onExit: (_) => setState(() => hover = null),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (d) => setState(() => hover = d.localPosition),
      onPanUpdate: (d) => setState(() => hover = d.localPosition),
      onPanEnd: (_) => setState(() => hover = null),
      child: child,
    ),
  );
}

// ---------------------------------------------------------------------------
// Cartesian charts
// ---------------------------------------------------------------------------

enum _CartesianKind { line, bar }

/// How [UuiBarChart] places multiple series.
enum UuiBarChartLayout { stacked, grouped }

/// Untitled UI line / area chart: monotone curves over [labels], with a
/// horizontal grid, axes, a legend and a hover tooltip with a cursor line.
class UuiLineChart extends StatelessWidget {
  const UuiLineChart({
    super.key,
    required this.labels,
    required this.series,
    this.height = 240,
    this.xAxisLabel,
    this.yAxisLabel,
    this.valueFormatter,
    this.tooltipTitleBuilder,
    this.showLegend = true,
    this.showPoints = false,
    this.maxY,
  });

  final List<String> labels;
  final List<UuiChartSeries> series;
  final double height;
  final String? xAxisLabel;
  final String? yAxisLabel;

  /// Formats axis ticks and tooltip values (default: thousands separators).
  final String Function(double value)? valueFormatter;

  /// Tooltip title for a label index (default: the label).
  final String Function(int index)? tooltipTitleBuilder;
  final bool showLegend;

  /// Draw a dot on every data point.
  final bool showPoints;
  final double? maxY;

  @override
  Widget build(BuildContext context) => _CartesianChart(
    kind: _CartesianKind.line,
    labels: labels,
    series: series,
    height: height,
    xAxisLabel: xAxisLabel,
    yAxisLabel: yAxisLabel,
    valueFormatter: valueFormatter ?? _defaultFormat,
    tooltipTitleBuilder: tooltipTitleBuilder,
    showLegend: showLegend,
    showPoints: showPoints,
    maxY: maxY,
    layout: UuiBarChartLayout.stacked,
  );
}

/// Untitled UI bar chart: stacked (default) or grouped bars over [labels].
class UuiBarChart extends StatelessWidget {
  const UuiBarChart({
    super.key,
    required this.labels,
    required this.series,
    this.layout = UuiBarChartLayout.stacked,
    this.height = 240,
    this.xAxisLabel,
    this.yAxisLabel,
    this.valueFormatter,
    this.tooltipTitleBuilder,
    this.showLegend = true,
    this.maxBarWidth,
    this.maxY,
  });

  final List<String> labels;
  final List<UuiChartSeries> series;
  final UuiBarChartLayout layout;
  final double height;
  final String? xAxisLabel;
  final String? yAxisLabel;
  final String Function(double value)? valueFormatter;
  final String Function(int index)? tooltipTitleBuilder;
  final bool showLegend;

  /// Maximum bar width; defaults to 32 on wide charts and 16 on narrow ones.
  final double? maxBarWidth;
  final double? maxY;

  @override
  Widget build(BuildContext context) => _CartesianChart(
    kind: _CartesianKind.bar,
    labels: labels,
    series: series,
    height: height,
    xAxisLabel: xAxisLabel,
    yAxisLabel: yAxisLabel,
    valueFormatter: valueFormatter ?? _defaultFormat,
    tooltipTitleBuilder: tooltipTitleBuilder,
    showLegend: showLegend,
    showPoints: false,
    maxBarWidth: maxBarWidth,
    maxY: maxY,
    layout: layout,
  );
}

class _CartesianChart extends StatefulWidget {
  const _CartesianChart({
    required this.kind,
    required this.labels,
    required this.series,
    required this.height,
    required this.xAxisLabel,
    required this.yAxisLabel,
    required this.valueFormatter,
    required this.tooltipTitleBuilder,
    required this.showLegend,
    required this.showPoints,
    required this.layout,
    this.maxBarWidth,
    this.maxY,
  });

  final _CartesianKind kind;
  final List<String> labels;
  final List<UuiChartSeries> series;
  final double height;
  final String? xAxisLabel;
  final String? yAxisLabel;
  final String Function(double) valueFormatter;
  final String Function(int index)? tooltipTitleBuilder;
  final bool showLegend;
  final bool showPoints;
  final UuiBarChartLayout layout;
  final double? maxBarWidth;
  final double? maxY;

  @override
  State<_CartesianChart> createState() => _CartesianChartState();
}

class _CartesianChartState extends State<_CartesianChart>
    with _HoverState<_CartesianChart> {
  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final colors = [
      for (final (i, s) in widget.series.indexed) _seriesColor(c, s.color, i),
    ];
    final legend = widget.showLegend
        ? Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: UuiChartLegend(
              entries: [
                for (final (i, s) in widget.series.indexed) (s.name, colors[i]),
              ],
            ),
          )
        : null;

    final chart = SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, widget.height);
          final geometry = _CartesianGeometry.compute(
            size: size,
            widget: widget,
            theme: theme,
          );
          final index = hover == null ? null : geometry.indexAt(hover!);
          Widget? tooltip;
          if (index != null) {
            tooltip = _TooltipLayer(
              anchor: Offset(
                geometry.xFor(index),
                hover!.dy.clamp(geometry.plot.top, geometry.plot.bottom),
              ),
              child: UuiChartTooltip(
                title:
                    widget.tooltipTitleBuilder?.call(index) ??
                    widget.labels[index],
                lines: [
                  for (final s in widget.series)
                    if (index < s.values.length)
                      '${s.name}: ${widget.valueFormatter(s.values[index])}',
                ],
              ),
            );
          }
          return Semantics(
            label:
                '${widget.kind == _CartesianKind.line ? 'Line' : 'Bar'} chart'
                '${widget.yAxisLabel == null ? '' : ' of ${widget.yAxisLabel}'}',
            child: hoverDetector(
              Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CartesianPainter(
                        geometry: geometry,
                        widget: widget,
                        colors: colors,
                        scheme: c,
                        hoverIndex: index,
                      ),
                    ),
                  ),
                  if (tooltip != null) Positioned.fill(child: tooltip),
                ],
              ),
            ),
          );
        },
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [?legend, chart],
    );
  }
}

class _CartesianGeometry {
  _CartesianGeometry({
    required this.plot,
    required this.ticks,
    required this.count,
    required this.kind,
    required this.tickStyle,
    required this.labelStyle,
    required this.wide,
  });

  final Rect plot;
  final List<double> ticks;
  final int count;
  final _CartesianKind kind;
  final TextStyle tickStyle;
  final TextStyle labelStyle;
  final bool wide;

  static const double _linePad = 10;

  double get minY => ticks.first;
  double get maxY => ticks.last;

  double yFor(double v) =>
      plot.bottom - (v - minY) / (maxY - minY) * plot.height;

  double get band => count == 0 ? 0 : plot.width / count;

  double xFor(int i) {
    if (kind == _CartesianKind.bar) return plot.left + band * (i + 0.5);
    if (count <= 1) return plot.center.dx;
    return plot.left + _linePad + i * (plot.width - _linePad * 2) / (count - 1);
  }

  int? indexAt(Offset p) {
    if (count == 0 || !plot.inflate(8).contains(p)) return null;
    var best = 0;
    var dist = double.infinity;
    for (var i = 0; i < count; i++) {
      final d = (xFor(i) - p.dx).abs();
      if (d < dist) {
        dist = d;
        best = i;
      }
    }
    return best;
  }

  static _CartesianGeometry compute({
    required Size size,
    required _CartesianChart widget,
    required UuiThemeData theme,
  }) {
    final c = theme.colors;
    final tickStyle = theme.typography.xs.copyWith(color: c.textTertiary);
    final labelStyle = theme.typography.xs.medium.copyWith(
      color: c.textTertiary,
    );
    final count = widget.labels.length;
    var maxValue = 0.0;
    var minValue = 0.0;
    for (var i = 0; i < count; i++) {
      if (widget.kind == _CartesianKind.bar &&
          widget.layout == UuiBarChartLayout.stacked) {
        var sum = 0.0;
        for (final s in widget.series) {
          if (i < s.values.length) sum += s.values[i];
        }
        maxValue = math.max(maxValue, sum);
      } else {
        for (final s in widget.series) {
          if (i < s.values.length) {
            maxValue = math.max(maxValue, s.values[i]);
            minValue = math.min(minValue, s.values[i]);
          }
        }
      }
    }
    final ticks = _niceTicks(minValue, widget.maxY ?? maxValue);
    final tickWidth = ticks
        .map((t) => _text(widget.valueFormatter(t), tickStyle).width)
        .fold<double>(0, math.max);
    final wide = size.width >= 600;
    final left = tickWidth + 8 + (widget.yAxisLabel != null ? 20 : 0);
    final top = wide ? 12.0 : 6.0;
    final bottom = 18 + 8 + (widget.xAxisLabel != null ? 20.0 : 0);
    return _CartesianGeometry(
      plot: Rect.fromLTRB(left, top, size.width - 4, size.height - bottom),
      ticks: ticks,
      count: count,
      kind: widget.kind,
      tickStyle: tickStyle,
      labelStyle: labelStyle,
      wide: wide,
    );
  }
}

class _CartesianPainter extends CustomPainter {
  _CartesianPainter({
    required this.geometry,
    required this.widget,
    required this.colors,
    required this.scheme,
    required this.hoverIndex,
  });

  final _CartesianGeometry geometry;
  final _CartesianChart widget;
  final List<Color> colors;
  final UuiColorScheme scheme;
  final int? hoverIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    final plot = g.plot;
    final grid = Paint()
      ..color = scheme.utility.shade(UuiColor.gray, 100)
      ..strokeWidth = 1;

    // Grid and y ticks.
    for (final t in g.ticks) {
      final y = g.yFor(t);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      final tp = _text(widget.valueFormatter(t), g.tickStyle);
      tp.paint(canvas, Offset(plot.left - 8 - tp.width, y - tp.height / 2));
    }

    // X labels, skipping evenly when they would overlap.
    if (g.count > 0) {
      final painters = [for (final l in widget.labels) _text(l, g.tickStyle)];
      final maxW = painters.map((p) => p.width).fold<double>(0, math.max);
      final fit = math.max(2, (plot.width / (maxW + 12)).floor());
      final indices = g.count <= fit
          ? List<int>.generate(g.count, (i) => i)
          : {
              for (var k = 0; k < fit; k++)
                ((k * (g.count - 1)) / (fit - 1)).round(),
            }.toList();
      for (final i in indices) {
        final tp = painters[i];
        var x = g.xFor(i) - tp.width / 2;
        x = x.clamp(0, size.width - tp.width).toDouble();
        tp.paint(canvas, Offset(x, plot.bottom + 8));
      }
    }

    // Axis titles.
    if (widget.xAxisLabel != null) {
      final tp = _text(widget.xAxisLabel!, g.labelStyle);
      tp.paint(
        canvas,
        Offset(plot.center.dx - tp.width / 2, size.height - tp.height),
      );
    }
    if (widget.yAxisLabel != null) {
      final tp = _text(widget.yAxisLabel!, g.labelStyle);
      canvas.save();
      canvas.translate(0, plot.center.dy + tp.width / 2);
      canvas.rotate(-math.pi / 2);
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }

    // Hover cursor (behind the data for bars, in front for lines).
    final hi = hoverIndex;
    if (hi != null && widget.kind == _CartesianKind.bar) {
      canvas.drawRect(
        Rect.fromLTWH(plot.left + g.band * hi, plot.top, g.band, plot.height),
        Paint()
          ..color = scheme.utility
              .shade(UuiColor.gray, 200)
              .withValues(alpha: 0.2),
      );
    }

    if (widget.kind == _CartesianKind.bar) {
      _paintBars(canvas);
    } else {
      _paintLines(canvas, hi);
    }
  }

  void _paintBars(Canvas canvas) {
    final g = geometry;
    final n = widget.series.length;
    if (n == 0) return;
    final maxBar = widget.maxBarWidth ?? (g.wide ? 32 : 16);
    final stacked = widget.layout == UuiBarChartLayout.stacked;
    const radius = Radius.circular(6);
    for (var i = 0; i < g.count; i++) {
      final cx = g.xFor(i);
      if (stacked) {
        final w = math.min(maxBar, g.band * 0.8);
        var base = 0.0;
        var top = -1;
        for (var s = 0; s < n; s++) {
          final v = i < widget.series[s].values.length
              ? widget.series[s].values[i]
              : 0.0;
          if (v > 0) top = s;
        }
        for (var s = 0; s < n; s++) {
          final values = widget.series[s].values;
          final v = i < values.length ? values[i] : 0.0;
          if (v <= 0) continue;
          final rect = Rect.fromLTRB(
            cx - w / 2,
            g.yFor(base + v),
            cx + w / 2,
            g.yFor(base),
          );
          base += v;
          final paint = Paint()..color = colors[s];
          if (s == top) {
            canvas.drawRRect(
              RRect.fromRectAndCorners(rect, topLeft: radius, topRight: radius),
              paint,
            );
          } else {
            canvas.drawRect(rect, paint);
          }
        }
      } else {
        const gap = 4.0;
        final w = math.min(maxBar, (g.band * 0.8 - gap * (n - 1)) / n);
        final total = w * n + gap * (n - 1);
        for (var s = 0; s < n; s++) {
          final values = widget.series[s].values;
          final v = i < values.length ? values[i] : 0.0;
          final left = cx - total / 2 + s * (w + gap);
          final rect = Rect.fromLTRB(left, g.yFor(v), left + w, g.yFor(0));
          canvas.drawRRect(
            RRect.fromRectAndCorners(rect, topLeft: radius, topRight: radius),
            Paint()..color = colors[s],
          );
        }
      }
    }
  }

  void _paintLines(Canvas canvas, int? hi) {
    final g = geometry;
    final plot = g.plot;
    if (hi != null) {
      canvas.drawLine(
        Offset(g.xFor(hi), plot.top),
        Offset(g.xFor(hi), plot.bottom),
        Paint()
          ..color = scheme.utility.shade(UuiColor.brand, 600)
          ..strokeWidth = 2,
      );
    }
    for (final (s, series) in widget.series.indexed) {
      final points = [
        for (var i = 0; i < math.min(g.count, series.values.length); i++)
          Offset(g.xFor(i), g.yFor(series.values[i])),
      ];
      if (points.isEmpty) continue;
      final color = colors[s];
      if (series.fillArea && points.length > 1) {
        final area = Path()..moveTo(points.first.dx, plot.bottom);
        _monotonePath(points, into: area);
        area
          ..lineTo(points.last.dx, plot.bottom)
          ..close();
        canvas.drawPath(
          area,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.05, 0.95],
              colors: [
                color.withValues(alpha: 0.12),
                color.withValues(alpha: 0),
              ],
            ).createShader(plot),
        );
      }
      canvas.drawPath(
        _monotonePath(points),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
      for (final (i, p) in points.indexed) {
        if (widget.showPoints || i == hi) {
          canvas.drawCircle(p, 4, Paint()..color = scheme.bgPrimary);
          canvas.drawCircle(
            p,
            4,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = i == hi
                  ? scheme.utility.shade(UuiColor.brand, 600)
                  : color,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CartesianPainter old) =>
      old.hoverIndex != hoverIndex ||
      old.widget != widget ||
      old.scheme != scheme ||
      old.geometry.plot != geometry.plot;
}

// ---------------------------------------------------------------------------
// Pie chart
// ---------------------------------------------------------------------------

/// Size of a [UuiPieChart].
enum UuiPieChartSize {
  xxs(120, 30, 60, 210),
  xs(160, 40, 80, 250),
  sm(200, 50, 100, 290),
  md(240, 60, 120, 384),
  lg(280, 70, 140, 384);

  const UuiPieChartSize(
    this.height,
    this.innerRadius,
    this.outerRadius,
    this.maxWidth,
  );

  final double height;
  final double innerRadius;
  final double outerRadius;
  final double maxWidth;
}

/// Untitled UI donut (pie) chart with a vertical legend. Slices start at the
/// top and run clockwise; hovering a slice shows its value.
class UuiPieChart extends StatefulWidget {
  const UuiPieChart({
    super.key,
    required this.data,
    this.size = UuiPieChartSize.md,
    this.showLegend = true,
    this.valueFormatter,
    this.innerRadius,
  });

  final List<UuiChartDatum> data;
  final UuiPieChartSize size;
  final bool showLegend;
  final String Function(double value)? valueFormatter;

  /// Overrides the hole radius; 0 for a full pie.
  final double? innerRadius;

  @override
  State<UuiPieChart> createState() => _UuiPieChartState();
}

class _UuiPieChartState extends State<UuiPieChart>
    with _HoverState<UuiPieChart> {
  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final colors = [
      for (final (i, d) in widget.data.indexed) _seriesColor(c, d.color, i),
    ];
    final size = widget.size;
    final inner = widget.innerRadius ?? size.innerRadius;
    final diameter = size.outerRadius * 2;
    final total = widget.data.fold<double>(
      0,
      (s, d) => s + math.max(0, d.value),
    );

    int? sliceAt(Offset p) {
      final center = Offset(diameter / 2, diameter / 2);
      final v = p - center;
      final r = v.distance;
      if (r < inner || r > size.outerRadius || total <= 0) return null;
      // Angle from the top, clockwise, in [0, 2π).
      var a = math.atan2(v.dx, -v.dy);
      if (a < 0) a += math.pi * 2;
      var acc = 0.0;
      for (var i = 0; i < widget.data.length; i++) {
        acc += math.max(0, widget.data[i].value) / total * math.pi * 2;
        if (a <= acc) return i;
      }
      return null;
    }

    final hi = hover == null ? null : sliceAt(hover!);
    final format = widget.valueFormatter ?? _defaultFormat;
    final pie = SizedBox.square(
      dimension: diameter,
      child: hoverDetector(
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _PiePainter(
                  values: [for (final d in widget.data) d.value],
                  colors: colors,
                  inner: inner,
                  hoverIndex: hi,
                ),
              ),
            ),
            if (hi != null)
              Positioned.fill(
                child: _TooltipLayer(
                  anchor: hover!,
                  child: UuiChartTooltip(
                    title: format(widget.data[hi].value),
                    lines: [widget.data[hi].name],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return Semantics(
      label:
          'Pie chart: ${[for (final d in widget.data) '${d.name} ${format(d.value)}'].join(', ')}',
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: size.maxWidth),
        child: SizedBox(
          height: size.height,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(child: FittedBox(child: pie)),
              ),
              if (widget.showLegend)
                UuiChartLegend(
                  direction: Axis.vertical,
                  entries: [
                    for (final (i, d) in widget.data.indexed)
                      (d.name, colors[i]),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter({
    required this.values,
    required this.colors,
    required this.inner,
    required this.hoverIndex,
  });

  final List<double> values;
  final List<Color> colors;
  final double inner;
  final int? hoverIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (s, v) => s + math.max(0, v));
    if (total <= 0) return;
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = math.max(0, values[i]) / total * math.pi * 2;
      if (sweep <= 0) continue;
      final path = Path()
        ..arcTo(
          Rect.fromCircle(center: center, radius: outer),
          start,
          sweep,
          true,
        );
      if (inner > 0) {
        path.arcTo(
          Rect.fromCircle(center: center, radius: inner),
          start + sweep,
          -sweep,
          false,
        );
      } else {
        path.lineTo(center.dx, center.dy);
      }
      path.close();
      final color = colors[i];
      canvas.drawPath(
        path,
        Paint()
          ..color = hoverIndex == null || hoverIndex == i
              ? color
              : color.withValues(alpha: color.a * 0.6),
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.hoverIndex != hoverIndex ||
      old.inner != inner ||
      !_listEquals(old.values, values) ||
      !_listEquals(old.colors, colors);
}

bool _listEquals<E>(List<E> a, List<E> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

// ---------------------------------------------------------------------------
// Activity gauge
// ---------------------------------------------------------------------------

/// Size of a [UuiActivityGauge].
enum UuiActivityGaugeSize {
  xs(220, 52, 86),
  sm(268, 61, 110),
  md(312, 74, 132),
  lg(356, 84, 154);

  const UuiActivityGaugeSize(this.height, this.innerRadius, this.outerRadius);

  final double height;
  final double innerRadius;
  final double outerRadius;
}

/// Untitled UI activity gauge: concentric rounded progress rings (first
/// datum innermost) starting at the top and running clockwise, with a
/// centered title and a legend below.
class UuiActivityGauge extends StatefulWidget {
  const UuiActivityGauge({
    super.key,
    required this.data,
    this.max = 1000,
    this.title,
    this.subtitle,
    this.size = UuiActivityGaugeSize.md,
    this.showLegend = true,
    this.valueFormatter,
  });

  final List<UuiChartDatum> data;

  /// The value of a full ring.
  final double max;
  final String? title;
  final String? subtitle;
  final UuiActivityGaugeSize size;
  final bool showLegend;
  final String Function(double value)? valueFormatter;

  @override
  State<UuiActivityGauge> createState() => _UuiActivityGaugeState();
}

class _UuiActivityGaugeState extends State<UuiActivityGauge>
    with _HoverState<UuiActivityGauge> {
  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final size = widget.size;
    final colors = [
      for (final (i, d) in widget.data.indexed) _seriesColor(c, d.color, i),
    ];
    final (TextStyle titleStyle, TextStyle subtitleStyle) = switch (size) {
      UuiActivityGaugeSize.xs => (t.xl, t.xs),
      UuiActivityGaugeSize.sm => (t.displayXs, t.xs),
      UuiActivityGaugeSize.md => (t.displaySm, t.sm),
      UuiActivityGaugeSize.lg => (t.displayMd, t.sm),
    };
    final n = widget.data.length;
    final bandWidth = n == 0 ? 0.0 : (size.outerRadius - size.innerRadius) / n;
    final diameter = size.outerRadius * 2;

    int? ringAt(Offset p) {
      final r = (p - Offset(diameter / 2, diameter / 2)).distance;
      if (r < size.innerRadius || r > size.outerRadius || n == 0) return null;
      return ((r - size.innerRadius) / bandWidth).floor().clamp(0, n - 1);
    }

    final hi = hover == null ? null : ringAt(hover!);
    final format = widget.valueFormatter ?? _defaultFormat;
    final gauge = SizedBox.square(
      dimension: diameter,
      child: hoverDetector(
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _GaugePainter(
                  fractions: [
                    for (final d in widget.data)
                      widget.max <= 0
                          ? 0
                          : (d.value / widget.max).clamp(0.0, 1.0),
                  ],
                  colors: colors,
                  track: c.utility.shade(UuiColor.gray, 100),
                  innerRadius: size.innerRadius,
                  bandWidth: bandWidth,
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.subtitle != null)
                  Text(
                    widget.subtitle!,
                    style: subtitleStyle.medium.copyWith(color: c.textTertiary),
                  ),
                if (widget.title != null)
                  Text(
                    widget.title!,
                    style: titleStyle.semibold.copyWith(color: c.textPrimary),
                  ),
              ],
            ),
            if (hi != null)
              Positioned.fill(
                child: _TooltipLayer(
                  anchor: hover!,
                  child: UuiChartTooltip(
                    title: format(widget.data[hi].value),
                    lines: [widget.data[hi].name],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return Semantics(
      label: [
        ?widget.subtitle,
        ?widget.title,
        for (final d in widget.data) '${d.name} ${format(d.value)}',
      ].join(', '),
      child: SizedBox(
        height: size.height,
        child: Column(
          children: [
            Expanded(
              child: Center(child: FittedBox(child: gauge)),
            ),
            if (widget.showLegend)
              UuiChartLegend(
                alignment: WrapAlignment.center,
                entries: [
                  for (final (i, d) in widget.data.indexed) (d.name, colors[i]),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.fractions,
    required this.colors,
    required this.track,
    required this.innerRadius,
    required this.bandWidth,
  });

  final List<double> fractions;
  final List<Color> colors;
  final Color track;
  final double innerRadius;
  final double bandWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final stroke = bandWidth * 0.8;
    for (var i = 0; i < fractions.length; i++) {
      final r = innerRadius + bandWidth * (i + 0.5);
      final rect = Rect.fromCircle(center: center, radius: r);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = track,
      );
      if (fractions[i] <= 0) continue;
      canvas.drawArc(
        rect,
        -math.pi / 2,
        fractions[i] * math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      !_listEquals(old.fractions, fractions) ||
      !_listEquals(old.colors, colors) ||
      old.track != track ||
      old.innerRadius != innerRadius ||
      old.bandWidth != bandWidth;
}

// ---------------------------------------------------------------------------
// Radar chart
// ---------------------------------------------------------------------------

/// Untitled UI radar chart: one polygon per series over [axes] (starting at
/// the top, clockwise), a polygon grid with pill-shaped value ticks, a
/// legend below and a hover tooltip.
class UuiRadarChart extends StatefulWidget {
  const UuiRadarChart({
    super.key,
    required this.axes,
    required this.series,
    this.max,
    this.height = 500,
    this.showLegend = true,
    this.valueFormatter,
  });

  final List<String> axes;
  final List<UuiChartSeries> series;

  /// Value at the outer ring; defaults to a nice value above the data.
  final double? max;
  final double height;
  final bool showLegend;
  final String Function(double value)? valueFormatter;

  @override
  State<UuiRadarChart> createState() => _UuiRadarChartState();
}

class _UuiRadarChartState extends State<UuiRadarChart>
    with _HoverState<UuiRadarChart> {
  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final colors = [
      for (final (i, s) in widget.series.indexed) _seriesColor(c, s.color, i),
    ];
    final format = widget.valueFormatter ?? _defaultFormat;
    var dataMax = 0.0;
    for (final s in widget.series) {
      for (final v in s.values) {
        dataMax = math.max(dataMax, v);
      }
    }
    final ticks = _niceTicks(0, widget.max ?? dataMax);

    return Semantics(
      label: 'Radar chart',
      child: SizedBox(
        height: widget.height,
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = constraints.biggest;
                  final center = size.center(Offset.zero);
                  final radius = size.shortestSide / 2 * 0.8;
                  final n = widget.axes.length;
                  int? axisAt(Offset p) {
                    final v = p - center;
                    if (n == 0 || v.distance > radius * 1.1) return null;
                    var a = math.atan2(v.dx, -v.dy);
                    if (a < 0) a += math.pi * 2;
                    return (a / (math.pi * 2 / n)).round() % n;
                  }

                  final hi = hover == null ? null : axisAt(hover!);
                  return hoverDetector(
                    Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _RadarPainter(
                              axes: widget.axes,
                              series: widget.series,
                              colors: colors,
                              ticks: ticks,
                              scheme: c,
                              labelStyle: theme.typography.xs.medium.copyWith(
                                color: c.utility.shade(UuiColor.gray, 700),
                              ),
                              format: format,
                              hoverIndex: hi,
                            ),
                          ),
                        ),
                        if (hi != null)
                          Positioned.fill(
                            child: _TooltipLayer(
                              anchor: hover!,
                              child: UuiChartTooltip(
                                title: widget.axes[hi],
                                lines: [
                                  for (final s in widget.series)
                                    if (hi < s.values.length)
                                      '${s.name}: ${format(s.values[hi])}',
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (widget.showLegend)
              UuiChartLegend(
                alignment: WrapAlignment.center,
                entries: [
                  for (final (i, s) in widget.series.indexed)
                    (s.name, colors[i]),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.axes,
    required this.series,
    required this.colors,
    required this.ticks,
    required this.scheme,
    required this.labelStyle,
    required this.format,
    required this.hoverIndex,
  });

  final List<String> axes;
  final List<UuiChartSeries> series;
  final List<Color> colors;
  final List<double> ticks;
  final UuiColorScheme scheme;
  final TextStyle labelStyle;
  final String Function(double) format;
  final int? hoverIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final n = axes.length;
    if (n < 3) return;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 * 0.8;
    final max = ticks.last;
    Offset point(int i, double r) {
      final a = -math.pi / 2 + i * math.pi * 2 / n;
      return center + Offset(math.cos(a), math.sin(a)) * r;
    }

    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = scheme.utility.shade(UuiColor.gray, 100);
    for (final t in ticks.skip(1)) {
      final r = t / max * radius;
      canvas.drawPath(
        Path()..addPolygon([for (var i = 0; i < n; i++) point(i, r)], true),
        grid,
      );
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, point(i, radius), grid);
    }

    // Axis labels outside the vertices.
    for (var i = 0; i < n; i++) {
      final tp = _text(axes[i], labelStyle);
      final p = point(i, radius + 14);
      final a = -math.pi / 2 + i * math.pi * 2 / n;
      final dx = math.cos(a);
      final x = dx.abs() < 0.2
          ? p.dx - tp.width / 2
          : (dx > 0 ? p.dx : p.dx - tp.width);
      tp.paint(canvas, Offset(x, p.dy - tp.height / 2));
    }

    if (hoverIndex != null) {
      canvas.drawLine(
        center,
        point(hoverIndex!, radius),
        Paint()
          ..color = scheme.utility.shade(UuiColor.brand, 600)
          ..strokeWidth = 2,
      );
    }

    for (final (s, data) in series.indexed) {
      final pts = [
        for (var i = 0; i < n; i++)
          point(
            i,
            (i < data.values.length ? data.values[i] : 0) / max * radius,
          ),
      ];
      final path = Path()..addPolygon(pts, true);
      canvas.drawPath(path, Paint()..color = colors[s].withValues(alpha: 0.2));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..color = colors[s],
      );
      if (hoverIndex != null) {
        final p = pts[hoverIndex!];
        canvas.drawCircle(p, 4, Paint()..color = scheme.bgPrimary);
        canvas.drawCircle(
          p,
          4,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = scheme.utility.shade(UuiColor.brand, 600),
        );
      }
    }

    // Value ticks as pills along the top axis.
    for (final t in ticks) {
      final tp = _text(format(t), labelStyle);
      final p = center - Offset(0, t / max * radius);
      final pill = RRect.fromRectAndRadius(
        Rect.fromCenter(center: p, width: tp.width + 16, height: tp.height + 8),
        const Radius.circular(11),
      );
      canvas.drawRRect(
        pill,
        Paint()..color = scheme.utility.shade(UuiColor.gray, 50),
      );
      canvas.drawRRect(
        pill,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = scheme.borderSecondaryAlt,
      );
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.hoverIndex != hoverIndex ||
      old.series != series ||
      old.axes != axes ||
      old.scheme != scheme ||
      !_listEquals(old.ticks, ticks);
}
