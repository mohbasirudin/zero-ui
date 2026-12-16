import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Placement side for anchored overlays such as popovers, tooltips, and menus.
enum ShadSide { top, right, bottom, left }

/// Alignment along the cross axis of an anchored overlay.
enum ShadAlign { start, center, end }

/// Anchored overlay portal used by Popover, Tooltip, HoverCard, Select,
/// DropdownMenu, Combobox, Menubar, NavigationMenu, and ContextMenu.
///
/// Renders [overlayBuilder] in the root overlay anchored to [child] via
/// [CompositedTransformTarget] and [CompositedTransformFollower], supporting
/// [side], [align], [sideOffset], [alignOffset], outside-tap dismissal, and
/// Escape key dismissal without extra pump delays.
class ShadPortal extends StatefulWidget {
  const ShadPortal({
    super.key,
    required this.open,
    required this.child,
    required this.overlayBuilder,
    this.side = ShadSide.bottom,
    this.align = ShadAlign.center,
    this.sideOffset = 4.0,
    this.alignOffset = 0.0,
    this.onDismiss,
    this.dismissOnTapOutside = true,
    this.dismissOnEscape = true,
    this.groupId,
    this.matchTargetWidth = false,
  });

  final bool open;
  final Widget child;
  final WidgetBuilder overlayBuilder;
  final ShadSide side;
  final ShadAlign align;
  final double sideOffset;
  final double alignOffset;
  final VoidCallback? onDismiss;
  final bool dismissOnTapOutside;
  final bool dismissOnEscape;
  final Object? groupId;
  final bool matchTargetWidth;

  @override
  State<ShadPortal> createState() => _ShadPortalState();
}

class _ShadPortalState extends State<ShadPortal> {
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _controller = OverlayPortalController();
  late final Object _groupId = widget.groupId ?? Object();
  final GlobalKey _targetKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller.show();
  }

  Alignment _targetAnchor(TextDirection dir) {
    final isRtl = dir == TextDirection.rtl;
    final horizontalStart = isRtl ? 1.0 : -1.0;
    final horizontalEnd = isRtl ? -1.0 : 1.0;

    switch (widget.side) {
      case ShadSide.top:
        return Alignment(
          switch (widget.align) {
            ShadAlign.start => horizontalStart,
            ShadAlign.center => 0.0,
            ShadAlign.end => horizontalEnd,
          },
          -1.0,
        );
      case ShadSide.bottom:
        return Alignment(
          switch (widget.align) {
            ShadAlign.start => horizontalStart,
            ShadAlign.center => 0.0,
            ShadAlign.end => horizontalEnd,
          },
          1.0,
        );
      case ShadSide.left:
        return Alignment(
          -1.0,
          switch (widget.align) {
            ShadAlign.start => -1.0,
            ShadAlign.center => 0.0,
            ShadAlign.end => 1.0,
          },
        );
      case ShadSide.right:
        return Alignment(
          1.0,
          switch (widget.align) {
            ShadAlign.start => -1.0,
            ShadAlign.center => 0.0,
            ShadAlign.end => 1.0,
          },
        );
    }
  }

  Alignment _followerAnchor(TextDirection dir) {
    final isRtl = dir == TextDirection.rtl;
    final horizontalStart = isRtl ? 1.0 : -1.0;
    final horizontalEnd = isRtl ? -1.0 : 1.0;

    switch (widget.side) {
      case ShadSide.top:
        return Alignment(
          switch (widget.align) {
            ShadAlign.start => horizontalStart,
            ShadAlign.center => 0.0,
            ShadAlign.end => horizontalEnd,
          },
          1.0,
        );
      case ShadSide.bottom:
        return Alignment(
          switch (widget.align) {
            ShadAlign.start => horizontalStart,
            ShadAlign.center => 0.0,
            ShadAlign.end => horizontalEnd,
          },
          -1.0,
        );
      case ShadSide.left:
        return Alignment(
          1.0,
          switch (widget.align) {
            ShadAlign.start => -1.0,
            ShadAlign.center => 0.0,
            ShadAlign.end => 1.0,
          },
        );
      case ShadSide.right:
        return Alignment(
          -1.0,
          switch (widget.align) {
            ShadAlign.start => -1.0,
            ShadAlign.center => 0.0,
            ShadAlign.end => 1.0,
          },
        );
    }
  }

  Offset _offset() {
    switch (widget.side) {
      case ShadSide.top:
        return Offset(widget.alignOffset, -widget.sideOffset);
      case ShadSide.bottom:
        return Offset(widget.alignOffset, widget.sideOffset);
      case ShadSide.left:
        return Offset(-widget.sideOffset, widget.alignOffset);
      case ShadSide.right:
        return Offset(widget.sideOffset, widget.alignOffset);
    }
  }

  double? _resolveTargetWidth() {
    if (!widget.matchTargetWidth) return null;
    final renderBox =
        _targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.hasSize) {
      return renderBox.size.width;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;

    return OverlayPortal(
      controller: _controller,
      overlayChildBuilder: (overlayContext) {
        if (!widget.open) {
          return const SizedBox.shrink();
        }
        final targetWidth = _resolveTargetWidth();
        Widget content = widget.overlayBuilder(overlayContext);
        if (targetWidth != null) {
          content = ConstrainedBox(
            constraints: BoxConstraints(minWidth: targetWidth),
            child: content,
          );
        }
        if (widget.dismissOnEscape && widget.onDismiss != null) {
          content = CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape):
                  widget.onDismiss!,
            },
            child: Focus(
              autofocus: true,
              canRequestFocus: true,
              child: content,
            ),
          );
        }
        if (widget.dismissOnTapOutside && widget.onDismiss != null) {
          content = TapRegion(
            groupId: _groupId,
            onTapOutside: (_) => widget.onDismiss?.call(),
            child: content,
          );
        }

        return Positioned(
          left: 0,
          top: 0,
          child: CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            targetAnchor: _targetAnchor(textDirection),
            followerAnchor: _followerAnchor(textDirection),
            offset: _offset(),
            child: content,
          ),
        );
      },
      child: TapRegion(
        groupId: _groupId,
        child: CompositedTransformTarget(
          link: _layerLink,
          child: KeyedSubtree(
            key: _targetKey,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
