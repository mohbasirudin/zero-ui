import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';

/// State and controls exposed to descendants of [ShadCollapsible] via
/// [ShadCollapsible.of] and [ShadCollapsible.maybeOf].
@immutable
class ShadCollapsibleScope {
  const ShadCollapsibleScope({
    required this.isOpen,
    required this.disabled,
    required this.toggle,
    required this.setOpen,
  });

  /// Whether the collapsible panel is currently expanded.
  final bool isOpen;

  /// Alias for [isOpen].
  bool get open => isOpen;

  /// Whether user interaction is disabled.
  final bool disabled;

  /// Toggles the open state when not [disabled].
  final VoidCallback toggle;

  /// Explicitly requests a new open state when not [disabled].
  final ValueChanged<bool> setOpen;
}

class _ShadCollapsibleInherited extends InheritedWidget {
  const _ShadCollapsibleInherited({
    required this.scope,
    required super.child,
  });

  final ShadCollapsibleScope scope;

  @override
  bool updateShouldNotify(_ShadCollapsibleInherited oldWidget) {
    return scope.isOpen != oldWidget.scope.isOpen ||
        scope.disabled != oldWidget.scope.disabled;
  }
}

/// An interactive component which expands and collapses a panel, matching the
/// shadcn/ui `Collapsible` component.
///
/// Compose with [ShadCollapsibleTrigger] and [ShadCollapsibleContent], or read
/// state anywhere within the subtree via [ShadCollapsible.of].
class ShadCollapsible extends StatefulWidget {
  const ShadCollapsible({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.disabled = false,
    this.child,
    this.children,
    this.spacing = 0.0,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  })  : assert(
          child != null || children != null,
          'Provide either child or children.',
        ),
        assert(
          child == null || children == null,
          'Cannot provide both child and children.',
        );

  /// Controlled open state. When non-null, overrides internal state.
  final bool? open;

  /// Initial open state when uncontrolled (defaults to `false`).
  final bool defaultOpen;

  /// Called whenever the collapsible requests an open-state change.
  final ValueChanged<bool>? onOpenChange;

  /// Disables toggling when `true`.
  final bool disabled;

  /// Single subtree child (e.g., custom layout containing trigger & content).
  final Widget? child;

  /// Convenience vertical list of children rendered in a [Column].
  final List<Widget>? children;

  /// Vertical gap between items when [children] is provided (defaults to `0.0`).
  final double spacing;

  /// Cross-axis alignment when [children] is provided.
  final CrossAxisAlignment crossAxisAlignment;

  /// Returns the closest [ShadCollapsibleScope], throwing if none exists.
  static ShadCollapsibleScope of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope == null) {
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary('ShadCollapsible.of() called with no ShadCollapsible ancestor.'),
        ErrorDescription(
          'Ensure ShadCollapsibleTrigger, ShadCollapsibleContent, or any '
          'caller of ShadCollapsible.of(context) is placed inside a ShadCollapsible.',
        ),
      ]);
    }
    return scope;
  }

  /// Returns the closest [ShadCollapsibleScope], or `null` if none exists.
  static ShadCollapsibleScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadCollapsibleInherited>()
        ?.scope;
  }

  @override
  State<ShadCollapsible> createState() => _ShadCollapsibleState();
}

class _ShadCollapsibleState extends State<ShadCollapsible> {
  late bool _internalOpen;

  bool get _isOpen => widget.open ?? _internalOpen;

  @override
  void initState() {
    super.initState();
    _internalOpen = widget.open ?? widget.defaultOpen;
  }

  @override
  void didUpdateWidget(ShadCollapsible oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open != null && oldWidget.open == null) {
      _internalOpen = widget.open!;
    }
  }

  void _setOpen(bool next) {
    if (widget.disabled || next == _isOpen) return;
    if (widget.open == null) {
      setState(() => _internalOpen = next);
    }
    widget.onOpenChange?.call(next);
  }

  void _toggle() {
    _setOpen(!_isOpen);
  }

  @override
  Widget build(BuildContext context) {
    final scope = ShadCollapsibleScope(
      isOpen: _isOpen,
      disabled: widget.disabled,
      toggle: _toggle,
      setOpen: _setOpen,
    );

    final Widget content;
    if (widget.child != null) {
      content = widget.child!;
    } else {
      final list = widget.children!;
      final spaced = <Widget>[];
      for (var i = 0; i < list.length; i++) {
        if (i > 0 && widget.spacing > 0) {
          spaced.add(SizedBox(height: widget.spacing));
        }
        spaced.add(list[i]);
      }
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: widget.crossAxisAlignment,
        children: spaced,
      );
    }

    return _ShadCollapsibleInherited(
      scope: scope,
      child: content,
    );
  }
}

/// Interactive trigger that toggles its ancestor [ShadCollapsible].
///
/// Provide either [child] (automatically wrapped with click, keyboard
/// Enter/Space, focus, and semantics) or [builder] receiving `(context, isOpen,
/// toggle)` for custom buttons such as `ShadButton`.
class ShadCollapsibleTrigger extends StatelessWidget {
  const ShadCollapsibleTrigger({
    super.key,
    this.child,
    this.builder,
    this.focusNode,
    this.autofocus = false,
    this.cursor,
    this.semanticLabel,
  })  : assert(
          child != null || builder != null,
          'Provide either child or builder.',
        ),
        assert(
          child == null || builder == null,
          'Cannot provide both child and builder.',
        );

  /// Static trigger content wrapped in a [ShadInteractive] button.
  final Widget? child;

  /// Custom builder receiving `(context, isOpen, toggle)`. When the enclosing
  /// [ShadCollapsible] is disabled, `toggle` is `null`.
  final Widget Function(
    BuildContext context,
    bool isOpen,
    VoidCallback? toggle,
  )? builder;

  /// Optional focus node used when rendering [child].
  final FocusNode? focusNode;

  /// Whether [child] trigger requests focus on mount.
  final bool autofocus;

  /// Optional mouse cursor override when rendering [child].
  final MouseCursor? cursor;

  /// Accessible label exposed to screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scope = ShadCollapsible.of(context);

    if (builder != null) {
      return Semantics(
        expanded: scope.isOpen,
        enabled: !scope.disabled,
        label: semanticLabel,
        child: builder!(
          context,
          scope.isOpen,
          scope.disabled ? null : scope.toggle,
        ),
      );
    }

    final theme = ShadTheme.of(context);

    return Semantics(
      expanded: scope.isOpen,
      child: ShadInteractive(
        enabled: !scope.disabled,
        onTap: scope.toggle,
        focusNode: focusNode,
        autofocus: autofocus,
        cursor: cursor,
        semanticLabel: semanticLabel,
        semanticButton: true,
        builder: (context, state) {
          Widget content = AnimatedContainer(
            duration: theme.animationDuration,
            decoration: BoxDecoration(
              borderRadius: theme.radii.borderRadiusSm,
              boxShadow: shadFocusRingShadows(
                theme,
                focused: state.focused,
              ),
            ),
            child: child!,
          );
          if (state.disabled) {
            content = Opacity(opacity: 0.5, child: content);
          }
          return content;
        },
      ),
    );
  }
}

/// Smoothly animated expandable/collapsible content panel for [ShadCollapsible].
///
/// By default ([maintainState] = `false`), [child] is unmounted once the
/// collapse animation finishes. Set [maintainState] to `true` to keep [child]'s
/// state alive offstage while collapsed.
class ShadCollapsibleContent extends StatefulWidget {
  const ShadCollapsibleContent({
    super.key,
    required this.child,
    this.maintainState = false,
    this.duration,
    this.curve = Curves.easeInOut,
  });

  /// Content revealed when the enclosing [ShadCollapsible] is open.
  final Widget child;

  /// Keeps [child] mounted offstage while collapsed so internal state persists.
  final bool maintainState;

  /// Optional duration override for the collapse/expand animation.
  final Duration? duration;

  /// Curve for the collapse/expand height transition.
  final Curve curve;

  @override
  State<ShadCollapsibleContent> createState() => _ShadCollapsibleContentState();
}

class _ShadCollapsibleContentState extends State<ShadCollapsibleContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late CurvedAnimation _heightFactor;
  bool _initialized = false;
  bool _wasOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration ?? const Duration(milliseconds: 200),
    );
    _heightFactor = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );
    _controller.addStatusListener(_handleStatusChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = ShadTheme.of(context);
    final effectiveDuration = widget.duration ?? theme.animationDuration;
    if (_controller.duration != effectiveDuration) {
      _controller.duration = effectiveDuration;
    }

    final isOpen = ShadCollapsible.of(context).isOpen;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    if (!_initialized) {
      _initialized = true;
      _wasOpen = isOpen;
      _controller.value = isOpen ? 1.0 : 0.0;
    } else if (_wasOpen != isOpen) {
      _wasOpen = isOpen;
      if (disableAnimations) {
        _controller.value = isOpen ? 1.0 : 0.0;
      } else if (isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void didUpdateWidget(ShadCollapsibleContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.curve != widget.curve) {
      _heightFactor.dispose();
      _heightFactor = CurvedAnimation(
        parent: _controller,
        curve: widget.curve,
      );
    }
    if (oldWidget.duration != widget.duration && widget.duration != null) {
      _controller.duration = widget.duration;
    }
  }

  void _handleStatusChange(AnimationStatus status) {
    if (status == AnimationStatus.dismissed ||
        status == AnimationStatus.completed) {
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatusChange);
    _heightFactor.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = ShadCollapsible.of(context).isOpen;
    final closed = !isOpen && _controller.isDismissed;

    if (closed && !widget.maintainState) {
      return const SizedBox.shrink();
    }

    final Widget animatedChild = AnimatedBuilder(
      animation: _heightFactor,
      child: widget.child,
      builder: (context, child) {
        return ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: _heightFactor.value,
            child: child,
          ),
        );
      },
    );

    if (widget.maintainState) {
      return Offstage(
        offstage: closed,
        child: TickerMode(
          enabled: !closed,
          child: animatedChild,
        ),
      );
    }

    return animatedChild;
  }
}
