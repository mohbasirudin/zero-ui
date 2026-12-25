import 'package:flutter/widgets.dart';

/// Paints Untitled UI's keyboard focus outline
/// (`focus-visible:outline-2 focus-visible:outline-offset-2`) around [child]
/// without affecting layout.
class UuiFocusOutline extends StatelessWidget {
  const UuiFocusOutline({
    super.key,
    required this.visible,
    required this.borderRadius,
    required this.color,
    required this.child,
    this.width = 2.0,
    this.offset = 2.0,
  });

  final bool visible;
  final BorderRadius borderRadius;
  final Color color;
  final double width;

  /// Gap between the widget edge and the outline (`outline-offset`).
  final double offset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: visible
          ? _OutlinePainter(borderRadius, color, width, offset)
          : null,
      child: child,
    );
  }
}

class _OutlinePainter extends CustomPainter {
  _OutlinePainter(this.radius, this.color, this.width, this.offset);

  final BorderRadius radius;
  final Color color;
  final double width;
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    final inflate = offset + width / 2;
    final rrect = radius.toRRect(Offset.zero & size).inflate(inflate);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.radius != radius ||
      old.color != color ||
      old.width != width ||
      old.offset != offset;
}

/// Paints Untitled UI surface details that CSS draws with inset shadows and
/// pseudo elements, which Flutter's [BoxShadow] cannot express:
///
/// * `shadow-skeuomorphic`: a 1px inset ring of 18% black and a 2px inset
///   bottom band of 5% black.
/// * `ring-1 ring-inset ring-*`: an inner 1px ring of [ringColor], drawn on
///   top of the skeuomorphic ring (as in CSS).
/// * The primary button's `before:border-white/12 before:mask-b-from-0%`
///   inner highlight that fades out towards the bottom.
class UuiSurfacePainter extends CustomPainter {
  const UuiSurfacePainter({
    required this.borderRadius,
    this.skeuomorphic = false,
    this.ringColor,
    this.ringWidth = 1.0,
    this.highlight = false,
  });

  final BorderRadius borderRadius;
  final bool skeuomorphic;
  final Color? ringColor;
  final double ringWidth;
  final bool highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = borderRadius.toRRect(Offset.zero & size);
    canvas.save();
    canvas.clipRRect(rrect);
    if (skeuomorphic) {
      // Bottom inset band: `0 -2px 0 0 rgba(0,0,0,0.05) inset`.
      final band = Path()
        ..addRRect(rrect)
        ..addRRect(rrect.shift(const Offset(0, -2)))
        ..fillType = PathFillType.evenOdd;
      canvas.drawPath(band, Paint()..color = const Color(0x0D000000));
      canvas.drawRRect(
        rrect.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0x2E000000),
      );
    }
    if (highlight) {
      final inner = rrect.deflate(1.5);
      canvas.drawRRect(
        inner,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x1FFFFFFF), Color(0x00FFFFFF)],
          ).createShader(Offset.zero & size),
      );
    }
    final ring = ringColor;
    if (ring != null && ring.a > 0) {
      canvas.drawRRect(
        rrect.deflate(ringWidth / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ringWidth
          ..color = ring,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(UuiSurfacePainter old) =>
      old.borderRadius != borderRadius ||
      old.skeuomorphic != skeuomorphic ||
      old.ringColor != ringColor ||
      old.ringWidth != ringWidth ||
      old.highlight != highlight;
}

/// Spinning loading arc used by buttons (`viewBox 0 0 20 20`, `r=8`,
/// background circle at 30% opacity and a `12.5 50` dashed arc).
class UuiSpinnerIcon extends StatefulWidget {
  const UuiSpinnerIcon({
    super.key,
    this.size = 20.0,
    this.color,
    this.strokeWidth = 2.0,
  });

  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  State<UuiSpinnerIcon> createState() => _UuiSpinnerIconState();
}

class _UuiSpinnerIconState extends State<UuiSpinnerIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _SpinnerPainter(
            color,
            widget.strokeWidth,
            _controller.value,
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter(this.color, this.strokeWidth, this.t);

  final Color color;
  final double strokeWidth;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 20;
    final center = size.center(Offset.zero);
    final radius = 8 * scale;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * scale
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(
      center,
      radius,
      paint..color = color.withValues(alpha: color.a * 0.3),
    );
    // Dash of 12.5 on a 2π·8 ≈ 50.27 circumference.
    const sweep = 12.5 / 50.265 * 2 * 3.141592653589793;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.141592653589793 / 2 + t * 2 * 3.141592653589793,
      sweep,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) =>
      old.t != t || old.color != color || old.strokeWidth != strokeWidth;
}

/// Whether a focused widget should show its focus ring, mirroring CSS
/// `:focus-visible`: rings appear for keyboard focus but not for pointer or
/// touch interaction.
bool uuiFocusVisible(bool focused) =>
    focused &&
    FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
