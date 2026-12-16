import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_scroll_fade.dart';
import 'button.dart';

/// Opening scroll position for a [ShadMessageScrollerProvider] transcript.
enum ShadMessageScrollerPosition {
  /// Open at the top of the transcript.
  start,

  /// Open at the absolute bottom of the transcript.
  end,

  /// Open at the last item marked with `scrollAnchor: true`, falling back to
  /// [end] when no anchor exists or the anchored turn already fits.
  lastAnchor,
}

/// Alignment options when programmatically scrolling to an item via
/// [ShadMessageScrollerController.scrollToItem].
enum ShadMessageScrollerAlign { start, center, end, nearest }

/// Target edge for [ShadMessageScrollerButton].
enum ShadMessageScrollerButtonDirection { start, end }

class _ShadRegisteredItem {
  _ShadRegisteredItem({
    required this.id,
    required this.scrollAnchor,
    required this.context,
  });

  final String id;
  bool scrollAnchor;
  BuildContext context;
}

class _ShadQueuedJump {
  const _ShadQueuedJump({
    required this.id,
    required this.align,
    required this.animate,
    required this.duration,
    required this.curve,
    required this.scrollMargin,
  });

  final String id;
  final ShadMessageScrollerAlign align;
  final bool animate;
  final Duration duration;
  final Curve curve;
  final double? scrollMargin;
}

/// Controller owning scroll state, turn anchoring, follow-output, prepend
/// scroll preservation, programmatic jumps, and visibility tracking for
/// [ShadMessageScroller].
class ShadMessageScrollerController extends ChangeNotifier {
  ShadMessageScrollerController({
    ScrollController? scrollController,
    bool autoScroll = false,
    ShadMessageScrollerPosition defaultScrollPosition =
        ShadMessageScrollerPosition.end,
    this._scrollEdgeThreshold = 8.0,
    this._scrollMargin = 0.0,
    this._scrollPreviousItemPeek = 64.0,
    this._preserveScrollOnPrepend = true,
  }) : _ownsScrollController = scrollController == null,
       scrollController = scrollController ?? ScrollController(),
       _autoScroll = autoScroll,
       _defaultScrollPosition = defaultScrollPosition,
       _isFollowing = autoScroll,
       _isPendingInitialScroll =
           defaultScrollPosition != ShadMessageScrollerPosition.start {
    this.scrollController.addListener(_handleScrollPositionChanged);
  }

  final bool _ownsScrollController;

  /// Underlying [ScrollController] attached to [ShadMessageScrollerViewport].
  final ScrollController scrollController;

  final GlobalKey _viewportKey = GlobalKey();
  final Map<String, _ShadRegisteredItem> _items =
      <String, _ShadRegisteredItem>{};
  List<String> _orderedItemIds = const <String>[];
  List<String> _orderedAnchorIds = const <String>[];

  bool _autoScroll;
  bool get autoScroll => _autoScroll;
  set autoScroll(bool value) {
    if (_autoScroll == value) return;
    _autoScroll = value;
    if (value && isAtBottom) {
      _isFollowing = true;
    } else if (!value) {
      _isFollowing = false;
    }
    notifyListeners();
  }

  ShadMessageScrollerPosition _defaultScrollPosition;
  ShadMessageScrollerPosition get defaultScrollPosition =>
      _defaultScrollPosition;
  set defaultScrollPosition(ShadMessageScrollerPosition value) {
    if (_defaultScrollPosition == value) return;
    _defaultScrollPosition = value;
    notifyListeners();
  }

  double _scrollEdgeThreshold;
  double get scrollEdgeThreshold => _scrollEdgeThreshold;
  set scrollEdgeThreshold(double value) {
    if (_scrollEdgeThreshold == value) return;
    _scrollEdgeThreshold = value;
    _syncScrollMetrics();
  }

  double _scrollMargin;
  double get scrollMargin => _scrollMargin;
  set scrollMargin(double value) {
    if (_scrollMargin == value) return;
    _scrollMargin = value;
  }

  double _scrollPreviousItemPeek;
  double get scrollPreviousItemPeek => _scrollPreviousItemPeek;
  set scrollPreviousItemPeek(double value) {
    if (_scrollPreviousItemPeek == value) return;
    _scrollPreviousItemPeek = value;
  }

  bool _preserveScrollOnPrepend;
  bool get preserveScrollOnPrepend => _preserveScrollOnPrepend;
  set preserveScrollOnPrepend(bool value) {
    if (_preserveScrollOnPrepend == value) return;
    _preserveScrollOnPrepend = value;
  }

  bool _canScrollStart = false;
  bool _canScrollEnd = false;
  bool _hasNewMessages = false;
  bool _isFollowing;
  bool _isAutoScrolling = false;
  bool _isPendingInitialScroll;
  bool _initialPositionApplied = false;
  bool _hasEverMountedItems = false;
  bool _isAdjustingProgrammatically = false;

  String? _activeAnchorId;
  double _activeAnchorPeek = 64.0;
  double _spacerHeight = 0.0;
  final ValueNotifier<double> _spacerNotifier = ValueNotifier<double>(0.0);

  String? _currentAnchorId;
  List<String> _visibleMessageIds = const <String>[];

  String? _topVisibleItemId;
  double _topVisibleItemViewportTop = 0.0;
  double _lastMaxExtent = 0.0;
  bool _pendingPrependRestore = false;
  String? _prependAnchorId;
  double _prependAnchorPrevViewportTop = 0.0;
  double _prependPrevMaxExtent = 0.0;

  _ShadQueuedJump? _queuedJump;
  bool _disposed = false;

  /// Whether content overflows above the current viewport.
  bool get canScrollStart => _canScrollStart;

  /// Whether content overflows below the current viewport.
  bool get canScrollEnd => _canScrollEnd;

  /// Whether the viewport is at (or within [scrollEdgeThreshold] of) the bottom.
  bool get isAtBottom => !_canScrollEnd;

  /// Whether the viewport is at (or within [scrollEdgeThreshold] of) the top.
  bool get isAtTop => !_canScrollStart;

  /// Whether the viewport has scrollable overflow in either direction.
  bool get isScrollable => _canScrollStart || _canScrollEnd;

  /// Whether new content arrived while the reader was scrolled away from the
  /// bottom. Automatically clears when returning to the bottom.
  bool get hasNewMessages => _hasNewMessages;

  /// Whether auto-scroll is actively following new streamed output at the live
  /// edge.
  bool get isFollowing => _isFollowing;

  /// Whether a programmatic scroll toward the latest message is in flight.
  bool get isAutoScrolling => _isAutoScrolling;

  /// Whether the initial [defaultScrollPosition] has not yet been applied.
  bool get isPendingInitialScroll => _isPendingInitialScroll;

  /// Current anchored turn at or above the viewport's reading line.
  String? get currentAnchorId => _currentAnchorId;

  /// Mounted item IDs currently intersecting the viewport, in document order.
  List<String> get visibleMessageIds => List.unmodifiable(_visibleMessageIds);

  /// Current height of the internal trailing spacer used for turn anchoring.
  double get spacerHeight => _spacerHeight;

  void _configure({
    required bool autoScroll,
    required ShadMessageScrollerPosition defaultScrollPosition,
    required double scrollEdgeThreshold,
    required double scrollMargin,
    required double scrollPreviousItemPeek,
    required bool preserveScrollOnPrepend,
  }) {
    _autoScroll = autoScroll;
    if (!autoScroll) {
      _isFollowing = false;
    } else if (isAtBottom && !_isFollowing) {
      _isFollowing = true;
    }
    _defaultScrollPosition = defaultScrollPosition;
    _scrollEdgeThreshold = scrollEdgeThreshold;
    _scrollMargin = scrollMargin;
    _scrollPreviousItemPeek = scrollPreviousItemPeek;
    _preserveScrollOnPrepend = preserveScrollOnPrepend;
  }

  void _registerItem(String id, bool scrollAnchor, BuildContext context) {
    final existing = _items[id];
    if (existing != null) {
      existing.scrollAnchor = scrollAnchor;
      existing.context = context;
    } else {
      _items[id] = _ShadRegisteredItem(
        id: id,
        scrollAnchor: scrollAnchor,
        context: context,
      );
    }
    _hasEverMountedItems = true;
  }

  void _unregisterItem(String id, BuildContext context) {
    final existing = _items[id];
    if (existing != null && identical(existing.context, context)) {
      _items.remove(id);
    }
  }

  void _syncItemOrder(List<String> orderedIds, List<String> orderedAnchors) {
    final prevIds = _orderedItemIds;
    final prevAnchors = _orderedAnchorIds;
    final prevFirstId = prevIds.isNotEmpty ? prevIds.first : null;

    var detectedPrepend = false;
    if (_preserveScrollOnPrepend &&
        _initialPositionApplied &&
        prevFirstId != null &&
        orderedIds.length > prevIds.length) {
      final newIndexOfOldFirst = orderedIds.indexOf(prevFirstId);
      if (newIndexOfOldFirst > 0) {
        detectedPrepend = true;
        _pendingPrependRestore = true;
        _prependAnchorId = _topVisibleItemId ?? prevFirstId;
        _prependAnchorPrevViewportTop = _topVisibleItemId != null
            ? _topVisibleItemViewportTop
            : (_measureItemViewportTop(prevFirstId) ?? 0.0);
        _prependPrevMaxExtent = _lastMaxExtent;
      }
    }

    String? newlyAppendedAnchor;
    if (_initialPositionApplied &&
        !detectedPrepend &&
        orderedAnchors.isNotEmpty) {
      final lastAnchor = orderedAnchors.last;
      if (!prevAnchors.contains(lastAnchor) &&
          orderedIds.isNotEmpty &&
          (orderedIds.last == lastAnchor ||
              orderedIds.indexOf(lastAnchor) >= prevIds.length)) {
        newlyAppendedAnchor = lastAnchor;
      }
    }

    final appendedItems =
        _initialPositionApplied &&
        !detectedPrepend &&
        orderedIds.length > prevIds.length;

    _orderedItemIds = List<String>.unmodifiable(orderedIds);
    _orderedAnchorIds = List<String>.unmodifiable(orderedAnchors);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed) return;

      if (!_initialPositionApplied && orderedIds.isNotEmpty) {
        _applyInitialScrollPosition();
        return;
      }

      if (_queuedJump != null && _items.containsKey(_queuedJump!.id)) {
        final jump = _queuedJump!;
        _queuedJump = null;
        scrollToItem(
          jump.id,
          align: jump.align,
          animate: jump.animate,
          duration: jump.duration,
          curve: jump.curve,
          scrollMargin: jump.scrollMargin,
        );
        return;
      }

      if (_pendingPrependRestore) {
        _restorePrependScrollPosition();
        return;
      }

      if (newlyAppendedAnchor != null) {
        anchorTurn(newlyAppendedAnchor);
        return;
      }

      if (_activeAnchorId != null) {
        _updateSpacerForActiveAnchor();
      }

      if (appendedItems) {
        if (_autoScroll && _isFollowing) {
          scrollToBottom(animate: false);
        } else if (!isAtBottom) {
          if (!_hasNewMessages) {
            _hasNewMessages = true;
            notifyListeners();
          }
        }
      }

      _syncScrollMetrics();
      _updateVisibilityState();
    });
  }

  void _applyInitialScrollPosition() {
    if (_initialPositionApplied) return;
    _initialPositionApplied = true;
    _isPendingInitialScroll = false;

    if (!scrollController.hasClients) {
      notifyListeners();
      return;
    }

    switch (_defaultScrollPosition) {
      case ShadMessageScrollerPosition.start:
        break;
      case ShadMessageScrollerPosition.end:
        final maxExtent = scrollController.position.maxScrollExtent;
        if (maxExtent > 0) {
          _runProgrammatic(() => scrollController.jumpTo(maxExtent));
        }
        if (_autoScroll) _isFollowing = true;
      case ShadMessageScrollerPosition.lastAnchor:
        final lastAnchorId = _orderedAnchorIds.isNotEmpty
            ? _orderedAnchorIds.last
            : null;
        if (lastAnchorId != null) {
          final target = _computeItemScrollOffset(
            lastAnchorId,
            align: ShadMessageScrollerAlign.start,
            margin: _scrollMargin,
          );
          final pos = scrollController.position;
          if (target != null &&
              (pos.maxScrollExtent - target) > _scrollEdgeThreshold) {
            _runProgrammatic(
              () => scrollController.jumpTo(
                target.clamp(0.0, pos.maxScrollExtent),
              ),
            );
          } else if (pos.maxScrollExtent > 0) {
            _runProgrammatic(
              () => scrollController.jumpTo(pos.maxScrollExtent),
            );
          }
        } else if (scrollController.position.maxScrollExtent > 0) {
          _runProgrammatic(
            () => scrollController.jumpTo(
              scrollController.position.maxScrollExtent,
            ),
          );
        }
    }

    _syncScrollMetrics();
    _updateVisibilityState();
    notifyListeners();
  }

  void _restorePrependScrollPosition() {
    _pendingPrependRestore = false;
    if (!scrollController.hasClients) return;
    final pos = scrollController.position;

    double? delta;
    if (_prependAnchorId != null) {
      final newViewportTop = _measureItemViewportTop(_prependAnchorId!);
      if (newViewportTop != null) {
        delta = newViewportTop - _prependAnchorPrevViewportTop;
      }
    }
    delta ??= pos.maxScrollExtent - _prependPrevMaxExtent;

    if (delta.abs() > 0.5) {
      final nextOffset = (pos.pixels + delta).clamp(0.0, pos.maxScrollExtent);
      _runProgrammatic(() => scrollController.jumpTo(nextOffset));
    }

    _syncScrollMetrics();
    _updateVisibilityState();
  }

  void _handleScrollPositionChanged() {
    if (_disposed) return;
    _syncScrollMetrics();
    _updateVisibilityState();
  }

  void _handleScrollNotification(ScrollNotification notification) {
    if (_disposed) return;

    if (notification is UserScrollNotification &&
        notification.direction != ScrollDirection.idle) {
      _releaseFollowingIfAwayFromBottom();
    } else if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null) {
      _releaseFollowingIfAwayFromBottom();
    }

    if (notification is ScrollEndNotification) {
      if (_isAutoScrolling) {
        _isAutoScrolling = false;
        notifyListeners();
      }
    }

    _syncScrollMetrics();
    _updateVisibilityState();
  }

  void _handleMetricsNotification(ScrollMetricsNotification notification) {
    if (_disposed) return;
    final metrics = notification.metrics;
    final prevMax = _lastMaxExtent;
    final nextMax = metrics.maxScrollExtent;

    if (_pendingPrependRestore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed && _pendingPrependRestore) {
          _restorePrependScrollPosition();
        }
      });
      return;
    }

    if (_initialPositionApplied &&
        !_isAdjustingProgrammatically &&
        nextMax > prevMax + 0.5) {
      if (_activeAnchorId != null) {
        _updateSpacerForActiveAnchor();
      }
      if (_autoScroll && _isFollowing) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_disposed && _autoScroll && _isFollowing) {
            scrollToBottom(animate: false);
          }
        });
      } else if ((nextMax - metrics.pixels) > _scrollEdgeThreshold &&
          !_hasNewMessages) {
        _hasNewMessages = true;
        notifyListeners();
      }
    }

    _syncScrollMetrics();
    _updateVisibilityState();
  }

  void _releaseFollowingIfAwayFromBottom() {
    if (!scrollController.hasClients) return;
    final pos = scrollController.position;
    final awayFromBottom =
        (pos.maxScrollExtent - pos.pixels) > _scrollEdgeThreshold;
    if (awayFromBottom && _isFollowing) {
      _isFollowing = false;
      _activeAnchorId = null;
      notifyListeners();
    }
  }

  void _syncScrollMetrics() {
    if (!scrollController.hasClients) return;
    final pos = scrollController.position;
    final nextStart = pos.pixels > _scrollEdgeThreshold;
    final nextEnd = (pos.maxScrollExtent - pos.pixels) > _scrollEdgeThreshold;
    _lastMaxExtent = pos.maxScrollExtent;

    var changed = false;
    if (nextStart != _canScrollStart) {
      _canScrollStart = nextStart;
      changed = true;
    }
    if (nextEnd != _canScrollEnd) {
      _canScrollEnd = nextEnd;
      changed = true;
    }

    if (!nextEnd) {
      if (_hasNewMessages) {
        _hasNewMessages = false;
        changed = true;
      }
      if (_autoScroll && !_isFollowing && !_isAdjustingProgrammatically) {
        _isFollowing = true;
        changed = true;
      }
    }

    if (changed && !_disposed) {
      notifyListeners();
    }
  }

  void _updateVisibilityState() {
    if (!scrollController.hasClients) return;
    final viewportBox =
        _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (viewportBox == null || !viewportBox.hasSize) return;
    final viewportHeight = viewportBox.size.height;

    final visible = <String>[];
    String? firstVisibleId;
    double firstVisibleTop = 0.0;
    String? latestAnchorAtOrAbove;

    final idsToScan = _orderedItemIds.isNotEmpty
        ? _orderedItemIds
        : _items.keys.toList();

    for (final id in idsToScan) {
      final entry = _items[id];
      if (entry == null) continue;
      final itemBox = entry.context.findRenderObject() as RenderBox?;
      if (itemBox == null || !itemBox.hasSize || !itemBox.attached) continue;

      final top = itemBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
      final bottom = top + itemBox.size.height;

      if (bottom > 0 && top < viewportHeight) {
        visible.add(id);
        if (firstVisibleId == null) {
          firstVisibleId = id;
          firstVisibleTop = top;
        }
      }

      if (entry.scrollAnchor && top <= _scrollMargin + _scrollEdgeThreshold) {
        latestAnchorAtOrAbove = id;
      }
    }

    _topVisibleItemId = firstVisibleId;
    _topVisibleItemViewportTop = firstVisibleTop;

    final prevAnchor = _currentAnchorId;
    final prevVisible = _visibleMessageIds;
    _currentAnchorId =
        latestAnchorAtOrAbove ??
        (_orderedAnchorIds.isNotEmpty &&
                visible.contains(_orderedAnchorIds.first)
            ? _orderedAnchorIds.first
            : prevAnchor);
    _visibleMessageIds = visible;

    if (prevAnchor != _currentAnchorId || !_listEquals(prevVisible, visible)) {
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  double? _measureItemViewportTop(String id) {
    final entry = _items[id];
    final viewportBox =
        _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (entry == null || viewportBox == null || !viewportBox.hasSize) {
      return null;
    }
    final itemBox = entry.context.findRenderObject() as RenderBox?;
    if (itemBox == null || !itemBox.hasSize || !itemBox.attached) return null;
    return itemBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
  }

  double? _computeItemScrollOffset(
    String id, {
    required ShadMessageScrollerAlign align,
    required double margin,
  }) {
    if (!scrollController.hasClients) return null;
    final entry = _items[id];
    final viewportBox =
        _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (entry == null || viewportBox == null || !viewportBox.hasSize) {
      return null;
    }
    final itemBox = entry.context.findRenderObject() as RenderBox?;
    if (itemBox == null || !itemBox.hasSize || !itemBox.attached) return null;

    final viewportHeight = viewportBox.size.height;
    final itemTopInViewport = itemBox
        .localToGlobal(Offset.zero, ancestor: viewportBox)
        .dy;
    final itemHeight = itemBox.size.height;
    final currentOffset = scrollController.offset;
    final itemContentTop = currentOffset + itemTopInViewport;

    return switch (align) {
      ShadMessageScrollerAlign.start => itemContentTop - margin,
      ShadMessageScrollerAlign.end =>
        itemContentTop + itemHeight - viewportHeight + margin,
      ShadMessageScrollerAlign.center =>
        itemContentTop - (viewportHeight - itemHeight) / 2,
      ShadMessageScrollerAlign.nearest =>
        itemTopInViewport < margin
            ? itemContentTop - margin
            : (itemTopInViewport + itemHeight > viewportHeight - margin
                  ? itemContentTop + itemHeight - viewportHeight + margin
                  : currentOffset),
    };
  }

  void _setSpacerHeight(double height) {
    final clamped = math.max(0.0, height);
    if ((clamped - _spacerHeight).abs() > 0.5) {
      _spacerHeight = clamped;
      _spacerNotifier.value = clamped;
    }
  }

  void _updateSpacerForActiveAnchor() {
    if (_activeAnchorId == null || !scrollController.hasClients) return;
    final pos = scrollController.position;
    final viewportHeight = pos.viewportDimension;
    final effectiveMargin = _scrollMargin + _activeAnchorPeek;
    final itemOffset = _computeItemScrollOffset(
      _activeAnchorId!,
      align: ShadMessageScrollerAlign.start,
      margin: effectiveMargin,
    );
    if (itemOffset == null) return;

    final naturalTotalHeight =
        pos.maxScrollExtent + viewportHeight - _spacerHeight;
    final desiredTotalHeight = math.max(0.0, itemOffset) + viewportHeight;
    final nextSpacer = math.max(0.0, desiredTotalHeight - naturalTotalHeight);
    _setSpacerHeight(nextSpacer);

    if (nextSpacer <= 0.5 && _autoScroll) {
      _activeAnchorId = null;
      _isFollowing = true;
    }
  }

  void _runProgrammatic(VoidCallback fn) {
    _isAdjustingProgrammatically = true;
    try {
      fn();
    } finally {
      _isAdjustingProgrammatically = false;
    }
  }

  /// Scrolls to the bottom (latest message) of the transcript and re-engages
  /// follow-output when [autoScroll] is enabled.
  Future<bool> scrollToBottom({
    bool animate = true,
    Duration duration = const Duration(milliseconds: 250),
    Curve curve = Curves.easeOutCubic,
  }) async {
    if (_disposed || !scrollController.hasClients) return false;
    _activeAnchorId = null;
    if (_spacerHeight > 0) {
      _setSpacerHeight(0.0);
    }
    _hasNewMessages = false;
    if (_autoScroll) {
      _isFollowing = true;
    }
    final target = scrollController.position.maxScrollExtent;
    _isAutoScrolling = animate;
    notifyListeners();

    if (animate) {
      _isAdjustingProgrammatically = true;
      try {
        await scrollController.animateTo(
          target,
          duration: duration,
          curve: curve,
        );
      } finally {
        _isAdjustingProgrammatically = false;
        if (!_disposed) {
          _isAutoScrolling = false;
          _syncScrollMetrics();
          _updateVisibilityState();
          notifyListeners();
        }
      }
    } else {
      _runProgrammatic(() => scrollController.jumpTo(target));
      _syncScrollMetrics();
      _updateVisibilityState();
      notifyListeners();
    }
    return true;
  }

  /// Alias for [scrollToBottom] matching `@shadcn/react`'s `scrollToEnd`.
  Future<bool> scrollToEnd({
    bool animate = true,
    Duration duration = const Duration(milliseconds: 250),
    Curve curve = Curves.easeOutCubic,
  }) {
    return scrollToBottom(animate: animate, duration: duration, curve: curve);
  }

  /// Scrolls to the top (start) of the transcript and releases follow-output.
  Future<bool> scrollToStart({
    bool animate = true,
    Duration duration = const Duration(milliseconds: 250),
    Curve curve = Curves.easeOutCubic,
  }) async {
    if (_disposed || !scrollController.hasClients) return false;
    _isFollowing = false;
    _activeAnchorId = null;

    if (animate) {
      _isAdjustingProgrammatically = true;
      try {
        await scrollController.animateTo(0.0, duration: duration, curve: curve);
      } finally {
        _isAdjustingProgrammatically = false;
        if (!_disposed) {
          _syncScrollMetrics();
          _updateVisibilityState();
          notifyListeners();
        }
      }
    } else {
      _runProgrammatic(() => scrollController.jumpTo(0.0));
      _syncScrollMetrics();
      _updateVisibilityState();
      notifyListeners();
    }
    return true;
  }

  /// Scrolls to a mounted [ShadMessageScrollerItem] by its `messageId`.
  ///
  /// Returns `false` if items are mounted and [id] does not exist, or if the
  /// viewport is not mounted. If called before any items mount, queues the jump
  /// and returns `true`.
  Future<bool> scrollToItem(
    String id, {
    ShadMessageScrollerAlign align = ShadMessageScrollerAlign.start,
    bool animate = true,
    Duration duration = const Duration(milliseconds: 250),
    Curve curve = Curves.easeOutCubic,
    double? scrollMargin,
  }) async {
    if (_disposed) return false;
    if (!_items.containsKey(id)) {
      if (!_hasEverMountedItems) {
        _queuedJump = _ShadQueuedJump(
          id: id,
          align: align,
          animate: animate,
          duration: duration,
          curve: curve,
          scrollMargin: scrollMargin,
        );
        return true;
      }
      return false;
    }
    if (!scrollController.hasClients) return false;

    _isFollowing = false;
    _activeAnchorId = null;

    final effectiveMargin = scrollMargin ?? _scrollMargin;
    final rawTarget = _computeItemScrollOffset(
      id,
      align: align,
      margin: effectiveMargin,
    );
    if (rawTarget == null) return false;

    final pos = scrollController.position;
    final target = rawTarget.clamp(0.0, pos.maxScrollExtent);

    if (animate) {
      _isAdjustingProgrammatically = true;
      try {
        await scrollController.animateTo(
          target,
          duration: duration,
          curve: curve,
        );
      } finally {
        _isAdjustingProgrammatically = false;
        if (!_disposed) {
          _syncScrollMetrics();
          _updateVisibilityState();
          notifyListeners();
        }
      }
    } else {
      _runProgrammatic(() => scrollController.jumpTo(target));
      _syncScrollMetrics();
      _updateVisibilityState();
      notifyListeners();
    }
    return true;
  }

  /// Alias for [scrollToItem] matching `@shadcn/react`'s `scrollToMessage`.
  Future<bool> scrollToMessage(
    String id, {
    ShadMessageScrollerAlign align = ShadMessageScrollerAlign.start,
    bool animate = true,
    Duration duration = const Duration(milliseconds: 250),
    Curve curve = Curves.easeOutCubic,
    double? scrollMargin,
  }) {
    return scrollToItem(
      id,
      align: align,
      animate: animate,
      duration: duration,
      curve: curve,
      scrollMargin: scrollMargin,
    );
  }

  /// Anchors the item identified by [id] near the top of the viewport, leaving
  /// `scrollMargin + previousItemPeek` above it so part of the previous turn
  /// remains visible. Adds an internal trailing spacer as needed so the turn
  /// can settle at the anchor point while a reply streams in below.
  Future<bool> anchorTurn(
    String id, {
    bool animate = true,
    double? previousItemPeek,
    Duration duration = const Duration(milliseconds: 250),
    Curve curve = Curves.easeOutCubic,
  }) async {
    if (_disposed || !scrollController.hasClients) return false;
    if (!_items.containsKey(id)) return false;

    final peek = previousItemPeek ?? _scrollPreviousItemPeek;
    _activeAnchorId = id;
    _activeAnchorPeek = peek;
    _hasNewMessages = false;

    final pos = scrollController.position;
    final viewportHeight = pos.viewportDimension;
    final effectiveMargin = _scrollMargin + peek;
    final rawTarget = _computeItemScrollOffset(
      id,
      align: ShadMessageScrollerAlign.start,
      margin: effectiveMargin,
    );
    if (rawTarget == null) return false;

    final desiredTarget = math.max(0.0, rawTarget);
    final naturalTotalHeight =
        pos.maxScrollExtent + viewportHeight - _spacerHeight;
    final neededSpacer = math.max(
      0.0,
      (desiredTarget + viewportHeight) - naturalTotalHeight,
    );
    _setSpacerHeight(neededSpacer);

    Future<void> performScroll() async {
      if (_disposed || !scrollController.hasClients) return;
      final updatedMax = scrollController.position.maxScrollExtent;
      final clampedTarget = desiredTarget.clamp(0.0, updatedMax);

      if (animate) {
        _isAdjustingProgrammatically = true;
        try {
          await scrollController.animateTo(
            clampedTarget,
            duration: duration,
            curve: curve,
          );
        } finally {
          _isAdjustingProgrammatically = false;
          if (!_disposed) {
            _syncScrollMetrics();
            _updateVisibilityState();
            notifyListeners();
          }
        }
      } else {
        _runProgrammatic(() => scrollController.jumpTo(clampedTarget));
        _syncScrollMetrics();
        _updateVisibilityState();
        notifyListeners();
      }
    }

    if (neededSpacer > 0.5) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        performScroll();
      });
      return true;
    }

    await performScroll();
    return true;
  }

  @override
  void dispose() {
    _disposed = true;
    scrollController.removeListener(_handleScrollPositionChanged);
    if (_ownsScrollController) {
      scrollController.dispose();
    }
    _spacerNotifier.dispose();
    super.dispose();
  }
}

class _ShadMessageScrollerScope
    extends InheritedNotifier<ShadMessageScrollerController> {
  const _ShadMessageScrollerScope({
    required ShadMessageScrollerController controller,
    required super.child,
  }) : super(notifier: controller);

  static ShadMessageScrollerController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadMessageScrollerScope>()
        ?.notifier;
  }
}

/// Headless root owning [ShadMessageScrollerController] state and transcript
/// scroll behavior, matching shadcn/ui `MessageScrollerProvider`.
class ShadMessageScrollerProvider extends StatefulWidget {
  const ShadMessageScrollerProvider({
    super.key,
    this.controller,
    this.autoScroll = false,
    this.defaultScrollPosition = ShadMessageScrollerPosition.end,
    this.scrollEdgeThreshold = 8.0,
    this.scrollMargin = 0.0,
    this.scrollPreviousItemPeek = 64.0,
    this.preserveScrollOnPrepend = true,
    required this.child,
  });

  /// Optional external controller. When omitted, an internal controller is
  /// created and disposed automatically.
  final ShadMessageScrollerController? controller;

  /// Follow new streamed content while the reader is at the live edge.
  final bool autoScroll;

  /// Opening scroll position applied once on the first non-empty render.
  final ShadMessageScrollerPosition defaultScrollPosition;

  /// Distance in logical pixels from either edge still considered "at edge".
  final double scrollEdgeThreshold;

  /// Edge margin used for programmatic item jumps and anchor alignment.
  final double scrollMargin;

  /// Extra top margin added when anchoring a new turn so a peek of the previous
  /// item stays visible.
  final double scrollPreviousItemPeek;

  /// Keeps the visible row stable when older messages are prepended above.
  final bool preserveScrollOnPrepend;

  /// Subtree containing [ShadMessageScroller] and optional sibling controls
  /// (jump menus, outlines, status bars).
  final Widget child;

  @override
  State<ShadMessageScrollerProvider> createState() =>
      _ShadMessageScrollerProviderState();
}

class _ShadMessageScrollerProviderState
    extends State<ShadMessageScrollerProvider> {
  ShadMessageScrollerController? _internalController;

  ShadMessageScrollerController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = ShadMessageScrollerController(
        autoScroll: widget.autoScroll,
        defaultScrollPosition: widget.defaultScrollPosition,
        scrollEdgeThreshold: widget.scrollEdgeThreshold,
        scrollMargin: widget.scrollMargin,
        scrollPreviousItemPeek: widget.scrollPreviousItemPeek,
        preserveScrollOnPrepend: widget.preserveScrollOnPrepend,
      );
    }
  }

  @override
  void didUpdateWidget(ShadMessageScrollerProvider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (widget.controller == null) {
        _internalController ??= ShadMessageScrollerController(
          autoScroll: widget.autoScroll,
          defaultScrollPosition: widget.defaultScrollPosition,
          scrollEdgeThreshold: widget.scrollEdgeThreshold,
          scrollMargin: widget.scrollMargin,
          scrollPreviousItemPeek: widget.scrollPreviousItemPeek,
          preserveScrollOnPrepend: widget.preserveScrollOnPrepend,
        );
      } else {
        _internalController?.dispose();
        _internalController = null;
      }
    }
    if (widget.controller == null) {
      _effectiveController._configure(
        autoScroll: widget.autoScroll,
        defaultScrollPosition: widget.defaultScrollPosition,
        scrollEdgeThreshold: widget.scrollEdgeThreshold,
        scrollMargin: widget.scrollMargin,
        scrollPreviousItemPeek: widget.scrollPreviousItemPeek,
        preserveScrollOnPrepend: widget.preserveScrollOnPrepend,
      );
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ShadMessageScrollerScope(
      controller: _effectiveController,
      child: widget.child,
    );
  }
}

/// Styled chat transcript frame laying out [ShadMessageScrollerViewport] and
/// floating [ShadMessageScrollerButton], matching shadcn/ui `MessageScroller`.
///
/// Works inside a [ShadMessageScrollerProvider] or standalone (automatically
/// creating an internal provider when none is found above it).
class ShadMessageScroller extends StatelessWidget {
  const ShadMessageScroller({
    super.key,
    this.viewport,
    this.button,
    this.child,
    this.children,
    this.controller,
    this.autoScroll = false,
    this.defaultScrollPosition = ShadMessageScrollerPosition.end,
    this.scrollEdgeThreshold = 8.0,
    this.scrollMargin = 0.0,
    this.scrollPreviousItemPeek = 64.0,
    this.preserveScrollOnPrepend = true,
    this.backgroundColor,
    this.borderRadius,
    this.border,
    this.clipBehavior = Clip.hardEdge,
  }) : assert(
         child == null || children == null,
         'Provide either child or children, not both.',
       );

  /// Optional viewport slot (typically [ShadMessageScrollerViewport]).
  final Widget? viewport;

  /// Optional floating scroll button slot (typically [ShadMessageScrollerButton]).
  final Widget? button;

  /// Single custom child.
  final Widget? child;

  /// Compositional children (e.g. `[ShadMessageScrollerViewport(...), ShadMessageScrollerButton()]`).
  final List<Widget>? children;

  /// Optional controller used when not wrapped in [ShadMessageScrollerProvider].
  final ShadMessageScrollerController? controller;

  final bool autoScroll;
  final ShadMessageScrollerPosition defaultScrollPosition;
  final double scrollEdgeThreshold;
  final double scrollMargin;
  final double scrollPreviousItemPeek;
  final bool preserveScrollOnPrepend;
  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final BoxBorder? border;
  final Clip clipBehavior;

  /// Returns the closest [ShadMessageScrollerController], throwing if none exists.
  static ShadMessageScrollerController of(BuildContext context) {
    final ctrl = maybeOf(context);
    if (ctrl == null) {
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary(
          'ShadMessageScroller.of() called with no ShadMessageScrollerProvider ancestor.',
        ),
        ErrorDescription(
          'Wrap your transcript and scroll controls in ShadMessageScrollerProvider '
          'or ShadMessageScroller.',
        ),
      ]);
    }
    return ctrl;
  }

  /// Returns the closest [ShadMessageScrollerController], or `null` if none exists.
  static ShadMessageScrollerController? maybeOf(BuildContext context) {
    return _ShadMessageScrollerScope.maybeOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final existing = maybeOf(context);

    Widget frame = _buildFrame();

    if (existing == null) {
      frame = ShadMessageScrollerProvider(
        controller: controller,
        autoScroll: autoScroll,
        defaultScrollPosition: defaultScrollPosition,
        scrollEdgeThreshold: scrollEdgeThreshold,
        scrollMargin: scrollMargin,
        scrollPreviousItemPeek: scrollPreviousItemPeek,
        preserveScrollOnPrepend: preserveScrollOnPrepend,
        child: frame,
      );
    }

    return frame;
  }

  Widget _buildFrame() {
    final mainItems = <Widget>[];
    final overlayButtons = <ShadMessageScrollerButton>[];

    if (viewport != null) mainItems.add(viewport!);
    if (child != null) {
      if (child is ShadMessageScrollerButton) {
        overlayButtons.add(child! as ShadMessageScrollerButton);
      } else {
        mainItems.add(child!);
      }
    }
    if (children != null) {
      for (final item in children!) {
        if (item is ShadMessageScrollerButton) {
          overlayButtons.add(item);
        } else {
          mainItems.add(item);
        }
      }
    }
    if (button is ShadMessageScrollerButton) {
      overlayButtons.add(button! as ShadMessageScrollerButton);
    } else if (button != null) {
      mainItems.add(button!);
    }

    final Widget primaryChild = mainItems.length == 1
        ? mainItems.first
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: mainItems,
          );

    Widget content = LayoutBuilder(
      builder: (context, constraints) {
        final Widget sizedPrimary = constraints.hasBoundedHeight
            ? SizedBox(
                width: constraints.hasBoundedWidth
                    ? constraints.maxWidth
                    : double.infinity,
                height: constraints.maxHeight,
                child: primaryChild,
              )
            : primaryChild;

        return Stack(
          alignment: Alignment.topCenter,
          children: [
            sizedPrimary,
            for (final btn in overlayButtons)
              Positioned(
                top: btn.direction == ShadMessageScrollerButtonDirection.start
                    ? btn.topOffset
                    : null,
                bottom: btn.direction == ShadMessageScrollerButtonDirection.end
                    ? btn.bottomOffset
                    : null,
                left: 0.0,
                right: 0.0,
                child: Center(child: btn),
              ),
          ],
        );
      },
    );

    if (backgroundColor != null || borderRadius != null || border != null) {
      content = Container(
        clipBehavior: clipBehavior,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
          border: border,
        ),
        child: content,
      );
    }

    return content;
  }
}

/// Scrollable transcript viewport receiving scroll events, handling keyboard
/// scrolling, optionally fading edges via [ShadScrollFade], and preserving
/// position on history prepend.
class ShadMessageScrollerViewport extends StatefulWidget {
  const ShadMessageScrollerViewport({
    super.key,
    required this.child,
    this.preserveScrollOnPrepend,
    this.scrollFade = false,
    this.scrollFadeSize,
    this.physics,
    this.padding,
    this.focusable = true,
    this.focusNode,
    this.semanticLabel = 'Messages',
  });

  /// Typically a [ShadMessageScrollerContent].
  final Widget child;

  /// Overrides [ShadMessageScrollerController.preserveScrollOnPrepend] when set.
  final bool? preserveScrollOnPrepend;

  /// Applies vertical [ShadScrollFade] edge fading when `true`.
  final bool scrollFade;

  /// Explicit fade depth passed to [ShadScrollFade] when [scrollFade] is `true`.
  final double? scrollFadeSize;

  /// Optional custom [ScrollPhysics].
  final ScrollPhysics? physics;

  /// Optional viewport padding.
  final EdgeInsetsGeometry? padding;

  /// Makes the viewport keyboard focusable and scrollable (`tabIndex={0}`).
  final bool focusable;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Accessible region name (defaults to `'Messages'`).
  final String semanticLabel;

  @override
  State<ShadMessageScrollerViewport> createState() =>
      _ShadMessageScrollerViewportState();
}

class _ShadMessageScrollerViewportState
    extends State<ShadMessageScrollerViewport> {
  FocusNode? _internalFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(
    ShadMessageScrollerController controller,
    KeyEvent event,
  ) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (!controller.scrollController.hasClients) {
      return KeyEventResult.ignored;
    }
    final pos = controller.scrollController.position;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.pageUp ||
        key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.home ||
        key == LogicalKeyboardKey.end) {
      final double target;
      if (key == LogicalKeyboardKey.home) {
        target = 0.0;
      } else if (key == LogicalKeyboardKey.end) {
        target = pos.maxScrollExtent;
      } else {
        final delta = switch (key) {
          LogicalKeyboardKey.arrowUp => -48.0,
          LogicalKeyboardKey.arrowDown => 48.0,
          LogicalKeyboardKey.pageUp => -pos.viewportDimension * 0.85,
          LogicalKeyboardKey.pageDown => pos.viewportDimension * 0.85,
          _ => 0.0,
        };
        target = (pos.pixels + delta).clamp(0.0, pos.maxScrollExtent);
      }
      if ((pos.maxScrollExtent - target) > controller.scrollEdgeThreshold) {
        controller._releaseFollowingIfAwayFromBottom();
      }
      controller.scrollController.jumpTo(target);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final controller = ShadMessageScroller.of(context);
    if (widget.preserveScrollOnPrepend != null) {
      controller.preserveScrollOnPrepend = widget.preserveScrollOnPrepend!;
    }

    Widget scrollView = SingleChildScrollView(
      key: controller._viewportKey,
      controller: controller.scrollController,
      physics: widget.physics,
      padding: widget.padding,
      child: widget.child,
    );

    if (widget.scrollFade) {
      scrollView = ShadScrollFade(
        axis: ShadScrollFadeAxis.vertical,
        fadeSize: widget.scrollFadeSize,
        child: scrollView,
      );
    }

    scrollView = NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        controller._handleMetricsNotification(notification);
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          controller._handleScrollNotification(notification);
          return false;
        },
        child: scrollView,
      ),
    );

    if (widget.focusable) {
      scrollView = Focus(
        focusNode: _focusNode,
        onKeyEvent: (_, event) => _handleKeyEvent(controller, event),
        child: scrollView,
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: scrollView,
    );
  }
}

/// Transcript content container inside [ShadMessageScrollerViewport].
///
/// Holds [ShadMessageScrollerItem] rows, detects prepends/appends/new anchors,
/// manages the internal trailing spacer for anchored turns, and sets live
/// region semantics (`role="log"`).
class ShadMessageScrollerContent extends StatefulWidget {
  const ShadMessageScrollerContent({
    super.key,
    required this.children,
    this.gap = 16.0,
    this.padding = const EdgeInsets.all(16.0),
    this.busy = false,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.spacerBuilder,
  });

  /// Transcript row children (typically [ShadMessageScrollerItem]).
  final List<Widget> children;

  /// Vertical spacing between rows (defaults to `16.0`).
  final double gap;

  /// Inner padding around the transcript list (defaults to `16.0`).
  final EdgeInsetsGeometry padding;

  /// Marks the live region busy (`aria-busy`) while a reply is streaming.
  final bool busy;

  /// Cross-axis alignment of the transcript column.
  final CrossAxisAlignment crossAxisAlignment;

  /// Optional custom builder for the internal anchor spacer.
  final Widget Function(BuildContext context, double height)? spacerBuilder;

  @override
  State<ShadMessageScrollerContent> createState() =>
      _ShadMessageScrollerContentState();
}

class _ShadMessageScrollerContentState
    extends State<ShadMessageScrollerContent> {
  void _extractAndSync(ShadMessageScrollerController controller) {
    final ids = <String>[];
    final anchors = <String>[];
    for (final child in widget.children) {
      if (child is ShadMessageScrollerItem && child.messageId != null) {
        ids.add(child.messageId!);
        if (child.scrollAnchor) {
          anchors.add(child.messageId!);
        }
      }
    }
    controller._syncItemOrder(ids, anchors);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ShadMessageScroller.of(context);
    _extractAndSync(controller);

    return Semantics(
      liveRegion: !widget.busy,
      child: Padding(
        padding: widget.padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: widget.crossAxisAlignment,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: widget.crossAxisAlignment,
              spacing: widget.gap,
              children: widget.children,
            ),
            ValueListenableBuilder<double>(
              valueListenable: controller._spacerNotifier,
              builder: (context, height, _) {
                if (widget.spacerBuilder != null) {
                  return widget.spacerBuilder!(context, height);
                }
                return SizedBox(height: height);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Transcript row boundary inside [ShadMessageScrollerContent].
///
/// Registers [messageId] and [scrollAnchor] with [ShadMessageScrollerController]
/// for turn anchoring, prepend preservation, visibility tracking, and
/// `scrollToItem` jumps.
class ShadMessageScrollerItem extends StatefulWidget {
  const ShadMessageScrollerItem({
    super.key,
    required this.child,
    this.messageId,
    this.scrollAnchor = false,
  });

  /// Row content (e.g., `ShadMessage`, divider, typing indicator).
  final Widget child;

  /// Stable unique identifier used by `scrollToItem`, visibility tracking, and
  /// prepend preservation.
  final String? messageId;

  /// Marks this row as a turn boundary that anchors newly appended turns.
  final bool scrollAnchor;

  @override
  State<ShadMessageScrollerItem> createState() =>
      _ShadMessageScrollerItemState();
}

class _ShadMessageScrollerItemState extends State<ShadMessageScrollerItem> {
  ShadMessageScrollerController? _controller;
  String? _registeredId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextController = ShadMessageScroller.maybeOf(context);
    if (!identical(nextController, _controller)) {
      _unregister();
      _controller = nextController;
    }
    _register();
  }

  @override
  void didUpdateWidget(ShadMessageScrollerItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.messageId != widget.messageId) {
      _unregister();
    }
    _register();
  }

  void _register() {
    final id = widget.messageId;
    if (_controller != null && id != null) {
      _registeredId = id;
      _controller!._registerItem(id, widget.scrollAnchor, context);
    }
  }

  void _unregister() {
    if (_controller != null && _registeredId != null) {
      _controller!._unregisterItem(_registeredId!, context);
      _registeredId = null;
    }
  }

  @override
  void dispose() {
    _unregister();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Auto-hiding scroll control button that appears when scrolled away from its
/// target edge (`end` = bottom, `start` = top) and smoothly scrolls back when
/// tapped, matching shadcn/ui `MessageScrollerButton`.
///
/// When inactive (already at the target edge), the button is visually hidden,
/// non-interactive, and excluded from keyboard tab order and semantics.
class ShadMessageScrollerButton extends StatelessWidget {
  const ShadMessageScrollerButton({
    super.key,
    this.direction = ShadMessageScrollerButtonDirection.end,
    this.animate = true,
    this.duration = const Duration(milliseconds: 250),
    this.child,
    this.builder,
    this.variant = ShadButtonVariant.outline,
    this.size = ShadButtonSize.iconSm,
    this.bottomOffset = 12.0,
    this.topOffset = 12.0,
    this.semanticLabel,
  });

  /// Edge this button scrolls toward (defaults to `end` / bottom).
  final ShadMessageScrollerButtonDirection direction;

  /// Whether tapping animates smoothly or jumps immediately.
  final bool animate;

  /// Animation duration when [animate] is `true`.
  final Duration duration;

  /// Optional custom button child (replaces the default arrow icon).
  final Widget? child;

  /// Optional custom builder receiving `(context, visible, onPressed)`.
  final Widget Function(
    BuildContext context,
    bool visible,
    VoidCallback? onPressed,
  )?
  builder;

  /// Button visual variant (defaults to [ShadButtonVariant.outline]).
  final ShadButtonVariant variant;

  /// Button size preset (defaults to [ShadButtonSize.iconSm]).
  final ShadButtonSize size;

  /// Bottom inset when positioned inside [ShadMessageScroller] with
  /// `direction == end`.
  final double bottomOffset;

  /// Top inset when positioned inside [ShadMessageScroller] with
  /// `direction == start`.
  final double topOffset;

  /// Accessible label override (defaults to `'Scroll to bottom'` / `'Scroll to top'`).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final controller = ShadMessageScroller.of(context);
    final isEnd = direction == ShadMessageScrollerButtonDirection.end;
    final visible = isEnd ? controller.canScrollEnd : controller.canScrollStart;
    final label =
        semanticLabel ?? (isEnd ? 'Scroll to bottom' : 'Scroll to top');

    void handlePressed() {
      if (isEnd) {
        controller.scrollToBottom(animate: animate, duration: duration);
      } else {
        controller.scrollToStart(animate: animate, duration: duration);
      }
    }

    final Widget buttonWidget = builder != null
        ? builder!(context, visible, visible ? handlePressed : null)
        : DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: theme.radii.borderRadiusFull,
              boxShadow: theme.shadows.md,
            ),
            child: ShadButton(
              variant: variant,
              size: child != null ? ShadButtonSize.sm : size,
              rounded: true,
              backgroundColor: theme.colors.background,
              semanticLabel: label,
              onPressed: visible ? handlePressed : null,
              child:
                  child ??
                  ShadIcon(
                    isEnd ? ShadIconData.arrowDown : ShadIconData.arrowUp,
                    size: 16.0,
                  ),
            ),
          );

    return AnimatedOpacity(
      opacity: visible ? 1.0 : 0.0,
      duration: theme.animationDuration,
      child: IgnorePointer(
        ignoring: !visible,
        child: ExcludeSemantics(
          excluding: !visible,
          child: Focus(
            canRequestFocus: false,
            descendantsAreFocusable: visible,
            descendantsAreTraversable: visible,
            child: buttonWidget,
          ),
        ),
      ),
    );
  }
}
