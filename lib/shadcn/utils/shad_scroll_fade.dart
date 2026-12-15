import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Scroll axis for [ShadScrollFade].
enum ShadScrollFadeAxis { vertical, horizontal }

/// Scroll-aware edge fade mask matching shadcn/ui `scroll-fade`.
///
/// Fades the start and/or end edges of a scrollable child only when content
/// actually overflows in that direction, easing in/out over [revealDistance]
/// and automatically mirroring start/end in RTL layouts for horizontal axes.
class ShadScrollFade extends StatefulWidget {
  const ShadScrollFade({
    super.key,
    required this.child,
    this.axis = ShadScrollFadeAxis.vertical,
    this.enabled = true,
    this.fadeStart = true,
    this.fadeEnd = true,
    this.fadeSize,
    this.startFadeSize,
    this.endFadeSize,
    this.revealDistance = 96.0,
  });

  final Widget child;
  final ShadScrollFadeAxis axis;
  final bool enabled;
  final bool fadeStart;
  final bool fadeEnd;

  /// Explicit fade depth in logical pixels. When null, defaults to
  /// `min(12% of container extent, 40.0)`.
  final double? fadeSize;
  final double? startFadeSize;
  final double? endFadeSize;
  final double revealDistance;

  @override
  State<ShadScrollFade> createState() => _ShadScrollFadeState();
}

class _ShadScrollFadeState extends State<ShadScrollFade> {
  double _startOpacity = 0.0;
  double _endOpacity = 0.0;

  void _updateFromMetrics(ScrollMetrics metrics) {
    final matchesAxis =
        (widget.axis == ShadScrollFadeAxis.vertical &&
            metrics.axis == Axis.vertical) ||
        (widget.axis == ShadScrollFadeAxis.horizontal &&
            metrics.axis == Axis.horizontal);
    if (!matchesAxis) return;

    final maxExtent = metrics.maxScrollExtent;
    final reveal = widget.revealDistance <= 0 ? 1.0 : widget.revealDistance;
    final nextStart = maxExtent <= 0
        ? 0.0
        : (metrics.extentBefore / reveal).clamp(0.0, 1.0);
    final nextEnd = maxExtent <= 0
        ? 0.0
        : (metrics.extentAfter / reveal).clamp(0.0, 1.0);

    if ((nextStart - _startOpacity).abs() > 0.01 ||
        (nextEnd - _endOpacity).abs() > 0.01) {
      setState(() {
        _startOpacity = nextStart;
        _endOpacity = nextEnd;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || (!widget.fadeStart && !widget.fadeEnd)) {
      return widget.child;
    }

    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final startFactor = widget.fadeStart ? _startOpacity : 0.0;
    final endFactor = widget.fadeEnd ? _endOpacity : 0.0;

    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        _updateFromMetrics(notification.metrics);
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          _updateFromMetrics(notification.metrics);
          return false;
        },
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) {
            final extent = widget.axis == ShadScrollFadeAxis.vertical
                ? bounds.height
                : bounds.width;
            if (extent <= 0) {
              return const LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
              ).createShader(bounds);
            }

            final defaultSize = math.min(extent * 0.12, 40.0);
            final sPx =
                (widget.startFadeSize ?? widget.fadeSize ?? defaultSize) *
                    startFactor;
            final ePx =
                (widget.endFadeSize ?? widget.fadeSize ?? defaultSize) *
                    endFactor;
            final sStop = (sPx / extent).clamp(0.0, 0.45);
            final eStop = (1.0 - (ePx / extent)).clamp(0.55, 1.0);

            final begin = widget.axis == ShadScrollFadeAxis.vertical
                ? Alignment.topCenter
                : (isRtl ? Alignment.centerRight : Alignment.centerLeft);
            final end = widget.axis == ShadScrollFadeAxis.vertical
                ? Alignment.bottomCenter
                : (isRtl ? Alignment.centerLeft : Alignment.centerRight);

            return LinearGradient(
              begin: begin,
              end: end,
              colors: [
                startFactor > 0.01
                    ? const Color(0x00000000)
                    : const Color(0xFFFFFFFF),
                const Color(0xFFFFFFFF),
                const Color(0xFFFFFFFF),
                endFactor > 0.01
                    ? const Color(0x00000000)
                    : const Color(0xFFFFFFFF),
              ],
              stops: [0.0, sStop, eStop, 1.0],
            ).createShader(bounds);
          },
          child: widget.child,
        ),
      ),
    );
  }
}
