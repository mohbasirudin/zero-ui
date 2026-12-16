import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../utils/shad_icons.dart';
import 'button.dart';

/// Scroll axis orientation for [ShadCarousel].
enum ShadCarouselOrientation {
  horizontal,
  vertical,
}

/// Slide alignment within the carousel viewport.
enum ShadCarouselAlign {
  start,
  center,
  end,
}

/// Configuration options for [ShadCarousel], mirroring Embla carousel options.
@immutable
class ShadCarouselOptions {
  const ShadCarouselOptions({
    this.loop = false,
    this.align = ShadCarouselAlign.center,
    this.slidesToScroll = 1,
    this.viewportFraction = 1.0,
    this.initialPage = 0,
    this.direction,
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeInOutCubic,
    this.dragEnabled = true,
  })  : assert(slidesToScroll >= 1, 'slidesToScroll must be at least 1.'),
        assert(
          viewportFraction > 0.0 && viewportFraction <= 1.0,
          'viewportFraction must be in (0.0, 1.0].',
        ),
        assert(initialPage >= 0, 'initialPage must be non-negative.');

  /// Wraps seamlessly from the last slide back to the first (and vice versa).
  final bool loop;

  /// Slide alignment inside the viewport (`start`, `center`, or `end`).
  final ShadCarouselAlign align;

  /// Number of slides to advance or rewind per next/previous action.
  final int slidesToScroll;

  /// Fraction of the viewport occupied by each slide (`0 < fraction <= 1.0`).
  final double viewportFraction;

  /// Initial 0-based slide index.
  final int initialPage;

  /// Optional explicit text direction (`ltr` / `rtl`) matching Embla's
  /// `direction` option.
  final TextDirection? direction;

  /// Duration of animated page transitions.
  final Duration animationDuration;

  /// Curve of animated page transitions.
  final Curve animationCurve;

  /// Whether pointer/touch swipe dragging is enabled. Defaults to `true`.
  final bool dragEnabled;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShadCarouselOptions &&
        other.loop == loop &&
        other.align == align &&
        other.slidesToScroll == slidesToScroll &&
        other.viewportFraction == viewportFraction &&
        other.initialPage == initialPage &&
        other.direction == direction &&
        other.animationDuration == animationDuration &&
        other.animationCurve == animationCurve &&
        other.dragEnabled == dragEnabled;
  }

  @override
  int get hashCode => Object.hash(
        loop,
        align,
        slidesToScroll,
        viewportFraction,
        initialPage,
        direction,
        animationDuration,
        animationCurve,
        dragEnabled,
      );
}

/// Imperative API and state notifier for [ShadCarousel], equivalent to
/// shadcn/ui's `CarouselApi`.
class ShadCarouselController extends ChangeNotifier {
  ShadCarouselController({int initialPage = 0})
      : _selectedIndex = math.max(0, initialPage);

  int _selectedIndex;
  int _itemCount = 0;
  bool _loop = false;
  int _slidesToScroll = 1;
  Future<void> Function(int targetIndex, {required bool jump, int? delta})?
      _scrollHandler;

  /// Zero-based index of the currently selected slide.
  int get selectedIndex => _selectedIndex;

  /// Total number of slides currently in the carousel.
  int get itemCount => _itemCount;

  /// Whether scrolling to the previous slide is currently possible.
  bool get canScrollPrev {
    if (_itemCount <= 1) return false;
    return _loop || _selectedIndex > 0;
  }

  /// Whether scrolling to the next slide is currently possible.
  bool get canScrollNext {
    if (_itemCount <= 1) return false;
    return _loop || _selectedIndex < _itemCount - 1;
  }

  void _configure({
    required bool loop,
    required int slidesToScroll,
    required Future<void> Function(
      int targetIndex, {
      required bool jump,
      int? delta,
    }) scrollHandler,
  }) {
    _loop = loop;
    _slidesToScroll = slidesToScroll;
    _scrollHandler = scrollHandler;
  }

  void _syncItemCount(int count, {bool notify = false}) {
    if (_itemCount == count) return;
    _itemCount = count;
    if (_itemCount > 0 && _selectedIndex >= _itemCount) {
      _selectedIndex = _itemCount - 1;
    } else if (_itemCount == 0) {
      _selectedIndex = 0;
    }
    if (notify) {
      notifyListeners();
    }
  }

  void _updateSelectedIndex(int nextIndex, {bool notify = true}) {
    if (_itemCount <= 0) return;
    final normalized = _loop
        ? ((nextIndex % _itemCount) + _itemCount) % _itemCount
        : nextIndex.clamp(0, _itemCount - 1);
    if (_selectedIndex == normalized) return;
    _selectedIndex = normalized;
    if (notify) {
      notifyListeners();
    }
  }

  void _detach() {
    _scrollHandler = null;
  }

  /// Advances the carousel by [ShadCarouselOptions.slidesToScroll] slides.
  Future<void> scrollNext() async {
    if (!canScrollNext || _itemCount <= 0) return;
    final target = _loop
        ? (_selectedIndex + _slidesToScroll) % _itemCount
        : math.min(_itemCount - 1, _selectedIndex + _slidesToScroll);
    final handler = _scrollHandler;
    if (handler != null) {
      await handler(target, jump: false, delta: _slidesToScroll);
    } else {
      _updateSelectedIndex(target);
    }
  }

  /// Moves the carousel backward by [ShadCarouselOptions.slidesToScroll] slides.
  Future<void> scrollPrev() async {
    if (!canScrollPrev || _itemCount <= 0) return;
    final target = _loop
        ? ((_selectedIndex - _slidesToScroll) % _itemCount + _itemCount) %
            _itemCount
        : math.max(0, _selectedIndex - _slidesToScroll);
    final handler = _scrollHandler;
    if (handler != null) {
      await handler(target, jump: false, delta: -_slidesToScroll);
    } else {
      _updateSelectedIndex(target);
    }
  }

  /// Scrolls smoothly (or jumps when [jump] is `true`) to slide [index].
  Future<void> scrollTo(int index, {bool jump = false}) async {
    if (_itemCount <= 0) return;
    final target = _loop
        ? ((index % _itemCount) + _itemCount) % _itemCount
        : index.clamp(0, _itemCount - 1);
    final handler = _scrollHandler;
    if (handler != null) {
      await handler(target, jump: jump);
    } else {
      _updateSelectedIndex(target);
    }
  }

  /// Immediately jumps without animation to slide [index].
  void jumpTo(int index) {
    scrollTo(index, jump: true);
  }
}

class _ShadCarouselScope extends InheritedWidget {
  const _ShadCarouselScope({
    required this.orientation,
    required this.opts,
    required this.controller,
    required this.pageController,
    required this.loopBase,
    required this.onSyncContent,
    required this.onUserPageChanged,
    required super.child,
  });

  final ShadCarouselOrientation orientation;
  final ShadCarouselOptions opts;
  final ShadCarouselController controller;
  final PageController pageController;
  final int loopBase;
  final void Function(int itemCount, double? itemBasis) onSyncContent;
  final ValueChanged<int> onUserPageChanged;

  static _ShadCarouselScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadCarouselScope>();
  }

  @override
  bool updateShouldNotify(_ShadCarouselScope oldWidget) {
    return orientation != oldWidget.orientation ||
        opts != oldWidget.opts ||
        controller != oldWidget.controller ||
        pageController != oldWidget.pageController ||
        loopBase != oldWidget.loopBase;
  }
}

/// Accessible horizontal or vertical carousel with swipe motion, keyboard
/// navigation, loop mode, custom alignment/viewportFraction, RTL support, and
/// an imperative [ShadCarouselController] API — matching shadcn/ui `Carousel`.
class ShadCarousel extends StatefulWidget {
  const ShadCarousel({
    super.key,
    this.orientation = ShadCarouselOrientation.horizontal,
    this.opts = const ShadCarouselOptions(),
    this.controller,
    this.onApiCreated,
    this.onPageChanged,
    this.textDirection,
    this.buttonGap = 8.0,
    this.focusNode,
    this.semanticLabel,
    this.child,
    this.children,
  }) : assert(
          child != null || children != null,
          'Either child or children must be provided.',
        );

  /// Primary scroll axis (`horizontal` or `vertical`).
  final ShadCarouselOrientation orientation;

  /// Carousel behavior options (`loop`, `align`, `slidesToScroll`,
  /// `viewportFraction`, `initialPage`, `direction`).
  final ShadCarouselOptions opts;

  /// Optional external controller (equivalent to `CarouselApi`).
  final ShadCarouselController? controller;

  /// Invoked once the [ShadCarouselController] is initialized (equivalent to
  /// shadcn's `setApi`).
  final ValueChanged<ShadCarouselController>? onApiCreated;

  /// Optional callback notified whenever the active slide index changes.
  final ValueChanged<int>? onPageChanged;

  /// Optional explicit text direction override (`ltr` / `rtl`).
  final TextDirection? textDirection;

  /// Gap between navigation buttons and content when using [children].
  final double buttonGap;

  /// Optional focus node for keyboard arrow navigation.
  final FocusNode? focusNode;

  /// Accessible region label for screen readers.
  final String? semanticLabel;

  /// Custom layout child (alternative to [children]).
  final Widget? child;

  /// Composable children such as `[ShadCarouselContent(...), ShadCarouselPrevious(), ShadCarouselNext()]`.
  final List<Widget>? children;

  @override
  State<ShadCarousel> createState() => _ShadCarouselState();
}

class _ShadCarouselState extends State<ShadCarousel> {
  static const int _loopMultiplier = 1000;

  ShadCarouselController? _internalController;
  late PageController _pageController;
  int _virtualPage = 0;
  int _loopBase = 0;
  double _activeViewportFraction = 1.0;
  bool _isProgrammaticScroll = false;

  ShadCarouselController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = ShadCarouselController(
        initialPage: widget.opts.initialPage,
      );
    } else if (widget.opts.initialPage > 0 &&
        widget.controller!.selectedIndex == 0) {
      widget.controller!._selectedIndex = widget.opts.initialPage;
    }

    final initialCount = _scanInitialItemCount();
    final initialBasis = _scanInitialBasis();
    _activeViewportFraction = _resolveViewportFraction(initialBasis);
    _effectiveController._syncItemCount(initialCount, notify: false);
    _initPageController(initialCount);
    _configureController();

    if (widget.onApiCreated != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onApiCreated?.call(_effectiveController);
        }
      });
    }
  }

  int _scanInitialItemCount() {
    final content = _findCarouselContent(widget.child, widget.children);
    return content?.children.length ?? 0;
  }

  double? _scanInitialBasis() {
    final content = _findCarouselContent(widget.child, widget.children);
    if (content == null) return null;
    for (final item in content.children) {
      if (item is ShadCarouselItem && item.basis != null) {
        return item.basis;
      }
    }
    return null;
  }

  ShadCarouselContent? _findCarouselContent(
    Widget? child,
    List<Widget>? children,
  ) {
    if (child is ShadCarouselContent) return child;
    if (children != null) {
      for (final c in children) {
        if (c is ShadCarouselContent) return c;
      }
    }
    if (child is SingleChildRenderObjectWidget) {
      return _findCarouselContent(child.child, null);
    }
    if (child is MultiChildRenderObjectWidget) {
      return _findCarouselContent(null, child.children);
    }
    return null;
  }

  double _resolveViewportFraction(double? itemBasis) {
    if (widget.opts.viewportFraction != 1.0) {
      return widget.opts.viewportFraction;
    }
    if (itemBasis != null && itemBasis > 0.0 && itemBasis <= 1.0) {
      return itemBasis;
    }
    return 1.0;
  }

  void _initPageController(int itemCount) {
    final initialIdx = itemCount > 0
        ? _effectiveController.selectedIndex.clamp(0, itemCount - 1)
        : 0;
    _loopBase = (widget.opts.loop && itemCount > 0)
        ? itemCount * _loopMultiplier
        : 0;
    _virtualPage = _loopBase + initialIdx;
    _pageController = PageController(
      initialPage: _virtualPage,
      viewportFraction: _activeViewportFraction,
    );
  }

  void _configureController() {
    _effectiveController._configure(
      loop: widget.opts.loop,
      slidesToScroll: widget.opts.slidesToScroll,
      scrollHandler: _handleScrollTo,
    );
  }

  @override
  void didUpdateWidget(ShadCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?._detach();
      if (oldWidget.controller == null && widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      } else if (oldWidget.controller != null && widget.controller == null) {
        _internalController = ShadCarouselController(
          initialPage: widget.opts.initialPage,
        );
      }
      _configureController();
    } else if (oldWidget.opts.loop != widget.opts.loop ||
        oldWidget.opts.slidesToScroll != widget.opts.slidesToScroll) {
      _configureController();
    }

    final nextFraction = _resolveViewportFraction(_scanInitialBasis());
    if (oldWidget.opts.loop != widget.opts.loop ||
        nextFraction != _activeViewportFraction) {
      _activeViewportFraction = nextFraction;
      _pageController.dispose();
      _initPageController(_effectiveController.itemCount);
    }
  }

  @override
  void dispose() {
    _effectiveController._detach();
    _internalController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _handleSyncContent(int itemCount, double? itemBasis) {
    final prevCount = _effectiveController.itemCount;
    _effectiveController._syncItemCount(itemCount, notify: false);
    if (prevCount == 0 && itemCount > 0 && widget.opts.loop && _loopBase == 0) {
      _loopBase = itemCount * _loopMultiplier;
      _virtualPage = _loopBase + _effectiveController.selectedIndex;
    }
  }

  Future<void> _handleScrollTo(
    int targetIndex, {
    required bool jump,
    int? delta,
  }) async {
    final count = _effectiveController.itemCount;
    if (count <= 0) return;

    int nextVirtual;
    if (widget.opts.loop) {
      if (delta != null) {
        nextVirtual = _virtualPage + delta;
      } else {
        final currentMod = ((_virtualPage % count) + count) % count;
        var diff = targetIndex - currentMod;
        if (diff > count / 2) diff -= count;
        if (diff < -count / 2) diff += count;
        nextVirtual = _virtualPage + diff;
      }
      if (nextVirtual < count) {
        nextVirtual += count * _loopMultiplier;
      }
    } else {
      nextVirtual = targetIndex.clamp(0, count - 1);
    }

    _virtualPage = nextVirtual;
    final normalizedIndex = widget.opts.loop
        ? ((nextVirtual % count) + count) % count
        : nextVirtual;
    final changed = _effectiveController.selectedIndex != normalizedIndex;
    _effectiveController._updateSelectedIndex(normalizedIndex);
    if (changed) {
      widget.onPageChanged?.call(normalizedIndex);
    }

    if (!_pageController.hasClients) return;

    _isProgrammaticScroll = true;
    try {
      if (jump) {
        _pageController.jumpToPage(nextVirtual);
      } else {
        await _pageController.animateToPage(
          nextVirtual,
          duration: widget.opts.animationDuration,
          curve: widget.opts.animationCurve,
        );
      }
    } finally {
      _isProgrammaticScroll = false;
    }
  }

  void _handleUserPageChanged(int rawPage) {
    if (_isProgrammaticScroll) return;
    final count = _effectiveController.itemCount;
    if (count <= 0) return;
    _virtualPage = rawPage;
    final normalized = widget.opts.loop
        ? ((rawPage % count) + count) % count
        : rawPage.clamp(0, count - 1);
    final changed = _effectiveController.selectedIndex != normalized;
    _effectiveController._updateSelectedIndex(normalized);
    if (changed) {
      widget.onPageChanged?.call(normalized);
    }
  }

  KeyEventResult _handleKeyEvent(
    FocusNode node,
    KeyEvent event,
    TextDirection effectiveDir,
  ) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final isHorizontal =
        widget.orientation == ShadCarouselOrientation.horizontal;
    final isRtl = effectiveDir == TextDirection.rtl;

    if (isHorizontal) {
      if (key == LogicalKeyboardKey.arrowRight) {
        if (isRtl) {
          _effectiveController.scrollPrev();
        } else {
          _effectiveController.scrollNext();
        }
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowLeft) {
        if (isRtl) {
          _effectiveController.scrollNext();
        } else {
          _effectiveController.scrollPrev();
        }
        return KeyEventResult.handled;
      }
    } else {
      if (key == LogicalKeyboardKey.arrowDown) {
        _effectiveController.scrollNext();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        _effectiveController.scrollPrev();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  Widget _buildDefaultComposition() {
    final children = widget.children!;
    ShadCarouselPrevious? prev;
    ShadCarouselNext? next;
    final mainChildren = <Widget>[];

    for (final c in children) {
      if (c is ShadCarouselPrevious && prev == null) {
        prev = c;
      } else if (c is ShadCarouselNext && next == null) {
        next = c;
      } else {
        mainChildren.add(c);
      }
    }

    final core = mainChildren.length == 1
        ? mainChildren.first
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: mainChildren,
          );

    if (prev == null && next == null) {
      return core;
    }

    if (widget.orientation == ShadCarouselOrientation.horizontal) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (prev != null) ...[
            prev,
            SizedBox(width: widget.buttonGap),
          ],
          Expanded(child: core),
          if (next != null) ...[
            SizedBox(width: widget.buttonGap),
            next,
          ],
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (prev != null) ...[
          prev,
          SizedBox(height: widget.buttonGap),
        ],
        Flexible(child: core),
        if (next != null) ...[
          SizedBox(height: widget.buttonGap),
          next,
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ambientDir = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final effectiveDir =
        widget.textDirection ?? widget.opts.direction ?? ambientDir;

    Widget content = widget.child ?? _buildDefaultComposition();

    content = _ShadCarouselScope(
      orientation: widget.orientation,
      opts: widget.opts,
      controller: _effectiveController,
      pageController: _pageController,
      loopBase: _loopBase,
      onSyncContent: _handleSyncContent,
      onUserPageChanged: _handleUserPageChanged,
      child: Focus(
        focusNode: widget.focusNode,
        onKeyEvent: (node, event) => _handleKeyEvent(node, event, effectiveDir),
        child: content,
      ),
    );

    if (widget.textDirection != null || widget.opts.direction != null) {
      content = Directionality(
        textDirection: effectiveDir,
        child: content,
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel ?? 'Carousel',
      child: content,
    );
  }
}

/// Scrollable viewport housing [ShadCarouselItem] slides, matching shadcn/ui
/// `CarouselContent`.
class ShadCarouselContent extends StatelessWidget {
  const ShadCarouselContent({
    super.key,
    required this.children,
    this.height,
    this.width,
    this.gap = 0.0,
    this.padding,
    this.physics,
  });

  /// Slide widgets (typically [ShadCarouselItem]).
  final List<Widget> children;

  /// Explicit height of the viewport. Useful for vertical carousels or when
  /// placed inside an unbounded column.
  final double? height;

  /// Optional explicit width of the viewport.
  final double? width;

  /// Spacing applied between slides along the scroll axis.
  final double gap;

  /// Optional inner padding around the viewport.
  final EdgeInsetsGeometry? padding;

  /// Optional scroll physics override.
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    final scope = _ShadCarouselScope.maybeOf(context);
    if (scope == null) {
      return const SizedBox.shrink();
    }

    double? itemBasis;
    for (final c in children) {
      if (c is ShadCarouselItem && c.basis != null) {
        itemBasis = c.basis;
        break;
      }
    }
    scope.onSyncContent(children.length, itemBasis);

    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    final isHorizontal =
        scope.orientation == ShadCarouselOrientation.horizontal;
    final scrollAxis = isHorizontal ? Axis.horizontal : Axis.vertical;
    final effectivePhysics = physics ??
        (scope.opts.dragEnabled
            ? const PageScrollPhysics()
            : const NeverScrollableScrollPhysics());
    final padEnds = scope.opts.align == ShadCarouselAlign.center;

    Widget buildSlide(int rawIndex) {
      final idx = scope.opts.loop
          ? ((rawIndex % children.length) + children.length) % children.length
          : rawIndex;
      Widget slide = children[idx];
      if (gap > 0) {
        slide = Padding(
          padding: isHorizontal
              ? EdgeInsets.symmetric(horizontal: gap / 2.0)
              : EdgeInsets.symmetric(vertical: gap / 2.0),
          child: slide,
        );
      }
      if (scope.opts.align == ShadCarouselAlign.end) {
        slide = Align(
          alignment: isHorizontal
              ? AlignmentDirectional.centerEnd
              : Alignment.bottomCenter,
          child: slide,
        );
      }
      return slide;
    }

    Widget viewport = LayoutBuilder(
      builder: (context, constraints) {
        final effectiveHeight = height ??
            (constraints.hasBoundedHeight
                ? constraints.maxHeight
                : (isHorizontal ? 240.0 : 270.0));
        final effectiveWidth = width ??
            (constraints.hasBoundedWidth ? constraints.maxWidth : 300.0);

        return SizedBox(
          width: effectiveWidth,
          height: effectiveHeight,
          child: PageView.builder(
            controller: scope.pageController,
            scrollDirection: scrollAxis,
            padEnds: padEnds,
            physics: effectivePhysics,
            itemCount: scope.opts.loop ? null : children.length,
            onPageChanged: scope.onUserPageChanged,
            itemBuilder: (context, index) => buildSlide(index),
          ),
        );
      },
    );

    if (padding != null) {
      viewport = Padding(padding: padding!, child: viewport);
    }

    return viewport;
  }
}

/// Individual slide item inside [ShadCarouselContent], matching shadcn/ui
/// `CarouselItem`.
class ShadCarouselItem extends StatelessWidget {
  const ShadCarouselItem({
    super.key,
    required this.child,
    this.basis,
    this.padding,
    this.semanticLabel,
  }) : assert(
          basis == null || (basis > 0.0 && basis <= 1.0),
          'basis must be in (0.0, 1.0].',
        );

  /// Content of this slide.
  final Widget child;

  /// Optional slide viewport fraction (`0 < basis <= 1.0`, e.g. `0.5` for
  /// `basis-1/2` or `1 / 3` for `basis-1/3`).
  final double? basis;

  /// Optional padding around the slide content.
  final EdgeInsetsGeometry? padding;

  /// Optional semantic label for this slide.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget result = child;
    if (padding != null) {
      result = Padding(padding: padding!, child: result);
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      child: result,
    );
  }
}

/// Previous-slide navigation button for [ShadCarousel], matching shadcn/ui
/// `CarouselPrevious`.
class ShadCarouselPrevious extends StatelessWidget {
  const ShadCarouselPrevious({
    super.key,
    this.variant = ShadButtonVariant.outline,
    this.size = ShadButtonSize.iconSm,
    this.icon,
    this.semanticLabel = 'Previous slide',
  });

  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final Widget? icon;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scope = _ShadCarouselScope.maybeOf(context);
    if (scope == null) {
      return ShadButton(
        variant: variant,
        size: size,
        rounded: true,
        disabled: true,
        semanticLabel: semanticLabel,
        child: icon ?? const ShadIcon(ShadIconData.arrowLeft, size: 16.0),
      );
    }

    final isHorizontal =
        scope.orientation == ShadCarouselOrientation.horizontal;
    final isRtl =
        (Directionality.maybeOf(context) ?? TextDirection.ltr) ==
            TextDirection.rtl;

    final defaultIcon = isHorizontal
        ? (isRtl ? ShadIconData.arrowRight : ShadIconData.arrowLeft)
        : ShadIconData.arrowUp;

    return ListenableBuilder(
      listenable: scope.controller,
      builder: (context, _) {
        final enabled = scope.controller.canScrollPrev;
        return ShadButton(
          variant: variant,
          size: size,
          rounded: true,
          disabled: !enabled,
          semanticLabel: semanticLabel,
          onPressed: enabled ? () => scope.controller.scrollPrev() : null,
          child: icon ?? ShadIcon(defaultIcon, size: 16.0),
        );
      },
    );
  }
}

/// Next-slide navigation button for [ShadCarousel], matching shadcn/ui
/// `CarouselNext`.
class ShadCarouselNext extends StatelessWidget {
  const ShadCarouselNext({
    super.key,
    this.variant = ShadButtonVariant.outline,
    this.size = ShadButtonSize.iconSm,
    this.icon,
    this.semanticLabel = 'Next slide',
  });

  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final Widget? icon;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scope = _ShadCarouselScope.maybeOf(context);
    if (scope == null) {
      return ShadButton(
        variant: variant,
        size: size,
        rounded: true,
        disabled: true,
        semanticLabel: semanticLabel,
        child: icon ?? const ShadIcon(ShadIconData.arrowRight, size: 16.0),
      );
    }

    final isHorizontal =
        scope.orientation == ShadCarouselOrientation.horizontal;
    final isRtl =
        (Directionality.maybeOf(context) ?? TextDirection.ltr) ==
            TextDirection.rtl;

    final defaultIcon = isHorizontal
        ? (isRtl ? ShadIconData.arrowLeft : ShadIconData.arrowRight)
        : ShadIconData.arrowDown;

    return ListenableBuilder(
      listenable: scope.controller,
      builder: (context, _) {
        final enabled = scope.controller.canScrollNext;
        return ShadButton(
          variant: variant,
          size: size,
          rounded: true,
          disabled: !enabled,
          semanticLabel: semanticLabel,
          onPressed: enabled ? () => scope.controller.scrollNext() : null,
          child: icon ?? ShadIcon(defaultIcon, size: 16.0),
        );
      },
    );
  }
}
