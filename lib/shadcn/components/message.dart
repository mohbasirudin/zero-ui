import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Horizontal alignment of a [ShadMessage] row in a conversation.
enum ShadMessageAlign {
  start,
  end,
}

class _ShadMessageScope extends InheritedWidget {
  const _ShadMessageScope({
    required this.align,
    required this.footerOffset,
    required this.onFooterHeightChanged,
    required super.child,
  });

  final ShadMessageAlign align;
  final double footerOffset;
  final ValueChanged<double> onFooterHeightChanged;

  static _ShadMessageScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadMessageScope>();
  }

  @override
  bool updateShouldNotify(_ShadMessageScope oldWidget) {
    return align != oldWidget.align || footerOffset != oldWidget.footerOffset;
  }
}

/// Lays out a single message row in a conversation with optional
/// [ShadMessageAvatar], [ShadMessageContent], [ShadMessageHeader], and
/// [ShadMessageFooter], matching the shadcn/ui `Message` component.
class ShadMessage extends StatefulWidget {
  const ShadMessage({
    super.key,
    this.align = ShadMessageAlign.start,
    this.avatar,
    this.content,
    this.children,
    this.child,
    this.gap = 8.0,
    this.padding,
    this.semanticLabel,
  }) : assert(
          child == null || children == null,
          'Provide either child or children, not both.',
        );

  /// Side of the conversation (`start` for incoming, `end` for outgoing).
  final ShadMessageAlign align;

  /// Optional avatar slot (typically [ShadMessageAvatar]).
  final Widget? avatar;

  /// Optional content slot (typically [ShadMessageContent]).
  final Widget? content;

  /// Compositional row children (e.g. `[ShadMessageAvatar(...), ShadMessageContent(...)]`).
  final List<Widget>? children;

  /// Optional single custom child.
  final Widget? child;

  /// Horizontal gap between avatar and message content (defaults to `8.0`).
  final double gap;

  /// Optional padding around the message row.
  final EdgeInsetsGeometry? padding;

  /// Optional semantic label for the message row.
  final String? semanticLabel;

  /// Returns the enclosing [ShadMessageAlign], defaulting to
  /// [ShadMessageAlign.start].
  static ShadMessageAlign alignOf(BuildContext context) {
    return maybeAlignOf(context) ?? ShadMessageAlign.start;
  }

  /// Returns the enclosing [ShadMessageAlign], or `null` if not inside a
  /// [ShadMessage].
  static ShadMessageAlign? maybeAlignOf(BuildContext context) {
    return _ShadMessageScope.maybeOf(context)?.align;
  }

  @override
  State<ShadMessage> createState() => _ShadMessageState();
}

class _ShadMessageState extends State<ShadMessage> {
  double _measuredFooterOffset = 0.0;

  bool _detectHasFooter() {
    bool containsFooter(Widget? w) {
      if (w == null) return false;
      if (w is ShadMessageFooter) return true;
      if (w is ShadMessageContent) {
        if (w.footer != null) return true;
        if (w.children != null) {
          return w.children!.any(containsFooter);
        }
        return containsFooter(w.child);
      }
      return false;
    }

    if (containsFooter(widget.content) || containsFooter(widget.child)) {
      return true;
    }
    if (widget.children != null) {
      return widget.children!.any(containsFooter);
    }
    return false;
  }

  void _handleFooterHeight(double height) {
    if ((height - _measuredFooterOffset).abs() > 0.5 && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (height - _measuredFooterOffset).abs() > 0.5) {
          setState(() => _measuredFooterOffset = height);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasFooter = _detectHasFooter();
    final effectiveFooterOffset =
        hasFooter ? (_measuredFooterOffset > 0 ? _measuredFooterOffset : 20.0) : 0.0;

    final rawItems = <Widget>[];
    if (widget.avatar != null) rawItems.add(widget.avatar!);
    if (widget.content != null) rawItems.add(widget.content!);
    if (widget.child != null) rawItems.add(widget.child!);
    if (widget.children != null) rawItems.addAll(widget.children!);

    final wrappedItems = rawItems.map<Widget>((item) {
      if (item is ShadMessageAvatar) return item;
      return Flexible(child: item);
    }).toList();

    final orderedItems = widget.align == ShadMessageAlign.end
        ? wrappedItems.reversed.toList()
        : wrappedItems;

    Widget row = Row(
      mainAxisAlignment: widget.align == ShadMessageAlign.end
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: widget.gap,
      children: orderedItems,
    );

    if (widget.padding != null) {
      row = Padding(padding: widget.padding!, child: row);
    }

    row = _ShadMessageScope(
      align: widget.align,
      footerOffset: effectiveFooterOffset,
      onFooterHeightChanged: _handleFooterHeight,
      child: row,
    );

    if (widget.semanticLabel != null) {
      row = Semantics(
        container: true,
        label: widget.semanticLabel,
        child: row,
      );
    }

    return row;
  }
}

/// Avatar slot inside [ShadMessage], anchored to the bottom of the message
/// surface and automatically shifted above [ShadMessageFooter].
///
/// Render an empty `ShadMessageAvatar()` on earlier rows inside a
/// [ShadMessageGroup] to preserve alignment with the avatar on the last row.
class ShadMessageAvatar extends StatelessWidget {
  const ShadMessageAvatar({
    super.key,
    this.child,
    this.size = 32.0,
    this.padding,
  }) : assert(size > 0, 'size must be greater than zero.');

  /// Avatar widget (typically [ShadAvatar]). When `null`, reserves [size] space.
  final Widget? child;

  /// Slot width and height in logical pixels (defaults to `32.0`).
  final double size;

  /// Optional extra padding override.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scope = _ShadMessageScope.maybeOf(context);
    final footerOffset = scope?.footerOffset ?? 0.0;

    Widget slot = child == null
        ? SizedBox(width: size, height: size)
        : ConstrainedBox(
            constraints: BoxConstraints(minWidth: size, minHeight: size),
            child: Center(widthFactor: 1.0, heightFactor: 1.0, child: child),
          );

    if (footerOffset > 0) {
      slot = Padding(
        padding: EdgeInsets.only(bottom: footerOffset),
        child: slot,
      );
    }

    if (padding != null) {
      slot = Padding(padding: padding!, child: slot);
    }

    return slot;
  }
}

/// Content column inside [ShadMessage] holding optional [ShadMessageHeader],
/// message body widgets, and optional [ShadMessageFooter].
///
/// Follows the enclosing [ShadMessage.align] while keeping [ShadMessageHeader]
/// anchored to inline-start regardless of alignment.
class ShadMessageContent extends StatelessWidget {
  const ShadMessageContent({
    super.key,
    this.header,
    this.footer,
    this.child,
    this.children,
    this.gap = 4.0,
    this.padding,
    this.maxWidth,
  }) : assert(
          child == null || children == null,
          'Provide either child or children, not both.',
        );

  /// Optional header slot (typically [ShadMessageHeader]).
  final Widget? header;

  /// Optional footer slot (typically [ShadMessageFooter]).
  final Widget? footer;

  /// Single message body child.
  final Widget? child;

  /// Compositional list of children (`ShadMessageHeader`, bubbles, attachments,
  /// `ShadMessageFooter`).
  final List<Widget>? children;

  /// Vertical gap between items (defaults to `4.0`).
  final double gap;

  /// Optional padding around the content column.
  final EdgeInsetsGeometry? padding;

  /// Optional maximum width constraint for the message content.
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final align = ShadMessage.alignOf(context);
    final textDirection = Directionality.of(context);

    final items = <Widget>[];
    if (header != null) items.add(header!);
    if (child != null) items.add(child!);
    if (children != null) items.addAll(children!);
    if (footer != null) items.add(footer!);

    final wrapped = items.map<Widget>((item) {
      final isHeader = item is ShadMessageHeader;
      return _ShadMessageContentItem(
        pinToStart: isHeader,
        child: item,
      );
    }).toList();

    Widget column = _ShadMessageContentLayout(
      align: align,
      textDirection: textDirection,
      gap: gap,
      children: wrapped,
    );

    if (maxWidth != null) {
      column = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth!),
        child: column,
      );
    }

    if (padding != null) {
      column = Padding(padding: padding!, child: column);
    }

    return column;
  }
}

class _ShadMessageContentParentData extends ContainerBoxParentData<RenderBox> {
  bool pinToStart = false;
}

class _ShadMessageContentItem
    extends ParentDataWidget<_ShadMessageContentParentData> {
  const _ShadMessageContentItem({
    required this.pinToStart,
    required super.child,
  });

  final bool pinToStart;

  @override
  void applyParentData(RenderObject renderObject) {
    final parentData =
        renderObject.parentData! as _ShadMessageContentParentData;
    if (parentData.pinToStart != pinToStart) {
      parentData.pinToStart = pinToStart;
      final targetParent = renderObject.parent;
      if (targetParent is RenderObject) {
        targetParent.markNeedsLayout();
      }
    }
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _ShadMessageContentLayout;
}

class _ShadMessageContentLayout extends MultiChildRenderObjectWidget {
  const _ShadMessageContentLayout({
    required this.align,
    required this.textDirection,
    required this.gap,
    required super.children,
  });

  final ShadMessageAlign align;
  final TextDirection textDirection;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderShadMessageContentLayout(
      align: align,
      textDirection: textDirection,
      gap: gap,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShadMessageContentLayout renderObject,
  ) {
    renderObject
      ..align = align
      ..textDirection = textDirection
      ..gap = gap;
  }
}

class _RenderShadMessageContentLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ShadMessageContentParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox,
            _ShadMessageContentParentData> {
  _RenderShadMessageContentLayout({
    required this._align,
    required this._textDirection,
    required this._gap,
  });

  ShadMessageAlign _align;
  ShadMessageAlign get align => _align;
  set align(ShadMessageAlign value) {
    if (_align == value) return;
    _align = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ShadMessageContentParentData) {
      child.parentData = _ShadMessageContentParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var width = 0.0;
    var child = firstChild;
    while (child != null) {
      width = math.max(width, child.getMinIntrinsicWidth(double.infinity));
      child = childAfter(child);
    }
    return width;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var width = 0.0;
    var child = firstChild;
    while (child != null) {
      width = math.max(width, child.getMaxIntrinsicWidth(double.infinity));
      child = childAfter(child);
    }
    return width;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    var height = 0.0;
    var count = 0;
    var child = firstChild;
    while (child != null) {
      height += child.getMinIntrinsicHeight(width);
      count++;
      child = childAfter(child);
    }
    if (count > 1) height += gap * (count - 1);
    return height;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    var height = 0.0;
    var count = 0;
    var child = firstChild;
    while (child != null) {
      height += child.getMaxIntrinsicHeight(width);
      count++;
      child = childAfter(child);
    }
    if (count > 1) height += gap * (count - 1);
    return height;
  }

  @override
  void performLayout() {
    final childConstraints = BoxConstraints(
      maxWidth: constraints.maxWidth,
    );

    var maxWidth = 0.0;
    var totalHeight = 0.0;
    var count = 0;
    var child = firstChild;
    while (child != null) {
      child.layout(childConstraints, parentUsesSize: true);
      maxWidth = math.max(maxWidth, child.size.width);
      totalHeight += child.size.height;
      count++;
      child = childAfter(child);
    }
    if (count > 1) {
      totalHeight += gap * (count - 1);
    }

    size = constraints.constrain(Size(maxWidth, totalHeight));

    var y = 0.0;
    final isRtl = textDirection == TextDirection.rtl;
    child = firstChild;
    while (child != null) {
      final parentData = child.parentData! as _ShadMessageContentParentData;
      final effectiveAlign =
          parentData.pinToStart ? ShadMessageAlign.start : align;
      final placeAtRight = (effectiveAlign == ShadMessageAlign.end && !isRtl) ||
          (effectiveAlign == ShadMessageAlign.start && isRtl);
      final dx = placeAtRight ? size.width - child.size.width : 0.0;
      parentData.offset = Offset(dx, y);
      y += child.size.height + gap;
      child = childAfter(child);
    }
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

/// Displays metadata above a message (such as a sender name). Always aligns to
/// inline-start regardless of [ShadMessage.align].
class ShadMessageHeader extends StatelessWidget {
  const ShadMessageHeader({
    super.key,
    this.text,
    this.child,
    this.children,
    this.gap = 6.0,
    this.padding = const EdgeInsetsDirectional.only(start: 4.0),
    this.style,
  }) : assert(
          text != null || child != null || children != null,
          'Provide text, child, or children.',
        );

  /// Plain text sender name or header label.
  final String? text;

  /// Optional single custom widget.
  final Widget? child;

  /// Optional horizontal row of header widgets.
  final List<Widget>? children;

  /// Spacing between [children].
  final double gap;

  /// Padding around the header (defaults to 4px inline-start).
  final EdgeInsetsGeometry padding;

  /// Optional text style override.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.bodyXs.copyWith(fontWeight: FontWeight.w500),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    final Widget content = children != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: gap,
            children: children!,
          )
        : (child ?? Text(text!));

    return Padding(
      padding: padding,
      child: DefaultTextStyle(
        style: effectiveStyle,
        child: content,
      ),
    );
  }
}

/// Displays metadata or message-level actions below the message surface
/// (such as delivery status, timestamps, or copy/retry buttons). Aligns to the
/// enclosing [ShadMessage.align] side and automatically keeps
/// [ShadMessageAvatar] clear of its height.
class ShadMessageFooter extends StatefulWidget {
  const ShadMessageFooter({
    super.key,
    this.text,
    this.child,
    this.children,
    this.gap = 4.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
    this.style,
  }) : assert(
          text != null || child != null || children != null,
          'Provide text, child, or children.',
        );

  /// Plain text footer status (e.g. `"Delivered"`).
  final String? text;

  /// Single custom footer widget.
  final Widget? child;

  /// Horizontal row of footer items (e.g. status label and action buttons).
  final List<Widget>? children;

  /// Horizontal gap between [children] (defaults to `4.0`).
  final double gap;

  /// Padding around footer content.
  final EdgeInsetsGeometry padding;

  /// Optional text style override.
  final TextStyle? style;

  @override
  State<ShadMessageFooter> createState() => _ShadMessageFooterState();
}

class _ShadMessageFooterState extends State<ShadMessageFooter> {
  final GlobalKey _measureKey = GlobalKey();
  _ShadMessageScope? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = _ShadMessageScope.maybeOf(context);
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(ShadMessageFooter oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleMeasure();
  }

  @override
  void dispose() {
    _scope?.onFooterHeightChanged(0.0);
    super.dispose();
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = _measureKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        _scope?.onFooterHeightChanged(box.size.height + 4.0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final align = ShadMessage.alignOf(context);
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.bodyXs.copyWith(fontWeight: FontWeight.w500),
          color: theme.colors.mutedForeground,
        )
        .merge(widget.style);

    final Widget content = widget.children != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: align == ShadMessageAlign.end
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: widget.gap,
            children: widget.children!,
          )
        : (widget.child ?? Text(widget.text!));

    return KeyedSubtree(
      key: _measureKey,
      child: Padding(
        padding: widget.padding,
        child: DefaultTextStyle(
          style: effectiveStyle,
          child: IconTheme(
            data: IconThemeData(
              size: 14.0,
              color: theme.colors.mutedForeground,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Stacks consecutive [ShadMessage] rows from the same sender with tighter
/// vertical spacing, matching shadcn/ui `MessageGroup`.
class ShadMessageGroup extends StatelessWidget {
  const ShadMessageGroup({
    super.key,
    required this.children,
    this.gap = 4.0,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.padding,
    this.semanticLabel,
  });

  /// Consecutive [ShadMessage] rows belonging to the same sender.
  final List<Widget> children;

  /// Vertical spacing between grouped messages (defaults to `4.0`).
  final double gap;

  /// Cross-axis alignment of the group column.
  final CrossAxisAlignment crossAxisAlignment;

  /// Optional outer padding.
  final EdgeInsetsGeometry? padding;

  /// Optional accessible group label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget group = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      spacing: gap,
      children: children,
    );

    if (padding != null) {
      group = Padding(padding: padding!, child: group);
    }

    if (semanticLabel != null) {
      group = Semantics(
        container: true,
        label: semanticLabel,
        child: group,
      );
    }

    return group;
  }
}
