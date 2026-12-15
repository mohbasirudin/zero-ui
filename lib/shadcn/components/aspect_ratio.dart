import 'package:flutter/widgets.dart';

/// Displays [child] within a desired aspect [ratio] (`width / height`),
/// matching the shadcn/ui `AspectRatio` component.
///
/// Supports optional rounded clipping, background color, decoration, and
/// width constraints while preserving full RTL compatibility via
/// [BorderRadiusGeometry].
class ShadAspectRatio extends StatelessWidget {
  const ShadAspectRatio({
    super.key,
    required this.ratio,
    required this.child,
    this.borderRadius,
    this.backgroundColor,
    this.decoration,
    this.clipBehavior = Clip.antiAlias,
    this.width,
    this.maxWidth,
    this.semanticLabel,
  }) : assert(ratio > 0, 'ratio must be greater than zero');

  /// The aspect ratio expressed as `width / height` (e.g., `16 / 9`, `1 / 1`,
  /// `9 / 16`).
  final double ratio;

  /// The widget to size and display within the aspect ratio bounds.
  final Widget child;

  /// Optional corner radius applied to the container and clip region.
  final BorderRadiusGeometry? borderRadius;

  /// Optional background color displayed behind [child] (e.g., muted surface).
  final Color? backgroundColor;

  /// Optional full [BoxDecoration]. When provided, [backgroundColor] and
  /// [borderRadius] are merged only when omitted from [decoration].
  final BoxDecoration? decoration;

  /// Clip behavior applied when [borderRadius] or [decoration] defines corners.
  final Clip clipBehavior;

  /// Optional explicit width constraint for the aspect ratio container.
  final double? width;

  /// Optional maximum width constraint (equivalent to Tailwind `max-w-*`).
  final double? maxWidth;

  /// Optional semantic label for accessibility tools.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? decoration?.borderRadius;

    Widget content = child;

    if (effectiveRadius != null && clipBehavior != Clip.none) {
      content = ClipRRect(
        borderRadius: effectiveRadius,
        clipBehavior: clipBehavior,
        child: content,
      );
    }

    final BoxDecoration? effectiveDecoration = decoration != null
        ? decoration!.copyWith(
            color: decoration!.color ?? backgroundColor,
            borderRadius: decoration!.borderRadius ?? borderRadius,
          )
        : (backgroundColor != null || borderRadius != null)
            ? BoxDecoration(
                color: backgroundColor,
                borderRadius: borderRadius,
              )
            : null;

    if (effectiveDecoration != null) {
      content = DecoratedBox(
        decoration: effectiveDecoration,
        child: content,
      );
    }

    Widget result = AspectRatio(
      aspectRatio: ratio,
      child: content,
    );

    if (width != null) {
      result = SizedBox(width: width, child: result);
    } else if (maxWidth != null) {
      result = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth!),
        child: result,
      );
    }

    if (semanticLabel != null) {
      result = Semantics(
        label: semanticLabel,
        child: result,
      );
    }

    return result;
  }
}
