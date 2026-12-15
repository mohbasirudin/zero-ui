import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Rotating loading indicator matching shadcn/ui `Spinner`.
///
/// Automatically respects reduced motion via [MediaQuery.maybeDisableAnimationsOf].
class ShadSpinner extends StatefulWidget {
  const ShadSpinner({
    super.key,
    this.size = 16.0,
    this.color,
    this.strokeWidth = 2.0,
    this.semanticLabel = 'Loading',
    this.duration = const Duration(milliseconds: 1000),
    this.animate = true,
    this.child,
  });

  final double size;
  final Color? color;
  final double strokeWidth;

  /// Accessibility label announced as a live status region (`role="status"`).
  final String? semanticLabel;

  final Duration duration;
  final bool animate;

  /// Optional custom icon widget to rotate instead of the default loader arc.
  final Widget? child;

  @override
  State<ShadSpinner> createState() => _ShadSpinnerState();
}

class _ShadSpinnerState extends State<ShadSpinner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _disableAnimations = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _syncAnimation();
  }

  @override
  void didUpdateWidget(ShadSpinner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (!widget.animate || _disableAnimations) {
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
    final theme = ShadTheme.of(context);
    final effectiveColor = widget.color ??
        DefaultTextStyle.of(context).style.color ??
        theme.colors.foreground;

    Widget indicator = SizedBox(
      width: widget.size,
      height: widget.size,
      child: widget.child != null
          ? IconTheme(
              data: IconThemeData(size: widget.size, color: effectiveColor),
              child: widget.child!,
            )
          : CustomPaint(
              painter: _ShadSpinnerPainter(
                color: effectiveColor,
                strokeWidth: widget.strokeWidth,
              ),
            ),
    );

    if (widget.animate && !_disableAnimations) {
      indicator = RotationTransition(
        turns: _controller,
        child: indicator,
      );
    }

    if (widget.semanticLabel != null) {
      return Semantics(
        label: widget.semanticLabel,
        liveRegion: true,
        excludeSemantics: true,
        child: indicator,
      );
    }

    return ExcludeSemantics(child: indicator);
  }
}

class _ShadSpinnerPainter extends CustomPainter {
  const _ShadSpinnerPainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final effectiveStroke = strokeWidth.clamp(0.5, size.shortestSide / 2);
    final inset = effectiveStroke / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      (size.width - effectiveStroke).clamp(0.0, double.infinity),
      (size.height - effectiveStroke).clamp(0.0, double.infinity),
    );

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = effectiveStroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, math.pi * 1.5, false, paint);
  }

  @override
  bool shouldRepaint(_ShadSpinnerPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}
