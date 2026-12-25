import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

class _ShadProgressScope extends InheritedWidget {
  const _ShadProgressScope({
    required this.value,
    required this.max,
    required this.indeterminate,
    required super.child,
  });

  final double? value;
  final double max;
  final bool indeterminate;

  double? get fraction {
    if (indeterminate || value == null) return null;
    return (value! / max).clamp(0.0, 1.0);
  }

  static _ShadProgressScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadProgressScope>();
  }

  @override
  bool updateShouldNotify(_ShadProgressScope oldWidget) {
    return value != oldWidget.value ||
        max != oldWidget.max ||
        indeterminate != oldWidget.indeterminate;
  }
}

/// Displays a horizontal completion progress indicator with smooth animated
/// fill, optional indeterminate mode, RTL-aware directionality, and composable
/// [ShadProgressLabel] and [ShadProgressValue] slots, matching the shadcn/ui
/// `Progress` component.
class ShadProgress extends StatelessWidget {
  const ShadProgress({
    super.key,
    this.value,
    this.max = 100.0,
    this.indeterminate = false,
    this.height = 8.0,
    this.backgroundColor,
    this.indicatorColor,
    this.borderRadius,
    this.label,
    this.valueLabel,
    this.child,
    this.children,
    this.gap = 6.0,
    this.duration,
    this.curve = Curves.easeInOut,
    this.semanticLabel,
    this.semanticValue,
  }) : assert(max > 0, 'max must be greater than zero.'),
       assert(height > 0, 'height must be greater than zero.'),
       assert(
         child == null || children == null,
         'Provide either child or children, not both.',
       );

  /// Current progress value in `0..max`. When `null` (or when [indeterminate]
  /// is `true`), renders a continuous indeterminate animation.
  final double? value;

  /// Maximum value representing 100% completion (defaults to `100.0`).
  final double max;

  /// Forces indeterminate animation even if [value] is non-null.
  final bool indeterminate;

  /// Track thickness in logical pixels (defaults to `8.0`, matching `h-2`).
  final double height;

  /// Track background color (defaults to `theme.colors.primary` at 20% alpha).
  final Color? backgroundColor;

  /// Filled indicator color (defaults to `theme.colors.primary`).
  final Color? indicatorColor;

  /// Corner radius for track and indicator (defaults to `borderRadiusFull`).
  final BorderRadiusGeometry? borderRadius;

  /// Optional shorthand label widget rendered at the header inline-start.
  final Widget? label;

  /// Optional shorthand value widget rendered at the header inline-end.
  final Widget? valueLabel;

  /// Optional custom header widget rendered above the progress track.
  final Widget? child;

  /// Optional header widgets (typically [ShadProgressLabel] and
  /// [ShadProgressValue]) arranged across the header row above the track.
  final List<Widget>? children;

  /// Vertical spacing between header content and the progress track.
  final double gap;

  /// Animation duration for determinate value transitions.
  final Duration? duration;

  /// Animation curve for determinate value transitions.
  final Curve curve;

  /// Accessible label announced by screen readers.
  final String? semanticLabel;

  /// Explicit semantic value override (defaults to percentage string).
  final String? semanticValue;

  bool get _isIndeterminate => indeterminate || value == null;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final textDirection = Directionality.of(context);
    final effectiveBg =
        backgroundColor ?? theme.colors.primary.withValues(alpha: 0.2);
    final effectiveIndicator = indicatorColor ?? theme.colors.primary;
    final effectiveRadius = (borderRadius ?? theme.radii.borderRadiusFull)
        .resolve(textDirection);

    final isIndeterminate = _isIndeterminate;
    final double? fraction = isIndeterminate
        ? null
        : (value! / max).clamp(0.0, 1.0);

    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final effectiveDuration = disableAnimations
        ? Duration.zero
        : (duration ?? theme.animationDuration);

    final Widget indicator = isIndeterminate
        ? _ShadIndeterminateBar(
            color: effectiveIndicator,
            borderRadius: effectiveRadius,
          )
        : AnimatedFractionallySizedBox(
            duration: effectiveDuration,
            curve: curve,
            alignment: AlignmentDirectional.centerStart,
            widthFactor: fraction!,
            heightFactor: 1.0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: effectiveIndicator,
                borderRadius: effectiveRadius,
              ),
            ),
          );

    final Widget track = ClipRRect(
      borderRadius: effectiveRadius,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: ColoredBox(color: effectiveBg, child: indicator),
      ),
    );

    Widget? header;
    if (child != null) {
      header = child;
    } else if (children != null && children!.isNotEmpty) {
      header = Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 8.0,
        // Loose flex lets long labels shrink instead of overflowing.
        children: [for (final c in children!) Flexible(child: c)],
      );
    } else if (label != null || valueLabel != null) {
      header = Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 8.0,
        children: [
          if (label != null)
            Flexible(child: label!)
          else
            const SizedBox.shrink(),
          ?valueLabel,
        ],
      );
    }

    final Widget body = header == null
        ? track
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: [header, track],
          );

    final computedSemanticValue =
        semanticValue ??
        (isIndeterminate ? null : '${(fraction! * 100).round()}%');

    return Semantics(
      container: true,
      label: semanticLabel,
      value: computedSemanticValue,
      child: _ShadProgressScope(
        value: value,
        max: max,
        indeterminate: isIndeterminate,
        child: body,
      ),
    );
  }
}

/// Descriptive label paired with [ShadProgress], matching shadcn/ui's
/// `ProgressLabel`.
class ShadProgressLabel extends StatelessWidget {
  const ShadProgressLabel({super.key, this.child, this.text, this.style})
    : assert(
        (child != null) != (text != null),
        'Provide either child or text, but not both.',
      );

  final Widget? child;
  final String? text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(theme.typography.label, color: theme.colors.foreground)
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      child: child ?? Text(text!),
    );
  }
}

/// Displays the formatted progress value inside [ShadProgress], matching
/// shadcn/ui's `ProgressValue`.
class ShadProgressValue extends StatelessWidget {
  const ShadProgressValue({
    super.key,
    this.builder,
    this.formatter,
    this.style,
  });

  /// Custom builder receiving `(context, value, max)` for complete control
  /// (e.g., localized numerals or custom markup).
  final Widget Function(BuildContext context, double? value, double max)?
  builder;

  /// Optional text formatter receiving `(value, max)`.
  final String Function(double? value, double max)? formatter;

  /// Optional text style override.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadProgressScope.maybeOf(context);
    final value = scope?.value;
    final max = scope?.max ?? 100.0;
    final indeterminate = scope?.indeterminate ?? (value == null);

    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.body.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    if (builder != null) {
      return DefaultTextStyle.merge(
        style: effectiveStyle,
        child: builder!(context, indeterminate ? null : value, max),
      );
    }

    final String display;
    if (formatter != null) {
      display = formatter!(indeterminate ? null : value, max);
    } else if (indeterminate || value == null) {
      display = '';
    } else {
      final percent = ((value / max).clamp(0.0, 1.0) * 100).round();
      display = '$percent%';
    }

    return Text(display, style: effectiveStyle);
  }
}

class _ShadIndeterminateBar extends StatefulWidget {
  const _ShadIndeterminateBar({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final BorderRadius borderRadius;

  @override
  State<_ShadIndeterminateBar> createState() => _ShadIndeterminateBarState();
}

class _ShadIndeterminateBarState extends State<_ShadIndeterminateBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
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
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: widget.borderRadius,
      ),
    );

    if (disableAnimations) {
      return FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 0.35,
        heightFactor: 1.0,
        child: bar,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      child: bar,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        // Slide smoothly from -1.0 (off-start) to +1.0 (off-end)
        final rawX = -1.6 + 3.2 * t;
        final alignX = isRtl ? -rawX : rawX;
        return FractionallySizedBox(
          alignment: Alignment(alignX, 0.0),
          widthFactor: 0.35,
          heightFactor: 1.0,
          child: child,
        );
      },
    );
  }
}
