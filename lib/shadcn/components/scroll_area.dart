import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_scroll_fade.dart';

/// Axis orientation for [ShadScrollBar].
enum ShadScrollBarOrientation { vertical, horizontal }

/// Styled scrollbar matching shadcn/ui `ScrollBar`.
///
/// Uses pure Flutter [RawScrollbar] with pill thumb styling and automatic RTL
/// placement for vertical scrollbars.
class ShadScrollBar extends StatelessWidget {
  const ShadScrollBar({
    super.key,
    this.controller,
    this.orientation = ShadScrollBarOrientation.vertical,
    this.thumbVisibility = false,
    this.thickness = 6.0,
    this.radius,
    required this.child,
    this.thumbColor,
    this.trackVisibility = false,
    this.trackColor,
    this.trackBorderColor,
    this.interactive = true,
    this.mainAxisMargin = 2.0,
    this.crossAxisMargin = 2.0,
    this.scrollbarOrientation,
  });

  final ScrollController? controller;
  final ShadScrollBarOrientation orientation;
  final bool thumbVisibility;
  final double thickness;
  final Radius? radius;
  final Widget child;
  final Color? thumbColor;
  final bool trackVisibility;
  final Color? trackColor;
  final Color? trackBorderColor;
  final bool interactive;
  final double mainAxisMargin;
  final double crossAxisMargin;

  /// Explicit edge placement override. When omitted, horizontal bars sit at
  /// [ScrollbarOrientation.bottom] and vertical bars automatically mirror
  /// between right (LTR) and left (RTL).
  final ScrollbarOrientation? scrollbarOrientation;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final expectedAxis = orientation == ShadScrollBarOrientation.horizontal
        ? Axis.horizontal
        : Axis.vertical;
    final effectiveOrientation =
        scrollbarOrientation ??
        (orientation == ShadScrollBarOrientation.horizontal
            ? ScrollbarOrientation.bottom
            : null);

    return RawScrollbar(
      controller: controller,
      thumbVisibility: thumbVisibility,
      trackVisibility: trackVisibility,
      thickness: thickness,
      radius: radius ?? Radius.circular(theme.radii.full),
      thumbColor: thumbColor ?? theme.colors.border,
      trackColor: trackColor,
      trackBorderColor: trackBorderColor,
      interactive: interactive,
      mainAxisMargin: mainAxisMargin,
      crossAxisMargin: crossAxisMargin,
      scrollbarOrientation: effectiveOrientation,
      notificationPredicate: (notification) =>
          notification.depth == 0 && notification.metrics.axis == expectedAxis,
      child: child,
    );
  }
}

/// Custom-styled scrollable viewport matching shadcn/ui `ScrollArea`.
///
/// Wraps [child] in a [SingleChildScrollView] paired with [ShadScrollBar] and
/// optional scroll-aware edge fading via [ShadScrollFade].
class ShadScrollArea extends StatefulWidget {
  const ShadScrollArea({
    super.key,
    required this.child,
    this.controller,
    this.scrollDirection = Axis.vertical,
    this.thumbVisibility = false,
    this.fade = false,
    this.fadeSize,
    this.padding,
    this.physics,
    this.width,
    this.height,
    this.borderRadius,
    this.bordered = false,
    this.backgroundColor,
    this.borderColor,
    this.thumbColor,
    this.scrollbarThickness = 6.0,
    this.scrollbarRadius,
  });

  final Widget child;
  final ScrollController? controller;
  final Axis scrollDirection;
  final bool thumbVisibility;

  /// Enables scroll-aware edge fading via [ShadScrollFade].
  final bool fade;

  final double? fadeSize;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final double? width;
  final double? height;
  final BorderRadiusGeometry? borderRadius;

  /// Draws a 1px theme border around the scroll viewport (`rounded-md border`).
  final bool bordered;

  final Color? backgroundColor;
  final Color? borderColor;
  final Color? thumbColor;
  final double scrollbarThickness;
  final Radius? scrollbarRadius;

  @override
  State<ShadScrollArea> createState() => _ShadScrollAreaState();
}

class _ShadScrollAreaState extends State<ShadScrollArea> {
  ScrollController? _internalController;

  ScrollController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = ScrollController();
    }
  }

  @override
  void didUpdateWidget(ShadScrollArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == null && widget.controller != null) {
      _internalController?.dispose();
      _internalController = null;
    } else if (oldWidget.controller != null && widget.controller == null) {
      _internalController = ScrollController();
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveRadius =
        widget.borderRadius ??
        (widget.bordered ? theme.radii.borderRadiusMd : BorderRadius.zero);
    final barOrientation = widget.scrollDirection == Axis.horizontal
        ? ShadScrollBarOrientation.horizontal
        : ShadScrollBarOrientation.vertical;

    Widget scrollable = ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        controller: _effectiveController,
        primary: false,
        scrollDirection: widget.scrollDirection,
        padding: widget.padding,
        physics: widget.physics,
        child: widget.child,
      ),
    );

    if (widget.fade) {
      scrollable = ShadScrollFade(
        axis: widget.scrollDirection == Axis.horizontal
            ? ShadScrollFadeAxis.horizontal
            : ShadScrollFadeAxis.vertical,
        fadeSize: widget.fadeSize,
        child: scrollable,
      );
    }

    Widget content = ShadScrollBar(
      controller: _effectiveController,
      orientation: barOrientation,
      thumbVisibility: widget.thumbVisibility,
      thickness: widget.scrollbarThickness,
      radius: widget.scrollbarRadius,
      thumbColor: widget.thumbColor,
      child: scrollable,
    );

    if (effectiveRadius != BorderRadius.zero) {
      content = ClipRRect(borderRadius: effectiveRadius, child: content);
    }

    return Container(
      width: widget.width,
      height: widget.height,
      decoration:
          (widget.bordered ||
              widget.backgroundColor != null ||
              widget.borderColor != null)
          ? BoxDecoration(
              color: widget.backgroundColor,
              borderRadius: effectiveRadius,
              border: (widget.bordered || widget.borderColor != null)
                  ? Border.all(color: widget.borderColor ?? theme.colors.border)
                  : null,
            )
          : null,
      child: content,
    );
  }
}
