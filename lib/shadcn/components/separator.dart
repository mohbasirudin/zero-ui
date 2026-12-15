import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Orientation for [ShadSeparator].
enum ShadSeparatorOrientation {
  horizontal,
  vertical,
}

/// Visually or semantically separates content along a horizontal or vertical
/// axis, matching the shadcn/ui `Separator` component.
///
/// Safe inside both bounded containers (`Column`, `SizedBox`) and intrinsic
/// layout widgets (`IntrinsicHeight`, `IntrinsicWidth`).
class ShadSeparator extends StatelessWidget {
  const ShadSeparator({
    super.key,
    this.orientation = ShadSeparatorOrientation.horizontal,
    this.decorative = true,
    this.thickness = 1.0,
    this.length,
    this.color,
    this.margin,
    this.semanticLabel,
  }) : assert(thickness > 0, 'thickness must be greater than zero');

  /// Convenience constructor for a horizontal separator.
  const ShadSeparator.horizontal({
    super.key,
    this.decorative = true,
    this.thickness = 1.0,
    this.length,
    this.color,
    this.margin,
    this.semanticLabel,
  })  : orientation = ShadSeparatorOrientation.horizontal,
        assert(thickness > 0, 'thickness must be greater than zero');

  /// Convenience constructor for a vertical separator.
  const ShadSeparator.vertical({
    super.key,
    this.decorative = true,
    this.thickness = 1.0,
    this.length,
    this.color,
    this.margin,
    this.semanticLabel,
  })  : orientation = ShadSeparatorOrientation.vertical,
        assert(thickness > 0, 'thickness must be greater than zero');

  /// Whether the separator runs horizontally or vertically.
  final ShadSeparatorOrientation orientation;

  /// When `true` (default), the separator is treated as purely visual and
  /// excluded from the accessibility tree. When `false`, it is exposed to
  /// assistive technologies as a semantic separator.
  final bool decorative;

  /// Line thickness in logical pixels (defaults to `1.0`).
  final double thickness;

  /// Optional explicit length along the separator's primary axis. When omitted,
  /// stretches to fill bounded constraints or falls back to `16.0` when
  /// unbounded.
  final double? length;

  /// Line color. Defaults to [ShadThemeData.colors]`border`.
  final Color? color;

  /// Optional outer spacing around the separator.
  final EdgeInsetsGeometry? margin;

  /// Optional semantic label used when [decorative] is `false`.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveColor = color ?? theme.colors.border;

    Widget separator = _ShadSeparatorRenderWidget(
      orientation: orientation,
      thickness: thickness,
      length: length,
      color: effectiveColor,
    );

    if (margin != null) {
      separator = Padding(padding: margin!, child: separator);
    }

    if (decorative) {
      return ExcludeSemantics(child: separator);
    }

    return Semantics(
      container: true,
      label: semanticLabel ?? 'Separator',
      child: separator,
    );
  }
}

class _ShadSeparatorRenderWidget extends LeafRenderObjectWidget {
  const _ShadSeparatorRenderWidget({
    required this.orientation,
    required this.thickness,
    required this.length,
    required this.color,
  });

  final ShadSeparatorOrientation orientation;
  final double thickness;
  final double? length;
  final Color color;

  @override
  _RenderShadSeparator createRenderObject(BuildContext context) {
    return _RenderShadSeparator(
      orientation,
      thickness,
      length,
      color,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShadSeparator renderObject,
  ) {
    renderObject
      ..orientation = orientation
      ..thickness = thickness
      ..length = length
      ..color = color;
  }
}

class _RenderShadSeparator extends RenderBox {
  _RenderShadSeparator(
    this._orientation,
    this._thickness,
    this._length,
    this._color,
  );

  static const double _unboundedFallbackLength = 16.0;

  ShadSeparatorOrientation _orientation;
  ShadSeparatorOrientation get orientation => _orientation;
  set orientation(ShadSeparatorOrientation value) {
    if (_orientation == value) return;
    _orientation = value;
    markNeedsLayout();
  }

  double _thickness;
  double get thickness => _thickness;
  set thickness(double value) {
    if (_thickness == value) return;
    _thickness = value;
    markNeedsLayout();
  }

  double? _length;
  double? get length => _length;
  set length(double? value) {
    if (_length == value) return;
    _length = value;
    markNeedsLayout();
  }

  Color _color;
  Color get color => _color;
  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    return _orientation == ShadSeparatorOrientation.horizontal
        ? (_length ?? 0.0)
        : _thickness;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return _orientation == ShadSeparatorOrientation.horizontal
        ? (_length ?? 0.0)
        : _thickness;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    return _orientation == ShadSeparatorOrientation.horizontal
        ? _thickness
        : (_length ?? 0.0);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    return _orientation == ShadSeparatorOrientation.horizontal
        ? _thickness
        : (_length ?? 0.0);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    if (_orientation == ShadSeparatorOrientation.horizontal) {
      final width = _length != null
          ? constraints.constrainWidth(_length!)
          : constraints.hasBoundedWidth
              ? constraints.maxWidth
              : constraints.constrainWidth(_unboundedFallbackLength);
      final height = constraints.constrainHeight(_thickness);
      return Size(width, height);
    } else {
      final width = constraints.constrainWidth(_thickness);
      final height = _length != null
          ? constraints.constrainHeight(_length!)
          : constraints.hasBoundedHeight
              ? constraints.maxHeight
              : constraints.constrainHeight(_unboundedFallbackLength);
      return Size(width, height);
    }
  }

  @override
  void performLayout() {
    size = computeDryLayout(constraints);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    final paint = Paint()..color = _color;
    context.canvas.drawRect(offset & size, paint);
  }
}
