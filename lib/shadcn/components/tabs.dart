import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';

/// Layout orientation for [ShadTabs].
enum ShadTabsOrientation {
  horizontal,
  vertical,
}

/// Visual style variant for [ShadTabsList].
enum ShadTabsListVariant {
  /// Segmented pill container on a muted surface (default).
  defaultVariant,

  /// Borderless transparent tab bar with a crisp active underline/edge bar.
  line,
}

class _TabTriggerEntry {
  _TabTriggerEntry({
    required this.value,
    required this.focusNode,
    required this.disabled,
  });

  final String value;
  final FocusNode focusNode;
  bool disabled;
}

/// Inherited coordinator exposed via [ShadTabs.of] and [ShadTabs.maybeOf].
class ShadTabsScope extends InheritedWidget {
  const ShadTabsScope({
    super.key,
    required this.owner,
    required this.activeValue,
    required this.orientation,
    required this.selectTab,
    required this.registerTrigger,
    required this.unregisterTrigger,
    required this.handleTriggerKeyEvent,
    required super.child,
  });

  final Object owner;
  final String? activeValue;
  final ShadTabsOrientation orientation;
  final ValueChanged<String> selectTab;
  final void Function(String value, FocusNode node, {required bool disabled})
      registerTrigger;
  final void Function(String value, FocusNode node) unregisterTrigger;
  final KeyEventResult Function(
    String currentValue,
    KeyEvent event,
    TextDirection dir,
  ) handleTriggerKeyEvent;

  static ShadTabsScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadTabsScope>();
  }

  static ShadTabsScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadTabsScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadTabsScope oldWidget) {
    return activeValue != oldWidget.activeValue ||
        orientation != oldWidget.orientation;
  }
}

class _ShadTabsListScope extends InheritedWidget {
  const _ShadTabsListScope({
    required this.variant,
    required super.child,
  });

  final ShadTabsListVariant variant;

  static _ShadTabsListScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadTabsListScope>();
  }

  @override
  bool updateShouldNotify(_ShadTabsListScope oldWidget) {
    return variant != oldWidget.variant;
  }
}

/// A set of layered tab panels displayed one at a time, matching the shadcn/ui
/// `Tabs` component.
///
/// Supports controlled ([value]) and uncontrolled ([defaultValue]) state,
/// [ShadTabsOrientation.horizontal] and [ShadTabsOrientation.vertical] layouts,
/// [ShadTabsListVariant.defaultVariant] and [ShadTabsListVariant.line] tab
/// bars, keyboard navigation (Arrow keys, Home, End, Enter, Space), RTL arrow
/// mirroring, and optional state preservation via [ShadTabsContent.maintainState].
class ShadTabs extends StatefulWidget {
  const ShadTabs({
    super.key,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.orientation = ShadTabsOrientation.horizontal,
    this.gap = 8.0,
    this.crossAxisAlignment,
    this.mainAxisSize = MainAxisSize.min,
    this.textDirection,
    this.children,
    this.child,
  }) : assert(
          children != null || child != null,
          'Provide either children or child.',
        );

  /// Controlled active tab value.
  final String? value;

  /// Initial active tab value for uncontrolled mode.
  final String? defaultValue;

  /// Called whenever the active tab changes.
  final ValueChanged<String>? onValueChange;

  /// Controls whether the tab list and panels stack horizontally or vertically.
  final ShadTabsOrientation orientation;

  /// Spacing between [ShadTabsList] and [ShadTabsContent] when [children] is
  /// used. Defaults to `8.0`.
  final double gap;

  final CrossAxisAlignment? crossAxisAlignment;
  final MainAxisSize mainAxisSize;
  final TextDirection? textDirection;
  final List<Widget>? children;
  final Widget? child;

  static ShadTabsScope of(BuildContext context) => ShadTabsScope.of(context);

  static ShadTabsScope? maybeOf(BuildContext context) =>
      ShadTabsScope.maybeOf(context);

  @override
  State<ShadTabs> createState() => _ShadTabsState();
}

class _ShadTabsState extends State<ShadTabs> {
  String? _uncontrolledValue;
  final List<_TabTriggerEntry> _triggers = <_TabTriggerEntry>[];

  String? get _activeValue => widget.value ?? _uncontrolledValue;

  @override
  void initState() {
    super.initState();
    _uncontrolledValue = widget.value ?? widget.defaultValue;
  }

  @override
  void didUpdateWidget(ShadTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != null && widget.value == null) {
      _uncontrolledValue = widget.defaultValue;
    }
  }

  void _selectTab(String next) {
    if (_activeValue == next) return;
    if (widget.value == null) {
      setState(() => _uncontrolledValue = next);
    }
    widget.onValueChange?.call(next);
  }

  void _registerTrigger(
    String value,
    FocusNode node, {
    required bool disabled,
  }) {
    for (final entry in _triggers) {
      if (entry.focusNode == node) {
        entry.disabled = disabled;
        return;
      }
    }
    _triggers.add(
      _TabTriggerEntry(value: value, focusNode: node, disabled: disabled),
    );
  }

  void _unregisterTrigger(String value, FocusNode node) {
    _triggers.removeWhere((e) => e.focusNode == node);
  }

  void _activateTriggerAt(int index) {
    final entry = _triggers[index];
    entry.focusNode.requestFocus();
    _selectTab(entry.value);
  }

  KeyEventResult _handleTriggerKeyEvent(
    String currentValue,
    KeyEvent event,
    TextDirection dir,
  ) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    final enabledIndices = <int>[
      for (var i = 0; i < _triggers.length; i++)
        if (!_triggers[i].disabled) i,
    ];
    if (enabledIndices.isEmpty) return KeyEventResult.ignored;

    final currentPos = enabledIndices.indexWhere(
      (idx) => _triggers[idx].value == currentValue,
    );
    if (currentPos == -1) return KeyEventResult.ignored;

    final key = event.logicalKey;
    final isHorizontal = widget.orientation == ShadTabsOrientation.horizontal;
    final isRtl = dir == TextDirection.rtl;

    if (key == LogicalKeyboardKey.home) {
      _activateTriggerAt(enabledIndices.first);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _activateTriggerAt(enabledIndices.last);
      return KeyEventResult.handled;
    }

    int? delta;
    if (isHorizontal) {
      if (key == LogicalKeyboardKey.arrowRight) {
        delta = isRtl ? -1 : 1;
      } else if (key == LogicalKeyboardKey.arrowLeft) {
        delta = isRtl ? 1 : -1;
      }
    } else {
      if (key == LogicalKeyboardKey.arrowDown) {
        delta = 1;
      } else if (key == LogicalKeyboardKey.arrowUp) {
        delta = -1;
      }
    }

    if (delta != null) {
      final nextPos = (currentPos + delta) % enabledIndices.length;
      final wrappedPos = nextPos < 0 ? nextPos + enabledIndices.length : nextPos;
      _activateTriggerAt(enabledIndices[wrappedPos]);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (widget.child != null) {
      body = widget.child!;
    } else if (widget.orientation == ShadTabsOrientation.vertical) {
      body = LayoutBuilder(
        builder: (context, constraints) {
          final hasBoundedWidth = constraints.hasBoundedWidth;
          final items = <Widget>[];
          for (final item in widget.children!) {
            if (hasBoundedWidth && item is ShadTabsContent) {
              items.add(Flexible(fit: FlexFit.loose, child: item));
            } else {
              items.add(item);
            }
          }
          return Row(
            mainAxisSize: widget.mainAxisSize,
            crossAxisAlignment:
                widget.crossAxisAlignment ?? CrossAxisAlignment.start,
            spacing: widget.gap,
            children: items,
          );
        },
      );
    } else {
      body = Column(
        mainAxisSize: widget.mainAxisSize,
        crossAxisAlignment:
            widget.crossAxisAlignment ?? CrossAxisAlignment.start,
        spacing: widget.gap,
        children: widget.children!,
      );
    }

    if (widget.textDirection != null) {
      body = Directionality(
        textDirection: widget.textDirection!,
        child: body,
      );
    }

    return ShadTabsScope(
      owner: this,
      activeValue: _activeValue,
      orientation: widget.orientation,
      selectTab: _selectTab,
      registerTrigger: _registerTrigger,
      unregisterTrigger: _unregisterTrigger,
      handleTriggerKeyEvent: _handleTriggerKeyEvent,
      child: body,
    );
  }
}

/// Container for [ShadTabsTrigger] controls, supporting pill
/// ([ShadTabsListVariant.defaultVariant]) and underline
/// ([ShadTabsListVariant.line]) variants, matching shadcn/ui `TabsList`.
class ShadTabsList extends StatelessWidget {
  const ShadTabsList({
    super.key,
    required this.children,
    this.variant = ShadTabsListVariant.defaultVariant,
    this.gap = 4.0,
    this.padding,
    this.backgroundColor,
    this.borderRadius,
    this.mainAxisSize = MainAxisSize.min,
    this.expandTriggers = false,
    this.semanticLabel,
  });

  final List<Widget> children;
  final ShadTabsListVariant variant;
  final double gap;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final MainAxisSize mainAxisSize;

  /// Expands horizontal triggers to equal widths when `true`.
  final bool expandTriggers;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final scope = ShadTabsScope.maybeOf(context);
    final orientation = scope?.orientation ?? ShadTabsOrientation.horizontal;
    final isVertical = orientation == ShadTabsOrientation.vertical;
    final isLine = variant == ShadTabsListVariant.line;

    final effectivePadding =
        padding ?? (isLine ? EdgeInsets.zero : const EdgeInsets.all(3.0));
    final effectiveRadius =
        borderRadius ?? (isLine ? BorderRadius.zero : theme.radii.borderRadiusMd);

    final BoxDecoration decoration = isLine
        ? BoxDecoration(
            color: backgroundColor ?? const Color(0x00000000),
            border: isVertical
                ? BorderDirectional(
                    end: BorderSide(color: c.border, width: 1.0),
                  )
                : Border(
                    bottom: BorderSide(color: c.border, width: 1.0),
                  ),
          )
        : BoxDecoration(
            color: backgroundColor ?? c.muted,
            borderRadius: effectiveRadius,
          );

    Widget listContent;
    if (isVertical) {
      listContent = IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: children,
        ),
      );
    } else {
      final rowChildren = expandTriggers
          ? [for (final item in children) Expanded(child: item)]
          : children;
      listContent = Row(
        mainAxisSize: expandTriggers ? MainAxisSize.max : mainAxisSize,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: gap,
        children: rowChildren,
      );
      if (!expandTriggers) {
        listContent = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: listContent,
        );
      }
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: _ShadTabsListScope(
        variant: variant,
        child: Container(
          padding: effectivePadding,
          decoration: decoration,
          child: listContent,
        ),
      ),
    );
  }
}

/// Interactive tab trigger within [ShadTabsList], matching shadcn/ui
/// `TabsTrigger`.
class ShadTabsTrigger extends StatefulWidget {
  const ShadTabsTrigger({
    super.key,
    required this.value,
    this.child,
    this.leading,
    this.trailing,
    this.disabled = false,
    this.focusNode,
    this.autofocus = false,
    this.padding,
    this.semanticLabel,
  }) : assert(
          child != null || leading != null || trailing != null,
          'Provide at least one of child, leading, or trailing.',
        );

  final String value;
  final Widget? child;
  final Widget? leading;
  final Widget? trailing;
  final bool disabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;

  @override
  State<ShadTabsTrigger> createState() => _ShadTabsTriggerState();
}

class _ShadTabsTriggerState extends State<ShadTabsTrigger> {
  FocusNode? _internalFocusNode;
  ShadTabsScope? _scope;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = ShadTabsScope.maybeOf(context);
    if (_scope?.owner != nextScope?.owner) {
      _scope?.unregisterTrigger(widget.value, _effectiveFocusNode);
    }
    _scope = nextScope;
    _scope?.registerTrigger(
      widget.value,
      _effectiveFocusNode,
      disabled: widget.disabled,
    );
  }

  @override
  void didUpdateWidget(ShadTabsTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      final oldNode = oldWidget.focusNode ?? _internalFocusNode;
      if (oldNode != null) {
        _scope?.unregisterTrigger(oldWidget.value, oldNode);
      }
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    } else if (oldWidget.value != widget.value) {
      _scope?.unregisterTrigger(oldWidget.value, _effectiveFocusNode);
    }
    _scope?.registerTrigger(
      widget.value,
      _effectiveFocusNode,
      disabled: widget.disabled,
    );
  }

  @override
  void dispose() {
    _scope?.unregisterTrigger(widget.value, _effectiveFocusNode);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final scope = ShadTabsScope.maybeOf(context);
    final listScope = _ShadTabsListScope.maybeOf(context);
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;

    final isActive = scope?.activeValue == widget.value;
    final orientation = scope?.orientation ?? ShadTabsOrientation.horizontal;
    final isVertical = orientation == ShadTabsOrientation.vertical;
    final isLine = listScope?.variant == ShadTabsListVariant.line;

    final effectivePadding = widget.padding ??
        (isLine
            ? const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0)
            : const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0));

    return Focus(
      skipTraversal: true,
      canRequestFocus: false,
      onKeyEvent: (node, event) {
        if (widget.disabled || scope == null) return KeyEventResult.ignored;
        return scope.handleTriggerKeyEvent(widget.value, event, dir);
      },
      child: ShadInteractive(
        enabled: !widget.disabled,
        focusNode: _effectiveFocusNode,
        autofocus: widget.autofocus,
        semanticLabel: widget.semanticLabel,
        semanticButton: true,
        semanticSelected: isActive,
        onTap: widget.disabled ? null : () => scope?.selectTab(widget.value),
        builder: (context, state) {
          final Color fg = isActive
              ? c.foreground
              : (state.hovered && !state.disabled
                  ? c.foreground
                  : c.mutedForeground);

          final BoxDecoration decoration;
          if (isLine) {
            final indicatorColor =
                isActive ? c.foreground : const Color(0x00000000);
            decoration = BoxDecoration(
              color: const Color(0x00000000),
              border: isVertical
                  ? BorderDirectional(
                      end: BorderSide(color: indicatorColor, width: 2.0),
                    )
                  : Border(
                      bottom: BorderSide(color: indicatorColor, width: 2.0),
                    ),
              boxShadow: shadFocusRingShadows(
                theme,
                focused: state.focused,
              ),
            );
          } else {
            final bg = isActive
                ? (isDark ? c.input.withValues(alpha: 0.3) : c.background)
                : const Color(0x00000000);
            final border = isActive && isDark
                ? Border.all(color: c.input, width: 1.0)
                : null;
            decoration = BoxDecoration(
              color: bg,
              borderRadius: theme.radii.borderRadiusSm,
              border: border,
              boxShadow: shadFocusRingShadows(
                theme,
                focused: state.focused,
                baseShadows: isActive ? theme.shadows.xs : null,
              ),
            );
          }

          final items = <Widget>[
            ?widget.leading,
            ?widget.child,
            ?widget.trailing,
          ];

          final textStyle = theme.typography.resolve(
            const TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
            color: fg,
          );

          Widget trigger = AnimatedContainer(
            duration: theme.animationDuration,
            padding: effectivePadding,
            decoration: decoration,
            alignment: isVertical
                ? AlignmentDirectional.centerStart
                : Alignment.center,
            child: DefaultTextStyle.merge(
              style: textStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: IconTheme(
                data: IconThemeData(color: fg, size: 16.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: isVertical
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 6.0,
                  children: items,
                ),
              ),
            ),
          );

          if (state.disabled) {
            trigger = Opacity(opacity: 0.5, child: trigger);
          }

          return trigger;
        },
      ),
    );
  }
}

/// Content panel associated with a [ShadTabsTrigger] of matching [value],
/// matching shadcn/ui `TabsContent`.
class ShadTabsContent extends StatelessWidget {
  const ShadTabsContent({
    super.key,
    required this.value,
    required this.child,
    this.maintainState = false,
    this.padding,
    this.semanticLabel,
  });

  /// Tab value that activates this panel.
  final String value;

  final Widget child;

  /// When `true`, keeps the panel mounted offstage while inactive so internal
  /// widget state (such as scroll offsets or text fields) is preserved.
  final bool maintainState;

  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scope = ShadTabsScope.maybeOf(context);
    final isActive = scope?.activeValue == value;

    Widget content =
        padding != null ? Padding(padding: padding!, child: child) : child;

    if (maintainState) {
      return Offstage(
        offstage: !isActive,
        child: TickerMode(
          enabled: isActive,
          child: ExcludeSemantics(
            excluding: !isActive,
            child: Semantics(
              container: true,
              label: semanticLabel,
              child: content,
            ),
          ),
        ),
      );
    }

    if (!isActive) {
      return const SizedBox.shrink();
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: content,
    );
  }
}
