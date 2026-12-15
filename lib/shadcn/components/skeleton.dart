import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Pulsing placeholder box while content is loading, matching shadcn/ui `Skeleton`.
///
/// Automatically respects reduced motion via [MediaQuery.maybeDisableAnimationsOf].
class ShadSkeleton extends StatefulWidget {
  const ShadSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.color,
    this.animate = true,
    this.duration = const Duration(milliseconds: 1000),
    this.minOpacity = 0.5,
    this.child,
    this.semanticLabel,
  });

  final double? width;
  final double? height;
  final BorderRadiusGeometry? borderRadius;
  final BoxShape shape;
  final Color? color;

  /// Enables or disables the pulse animation.
  final bool animate;

  /// Half-cycle pulse duration (default 1s down + 1s up = 2s full cycle).
  final Duration duration;

  /// Lowest opacity reached during the pulse animation (`0.0..1.0`).
  final double minOpacity;

  final Widget? child;
  final String? semanticLabel;

  @override
  State<ShadSkeleton> createState() => _ShadSkeletonState();
}

class _ShadSkeletonState extends State<ShadSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  bool _disableAnimations = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacity = _buildOpacityAnimation();
  }

  Animation<double> _buildOpacityAnimation() {
    return Tween<double>(
      begin: 1.0,
      end: widget.minOpacity.clamp(0.0, 1.0),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextDisabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _disableAnimations = nextDisabled;
    _syncAnimation();
  }

  @override
  void didUpdateWidget(ShadSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.minOpacity != widget.minOpacity) {
      _opacity = _buildOpacityAnimation();
    }
    if (oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (!widget.animate || _disableAnimations) {
      _controller.stop();
      _controller.value = 0.0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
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
    final effectiveColor = widget.color ?? theme.colors.accent;
    final effectiveRadius = widget.shape == BoxShape.circle
        ? null
        : (widget.borderRadius ?? theme.radii.borderRadiusMd);

    Widget box = Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: effectiveColor,
        shape: widget.shape,
        borderRadius: effectiveRadius,
      ),
      child: widget.child,
    );

    if (widget.animate && !_disableAnimations) {
      box = FadeTransition(
        opacity: _opacity,
        child: box,
      );
    }

    if (widget.semanticLabel != null) {
      return Semantics(
        label: widget.semanticLabel,
        excludeSemantics: true,
        child: box,
      );
    }

    return ExcludeSemantics(child: box);
  }
}
