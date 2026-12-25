import 'dart:async';

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_responsive_layout.dart';
import 'button.dart';
import 'spinner.dart';

/// Visual status type for a toast notification.
enum ShadToastType { defaultType, success, info, warning, error, loading }

/// Announcement priority for assistive technologies and ordering.
enum ShadToastPriority { low, high }

/// Viewport corner or edge placement for [ShadToaster].
enum ShadToastPosition {
  topLeft,
  topCenter,
  topRight,
  bottomLeft,
  bottomCenter,
  bottomRight,
}

/// Interactive action button displayed inside a toast notification.
@immutable
class ShadToastAction {
  const ShadToastAction({
    required this.label,
    required this.onPressed,
    this.variant,
  });

  final String label;
  final VoidCallback onPressed;
  final ShadButtonVariant? variant;
}

/// Immutable data snapshot describing an active toast notification.
@immutable
class ShadToastData {
  const ShadToastData({
    required this.id,
    this.title,
    this.description,
    this.type = ShadToastType.defaultType,
    this.priority = ShadToastPriority.low,
    this.duration,
    this.action,
    this.dismissible = true,
    this.onDismiss,
    this.icon,
  });

  final String id;
  final String? title;
  final String? description;
  final ShadToastType type;
  final ShadToastPriority priority;
  final Duration? duration;
  final ShadToastAction? action;
  final bool dismissible;
  final VoidCallback? onDismiss;
  final Widget? icon;

  ShadToastData copyWith({
    String? title,
    String? description,
    ShadToastType? type,
    ShadToastPriority? priority,
    Duration? duration,
    ShadToastAction? action,
    bool clearAction = false,
    bool? dismissible,
    VoidCallback? onDismiss,
    Widget? icon,
    bool clearIcon = false,
  }) {
    return ShadToastData(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      duration: duration ?? this.duration,
      action: clearAction ? null : (action ?? this.action),
      dismissible: dismissible ?? this.dismissible,
      onDismiss: onDismiss ?? this.onDismiss,
      icon: clearIcon ? null : (icon ?? this.icon),
    );
  }
}

/// Manages active toast notifications, auto-dismiss timers, updates, and
/// asynchronous [promise] lifecycles, matching shadcn/ui `toast` manager.
class ShadToastManager extends ChangeNotifier {
  ShadToastManager({this.defaultDuration = const Duration(seconds: 5)});

  /// Default auto-dismiss duration for non-loading toasts.
  final Duration defaultDuration;

  final List<ShadToastData> _toasts = <ShadToastData>[];
  final Map<String, Timer> _timers = <String, Timer>{};
  int _nextId = 0;
  bool _disposed = false;

  /// Read-only list of currently active toasts in creation order.
  List<ShadToastData> get toasts => List<ShadToastData>.unmodifiable(_toasts);

  void _cancelTimer(String id) {
    _timers.remove(id)?.cancel();
  }

  void _scheduleTimer(ShadToastData data) {
    _cancelTimer(data.id);
    if (_disposed) return;

    // Loading toasts stay visible until updated or explicitly closed unless a
    // positive duration is explicitly specified.
    final Duration? effectiveDuration =
        data.duration ??
        (data.type == ShadToastType.loading ? null : defaultDuration);

    if (effectiveDuration == null || effectiveDuration <= Duration.zero) {
      return;
    }

    _timers[data.id] = Timer(effectiveDuration, () {
      _timers.remove(data.id);
      if (!_disposed) {
        close(data.id);
      }
    });
  }

  /// Adds a new toast notification and returns its unique identifier.
  String add({
    String? id,
    String? title,
    String? description,
    ShadToastType type = ShadToastType.defaultType,
    ShadToastPriority priority = ShadToastPriority.low,
    Duration? duration,
    ShadToastAction? action,
    bool dismissible = true,
    VoidCallback? onDismiss,
    Widget? icon,
  }) {
    final resolvedId = id ?? 'shad_toast_${++_nextId}';
    final toast = ShadToastData(
      id: resolvedId,
      title: title,
      description: description,
      type: type,
      priority: priority,
      duration: duration,
      action: action,
      dismissible: dismissible,
      onDismiss: onDismiss,
      icon: icon,
    );

    final existingIndex = _toasts.indexWhere((t) => t.id == resolvedId);
    if (existingIndex != -1) {
      _toasts[existingIndex] = toast;
    } else {
      _toasts.add(toast);
    }

    _scheduleTimer(toast);
    if (!_disposed) {
      notifyListeners();
    }
    return resolvedId;
  }

  /// Updates an active toast by [id] and resets its auto-dismiss timer.
  void update(
    String id, {
    String? title,
    String? description,
    ShadToastType? type,
    ShadToastPriority? priority,
    Duration? duration,
    ShadToastAction? action,
    bool clearAction = false,
    bool? dismissible,
    VoidCallback? onDismiss,
    Widget? icon,
    bool clearIcon = false,
  }) {
    final index = _toasts.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final updated = _toasts[index].copyWith(
      title: title,
      description: description,
      type: type,
      priority: priority,
      duration: duration,
      action: action,
      clearAction: clearAction,
      dismissible: dismissible,
      onDismiss: onDismiss,
      icon: icon,
      clearIcon: clearIcon,
    );
    _toasts[index] = updated;
    _scheduleTimer(updated);
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Dismisses the toast identified by [id] and cancels its pending timer.
  void close(String id) {
    _cancelTimer(id);
    final index = _toasts.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final removed = _toasts.removeAt(index);
    removed.onDismiss?.call();
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Dismisses all active toasts and cancels all pending timers.
  void dismissAll() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    if (_toasts.isEmpty) return;
    final removed = List<ShadToastData>.of(_toasts);
    _toasts.clear();
    for (final toast in removed) {
      toast.onDismiss?.call();
    }
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Tracks an asynchronous [future], showing a loading toast first and
  /// updating it in place upon completion ([success]) or failure ([error]).
  ///
  /// [success] may be a [String], `String Function(T data)`, or
  /// `String Function()`. [error] may be a [String],
  /// `String Function(Object error)`, or `String Function()`.
  Future<T> promise<T>(
    Future<T> future, {
    required String loading,
    Object? success,
    Object? error,
    String? title,
    Duration? duration,
    ShadToastPriority priority = ShadToastPriority.low,
  }) async {
    final id = add(
      title: title,
      description: loading,
      type: ShadToastType.loading,
      priority: priority,
      dismissible: false,
    );

    try {
      final result = await future;
      if (!_disposed) {
        final successDesc = _resolveSuccessMessage<T>(success, result);
        update(
          id,
          description: successDesc,
          type: ShadToastType.success,
          duration: duration,
          dismissible: true,
        );
      }
      return result;
    } catch (err) {
      if (!_disposed) {
        final errorDesc = _resolveErrorMessage(error, err);
        update(
          id,
          description: errorDesc,
          type: ShadToastType.error,
          priority: ShadToastPriority.high,
          duration: duration,
          dismissible: true,
        );
      }
      rethrow;
    }
  }

  static String _resolveSuccessMessage<T>(Object? success, T data) {
    if (success == null) return 'Completed.';
    if (success is String) return success;
    if (success is String Function(T)) return success(data);
    if (success is String Function()) return success();
    return success.toString();
  }

  static String _resolveErrorMessage(Object? error, Object err) {
    if (error == null) return err.toString();
    if (error is String) return error;
    if (error is String Function(Object)) return error(err);
    if (error is String Function()) return error();
    return error.toString();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _toasts.clear();
    super.dispose();
  }
}

/// Global default [ShadToastManager] instance, equivalent to shadcn/ui `toast`.
final ShadToastManager shadToast = ShadToastManager();

/// Renders active toast notifications from a [ShadToastManager] (defaults to
/// [shadToast]), matching shadcn/ui `Toaster`.
///
/// Can either wrap an app subtree via [child] (`ShadToaster(child: app)`) or
/// sit directly inside a [Stack] (`Stack(children: [app, ShadToaster()])`).
class ShadToaster extends StatefulWidget {
  const ShadToaster({
    super.key,
    this.manager,
    this.position = ShadToastPosition.bottomRight,
    this.limit = 3,
    this.padding = const EdgeInsets.all(16.0),
    this.gap = 8.0,
    this.maxWidth = 360.0,
    this.child,
  }) : assert(limit > 0, 'limit must be greater than zero');

  /// Toast manager to observe (defaults to global [shadToast]).
  final ShadToastManager? manager;

  /// Corner or edge placement in the viewport (defaults to
  /// [ShadToastPosition.bottomRight]).
  final ShadToastPosition position;

  /// Maximum number of simultaneously visible toasts (defaults to `3`).
  final int limit;

  final EdgeInsetsGeometry padding;
  final double gap;
  final double maxWidth;

  /// Optional subtree wrapped beneath the toast overlay.
  final Widget? child;

  @override
  State<ShadToaster> createState() => _ShadToasterState();
}

class _ShadToasterState extends State<ShadToaster> {
  ShadToastManager get _effectiveManager => widget.manager ?? shadToast;

  @override
  void initState() {
    super.initState();
    _effectiveManager.addListener(_handleChanged);
  }

  @override
  void didUpdateWidget(ShadToaster oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldManager = oldWidget.manager ?? shadToast;
    final newManager = widget.manager ?? shadToast;
    if (oldManager != newManager) {
      oldManager.removeListener(_handleChanged);
      newManager.addListener(_handleChanged);
    }
  }

  @override
  void dispose() {
    _effectiveManager.removeListener(_handleChanged);
    super.dispose();
  }

  void _handleChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Alignment _resolveAlignment() {
    return switch (widget.position) {
      ShadToastPosition.topLeft => Alignment.topLeft,
      ShadToastPosition.topCenter => Alignment.topCenter,
      ShadToastPosition.topRight => Alignment.topRight,
      ShadToastPosition.bottomLeft => Alignment.bottomLeft,
      ShadToastPosition.bottomCenter => Alignment.bottomCenter,
      ShadToastPosition.bottomRight => Alignment.bottomRight,
    };
  }

  bool get _isTopPosition =>
      widget.position == ShadToastPosition.topLeft ||
      widget.position == ShadToastPosition.topCenter ||
      widget.position == ShadToastPosition.topRight;

  Widget _buildViewport(BuildContext context) {
    final all = _effectiveManager.toasts;
    if (all.isEmpty) {
      return const SizedBox.shrink();
    }

    final start = all.length > widget.limit ? all.length - widget.limit : 0;
    final visible = all.sublist(start);
    final ordered = _isTopPosition ? visible.reversed.toList() : visible;

    // Keeps toasts clear of notches, status bars, home indicators, and the
    // on-screen keyboard on phones.
    return ShadKeyboardInsets(
      child: SafeArea(
        child: Align(
          alignment: _resolveAlignment(),
          child: Padding(
            padding: widget.padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: widget.maxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: widget.gap,
                children: [
                  for (final toast in ordered)
                    _ShadToastCard(
                      key: ValueKey<String>(toast.id),
                      data: toast,
                      onClose: () => _effectiveManager.close(toast.id),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewport = _buildViewport(context);
    if (widget.child != null) {
      return Stack(
        children: [
          widget.child!,
          Positioned.fill(child: viewport),
        ],
      );
    }
    return viewport;
  }
}

class _ShadToastCard extends StatelessWidget {
  const _ShadToastCard({super.key, required this.data, required this.onClose});

  final ShadToastData data;
  final VoidCallback onClose;

  Widget? _buildStatusIcon(ShadThemeData theme) {
    if (data.icon != null) return data.icon;
    final c = theme.colors;
    return switch (data.type) {
      ShadToastType.defaultType => null,
      ShadToastType.success => ShadIcon(
        ShadIconData.checkCircle,
        size: 16.0,
        color: c.success,
      ),
      ShadToastType.info => ShadIcon(
        ShadIconData.info,
        size: 16.0,
        color: c.info,
      ),
      ShadToastType.warning => ShadIcon(
        ShadIconData.alertTriangle,
        size: 16.0,
        color: c.warning,
      ),
      ShadToastType.error => ShadIcon(
        ShadIconData.alertCircle,
        size: 16.0,
        color: c.destructive,
      ),
      ShadToastType.loading => ShadSpinner(
        size: 16.0,
        color: c.mutedForeground,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final statusIcon = _buildStatusIcon(theme);

    final titleStyle = theme.typography.resolve(
      const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500, height: 1.3),
      color: c.popoverForeground,
    );

    final descStyle = theme.typography.resolve(
      theme.typography.bodySm,
      color: c.mutedForeground,
    );

    final textChildren = <Widget>[
      if (data.title != null) Text(data.title!, style: titleStyle),
      if (data.description != null) Text(data.description!, style: descStyle),
    ];

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: c.popover,
        borderRadius: theme.radii.borderRadiusLg,
        border: Border.all(
          color: data.type == ShadToastType.error
              ? c.destructive.withValues(alpha: 0.4)
              : c.border,
          width: 1.0,
        ),
        boxShadow: theme.shadows.lg,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 10.0,
          children: [
            ?statusIcon,
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2.0,
                children: textChildren,
              ),
            ),
            if (data.action != null)
              ShadButton(
                size: ShadButtonSize.xs,
                variant: data.action!.variant ?? ShadButtonVariant.outline,
                onPressed: data.action!.onPressed,
                child: Text(data.action!.label),
              ),
            if (data.dismissible)
              ShadInteractive(
                onTap: onClose,
                semanticButton: true,
                semanticLabel: 'Close toast',
                builder: (context, state) {
                  return Container(
                    width: 22.0,
                    height: 22.0,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: state.hovered ? c.accent : const Color(0x00000000),
                      borderRadius: theme.radii.borderRadiusXs,
                    ),
                    child: ShadIcon(
                      ShadIconData.x,
                      size: 14.0,
                      color: state.hovered
                          ? c.accentForeground
                          : c.mutedForeground,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      liveRegion: true,
      label: data.title ?? data.description,
      child: card,
    );
  }
}
