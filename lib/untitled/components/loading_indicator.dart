import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';

/// Loading indicator styles.
enum UuiLoadingIndicatorType { lineSimple, lineSpinner, dotCircle }

/// Loading indicator sizes: 32, 48, 56, and 64px.
enum UuiLoadingIndicatorSize { sm, md, lg, xl }

/// Untitled UI `LoadingIndicator`: a spinning indicator with an optional
/// label below. Stops spinning when the platform requests reduced motion.
class UuiLoadingIndicator extends StatefulWidget {
  const UuiLoadingIndicator({
    super.key,
    this.type = UuiLoadingIndicatorType.lineSimple,
    this.size = UuiLoadingIndicatorSize.sm,
    this.label,
  });

  final UuiLoadingIndicatorType type;
  final UuiLoadingIndicatorSize size;
  final String? label;

  @override
  State<UuiLoadingIndicator> createState() => _UuiLoadingIndicatorState();
}

class _UuiLoadingIndicatorState extends State<UuiLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final dim = switch (widget.size) {
      UuiLoadingIndicatorSize.sm => 32.0,
      UuiLoadingIndicatorSize.md => 48.0,
      UuiLoadingIndicatorSize.lg => 56.0,
      UuiLoadingIndicatorSize.xl => 64.0,
    };
    final large = widget.size.index >= UuiLoadingIndicatorSize.lg.index;
    final spinner = RotationTransition(
      turns: _c,
      child: CustomPaint(
        size: Size.square(dim),
        painter: _LoadingPainter(widget.type, c.fgBrandPrimary, c.bgTertiary),
      ),
    );
    return Semantics(
      label: widget.label ?? 'Loading',
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: widget.size == UuiLoadingIndicatorSize.xl ? 20 : 16,
        children: [
          spinner,
          if (widget.label != null)
            Text(
              widget.label!,
              textAlign: TextAlign.center,
              style: (large ? theme.typography.lg : theme.typography.sm).medium
                  .withColor(c.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _LoadingPainter extends CustomPainter {
  _LoadingPainter(this.type, this.color, this.track);

  final UuiLoadingIndicatorType type;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case UuiLoadingIndicatorType.lineSimple:
      case UuiLoadingIndicatorType.lineSpinner:
        // viewBox 32, r 14, stroke 4, dasharray 100 on a ~88 circumference.
        final s = size.width / 32;
        final center = size.center(Offset.zero);
        final r = 14 * s;
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 * s
          ..strokeCap = StrokeCap.round;
        const circumference = 2 * math.pi * 14;
        final simple = type == UuiLoadingIndicatorType.lineSimple;
        if (simple) canvas.drawCircle(center, r, paint..color = track);
        // `strokeDasharray=100` shifted by `strokeDashoffset` (75 or 40)
        // leaves a visible dash of 100 - offset path units.
        final dash = math.min(100.0 - (simple ? 75 : 40), circumference);
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: r),
          0,
          2 * math.pi * dash / circumference,
          false,
          paint..color = color,
        );
      case UuiLoadingIndicatorType.dotCircle:
        // Two dotted half arcs (viewBox 36, r 16): a top half fading from
        // full to 50% and a bottom half fading from 0% to 48%.
        final s = size.width / 36;
        final center = size.center(Offset.zero);
        final r = 16 * s;
        const dots = 6;
        for (var half = 0; half < 2; half++) {
          for (var i = 0; i <= dots; i++) {
            final f = i / dots;
            final top = half == 0;
            // Top: from 0° (right) counter-clockwise to 180°.
            final angle = top ? -math.pi * f : math.pi - math.pi * (1 - f);
            final alpha = top ? 1 - 0.5 * f : 0.48 * (1 - f);
            final p = center + Offset(math.cos(angle), math.sin(angle)) * r;
            canvas.drawCircle(
              p,
              2 * s,
              Paint()..color = color.withValues(alpha: color.a * alpha),
            );
          }
        }
    }
  }

  @override
  bool shouldRepaint(_LoadingPainter old) =>
      old.type != type || old.color != color || old.track != track;
}
