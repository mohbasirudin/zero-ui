import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';

/// Selection mode for [ShadAccordion].
enum ShadAccordionType {
  single,
  multiple,
}

/// A vertically stacked set of interactive headings that each reveal a section
/// of content, matching the shadcn/ui `Accordion` component.
///
/// Supports [ShadAccordionType.single] (with optional [collapsible] toggle-off)
/// and [ShadAccordionType.multiple], controlled and uncontrolled state,
/// [disabled] group or per-item state, [bordered] framed styling, WAI-ARIA
/// keyboard navigation (ArrowUp/ArrowDown/Home/End/Enter/Space), smooth
/// collapse/expand animations, rotating chevron icons, and RTL mirroring.
class ShadAccordion extends StatefulWidget {
  const ShadAccordion({
    super.key,
    this.type = ShadAccordionType.single,
    this.collapsible = true,
    this.value,
    this.values,
    this.defaultValue,
    this.defaultValues,
    this.onValueChange,
    this.onValuesChange,
    this.disabled = false,
    this.bordered = false,
    required this.children,
  });

  /// Whether only one item (`single`) or multiple items (`multiple`) may be
  /// open simultaneously.
  final ShadAccordionType type;

  /// When [type] is [ShadAccordionType.single], controls whether clicking an
  /// open item collapses it (defaults to `true`).
  final bool collapsible;

  /// Controlled open item value for [ShadAccordionType.single].
  final String? value;

  /// Controlled open item values for [ShadAccordionType.multiple] (or single).
  final Set<String>? values;

  /// Initial open item value when uncontrolled (`single`).
  final String? defaultValue;

  /// Initial open item values when uncontrolled (`multiple` or `single`).
  final Set<String>? defaultValues;

  /// Callback invoked with the new open item value in `single` mode (nullable
  /// when all items are collapsed).
  final ValueChanged<String?>? onValueChange;

  /// Callback invoked with the complete set of open item values.
  final ValueChanged<Set<String>>? onValuesChange;

  /// Disables all accordion items when `true`.
  final bool disabled;

  /// Wraps the accordion in a rounded border card with horizontal item padding.
  final bool bordered;

  /// Child items (typically [ShadAccordionItem] widgets).
  final List<Widget> children;

  @override
  State<ShadAccordion> createState() => _ShadAccordionState();
}

class _ShadAccordionState extends State<ShadAccordion> {
  late Set<String> _internalValues;
  final Map<int, FocusNode> _triggerNodes = {};

  bool get _isControlledByValues => widget.values != null;
  bool get _isControlledBySingleValue => widget.value != null;

  Set<String> get _openValues {
    if (_isControlledByValues) {
      return widget.values!;
    }
    if (_isControlledBySingleValue) {
      return <String>{widget.value!};
    }
    return _internalValues;
  }

  @override
  void initState() {
    super.initState();
    _internalValues = _computeInitialValues();
  }

  Set<String> _computeInitialValues() {
    if (widget.values != null) {
      return Set<String>.from(widget.values!);
    }
    if (widget.value != null) {
      return <String>{widget.value!};
    }
    if (widget.defaultValues != null) {
      if (widget.type == ShadAccordionType.single &&
          widget.defaultValues!.isNotEmpty) {
        return <String>{widget.defaultValues!.first};
      }
      return Set<String>.from(widget.defaultValues!);
    }
    if (widget.defaultValue != null) {
      return <String>{widget.defaultValue!};
    }
    return <String>{};
  }

  @override
  void didUpdateWidget(ShadAccordion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != null &&
        widget.value == null &&
        widget.values == null) {
      _internalValues = <String>{};
    }
    if (widget.values != null && oldWidget.values == null) {
      _internalValues = Set<String>.from(widget.values!);
    }
  }

  void _registerTriggerNode(int index, FocusNode node) {
    _triggerNodes[index] = node;
  }

  void _unregisterTriggerNode(int index, FocusNode node) {
    if (_triggerNodes[index] == node) {
      _triggerNodes.remove(index);
    }
  }

  void _moveFocus(int fromIndex, int step) {
    final sorted = _triggerNodes.keys.toList()..sort();
    if (sorted.isEmpty) return;
    final pos = sorted.indexOf(fromIndex);
    if (pos == -1) return;
    final len = sorted.length;
    for (var offset = 1; offset <= len; offset++) {
      final idx = sorted[(pos + step * offset % len + len) % len];
      final node = _triggerNodes[idx];
      if (node != null && node.canRequestFocus) {
        node.requestFocus();
        return;
      }
    }
  }

  void _focusEdge({required bool first}) {
    final sorted = _triggerNodes.keys.toList()..sort();
    final ordered = first ? sorted : sorted.reversed;
    for (final idx in ordered) {
      final node = _triggerNodes[idx];
      if (node != null && node.canRequestFocus) {
        node.requestFocus();
        return;
      }
    }
  }

  void _toggleItem(String itemValue) {
    if (widget.disabled) return;
    final current = _openValues;
    final Set<String> next;

    if (widget.type == ShadAccordionType.single) {
      if (current.contains(itemValue)) {
        if (!widget.collapsible) {
          return;
        }
        next = <String>{};
      } else {
        next = <String>{itemValue};
      }
    } else {
      next = Set<String>.from(current);
      if (!next.remove(itemValue)) {
        next.add(itemValue);
      }
    }

    if (!_isControlledByValues && !_isControlledBySingleValue) {
      setState(() => _internalValues = next);
    }

    widget.onValueChange?.call(next.isEmpty ? null : next.first);
    widget.onValuesChange?.call(Set<String>.unmodifiable(next));
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final total = widget.children.length;

    Widget column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < total; i++)
          _ShadAccordionSlot(
            index: i,
            isLast: i == total - 1,
            child: widget.children[i],
          ),
      ],
    );

    if (widget.bordered) {
      column = Container(
        decoration: BoxDecoration(
          borderRadius: theme.radii.borderRadiusLg,
          border: Border.all(color: theme.colors.border, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: column,
      );
    }

    return _ShadAccordionScope(
      openValues: _openValues,
      disabled: widget.disabled,
      bordered: widget.bordered,
      toggleItem: _toggleItem,
      registerNode: _registerTriggerNode,
      unregisterNode: _unregisterTriggerNode,
      moveFocus: _moveFocus,
      focusEdge: _focusEdge,
      child: column,
    );
  }
}

class _ShadAccordionScope extends InheritedWidget {
  const _ShadAccordionScope({
    required this.openValues,
    required this.disabled,
    required this.bordered,
    required this.toggleItem,
    required this.registerNode,
    required this.unregisterNode,
    required this.moveFocus,
    required this.focusEdge,
    required super.child,
  });

  final Set<String> openValues;
  final bool disabled;
  final bool bordered;
  final ValueChanged<String> toggleItem;
  final void Function(int index, FocusNode node) registerNode;
  final void Function(int index, FocusNode node) unregisterNode;
  final void Function(int fromIndex, int step) moveFocus;
  final void Function({required bool first}) focusEdge;

  static _ShadAccordionScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadAccordionScope>();
  }

  @override
  bool updateShouldNotify(_ShadAccordionScope oldWidget) {
    return openValues != oldWidget.openValues ||
        disabled != oldWidget.disabled ||
        bordered != oldWidget.bordered;
  }
}

class _ShadAccordionSlot extends InheritedWidget {
  const _ShadAccordionSlot({
    required this.index,
    required this.isLast,
    required super.child,
  });

  final int index;
  final bool isLast;

  static _ShadAccordionSlot? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadAccordionSlot>();
  }

  @override
  bool updateShouldNotify(_ShadAccordionSlot oldWidget) {
    return index != oldWidget.index || isLast != oldWidget.isLast;
  }
}

class _ShadAccordionItemScope extends InheritedWidget {
  const _ShadAccordionItemScope({
    required this.value,
    required this.isOpen,
    required this.disabled,
    required this.toggle,
    required super.child,
  });

  final String value;
  final bool isOpen;
  final bool disabled;
  final VoidCallback toggle;

  static _ShadAccordionItemScope of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<_ShadAccordionItemScope>();
    if (scope == null) {
      throw FlutterError(
        'ShadAccordionTrigger and ShadAccordionContent must be descendants of ShadAccordionItem.',
      );
    }
    return scope;
  }

  @override
  bool updateShouldNotify(_ShadAccordionItemScope oldWidget) {
    return value != oldWidget.value ||
        isOpen != oldWidget.isOpen ||
        disabled != oldWidget.disabled;
  }
}

/// An individual collapsible section inside a [ShadAccordion].
class ShadAccordionItem extends StatelessWidget {
  const ShadAccordionItem({
    super.key,
    required this.value,
    this.disabled = false,
    this.child,
    this.children,
    this.padding,
    this.showBorder,
  })  : assert(
          child != null || children != null,
          'Provide either child or children.',
        ),
        assert(
          child == null || children == null,
          'Cannot provide both child and children.',
        );

  /// Unique string value identifying this item inside [ShadAccordion].
  final String value;

  /// Disables toggling this item when `true`.
  final bool disabled;

  /// Single child widget containing trigger and content.
  final Widget? child;

  /// Convenience list of children (typically `[ShadAccordionTrigger, ShadAccordionContent]`).
  final List<Widget>? children;

  /// Optional padding override for the item. Defaults to horizontal `16px`
  /// when enclosing [ShadAccordion.bordered] is `true`, otherwise zero.
  final EdgeInsetsGeometry? padding;

  /// Explicit override for whether a bottom divider border is rendered.
  /// Defaults to `true` for every item except the last item.
  final bool? showBorder;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final accordion = _ShadAccordionScope.maybeOf(context);
    final slot = _ShadAccordionSlot.maybeOf(context);

    final isOpen = accordion?.openValues.contains(value) ?? false;
    final isDisabled = disabled || (accordion?.disabled ?? false);
    final isBordered = accordion?.bordered ?? false;
    final shouldShowBorder = showBorder ?? !(slot?.isLast ?? false);

    final effectivePadding = padding ??
        (isBordered
            ? const EdgeInsets.symmetric(horizontal: 16.0)
            : EdgeInsets.zero);

    final Widget body = child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children!,
        );

    return _ShadAccordionItemScope(
      value: value,
      isOpen: isOpen,
      disabled: isDisabled,
      toggle: () {
        if (!isDisabled) {
          accordion?.toggleItem(value);
        }
      },
      child: Container(
        padding: effectivePadding,
        decoration: shouldShowBorder
            ? BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: theme.colors.border,
                    width: 1.0,
                  ),
                ),
              )
            : null,
        child: body,
      ),
    );
  }
}

/// Interactive heading trigger for a [ShadAccordionItem] with a rotating
/// chevron indicator, hover underline, focus ring, and WAI-ARIA keyboard
/// navigation.
class ShadAccordionTrigger extends StatefulWidget {
  const ShadAccordionTrigger({
    super.key,
    required this.child,
    this.icon,
    this.rotateIcon = true,
    this.padding,
    this.focusNode,
    this.semanticLabel,
  });

  /// Heading label widget.
  final Widget child;

  /// Optional trailing indicator icon (defaults to a rotating `chevronDown`).
  final Widget? icon;

  /// Whether [icon] rotates 180 degrees when expanded (defaults to `true`).
  final bool rotateIcon;

  /// Inner vertical/horizontal padding (defaults to `vertical: 16.0`).
  final EdgeInsetsGeometry? padding;

  /// Optional focus node for keyboard navigation.
  final FocusNode? focusNode;

  /// Accessible label for screen readers.
  final String? semanticLabel;

  @override
  State<ShadAccordionTrigger> createState() => _ShadAccordionTriggerState();
}

class _ShadAccordionTriggerState extends State<ShadAccordionTrigger> {
  FocusNode? _internalFocusNode;
  _ShadAccordionScope? _accordionScope;
  int? _registeredIndex;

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
    final nextAccordion = _ShadAccordionScope.maybeOf(context);
    final slot = _ShadAccordionSlot.maybeOf(context);
    final nextIndex = slot?.index;

    if (_accordionScope != nextAccordion || _registeredIndex != nextIndex) {
      if (_accordionScope != null && _registeredIndex != null) {
        _accordionScope!.unregisterNode(_registeredIndex!, _effectiveFocusNode);
      }
      _accordionScope = nextAccordion;
      _registeredIndex = nextIndex;
      if (_accordionScope != null && _registeredIndex != null) {
        _accordionScope!.registerNode(_registeredIndex!, _effectiveFocusNode);
      }
    }
  }

  @override
  void didUpdateWidget(ShadAccordionTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      if (_accordionScope != null && _registeredIndex != null) {
        _accordionScope!.unregisterNode(
          _registeredIndex!,
          oldWidget.focusNode ?? _internalFocusNode!,
        );
      }
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
      if (_accordionScope != null && _registeredIndex != null) {
        _accordionScope!.registerNode(_registeredIndex!, _effectiveFocusNode);
      }
    }
  }

  @override
  void dispose() {
    if (_accordionScope != null && _registeredIndex != null) {
      _accordionScope!.unregisterNode(_registeredIndex!, _effectiveFocusNode);
    }
    _internalFocusNode?.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final scope = _accordionScope;
    final index = _registeredIndex;
    if (scope == null || index == null) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      scope.moveFocus(index, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      scope.moveFocus(index, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      scope.focusEdge(first: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      scope.focusEdge(first: false);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final item = _ShadAccordionItemScope.of(context);
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final effectivePadding =
        widget.padding ?? const EdgeInsets.symmetric(vertical: 16.0);

    final Widget indicator = widget.icon ??
        ShadIcon(
          ShadIconData.chevronDown,
          size: 16.0,
          color: c.mutedForeground,
        );

    final Widget trailingIcon = widget.rotateIcon
        ? AnimatedRotation(
            turns: item.isOpen ? 0.5 : 0.0,
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: indicator,
          )
        : indicator;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) => _handleKeyEvent(event),
      child: Semantics(
        header: true,
        expanded: item.isOpen,
        child: ShadInteractive(
          enabled: !item.disabled,
          onTap: item.toggle,
          focusNode: _effectiveFocusNode,
          semanticLabel: widget.semanticLabel,
          semanticButton: true,
          builder: (context, state) {
            final labelStyle = theme.typography
                .resolve(
                  theme.typography.label,
                  color: c.foreground,
                )
                .copyWith(
                  decoration: (!state.disabled && state.hovered)
                      ? TextDecoration.underline
                      : TextDecoration.none,
                  decorationColor: c.foreground,
                );

            Widget triggerBox = AnimatedContainer(
              duration: theme.animationDuration,
              padding: effectivePadding,
              decoration: BoxDecoration(
                borderRadius: theme.radii.borderRadiusSm,
                boxShadow: shadFocusRingShadows(
                  theme,
                  focused: state.focused,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: labelStyle,
                      textAlign: TextAlign.start,
                      child: widget.child,
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  trailingIcon,
                ],
              ),
            );

            if (state.disabled) {
              triggerBox = Opacity(opacity: 0.5, child: triggerBox);
            }

            return triggerBox;
          },
        ),
      ),
    );
  }
}

/// Smoothly animated content panel for a [ShadAccordionItem].
class ShadAccordionContent extends StatefulWidget {
  const ShadAccordionContent({
    super.key,
    required this.child,
    this.padding,
    this.maintainState = false,
    this.duration,
    this.curve = Curves.easeInOut,
  });

  /// Panel body displayed when the enclosing [ShadAccordionItem] is open.
  final Widget child;

  /// Inner padding around [child] (defaults to `EdgeInsets.only(bottom: 16.0)`).
  final EdgeInsetsGeometry? padding;

  /// Keeps [child] mounted offstage while collapsed when `true`.
  final bool maintainState;

  /// Optional animation duration override.
  final Duration? duration;

  /// Curve for the collapse/expand animation.
  final Curve curve;

  @override
  State<ShadAccordionContent> createState() => _ShadAccordionContentState();
}

class _ShadAccordionContentState extends State<ShadAccordionContent>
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

    final isOpen = _ShadAccordionItemScope.of(context).isOpen;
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
  void didUpdateWidget(ShadAccordionContent oldWidget) {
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
    final theme = ShadTheme.of(context);
    final item = _ShadAccordionItemScope.of(context);
    final closed = !item.isOpen && _controller.isDismissed;

    if (closed && !widget.maintainState) {
      return const SizedBox.shrink();
    }

    final effectivePadding =
        widget.padding ?? const EdgeInsets.only(bottom: 16.0);

    final bodyStyle = theme.typography.resolve(
      theme.typography.body,
      color: theme.colors.foreground,
    );

    final Widget paddedChild = Padding(
      padding: effectivePadding,
      child: DefaultTextStyle.merge(
        style: bodyStyle,
        child: widget.child,
      ),
    );

    final Widget animated = AnimatedBuilder(
      animation: _heightFactor,
      child: paddedChild,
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
          child: animated,
        ),
      );
    }

    return animated;
  }
}
