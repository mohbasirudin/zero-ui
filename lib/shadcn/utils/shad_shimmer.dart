import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Sweeping highlight shimmer utility matching shadcn/ui `shimmer`.
///
/// Respects reduced motion ([MediaQuery.disableAnimationsOf]) and reading
/// direction ([Directionality.of]).
class ShadShimmer extends StatefulWidget {
  const ShadShimmer({
    super.key,
    required this.child,
    this.enabled = true,
    this.duration = const Duration(milliseconds: 2000),
    this.spread = 0.3,
    this.angle = 20.0,
    this.reverse = false,
    this.once = false,
    this.color,
  });

  final Widget child;
  final bool enabled;
  final Duration duration;

  /// Relative width of the highlight band (0.05..0.8).
  final double spread;

  /// Tilt angle of the highlight band in degrees.
  final double angle;

  /// Flips the sweep direction.
  final bool reverse;

  /// Plays one sweep instead of looping infinitely.
  final bool once;

  /// Optional explicit highlight color. Defaults to a contrast-aware tint.
  final Color? color;

  @override
  State<ShadShimmer> createState() => _ShadShimmerState();
}

class _ShadShimmerState extends State<ShadShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _syncAnimation();
  }

  @override
  void didUpdateWidget(ShadShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.once != widget.once ||
        oldWidget.reverse != widget.reverse) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (!widget.enabled) {
      _controller.stop();
      return;
    }
    if (widget.once) {
      _controller.forward(from: 0.0);
    } else {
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
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.enabled || disableAnimations) {
      return widget.child;
    }

    final theme = ShadTheme.of(context);
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final effectiveReverse = isRtl ? !widget.reverse : widget.reverse;
    final highlight =
        widget.color ??
        (theme.brightness == Brightness.dark
            ? const Color(0xE6FFFFFF)
            : theme.colors.foreground.withValues(alpha: 0.95));
    final baseColor = theme.colors.mutedForeground;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final rawT = _controller.value;
        final t = effectiveReverse ? 1.0 - rawT : rawT;
        final band = widget.spread.clamp(0.05, 0.8);
        final center = -band + t * (1.0 + 2 * band);
        final radians = widget.angle * math.pi / 180.0;

        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-math.cos(radians), -math.sin(radians)),
              end: Alignment(math.cos(radians), math.sin(radians)),
              colors: [
                baseColor.withValues(alpha: 0.0),
                highlight.withValues(alpha: 0.75),
                baseColor.withValues(alpha: 0.0),
              ],
              stops: [
                (center - band / 2).clamp(0.0, 1.0),
                center.clamp(0.0, 1.0),
                (center + band / 2).clamp(0.0, 1.0),
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}
