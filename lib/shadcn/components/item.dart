import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import 'separator.dart';

/// Surface style variants for [ShadItem], matching shadcn/ui `Item`.
enum ShadItemVariant {
  /// Transparent background with no visible border.
  defaultVariant,

  /// Outlined surface with a 1px border.
  outline,

  /// Subtle muted fill (`muted/50`) for secondary content.
  muted,
}

/// Density presets for [ShadItem], matching shadcn/ui `Item`.
enum ShadItemSize {
  /// Standard padding (`16px`) and gap (`16px`).
  defaultSize,

  /// Compact padding (`12px` vertical, `16px` horizontal) and gap (`10px`).
  sm,

  /// Extra-compact padding (`8px` vertical, `10px` horizontal) and gap (`8px`).
  xs,
}

/// Presentation variants for [ShadItemMedia], matching shadcn/ui `ItemMedia`.
enum ShadItemMediaVariant {
  /// Transparent wrapper suited for avatars or custom badges.
  defaultVariant,

  /// Framed `32x32` muted icon box (`border rounded-sm bg-muted`).
  icon,

  /// Clipped rounded thumbnail (`40x40`, or `32x32` in [ShadItemSize.xs]).
  image,
}

class _ShadItemScope extends InheritedWidget {
  const _ShadItemScope({
    required this.variant,
    required this.size,
    required super.child,
  });

  final ShadItemVariant variant;
  final ShadItemSize size;

  static _ShadItemScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadItemScope>();
  }

  @override
  bool updateShouldNotify(_ShadItemScope oldWidget) {
    return variant != oldWidget.variant || size != oldWidget.size;
  }
}

/// Vertical list container grouping related [ShadItem] widgets together,
/// matching shadcn/ui `ItemGroup`.
class ShadItemGroup extends StatelessWidget {
  const ShadItemGroup({
    super.key,
    required this.children,
    this.gap = 0.0,
    this.padding,
    this.semanticLabel,
  });

  final List<Widget> children;

  /// Vertical spacing between items in the group (defaults to `0.0`).
  final double gap;

  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: children,
    );

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    return Semantics(container: true, label: semanticLabel, child: content);
  }
}

/// Horizontal divider separating items inside a [ShadItemGroup], matching
/// shadcn/ui `ItemSeparator`.
class ShadItemSeparator extends StatelessWidget {
  const ShadItemSeparator({
    super.key,
    this.thickness = 1.0,
    this.color,
    this.margin = EdgeInsets.zero,
    this.decorative = true,
    this.semanticLabel,
  });

  final double thickness;
  final Color? color;
  final EdgeInsetsGeometry margin;
  final bool decorative;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return ShadSeparator.horizontal(
      thickness: thickness,
      color: color,
      margin: margin,
      decorative: decorative,
      semanticLabel: semanticLabel,
    );
  }
}

/// Versatile flex container for displaying content with media, title,
/// description, actions, and optional header/footer rows, matching the
/// shadcn/ui `Item` component.
class ShadItem extends StatelessWidget {
  const ShadItem({
    super.key,
    this.variant = ShadItemVariant.defaultVariant,
    this.size = ShadItemSize.defaultSize,
    this.onTap,
    this.onLongPress,
    this.disabled = false,
    this.child,
    this.children,
    this.padding,
    this.gap,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.focusNode,
    this.autofocus = false,
    this.cursor,
    this.semanticLabel,
    this.textDirection,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final ShadItemVariant variant;
  final ShadItemSize size;

  /// When provided, makes the entire item interactive with hover background,
  /// focus ring, pointer cursor, and Enter/Space keyboard activation.
  final VoidCallback? onTap;

  final VoidCallback? onLongPress;
  final bool disabled;

  /// Custom single child layout.
  final Widget? child;

  /// Composed subcomponents ([ShadItemHeader], [ShadItemMedia],
  /// [ShadItemContent], [ShadItemActions], [ShadItemFooter]).
  final List<Widget>? children;

  final EdgeInsetsGeometry? padding;
  final double? gap;
  final BorderRadiusGeometry? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final CrossAxisAlignment crossAxisAlignment;
  final FocusNode? focusNode;
  final bool autofocus;
  final MouseCursor? cursor;
  final String? semanticLabel;
  final TextDirection? textDirection;

  bool get _isInteractive =>
      !disabled && (onTap != null || onLongPress != null);

  EdgeInsetsGeometry _defaultPadding() {
    switch (size) {
      case ShadItemSize.defaultSize:
        return const EdgeInsets.all(16.0);
      case ShadItemSize.sm:
        return const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);
      case ShadItemSize.xs:
        return const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0);
    }
  }

  double _defaultGap() {
    switch (size) {
      case ShadItemSize.defaultSize:
        return 16.0;
      case ShadItemSize.sm:
        return 10.0;
      case ShadItemSize.xs:
        return 8.0;
    }
  }

  Widget _buildBody(BuildContext context, double effectiveGap) {
    if (child != null) return child!;

    final headers = <Widget>[];
    final bodyItems = <Widget>[];
    final footers = <Widget>[];

    for (final entry in children!) {
      if (entry is ShadItemHeader) {
        headers.add(entry);
      } else if (entry is ShadItemFooter) {
        footers.add(entry);
      } else {
        bodyItems.add(entry);
      }
    }

    Widget? mainRow;
    if (bodyItems.isNotEmpty) {
      final flexIndex = bodyItems.indexWhere(
        (w) => w is ShadItemContent && w.expand,
      );
      final hasOtherFlex = bodyItems.any((w) => w is Flexible);
      if (flexIndex >= 0 && !hasOtherFlex) {
        // shadcn/ui Item is `flex flex-wrap`: on narrow screens trailing
        // actions wrap below the content instead of overflowing.
        mainRow = _ShadItemWrapRow(
          flexIndex: flexIndex,
          gap: effectiveGap,
          crossAxisAlignment: crossAxisAlignment,
          textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
          minFlexWidth: 120.0,
          children: bodyItems,
        );
      } else {
        mainRow = Row(
          crossAxisAlignment: crossAxisAlignment,
          spacing: effectiveGap,
          children: [
            for (final w in bodyItems)
              w is ShadItemContent && w.expand ? Expanded(child: w) : w,
          ],
        );
      }
    }

    if (headers.isEmpty && footers.isEmpty) {
      return mainRow ?? const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: effectiveGap,
      children: [...headers, ?mainRow, ...footers],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final effectivePadding = padding ?? _defaultPadding();
    final effectiveGap = gap ?? _defaultGap();
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = disableAnimations
        ? Duration.zero
        : theme.animationDuration;

    Color baseBackground() {
      if (backgroundColor != null) return backgroundColor!;
      switch (variant) {
        case ShadItemVariant.defaultVariant:
          return const Color(0x00000000);
        case ShadItemVariant.outline:
          return const Color(0x00000000);
        case ShadItemVariant.muted:
          return colors.muted.withValues(alpha: 0.5);
      }
    }

    Color resolvedBorderColor(bool focused) {
      if (focused) return colors.ring;
      if (borderColor != null) return borderColor!;
      switch (variant) {
        case ShadItemVariant.outline:
          return colors.border;
        case ShadItemVariant.defaultVariant:
        case ShadItemVariant.muted:
          return const Color(0x00000000);
      }
    }

    Widget buildBox({required bool hovered, required bool focused}) {
      final bg = hovered
          ? colors.accent.withValues(alpha: 0.5)
          : baseBackground();

      Widget box = AnimatedContainer(
        duration: duration,
        padding: effectivePadding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: effectiveRadius,
          border: Border.all(color: resolvedBorderColor(focused), width: 1.0),
          boxShadow: shadFocusRingShadows(theme, focused: focused),
        ),
        child: DefaultTextStyle.merge(
          style: theme.typography.resolve(
            theme.typography.body,
            color: colors.foreground,
          ),
          child: _buildBody(context, effectiveGap),
        ),
      );

      if (disabled) {
        box = Opacity(opacity: 0.5, child: box);
      }

      return box;
    }

    Widget result;
    if (onTap != null || onLongPress != null) {
      result = ShadInteractive(
        enabled: !disabled,
        onTap: onTap,
        onLongPress: onLongPress,
        focusNode: focusNode,
        autofocus: autofocus,
        cursor:
            cursor ??
            (_isInteractive
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic),
        semanticLabel: semanticLabel,
        semanticButton: onTap != null,
        builder: (context, state) => buildBox(
          hovered: _isInteractive && (state.hovered || state.pressed),
          focused: _isInteractive && state.focused,
        ),
      );
    } else {
      result = Semantics(
        container: true,
        label: semanticLabel,
        child: buildBox(hovered: false, focused: false),
      );
    }

    result = _ShadItemScope(variant: variant, size: size, child: result);

    if (textDirection != null) {
      result = Directionality(textDirection: textDirection!, child: result);
    }

    return result;
  }
}

/// Media slot inside [ShadItem] supporting default (avatar/custom), framed
/// [ShadItemMediaVariant.icon], and clipped [ShadItemMediaVariant.image]
/// variants, matching shadcn/ui `ItemMedia`.
class ShadItemMedia extends StatelessWidget {
  const ShadItemMedia({
    super.key,
    required this.child,
    this.variant = ShadItemMediaVariant.defaultVariant,
    this.size,
    this.iconSize = 16.0,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
  });

  final Widget child;
  final ShadItemMediaVariant variant;
  final double? size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final itemScope = _ShadItemScope.maybeOf(context);
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusSm;

    switch (variant) {
      case ShadItemMediaVariant.defaultVariant:
        return IconTheme(
          data: IconThemeData(size: 20.0, color: colors.foreground),
          child: child,
        );
      case ShadItemMediaVariant.icon:
        final boxSize = size ?? 32.0;
        return Container(
          width: boxSize,
          height: boxSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: backgroundColor ?? colors.muted,
            borderRadius: effectiveRadius,
            border: Border.all(color: borderColor ?? colors.border, width: 1.0),
          ),
          child: IconTheme(
            data: IconThemeData(size: iconSize, color: colors.foreground),
            child: child,
          ),
        );
      case ShadItemMediaVariant.image:
        final defaultImageSize = itemScope?.size == ShadItemSize.xs
            ? 32.0
            : 40.0;
        final boxSize = size ?? defaultImageSize;
        return ClipRRect(
          borderRadius: effectiveRadius,
          child: SizedBox(width: boxSize, height: boxSize, child: child),
        );
    }
  }
}

/// Primary text container inside [ShadItem] wrapping [ShadItemTitle] and
/// [ShadItemDescription], matching shadcn/ui `ItemContent`.
class ShadItemContent extends StatelessWidget {
  const ShadItemContent({
    super.key,
    this.child,
    this.children,
    this.gap = 4.0,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.expand = true,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final double gap;
  final CrossAxisAlignment crossAxisAlignment;

  /// When `true` (default), expands horizontally (`flex-1`) inside [ShadItem].
  /// Set to `false` (`flex-none`) for fixed-width secondary content columns.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    if (child != null) return child!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      spacing: gap,
      children: children!,
    );
  }
}

/// Primary title inside [ShadItemContent], matching shadcn/ui `ItemTitle`.
class ShadItemTitle extends StatelessWidget {
  const ShadItemTitle({
    super.key,
    this.text,
    this.child,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  }) : assert(
         (text != null) != (child != null),
         'Provide either text or child, but not both.',
       );

  final String? text;
  final Widget? child;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final baseStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 14.0,
            fontWeight: FontWeight.w500,
            height: 1.375,
          ),
          color: theme.colors.foreground,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: baseStyle,
      maxLines: maxLines,
      overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
      textAlign: textAlign,
      child:
          child ??
          Text(
            text!,
            maxLines: maxLines,
            overflow: overflow,
            textAlign: textAlign,
          ),
    );
  }
}

/// Secondary descriptive copy inside [ShadItemContent] (`line-clamp-2`),
/// matching shadcn/ui `ItemDescription`.
class ShadItemDescription extends StatelessWidget {
  const ShadItemDescription({
    super.key,
    this.text,
    this.child,
    this.style,
    this.maxLines = 2,
    this.overflow = TextOverflow.ellipsis,
    this.textAlign,
  }) : assert(
         (text != null) != (child != null),
         'Provide either text or child, but not both.',
       );

  final String? text;
  final Widget? child;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final baseStyle = theme.typography
        .resolve(
          theme.typography.muted.copyWith(height: 1.45),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: baseStyle,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      child:
          child ??
          Text(
            text!,
            maxLines: maxLines,
            overflow: overflow,
            textAlign: textAlign,
          ),
    );
  }
}

/// Trailing container for buttons or affordances inside [ShadItem], matching
/// shadcn/ui `ItemActions`.
class ShadItemActions extends StatelessWidget {
  const ShadItemActions({super.key, this.child, this.children, this.gap = 8.0})
    : assert(
        (child != null) != (children != null),
        'Provide either child or children, but not both.',
      );

  final Widget? child;
  final List<Widget>? children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (child != null) return child!;
    if (children!.any((w) => w is Flexible)) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: gap,
        children: children!,
      );
    }
    // Wraps instead of overflowing when several actions do not fit.
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: gap,
      runSpacing: gap,
      children: children!,
    );
  }
}

/// Full-width header row rendered above the body of a [ShadItem], matching
/// shadcn/ui `ItemHeader`.
class ShadItemHeader extends StatelessWidget {
  const ShadItemHeader({
    super.key,
    this.child,
    this.children,
    this.mainAxisAlignment = MainAxisAlignment.spaceBetween,
    this.gap = 8.0,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final MainAxisAlignment mainAxisAlignment;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (child != null) return child!;
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: gap,
      children: children!,
    );
  }
}

/// Full-width footer row rendered below the body of a [ShadItem], matching
/// shadcn/ui `ItemFooter`.
class ShadItemFooter extends StatelessWidget {
  const ShadItemFooter({
    super.key,
    this.child,
    this.children,
    this.mainAxisAlignment = MainAxisAlignment.spaceBetween,
    this.gap = 8.0,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final MainAxisAlignment mainAxisAlignment;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (child != null) return child!;
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: gap,
      children: children!,
    );
  }
}

/// Row with one `flex-1` child that wraps the children after it onto new
/// lines when the row cannot fit, mirroring shadcn/ui's
/// `flex flex-wrap` + `flex-1` Item layout on narrow screens.
class _ShadItemWrapRow extends MultiChildRenderObjectWidget {
  const _ShadItemWrapRow({
    required this.flexIndex,
    required this.gap,
    required this.crossAxisAlignment,
    required this.textDirection,
    required this.minFlexWidth,
    required super.children,
  });

  final int flexIndex;
  final double gap;
  final CrossAxisAlignment crossAxisAlignment;
  final TextDirection textDirection;
  final double minFlexWidth;

  @override
  _RenderShadItemWrapRow createRenderObject(BuildContext context) {
    return _RenderShadItemWrapRow(
      flexIndex: flexIndex,
      gap: gap,
      crossAxisAlignment: crossAxisAlignment,
      textDirection: textDirection,
      minFlexWidth: minFlexWidth,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShadItemWrapRow renderObject,
  ) {
    renderObject
      ..flexIndex = flexIndex
      ..gap = gap
      ..crossAxisAlignment = crossAxisAlignment
      ..textDirection = textDirection
      ..minFlexWidth = minFlexWidth;
  }
}

class _ShadItemWrapParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderShadItemWrapRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ShadItemWrapParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ShadItemWrapParentData> {
  _RenderShadItemWrapRow({
    required this._flexIndex,
    required this._gap,
    required this._crossAxisAlignment,
    required this._textDirection,
    required this._minFlexWidth,
  });

  int _flexIndex;
  set flexIndex(int value) {
    if (value == _flexIndex) return;
    _flexIndex = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  CrossAxisAlignment _crossAxisAlignment;
  set crossAxisAlignment(CrossAxisAlignment value) {
    if (value == _crossAxisAlignment) return;
    _crossAxisAlignment = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _minFlexWidth;
  set minFlexWidth(double value) {
    if (value == _minFlexWidth) return;
    _minFlexWidth = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ShadItemWrapParentData) {
      child.parentData = _ShadItemWrapParentData();
    }
  }

  List<RenderBox> get _children {
    final result = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      result.add(child);
      child = childAfter(child);
    }
    return result;
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var result = 0.0;
    for (final child in _children) {
      result = math.max(result, child.getMinIntrinsicWidth(height));
    }
    return result;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final children = _children;
    var result = 0.0;
    for (final child in children) {
      result += child.getMaxIntrinsicWidth(height);
    }
    return result + _gap * math.max(0, children.length - 1);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _computeLayout(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _computeLayout(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _computeLayout(constraints, dry: true);

  @override
  void performLayout() {
    size = _computeLayout(constraints, dry: false);
  }

  Size _computeLayout(BoxConstraints constraints, {required bool dry}) {
    final children = _children;
    if (children.isEmpty) return constraints.smallest;

    Size layoutChild(RenderBox child, BoxConstraints c) {
      if (dry) return child.getDryLayout(c);
      child.layout(c, parentUsesSize: true);
      return child.size;
    }

    final maxWidth = constraints.maxWidth;
    final flexIndex = _flexIndex.clamp(-1, children.length - 1);
    final sizes = List<Size>.filled(children.length, Size.zero);
    final loose = BoxConstraints(
      maxWidth: maxWidth.isFinite ? maxWidth : double.infinity,
    );

    var fixedWidth = 0.0;
    for (var i = 0; i < children.length; i++) {
      if (i == flexIndex) continue;
      sizes[i] = layoutChild(children[i], loose);
      fixedWidth += sizes[i].width;
    }
    final gaps = _gap * (children.length - 1);

    // Lines of child indices; each line is laid out like a row.
    final lines = <List<int>>[];
    if (flexIndex < 0 || !maxWidth.isFinite) {
      lines.add([for (var i = 0; i < children.length; i++) i]);
      if (flexIndex >= 0) {
        sizes[flexIndex] = layoutChild(children[flexIndex], loose);
      }
    } else if (fixedWidth + gaps + _minFlexWidth <= maxWidth) {
      lines.add([for (var i = 0; i < children.length; i++) i]);
      final flexWidth = math.max(0.0, maxWidth - fixedWidth - gaps);
      sizes[flexIndex] = layoutChild(
        children[flexIndex],
        BoxConstraints.tightFor(width: flexWidth),
      );
    } else {
      // First line: everything up to and including the flex child, which
      // takes the remaining width. Following children wrap like flex-wrap.
      var leadingWidth = 0.0;
      for (var i = 0; i < flexIndex; i++) {
        leadingWidth += sizes[i].width + _gap;
      }
      final flexWidth = math.max(0.0, maxWidth - leadingWidth);
      sizes[flexIndex] = layoutChild(
        children[flexIndex],
        BoxConstraints.tightFor(width: flexWidth),
      );
      lines.add([for (var i = 0; i <= flexIndex; i++) i]);
      var current = <int>[];
      var currentWidth = 0.0;
      for (var i = flexIndex + 1; i < children.length; i++) {
        final w = sizes[i].width;
        final needed = current.isEmpty ? w : currentWidth + _gap + w;
        if (current.isNotEmpty && needed > maxWidth) {
          lines.add(current);
          current = <int>[i];
          currentWidth = w;
        } else {
          current.add(i);
          currentWidth = needed;
        }
      }
      if (current.isNotEmpty) lines.add(current);
    }

    var width = 0.0;
    var y = 0.0;
    final isRtl = _textDirection == TextDirection.rtl;
    final positions = List<Offset>.filled(children.length, Offset.zero);
    for (var l = 0; l < lines.length; l++) {
      final line = lines[l];
      var lineHeight = 0.0;
      var lineWidth = 0.0;
      for (final i in line) {
        lineHeight = math.max(lineHeight, sizes[i].height);
        lineWidth += sizes[i].width;
      }
      lineWidth += _gap * (line.length - 1);
      width = math.max(width, lineWidth);
      var x = 0.0;
      for (final i in line) {
        final dy = switch (_crossAxisAlignment) {
          CrossAxisAlignment.start || CrossAxisAlignment.baseline => 0.0,
          CrossAxisAlignment.end => lineHeight - sizes[i].height,
          _ => (lineHeight - sizes[i].height) / 2,
        };
        positions[i] = Offset(x, y + dy);
        x += sizes[i].width + _gap;
      }
      y += lineHeight;
      if (l < lines.length - 1) y += _gap;
    }

    final result = constraints.constrain(
      Size(maxWidth.isFinite ? maxWidth : width, y),
    );
    if (!dry) {
      for (var i = 0; i < children.length; i++) {
        final p = positions[i];
        final dx = isRtl ? result.width - p.dx - sizes[i].width : p.dx;
        (children[i].parentData! as _ShadItemWrapParentData).offset = Offset(
          dx,
          p.dy,
        );
      }
    }
    return result;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}
