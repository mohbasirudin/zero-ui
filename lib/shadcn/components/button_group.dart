import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_responsive_layout.dart';
import 'button.dart';
import 'input.dart';
import 'separator.dart';

/// Layout orientation for [ShadButtonGroup] and [ShadButtonGroupSeparator].
enum ShadButtonGroupOrientation { horizontal, vertical }

class _ShadButtonGroupDefaults extends InheritedWidget {
  const _ShadButtonGroupDefaults({
    required this.borderRadius,
    required super.child,
  });

  final BorderRadiusGeometry borderRadius;

  static _ShadButtonGroupDefaults? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadButtonGroupDefaults>();
  }

  @override
  bool updateShouldNotify(_ShadButtonGroupDefaults oldWidget) {
    return borderRadius != oldWidget.borderRadius;
  }
}

/// A container that groups related buttons, inputs, separators, and text
/// labels together with seamlessly merged corners and collapsed seams,
/// matching the shadcn/ui `ButtonGroup` component.
///
/// Supports [ShadButtonGroupOrientation.horizontal] and
/// [ShadButtonGroupOrientation.vertical] layouts, nested [ShadButtonGroup]
/// children with automatic [gap] spacing, [ShadButtonGroupScope] integration
/// for [ShadButton] and [ShadInput], and RTL-aware start/end corner merging.
class ShadButtonGroup extends StatelessWidget {
  const ShadButtonGroup({
    super.key,
    required this.children,
    this.orientation = ShadButtonGroupOrientation.horizontal,
    this.gap = 8.0,
    this.borderRadius,
    this.mainAxisSize = MainAxisSize.min,
    this.semanticLabel,
  }) : assert(gap >= 0, 'gap must be non-negative');

  /// Grouped items (buttons, inputs, [ShadButtonGroupSeparator],
  /// [ShadButtonGroupText], or nested [ShadButtonGroup]s).
  final List<Widget> children;

  /// Direction in which children are arranged.
  final ShadButtonGroupOrientation orientation;

  /// Spacing inserted between nested [ShadButtonGroup] siblings (defaults to
  /// `8.0`, matching shadcn `gap-2`).
  final double gap;

  /// Outer corner radius for the group (defaults to inherited parent group
  /// radius or `theme.radii.borderRadiusMd`).
  final BorderRadiusGeometry? borderRadius;

  /// Main axis size of the underlying [Row] or [Column].
  final MainAxisSize mainAxisSize;

  /// Accessible label for screen readers (`aria-label` on `role="group"`).
  final String? semanticLabel;

  bool get _isHorizontal =>
      orientation == ShadButtonGroupOrientation.horizontal;

  static bool _isBorderedChild(Widget widget) {
    if (widget is ShadButton) {
      return widget.variant == ShadButtonVariant.outline ||
          widget.borderColor != null;
    }
    if (widget is ShadInput) {
      return !widget.borderless;
    }
    if (widget is ShadButtonGroupText) {
      return true;
    }
    return false;
  }

  static Widget _unwrapChild(Widget widget) {
    if (widget is Flexible) return widget.child;
    return widget;
  }

  BorderRadiusGeometry _radiusForPosition({
    required BorderRadius resolvedBase,
    required TextDirection textDirection,
    required bool isFirst,
    required bool isLast,
  }) {
    if (isFirst && isLast) return resolvedBase;

    final isLtr = textDirection == TextDirection.ltr;
    final topStart = isLtr ? resolvedBase.topLeft : resolvedBase.topRight;
    final topEnd = isLtr ? resolvedBase.topRight : resolvedBase.topLeft;
    final bottomStart = isLtr
        ? resolvedBase.bottomLeft
        : resolvedBase.bottomRight;
    final bottomEnd = isLtr
        ? resolvedBase.bottomRight
        : resolvedBase.bottomLeft;

    if (_isHorizontal) {
      if (isFirst) {
        return BorderRadiusDirectional.only(
          topStart: topStart,
          bottomStart: bottomStart,
        );
      }
      if (isLast) {
        return BorderRadiusDirectional.only(
          topEnd: topEnd,
          bottomEnd: bottomEnd,
        );
      }
      return BorderRadius.zero;
    } else {
      if (isFirst) {
        return BorderRadiusDirectional.only(topStart: topStart, topEnd: topEnd);
      }
      if (isLast) {
        return BorderRadiusDirectional.only(
          bottomStart: bottomStart,
          bottomEnd: bottomEnd,
        );
      }
      return BorderRadius.zero;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final textDirection = Directionality.of(context);
    final inheritedDefaults = _ShadButtonGroupDefaults.maybeOf(context);
    final effectiveBaseRadius =
        borderRadius ??
        inheritedDefaults?.borderRadius ??
        theme.radii.borderRadiusMd;
    final resolvedBaseRadius = effectiveBaseRadius.resolve(textDirection);
    final axis = _isHorizontal ? Axis.horizontal : Axis.vertical;

    final builtChildren = <Widget>[];
    final count = children.length;

    for (var i = 0; i < count; i++) {
      final rawChild = children[i];

      if (rawChild is ShadButtonGroup) {
        if (i > 0) {
          builtChildren.add(
            _isHorizontal ? SizedBox(width: gap) : SizedBox(height: gap),
          );
        }
        builtChildren.add(rawChild);
        continue;
      }

      if (i > 0 && children[i - 1] is ShadButtonGroup) {
        builtChildren.add(
          _isHorizontal ? SizedBox(width: gap) : SizedBox(height: gap),
        );
      }

      final isFirstInRun = i == 0 || children[i - 1] is ShadButtonGroup;
      final isLastInRun = i == count - 1 || children[i + 1] is ShadButtonGroup;

      final slotRadius = _radiusForPosition(
        resolvedBase: resolvedBaseRadius,
        textDirection: textDirection,
        isFirst: isFirstInRun,
        isLast: isLastInRun,
      );

      final inner = _unwrapChild(rawChild);
      Widget scoped = ShadButtonGroupScope(
        borderRadius: slotRadius,
        orientation: axis,
        child: inner,
      );

      final prevInner = (!isFirstInRun) ? _unwrapChild(children[i - 1]) : null;
      final shouldOverlap =
          rawChild is! Flexible &&
          !isFirstInRun &&
          inner is! ShadButtonGroupSeparator &&
          prevInner != null &&
          prevInner is! ShadButtonGroupSeparator &&
          _isBorderedChild(inner) &&
          _isBorderedChild(prevInner);

      if (shouldOverlap) {
        scoped = _ShadBorderOverlap(
          axis: axis,
          overlap: 1.0,
          textDirection: textDirection,
          child: scoped,
        );
      }

      if (rawChild is Flexible) {
        builtChildren.add(
          Flexible(flex: rawChild.flex, fit: rawChild.fit, child: scoped),
        );
      } else {
        builtChildren.add(scoped);
      }
    }

    final hasFlexChild = builtChildren.any((c) => c is Flexible);
    Widget row = IntrinsicHeight(
      child: Row(
        mainAxisSize: mainAxisSize,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: builtChildren,
      ),
    );
    if (!hasFlexChild && mainAxisSize == MainAxisSize.min) {
      // Scrolls sideways instead of overflowing on narrow screens.
      row = ShadOverflowScroll(child: row);
    }

    final Widget flex = _isHorizontal
        ? row
        : IntrinsicWidth(
            child: Column(
              mainAxisSize: mainAxisSize,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: builtChildren,
            ),
          );

    return Semantics(
      container: true,
      label: semanticLabel,
      child: _ShadButtonGroupDefaults(
        borderRadius: effectiveBaseRadius,
        child: flex,
      ),
    );
  }
}

/// Visually divides controls within a [ShadButtonGroup], matching shadcn/ui's
/// `ButtonGroupSeparator`.
///
/// Defaults to perpendicular orientation relative to the enclosing
/// [ShadButtonGroup] (vertical inside a horizontal group, horizontal inside a
/// vertical group), or [ShadButtonGroupOrientation.vertical] when standalone.
class ShadButtonGroupSeparator extends StatelessWidget {
  const ShadButtonGroupSeparator({
    super.key,
    this.orientation,
    this.color,
    this.thickness = 1.0,
    this.length,
    this.margin,
  }) : assert(thickness > 0, 'thickness must be greater than zero');

  /// Optional explicit orientation override.
  final ShadButtonGroupOrientation? orientation;

  /// Separator color (defaults to `theme.colors.input`).
  final Color? color;

  /// Line thickness in logical pixels (defaults to `1.0`).
  final double thickness;

  /// Optional explicit length along the separator's primary axis.
  final double? length;

  /// Optional outer margin around the separator.
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final groupScope = ShadButtonGroupScope.maybeOf(context);

    final ShadSeparatorOrientation effectiveOrientation;
    if (orientation != null) {
      effectiveOrientation =
          orientation == ShadButtonGroupOrientation.horizontal
          ? ShadSeparatorOrientation.horizontal
          : ShadSeparatorOrientation.vertical;
    } else if (groupScope?.orientation == Axis.vertical) {
      effectiveOrientation = ShadSeparatorOrientation.horizontal;
    } else {
      effectiveOrientation = ShadSeparatorOrientation.vertical;
    }

    return ShadSeparator(
      orientation: effectiveOrientation,
      color: color ?? theme.colors.input,
      thickness: thickness,
      length: length,
      margin: margin,
      decorative: true,
    );
  }
}

/// Displays static text or label content styled seamlessly within a
/// [ShadButtonGroup], matching shadcn/ui's `ButtonGroupText`.
class ShadButtonGroupText extends StatelessWidget {
  const ShadButtonGroupText({
    super.key,
    this.child,
    this.text,
    this.leading,
    this.trailing,
    this.padding,
    this.height,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderRadius,
    this.textStyle,
    this.semanticLabel,
  }) : assert(
         (child != null) != (text != null),
         'Provide either child or text, but not both.',
       );

  /// Custom widget content (mutually exclusive with [text]).
  final Widget? child;

  /// Plain text content (mutually exclusive with [child]).
  final String? text;

  /// Optional widget rendered at inline-start before the content.
  final Widget? leading;

  /// Optional widget rendered at inline-end after the content.
  final Widget? trailing;

  /// Inner padding (defaults to `horizontal: 16.0`, matching `px-4`).
  final EdgeInsetsGeometry? padding;

  /// Optional explicit height (defaults to minimum height of `36.0`).
  final double? height;

  /// Background color override (defaults to `theme.colors.muted`).
  final Color? backgroundColor;

  /// Foreground text/icon color override (defaults to `theme.colors.foreground`).
  final Color? foregroundColor;

  /// Border color override (defaults to `theme.colors.input` in dark mode or
  /// `theme.colors.border` in light mode).
  final Color? borderColor;

  /// Corner radius override (defaults to [ShadButtonGroupScope.borderRadius]
  /// or `theme.radii.borderRadiusMd`).
  final BorderRadiusGeometry? borderRadius;

  /// Optional text style merged over `theme.typography.label`.
  final TextStyle? textStyle;

  /// Optional semantic label for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final groupScope = ShadButtonGroupScope.maybeOf(context);

    final fg = foregroundColor ?? c.foreground;
    final bg = backgroundColor ?? c.muted;
    final resolvedBorderColor = borderColor ?? (isDark ? c.input : c.border);
    final effectiveRadius =
        borderRadius ?? groupScope?.borderRadius ?? theme.radii.borderRadiusMd;
    final effectiveStyle = theme.typography
        .resolve(theme.typography.label, color: fg)
        .merge(textStyle);

    final items = <Widget>[?leading, child ?? Text(text!), ?trailing];

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 8.0,
      children: items,
    );

    final Widget box = Container(
      height: height,
      constraints: height == null
          ? const BoxConstraints(minHeight: 36.0)
          : null,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: effectiveRadius,
        border: Border.all(color: resolvedBorderColor, width: 1.0),
        boxShadow: theme.shadows.xs,
      ),
      child: DefaultTextStyle.merge(
        style: effectiveStyle,
        child: IconTheme(
          data: IconThemeData(color: fg, size: 16.0),
          // Shrink-wrap like CSS `inline-flex` instead of filling
          // the available width (Container.alignment would expand).
          child: Align(widthFactor: 1.0, heightFactor: 1.0, child: content),
        ),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(label: semanticLabel, child: box);
    }

    return box;
  }
}

/// Shifts a child by `-overlap` along its leading edge so adjacent 1px
/// bordered controls merge into a single crisp 1px seam while retaining
/// uniform borders with rounded corners.
class _ShadBorderOverlap extends SingleChildRenderObjectWidget {
  const _ShadBorderOverlap({
    required this.axis,
    required this.overlap,
    required this.textDirection,
    required super.child,
  });

  final Axis axis;
  final double overlap;
  final TextDirection textDirection;

  @override
  _RenderShadBorderOverlap createRenderObject(BuildContext context) {
    return _RenderShadBorderOverlap(axis, overlap, textDirection);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShadBorderOverlap renderObject,
  ) {
    renderObject
      ..axis = axis
      ..overlap = overlap
      ..textDirection = textDirection;
  }
}

class _RenderShadBorderOverlap extends RenderProxyBox {
  _RenderShadBorderOverlap(this._axis, this._overlap, this._textDirection);

  Axis _axis;
  set axis(Axis value) {
    if (_axis == value) return;
    _axis = value;
    markNeedsLayout();
  }

  double _overlap;
  set overlap(double value) {
    if (_overlap == value) return;
    _overlap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsPaint();
  }

  Offset get _childOffset {
    if (_axis == Axis.horizontal) {
      return _textDirection == TextDirection.ltr
          ? Offset(-_overlap, 0.0)
          : Offset.zero;
    }
    return Offset(0.0, -_overlap);
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final w = super.computeMinIntrinsicWidth(height);
    return _axis == Axis.horizontal ? math.max(0.0, w - _overlap) : w;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final w = super.computeMaxIntrinsicWidth(height);
    return _axis == Axis.horizontal ? math.max(0.0, w - _overlap) : w;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final h = super.computeMinIntrinsicHeight(width);
    return _axis == Axis.vertical ? math.max(0.0, h - _overlap) : h;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final h = super.computeMaxIntrinsicHeight(width);
    return _axis == Axis.vertical ? math.max(0.0, h - _overlap) : h;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final childSize = child.getDryLayout(constraints);
    if (_axis == Axis.horizontal) {
      return constraints.constrain(
        Size(math.max(0.0, childSize.width - _overlap), childSize.height),
      );
    }
    return constraints.constrain(
      Size(childSize.width, math.max(0.0, childSize.height - _overlap)),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    if (_axis == Axis.horizontal) {
      size = constraints.constrain(
        Size(math.max(0.0, child.size.width - _overlap), child.size.height),
      );
    } else {
      size = constraints.constrain(
        Size(child.size.width, math.max(0.0, child.size.height - _overlap)),
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: _childOffset,
      position: position,
      hitTest: (BoxHitTestResult result, Offset transformed) {
        return child.hitTest(result, position: transformed);
      },
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(_childOffset.dx, _childOffset.dy, 0.0, 1.0);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) {
      context.paintChild(child, offset + _childOffset);
    }
  }
}
