import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Placement side for anchored overlays such as popovers, tooltips, and menus.
enum ShadSide { top, right, bottom, left }

/// Alignment along the cross axis of an anchored overlay.
enum ShadAlign { start, center, end }

/// Anchored overlay portal used by Popover, Tooltip, HoverCard, Select,
/// DropdownMenu, Combobox, Menubar, NavigationMenu, and ContextMenu.
///
/// Renders [overlayBuilder] in the nearest overlay anchored to [child],
/// supporting [side], [align], [sideOffset], [alignOffset], outside-tap
/// dismissal, and Escape key dismissal.
///
/// The overlay is responsive on every screen size (matching Radix /
/// floating-ui `avoidCollisions`): when [avoidCollisions] is `true` (the
/// default) it flips to the opposite [side] when there is not enough room,
/// shifts along the cross axis to stay on screen, and constrains its maximum
/// size to the visible viewport, minus safe areas, the on-screen keyboard and
/// [collisionPadding]. The anchor is tracked every frame, so the overlay
/// follows its trigger while scrolling or resizing the window.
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
    this.avoidCollisions = true,
    this.collisionPadding = 8.0,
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

  /// Flips, shifts, and size-constrains the overlay so it stays inside the
  /// visible viewport. Defaults to `true`.
  final bool avoidCollisions;

  /// Minimum distance kept between the overlay and the viewport edges when
  /// [avoidCollisions] is `true`. Defaults to `8.0`.
  final double collisionPadding;

  @override
  State<ShadPortal> createState() => _ShadPortalState();
}

class _ShadPortalState extends State<ShadPortal> {
  final OverlayPortalController _controller = OverlayPortalController();
  late final Object _groupId = widget.groupId ?? Object();

  @override
  void initState() {
    super.initState();
    _controller.show();
  }

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;

    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _controller,
      overlayChildBuilder: (overlayContext, info) {
        if (!widget.open) {
          return const SizedBox.shrink();
        }
        Widget content = widget.overlayBuilder(overlayContext);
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

        final targetRect = MatrixUtils.transformRect(
          info.childPaintTransform,
          Offset.zero & info.childSize,
        );
        final safePadding =
            MediaQuery.maybePaddingOf(overlayContext) ?? EdgeInsets.zero;
        final keyboard =
            MediaQuery.maybeViewInsetsOf(overlayContext) ?? EdgeInsets.zero;
        final viewport = widget.avoidCollisions
            ? _deflateSafely(
                Offset.zero & info.overlaySize,
                EdgeInsets.fromLTRB(
                  safePadding.left + widget.collisionPadding,
                  safePadding.top + widget.collisionPadding,
                  safePadding.right + widget.collisionPadding,
                  math.max(safePadding.bottom, keyboard.bottom) +
                      widget.collisionPadding,
                ),
              )
            : Rect.largest;

        return _ShadAnchoredLayout(
          targetRect: targetRect,
          viewport: viewport,
          side: widget.side,
          align: widget.align,
          sideOffset: widget.sideOffset,
          alignOffset: widget.alignOffset,
          textDirection: textDirection,
          minWidth: widget.matchTargetWidth ? targetRect.width : 0.0,
          avoidCollisions: widget.avoidCollisions,
          child: content,
        );
      },
      child: TapRegion(groupId: _groupId, child: widget.child),
    );
  }
}

Rect _deflateSafely(Rect rect, EdgeInsets insets) {
  final left = rect.left + insets.left;
  final top = rect.top + insets.top;
  final right = math.max(left, rect.right - insets.right);
  final bottom = math.max(top, rect.bottom - insets.bottom);
  return Rect.fromLTRB(left, top, right, bottom);
}

/// Positions a single child next to [targetRect] inside [viewport], flipping
/// and shifting it to avoid collisions with the viewport edges.
class _ShadAnchoredLayout extends SingleChildRenderObjectWidget {
  const _ShadAnchoredLayout({
    required this.targetRect,
    required this.viewport,
    required this.side,
    required this.align,
    required this.sideOffset,
    required this.alignOffset,
    required this.textDirection,
    required this.minWidth,
    required this.avoidCollisions,
    super.child,
  });

  final Rect targetRect;
  final Rect viewport;
  final ShadSide side;
  final ShadAlign align;
  final double sideOffset;
  final double alignOffset;
  final TextDirection textDirection;
  final double minWidth;
  final bool avoidCollisions;

  @override
  _RenderShadAnchoredLayout createRenderObject(BuildContext context) {
    return _RenderShadAnchoredLayout(
      targetRect: targetRect,
      viewport: viewport,
      side: side,
      align: align,
      sideOffset: sideOffset,
      alignOffset: alignOffset,
      textDirection: textDirection,
      minWidth: minWidth,
      avoidCollisions: avoidCollisions,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShadAnchoredLayout renderObject,
  ) {
    renderObject
      ..targetRect = targetRect
      ..viewport = viewport
      ..side = side
      ..align = align
      ..sideOffset = sideOffset
      ..alignOffset = alignOffset
      ..textDirection = textDirection
      ..minWidth = minWidth
      ..avoidCollisions = avoidCollisions;
  }
}

class _RenderShadAnchoredLayout extends RenderShiftedBox {
  _RenderShadAnchoredLayout({
    required this._targetRect,
    required this._viewport,
    required this._side,
    required this._align,
    required this._sideOffset,
    required this._alignOffset,
    required this._textDirection,
    required this._minWidth,
    required this._avoidCollisions,
  }) : super(null);

  Rect _targetRect;
  set targetRect(Rect value) {
    if (value == _targetRect) return;
    _targetRect = value;
    markNeedsLayout();
  }

  Rect _viewport;
  set viewport(Rect value) {
    if (value == _viewport) return;
    _viewport = value;
    markNeedsLayout();
  }

  ShadSide _side;
  set side(ShadSide value) {
    if (value == _side) return;
    _side = value;
    markNeedsLayout();
  }

  ShadAlign _align;
  set align(ShadAlign value) {
    if (value == _align) return;
    _align = value;
    markNeedsLayout();
  }

  double _sideOffset;
  set sideOffset(double value) {
    if (value == _sideOffset) return;
    _sideOffset = value;
    markNeedsLayout();
  }

  double _alignOffset;
  set alignOffset(double value) {
    if (value == _alignOffset) return;
    _alignOffset = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _minWidth;
  set minWidth(double value) {
    if (value == _minWidth) return;
    _minWidth = value;
    markNeedsLayout();
  }

  bool _avoidCollisions;
  set avoidCollisions(bool value) {
    if (value == _avoidCollisions) return;
    _avoidCollisions = value;
    markNeedsLayout();
  }

  bool get _isVertical => _side == ShadSide.top || _side == ShadSide.bottom;

  /// Physical side after resolving RTL is not needed for top/bottom; left and
  /// right are already physical in [ShadSide].
  ShadSide get _opposite => switch (_side) {
    ShadSide.top => ShadSide.bottom,
    ShadSide.bottom => ShadSide.top,
    ShadSide.left => ShadSide.right,
    ShadSide.right => ShadSide.left,
  };

  double _spaceOn(ShadSide side) {
    final space = switch (side) {
      ShadSide.top => _targetRect.top - _viewport.top,
      ShadSide.bottom => _viewport.bottom - _targetRect.bottom,
      ShadSide.left => _targetRect.left - _viewport.left,
      ShadSide.right => _viewport.right - _targetRect.right,
    };
    return math.max(0.0, space - _sideOffset);
  }

  BoxConstraints _childConstraints(double mainAxisMax) {
    if (!_avoidCollisions) {
      return BoxConstraints(minWidth: _minWidth);
    }
    final maxWidth = _isVertical
        ? _viewport.width
        : math.min(_viewport.width, mainAxisMax);
    final maxHeight = _isVertical
        ? math.min(_viewport.height, mainAxisMax)
        : _viewport.height;
    return BoxConstraints(
      minWidth: math.min(_minWidth, maxWidth),
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final child = this.child;
    if (child == null) return;

    var side = _side;
    if (!_avoidCollisions) {
      child.layout(_childConstraints(double.infinity), parentUsesSize: true);
    } else {
      final preferred = _spaceOn(_side);
      final opposite = _spaceOn(_opposite);
      // Measure the natural size within the whole viewport first.
      child.layout(_childConstraints(double.infinity), parentUsesSize: true);
      final needed = _isVertical ? child.size.height : child.size.width;
      if (needed > preferred && opposite > preferred) {
        side = _opposite;
      }
      final available = side == _side ? preferred : opposite;
      // Shrink (and let the content scroll) along the vertical axis when the
      // remaining room is still useful. Otherwise keep the natural size and
      // let the cross-axis clamp shift it over the anchor, like floating-ui.
      if (_isVertical &&
          needed > available &&
          available >= math.min(needed, _minUsefulExtent)) {
        child.layout(_childConstraints(available), parentUsesSize: true);
      }
    }

    final childSize = child.size;
    final isRtl = _textDirection == TextDirection.rtl;
    double dx;
    double dy;

    double alignCross(double start, double end, double extent, bool flip) {
      final align = switch (_align) {
        ShadAlign.start => flip ? ShadAlign.end : ShadAlign.start,
        ShadAlign.center => ShadAlign.center,
        ShadAlign.end => flip ? ShadAlign.start : ShadAlign.end,
      };
      return switch (align) {
        ShadAlign.start => start,
        ShadAlign.center => (start + end) / 2 - extent / 2,
        ShadAlign.end => end - extent,
      };
    }

    switch (side) {
      case ShadSide.top:
      case ShadSide.bottom:
        dx =
            alignCross(
              _targetRect.left,
              _targetRect.right,
              childSize.width,
              isRtl,
            ) +
            _alignOffset;
        dy = side == ShadSide.bottom
            ? _targetRect.bottom + _sideOffset
            : _targetRect.top - _sideOffset - childSize.height;
      case ShadSide.left:
      case ShadSide.right:
        dy =
            alignCross(
              _targetRect.top,
              _targetRect.bottom,
              childSize.height,
              false,
            ) +
            _alignOffset;
        dx = side == ShadSide.right
            ? _targetRect.right + _sideOffset
            : _targetRect.left - _sideOffset - childSize.width;
    }

    if (_avoidCollisions) {
      dx = _clamp(dx, _viewport.left, _viewport.right - childSize.width);
      dy = _clamp(dy, _viewport.top, _viewport.bottom - childSize.height);
    }

    (child.parentData! as BoxParentData).offset = Offset(dx, dy);
  }

  /// Smallest height worth shrinking to before overlapping the anchor.
  static const double _minUsefulExtent = 120.0;

  static double _clamp(double value, double min, double max) {
    if (max < min) return min;
    return value.clamp(min, max);
  }
}
