import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';

/// Where a [UuiProgressBar] shows its value.
enum UuiProgressLabelPosition {
  none,
  right,
  bottom,
  topFloating,
  bottomFloating,
}

/// Formats a progress value; receives the raw value and its percentage.
typedef UuiProgressFormatter = String Function(double value, double percent);

double _percent(double value, double min, double max) =>
    max == min ? 0 : ((value - min) * 100 / (max - min)).clamp(0.0, 100.0);

/// Untitled UI `ProgressBar`: an 8px track with an optional value label.
class UuiProgressBar extends StatelessWidget {
  const UuiProgressBar({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.labelPosition = UuiProgressLabelPosition.none,
    this.valueFormatter,
    this.color,
    this.trackColor,
  });

  final double value;
  final double min;
  final double max;
  final UuiProgressLabelPosition labelPosition;
  final UuiProgressFormatter? valueFormatter;

  /// Fill color; defaults to `fg-brand-primary`.
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final p = _percent(value, min, max);
    final label = valueFormatter?.call(value, p) ?? '${p.round()}%';
    const tabular = [FontFeature.tabularFigures()];

    final bar = Semantics(
      value: label,
      child: Container(
        height: 8,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: trackColor ?? c.bgQuaternary,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 75),
            widthFactor: p / 100,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color ?? c.fgBrandPrimary,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
      ),
    );

    final text = Text(
      label,
      style: t.sm.medium
          .withColor(c.textSecondary)
          .copyWith(fontFeatures: tabular),
    );

    Widget floating(bool top) => LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final bubble = FractionalTranslation(
          translation: Offset(-0.5, top ? -1 : 1),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: c.bgPrimaryAlt,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: c.borderSecondaryAlt),
              boxShadow: UuiShadows.lg,
            ),
            child: Text(
              label,
              style: t.xs.semibold
                  .withColor(c.textSecondary)
                  .copyWith(fontFeatures: tabular),
            ),
          ),
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            bar,
            Positioned(
              left: w * p / 100,
              top: top ? -8 : null,
              bottom: top ? null : -8,
              child: bubble,
            ),
          ],
        );
      },
    );

    return switch (labelPosition) {
      UuiProgressLabelPosition.none => bar,
      UuiProgressLabelPosition.right => Row(
        spacing: 12,
        children: [
          Expanded(child: bar),
          text,
        ],
      ),
      UuiProgressLabelPosition.bottom => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 8,
        children: [bar, text],
      ),
      UuiProgressLabelPosition.topFloating => floating(true),
      UuiProgressLabelPosition.bottomFloating => floating(false),
    };
  }
}

/// Progress circle sizes (radius / stroke): 29/6, 72/16, 90/20, 108/24,
/// 126/28.
enum UuiProgressCircleSize { xxs, xs, sm, md, lg }

class _CircleSpec {
  const _CircleSpec(this.stroke, this.radius, this.bottomInset);

  final double stroke;
  final double radius;

  /// Text offset from the bottom of a half circle.
  final double bottomInset;

  static _CircleSpec of(UuiProgressCircleSize s) => switch (s) {
    UuiProgressCircleSize.xxs => const _CircleSpec(6, 29, 2),
    UuiProgressCircleSize.xs => const _CircleSpec(16, 72, 2),
    UuiProgressCircleSize.sm => const _CircleSpec(20, 90, 8),
    UuiProgressCircleSize.md => const _CircleSpec(24, 108, 4),
    UuiProgressCircleSize.lg => const _CircleSpec(28, 126, 0),
  };
}

(TextStyle, TextStyle) _circleText(
  UuiThemeData theme,
  UuiProgressCircleSize size,
) {
  final c = theme.colors;
  final t = theme.typography;
  final value = switch (size) {
    UuiProgressCircleSize.xxs => t.sm,
    UuiProgressCircleSize.xs => t.displayXs,
    UuiProgressCircleSize.sm => t.displaySm,
    UuiProgressCircleSize.md => t.displayMd,
    UuiProgressCircleSize.lg => t.displayLg,
  }.semibold.withColor(c.textPrimary);
  final label = (size.index >= UuiProgressCircleSize.md.index ? t.sm : t.xs)
      .medium
      .withColor(c.textTertiary);
  return (value, label);
}

/// Untitled UI `ProgressBarCircle`: a full ring with the value (and
/// optional label) in the middle.
class UuiProgressCircle extends StatelessWidget {
  const UuiProgressCircle({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.size = UuiProgressCircleSize.sm,
    this.label,
    this.valueFormatter,
    this.color,
  });

  final double value;
  final double min;
  final double max;
  final UuiProgressCircleSize size;
  final String? label;
  final UuiProgressFormatter? valueFormatter;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final spec = _CircleSpec.of(size);
    final p = _percent(value, min, max).roundToDouble();
    final text = valueFormatter?.call(value, p) ?? '${p.round()}%';
    final (valueStyle, labelStyle) = _circleText(theme, size);
    final d = 2 * (spec.radius + spec.stroke / 2);
    final inside = label != null && size != UuiProgressCircleSize.xxs;
    return Semantics(
      value: text,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          SizedBox.square(
            dimension: d,
            child: CustomPaint(
              painter: _RingPainter(
                fraction: p / 100,
                stroke: spec.stroke,
                radius: spec.radius,
                track: c.bgQuaternary,
                color: color ?? c.fgBrandPrimary,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (inside) Text(label!, style: labelStyle),
                    Text(text, style: valueStyle),
                  ],
                ),
              ),
            ),
          ),
          if (label != null && !inside) Text(label!, style: labelStyle),
        ],
      ),
    );
  }
}

/// Untitled UI `ProgressBarHalfCircle`: a semicircular gauge filling from
/// left to right.
class UuiProgressHalfCircle extends StatelessWidget {
  const UuiProgressHalfCircle({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.size = UuiProgressCircleSize.sm,
    this.label,
    this.valueFormatter,
    this.color,
  });

  final double value;
  final double min;
  final double max;
  final UuiProgressCircleSize size;
  final String? label;
  final UuiProgressFormatter? valueFormatter;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final spec = _CircleSpec.of(size);
    final p = _percent(value, min, max).roundToDouble();
    final text = valueFormatter?.call(value, p) ?? '${p.round()}%';
    final (valueStyle, labelStyle) = _circleText(theme, size);
    final w = 2 * (spec.radius + spec.stroke / 2);
    final h = spec.radius + spec.stroke;
    final inside = label != null && size != UuiProgressCircleSize.xxs;
    return Semantics(
      value: text,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          SizedBox(
            width: w,
            height: h,
            child: CustomPaint(
              painter: _HalfRingPainter(
                fraction: p / 100,
                stroke: spec.stroke,
                radius: spec.radius,
                track: c.bgQuaternary,
                color: color ?? c.fgBrandPrimary,
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: spec.bottomInset),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (inside) Text(label!, style: labelStyle),
                      Text(text, style: valueStyle),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (label != null && !inside) Text(label!, style: labelStyle),
        ],
      ),
    );
  }
}

/// Untitled UI `CircleProgressBar`: a compact 64px ring with the percentage
/// in the middle.
class UuiSimpleProgressCircle extends StatelessWidget {
  const UuiSimpleProgressCircle({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
  });

  final double value;
  final double min;
  final double max;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final p = _percent(value, min, max);
    // viewBox 60, r 26, stroke 6 → scaled to 64px.
    const scale = 64 / 60;
    return Semantics(
      value: '${p.round()}%',
      child: SizedBox.square(
        dimension: 64,
        child: CustomPaint(
          painter: _RingPainter(
            fraction: p / 100,
            stroke: 6 * scale,
            radius: 26 * scale,
            track: c.bgQuaternary,
            color: c.fgBrandPrimary,
            roundTrack: false,
          ),
          child: Center(
            child: Text(
              '${p.round()}%',
              style: theme.typography.sm.medium.withColor(c.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.stroke,
    required this.radius,
    required this.track,
    required this.color,
    this.roundTrack = true,
  });

  final double fraction;
  final double stroke;
  final double radius;
  final Color track;
  final Color color;
  final bool roundTrack;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, paint..color = track);
    if (fraction > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * fraction.clamp(0, 1),
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction ||
      old.stroke != stroke ||
      old.radius != radius ||
      old.track != track ||
      old.color != color;
}

class _HalfRingPainter extends CustomPainter {
  _HalfRingPainter({
    required this.fraction,
    required this.stroke,
    required this.radius,
    required this.track,
    required this.color,
  });

  final double fraction;
  final double stroke;
  final double radius;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, radius + stroke / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, paint..color = track);
    if (fraction > 0) {
      canvas.drawArc(
        rect,
        math.pi,
        math.pi * fraction.clamp(0, 1),
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_HalfRingPainter old) =>
      old.fraction != fraction ||
      old.stroke != stroke ||
      old.radius != radius ||
      old.track != track ||
      old.color != color;
}
