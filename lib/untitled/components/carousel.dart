import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../utils/uui_decorations.dart';
import 'pagination.dart';

/// Size of the [UuiCarousel] controls.
enum UuiCarouselSize { md, lg }

/// Untitled UI carousel: swipeable slides with previous / next arrows and a
/// framed dot indicator.
///
/// Slides are separated by [gap] and clipped to [itemRadius]. Use the left
/// and right arrow keys while the carousel has focus to change slides.
class UuiCarousel extends StatefulWidget {
  const UuiCarousel({
    super.key,
    required this.children,
    this.size = UuiCarouselSize.md,
    this.aspectRatio = 1.6,
    this.maxWidth = 640,
    this.gap = 8,
    this.itemRadius = 12,
    this.showArrows = true,
    this.showIndicator = true,
    this.indicatorIsBrand = false,
    this.loop = false,
    this.initialIndex = 0,
    this.onIndexChanged,
    this.semanticLabel,
  });

  /// The slides, usually images with `BoxFit.cover`.
  final List<Widget> children;
  final UuiCarouselSize size;

  /// Width / height of the carousel; null to fill the parent's height.
  final double? aspectRatio;

  /// Maximum width (`max-w-160`); null for no limit.
  final double? maxWidth;
  final double gap;
  final double itemRadius;
  final bool showArrows;
  final bool showIndicator;

  /// Use the light dot style for brand-colored slides.
  final bool indicatorIsBrand;

  /// Wrap around from the last slide to the first and vice versa.
  final bool loop;
  final int initialIndex;
  final ValueChanged<int>? onIndexChanged;
  final String? semanticLabel;

  @override
  State<UuiCarousel> createState() => UuiCarouselState();
}

/// State of a [UuiCarousel]; use a `GlobalKey<UuiCarouselState>` to drive it.
class UuiCarouselState extends State<UuiCarousel> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  /// The index of the current slide.
  int get index => _index;

  int get _count => widget.children.length;
  bool get canScrollPrev => widget.loop ? _count > 1 : _index > 0;
  bool get canScrollNext => widget.loop ? _count > 1 : _index < _count - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Animates to slide [index].
  void scrollTo(int index) {
    if (_count == 0) return;
    final target = index % _count;
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void scrollPrev() {
    if (canScrollPrev) scrollTo(_index - 1);
  }

  void scrollNext() {
    if (canScrollNext) scrollTo(_index + 1);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      rtl ? scrollNext() : scrollPrev();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      rtl ? scrollPrev() : scrollNext();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final lg = widget.size == UuiCarouselSize.lg;
    final inset = lg ? 20.0 : 16.0;

    Widget content = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final pages = PageView.builder(
          controller: _controller,
          itemCount: _count,
          onPageChanged: (i) {
            setState(() => _index = i);
            widget.onIndexChanged?.call(i);
          },
          itemBuilder: (context, i) => Padding(
            padding: EdgeInsetsDirectional.only(end: widget.gap),
            child: Semantics(
              container: true,
              label: 'Slide ${i + 1} of $_count',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.itemRadius),
                child: SizedBox.expand(child: widget.children[i]),
              ),
            ),
          ),
        );
        // Widen the viewport by the gap so each slide keeps the full width
        // and the gap only shows between slides.
        return ClipRect(
          child: OverflowBox(
            alignment: AlignmentDirectional.centerStart,
            minWidth: width + widget.gap,
            maxWidth: width + widget.gap,
            child: pages,
          ),
        );
      },
    );

    content = Stack(
      children: [
        Positioned.fill(child: content),
        if (widget.showArrows && _count > 1) ...[
          PositionedDirectional(
            start: inset,
            top: 0,
            bottom: 0,
            child: Center(
              child: _ArrowButton(
                previous: true,
                large: lg,
                onPressed: canScrollPrev ? scrollPrev : null,
              ),
            ),
          ),
          PositionedDirectional(
            end: inset,
            top: 0,
            bottom: 0,
            child: Center(
              child: _ArrowButton(
                previous: false,
                large: lg,
                onPressed: canScrollNext ? scrollNext : null,
              ),
            ),
          ),
        ],
        if (widget.showIndicator && _count > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: inset,
            child: Center(
              child: UuiPaginationDot(
                page: _index + 1,
                total: _count,
                framed: true,
                isBrand: widget.indicatorIsBrand,
                size: lg
                    ? UuiPaginationIndicatorSize.lg
                    : UuiPaginationIndicatorSize.md,
                onPageChange: (p) => scrollTo(p - 1),
              ),
            ),
          ),
      ],
    );

    if (widget.aspectRatio != null) {
      content = AspectRatio(aspectRatio: widget.aspectRatio!, child: content);
    }
    if (widget.maxWidth != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.maxWidth!),
        child: content,
      );
    }
    return Semantics(
      container: true,
      label: widget.semanticLabel ?? 'Carousel',
      child: Focus(onKeyEvent: _onKey, child: content),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.previous,
    required this.large,
    required this.onPressed,
  });

  final bool previous;
  final bool large;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final double dimension = large ? 44 : 36;
    return ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      semanticButton: true,
      semanticLabel: previous ? 'Previous slide' : 'Next slide',
      cursor: onPressed == null
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      builder: (context, state) => UuiFocusOutline(
        visible: uuiFocusVisible(state.focused),
        borderRadius: BorderRadius.circular(dimension / 2),
        color: c.focusRing,
        child: Opacity(
          opacity: onPressed == null ? 0.5 : 1,
          child: ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: Container(
                width: dimension,
                height: dimension,
                alignment: Alignment.center,
                color: c.alphaWhite.withValues(alpha: c.alphaWhite.a * 0.9),
                child: UuiIcon(
                  previous ? UuiIcons.chevronLeft : UuiIcons.chevronRight,
                  size: large ? 24 : 20,
                  color: c.fgSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
