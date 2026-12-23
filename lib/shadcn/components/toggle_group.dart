import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_responsive_layout.dart';
import 'toggle.dart';

/// Selection mode for [ShadToggleGroup].
enum ShadToggleGroupType { single, multiple }

/// Layout direction for [ShadToggleGroup].
enum ShadToggleGroupOrientation { horizontal, vertical }

/// A set of two-state toggle buttons that can be toggled on or off in single
/// or multiple selection mode, matching the shadcn/ui `ToggleGroup` component.
///
/// When [spacing] is `0` (default), adjacent items connect seamlessly with
/// merged borders and rounded outer corners only. Set [spacing] > `0` for
/// separated items with individual borders and corner radii.
class ShadToggleGroup<T> extends StatefulWidget {
  const ShadToggleGroup({
    super.key,
    this.type = ShadToggleGroupType.single,
    this.value,
    this.values,
    this.defaultValue,
    this.defaultValues,
    this.onChanged,
    this.onValuesChanged,
    this.variant = ShadToggleVariant.defaultVariant,
    this.size = ShadToggleSize.defaultSize,
    this.orientation = ShadToggleGroupOrientation.horizontal,
    this.spacing = 0.0,
    this.disabled = false,
    required this.children,
  }) : assert(spacing >= 0.0, 'spacing must be non-negative');

  /// Single or multiple selection mode (defaults to [ShadToggleGroupType.single]).
  final ShadToggleGroupType type;

  /// Controlled selected value for [ShadToggleGroupType.single].
  final T? value;

  /// Controlled selected values for [ShadToggleGroupType.multiple] (or single).
  final Set<T>? values;

  /// Initial selected value for uncontrolled single mode.
  final T? defaultValue;

  /// Initial selected values for uncontrolled multiple mode.
  final Set<T>? defaultValues;

  /// Callback for [ShadToggleGroupType.single] selection changes (nullable when deselected).
  final ValueChanged<T?>? onChanged;

  /// Callback for selection changes delivering the full selected set.
  final ValueChanged<Set<T>>? onValuesChanged;

  /// Visual variant inherited by all descendant [ShadToggleGroupItem]s.
  final ShadToggleVariant variant;

  /// Size preset inherited by all descendant [ShadToggleGroupItem]s.
  final ShadToggleSize size;

  /// Horizontal or vertical layout orientation.
  final ShadToggleGroupOrientation orientation;

  /// Gap in logical pixels between items. Defaults to `0.0` (connected items
  /// with merged borders).
  final double spacing;

  /// Disables all items within the group.
  final bool disabled;

  /// Items within the toggle group (typically [ShadToggleGroupItem] widgets).
  final List<Widget> children;

  @override
  State<ShadToggleGroup<T>> createState() => _ShadToggleGroupState<T>();
}

class _ShadToggleGroupState<T> extends State<ShadToggleGroup<T>> {
  late Set<T> _internalValues;
  final Map<int, FocusNode> _registeredNodes = {};

  bool get _isControlledByValues => widget.values != null;
  bool get _isControlledBySingleValue => widget.value != null;

  Set<T> get _effectiveValues {
    if (_isControlledByValues) {
      return widget.values!;
    }
    if (_isControlledBySingleValue) {
      return <T>{widget.value as T};
    }
    return _internalValues;
  }

  @override
  void initState() {
    super.initState();
    _internalValues = _computeInitialValues();
  }

  Set<T> _computeInitialValues() {
    if (widget.values != null) {
      return Set<T>.from(widget.values!);
    }
    if (widget.value != null) {
      return <T>{widget.value as T};
    }
    if (widget.defaultValues != null) {
      if (widget.type == ShadToggleGroupType.single &&
          widget.defaultValues!.isNotEmpty) {
        return <T>{widget.defaultValues!.first};
      }
      return Set<T>.from(widget.defaultValues!);
    }
    if (widget.defaultValue != null) {
      return <T>{widget.defaultValue as T};
    }
    return <T>{};
  }

  @override
  void didUpdateWidget(ShadToggleGroup<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If parent was controlling via `value` and cleared it back to `null`,
    // mirror that clear into internal state so the UI clears cleanly.
    if (oldWidget.value != null &&
        widget.value == null &&
        widget.values == null) {
      _internalValues = <T>{};
    }
    if (widget.values != null && oldWidget.values == null) {
      _internalValues = Set<T>.from(widget.values!);
    }
  }

  void _registerNode(int index, FocusNode node) {
    _registeredNodes[index] = node;
  }

  void _unregisterNode(int index, FocusNode node) {
    if (_registeredNodes[index] == node) {
      _registeredNodes.remove(index);
    }
  }

  void _moveFocus(int fromIndex, int step) {
    final sortedKeys = _registeredNodes.keys.toList()..sort();
    if (sortedKeys.isEmpty) return;
    final currentPos = sortedKeys.indexOf(fromIndex);
    if (currentPos == -1) return;

    final count = sortedKeys.length;
    for (var offset = 1; offset <= count; offset++) {
      final candidateIdx =
          sortedKeys[(currentPos + step * offset % count + count) % count];
      final node = _registeredNodes[candidateIdx];
      if (node != null && node.canRequestFocus) {
        node.requestFocus();
        return;
      }
    }
  }

  void _focusEdge({required bool first}) {
    final sortedKeys = _registeredNodes.keys.toList()..sort();
    final ordered = first ? sortedKeys : sortedKeys.reversed;
    for (final idx in ordered) {
      final node = _registeredNodes[idx];
      if (node != null && node.canRequestFocus) {
        node.requestFocus();
        return;
      }
    }
  }

  void _handleItemToggle(T itemValue) {
    if (widget.disabled) return;
    final current = _effectiveValues;
    final Set<T> next;
    if (widget.type == ShadToggleGroupType.single) {
      if (current.contains(itemValue)) {
        next = <T>{};
      } else {
        next = <T>{itemValue};
      }
    } else {
      next = Set<T>.from(current);
      if (!next.remove(itemValue)) {
        next.add(itemValue);
      }
    }

    if (!_isControlledByValues && !_isControlledBySingleValue) {
      setState(() => _internalValues = next);
    }

    widget.onChanged?.call(next.isEmpty ? null : next.first);
    widget.onValuesChanged?.call(Set<T>.unmodifiable(next));
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.children.length;
    final isHorizontal =
        widget.orientation == ShadToggleGroupOrientation.horizontal;
    final effectiveValues = _effectiveValues;

    final builtChildren = <Widget>[];
    for (var i = 0; i < total; i++) {
      if (i > 0 && widget.spacing > 0) {
        builtChildren.add(
          isHorizontal
              ? SizedBox(width: widget.spacing)
              : SizedBox(height: widget.spacing),
        );
      }
      builtChildren.add(
        _ShadToggleGroupItemPosition(
          index: i,
          total: total,
          child: widget.children[i],
        ),
      );
    }

    final Widget layout = isHorizontal
        // Scrolls sideways instead of overflowing on narrow screens.
        ? ShadOverflowScroll(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: builtChildren,
            ),
          )
        : IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: builtChildren,
            ),
          );

    return _ShadToggleGroupScope(
      variant: widget.variant,
      size: widget.size,
      orientation: widget.orientation,
      spacing: widget.spacing,
      disabled: widget.disabled,
      selectedValues: effectiveValues,
      onToggle: (val) {
        if (val is T) {
          _handleItemToggle(val);
        }
      },
      registerNode: _registerNode,
      unregisterNode: _unregisterNode,
      moveFocus: _moveFocus,
      focusEdge: _focusEdge,
      child: Semantics(container: true, child: layout),
    );
  }
}

class _ShadToggleGroupScope extends InheritedWidget {
  const _ShadToggleGroupScope({
    required this.variant,
    required this.size,
    required this.orientation,
    required this.spacing,
    required this.disabled,
    required this.selectedValues,
    required this.onToggle,
    required this.registerNode,
    required this.unregisterNode,
    required this.moveFocus,
    required this.focusEdge,
    required super.child,
  });

  final ShadToggleVariant variant;
  final ShadToggleSize size;
  final ShadToggleGroupOrientation orientation;
  final double spacing;
  final bool disabled;
  final Set<dynamic> selectedValues;
  final void Function(dynamic value) onToggle;
  final void Function(int index, FocusNode node) registerNode;
  final void Function(int index, FocusNode node) unregisterNode;
  final void Function(int fromIndex, int step) moveFocus;
  final void Function({required bool first}) focusEdge;

  static _ShadToggleGroupScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadToggleGroupScope>();
  }

  @override
  bool updateShouldNotify(_ShadToggleGroupScope oldWidget) {
    return variant != oldWidget.variant ||
        size != oldWidget.size ||
        orientation != oldWidget.orientation ||
        spacing != oldWidget.spacing ||
        disabled != oldWidget.disabled ||
        selectedValues != oldWidget.selectedValues;
  }
}

class _ShadToggleGroupItemPosition extends InheritedWidget {
  const _ShadToggleGroupItemPosition({
    required this.index,
    required this.total,
    required super.child,
  });

  final int index;
  final int total;

  static _ShadToggleGroupItemPosition? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadToggleGroupItemPosition>();
  }

  @override
  bool updateShouldNotify(_ShadToggleGroupItemPosition oldWidget) {
    return index != oldWidget.index || total != oldWidget.total;
  }
}

/// An individual selectable item inside a [ShadToggleGroup].
class ShadToggleGroupItem<T> extends StatefulWidget {
  const ShadToggleGroupItem({
    super.key,
    required this.value,
    this.disabled = false,
    required this.child,
    this.leading,
    this.trailing,
    this.focusNode,
    this.padding,
    this.width,
    this.height,
    this.borderRadius,
    this.semanticLabel,
  });

  /// Unique value identifying this toggle item within its [ShadToggleGroup].
  final T value;

  /// Disables this individual item regardless of the group's disabled state.
  final bool disabled;

  /// Primary content displayed inside the toggle item.
  final Widget child;

  /// Optional inline-start widget before [child].
  final Widget? leading;

  /// Optional inline-end widget after [child].
  final Widget? trailing;

  /// Optional focus node for keyboard focus management.
  final FocusNode? focusNode;

  /// Optional inner padding override.
  final EdgeInsetsGeometry? padding;

  /// Optional explicit width override.
  final double? width;

  /// Optional explicit height override.
  final double? height;

  /// Optional corner radius override (overrides connected-group corner merging).
  final BorderRadiusGeometry? borderRadius;

  /// Accessible label for screen readers.
  final String? semanticLabel;

  @override
  State<ShadToggleGroupItem<T>> createState() => _ShadToggleGroupItemState<T>();
}

class _ShadToggleGroupItemState<T> extends State<ShadToggleGroupItem<T>> {
  FocusNode? _internalFocusNode;
  _ShadToggleGroupScope? _scope;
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
    final nextScope = _ShadToggleGroupScope.maybeOf(context);
    final pos = _ShadToggleGroupItemPosition.maybeOf(context);
    final nextIndex = pos?.index;

    if (_scope != nextScope || _registeredIndex != nextIndex) {
      if (_scope != null && _registeredIndex != null) {
        _scope!.unregisterNode(_registeredIndex!, _effectiveFocusNode);
      }
      _scope = nextScope;
      _registeredIndex = nextIndex;
      if (_scope != null && _registeredIndex != null) {
        _scope!.registerNode(_registeredIndex!, _effectiveFocusNode);
      }
    }
  }

  @override
  void didUpdateWidget(ShadToggleGroupItem<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      if (_scope != null && _registeredIndex != null) {
        _scope!.unregisterNode(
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
      if (_scope != null && _registeredIndex != null) {
        _scope!.registerNode(_registeredIndex!, _effectiveFocusNode);
      }
    }
  }

  @override
  void dispose() {
    if (_scope != null && _registeredIndex != null) {
      _scope!.unregisterNode(_registeredIndex!, _effectiveFocusNode);
    }
    _internalFocusNode?.dispose();
    super.dispose();
  }

  BorderRadiusGeometry? _resolveGroupedRadius(
    ShadThemeData theme,
    _ShadToggleGroupScope scope,
    _ShadToggleGroupItemPosition? pos,
    TextDirection dir,
  ) {
    if (widget.borderRadius != null) return widget.borderRadius;
    if (scope.spacing > 0 || pos == null || pos.total <= 1) {
      return theme.radii.borderRadiusMd;
    }

    final r = Radius.circular(theme.radii.md);
    final isFirst = pos.index == 0;
    final isLast = pos.index == pos.total - 1;

    if (scope.orientation == ShadToggleGroupOrientation.horizontal) {
      final isRtl = dir == TextDirection.rtl;
      if (isFirst) {
        return isRtl
            ? BorderRadius.horizontal(right: r)
            : BorderRadius.horizontal(left: r);
      }
      if (isLast) {
        return isRtl
            ? BorderRadius.horizontal(left: r)
            : BorderRadius.horizontal(right: r);
      }
      return BorderRadius.zero;
    } else {
      if (isFirst) {
        return BorderRadius.vertical(top: r);
      }
      if (isLast) {
        return BorderRadius.vertical(bottom: r);
      }
      return BorderRadius.zero;
    }
  }

  BoxBorder? _resolveGroupedBorder(
    ShadThemeData theme,
    _ShadToggleGroupScope scope,
    _ShadToggleGroupItemPosition? pos,
    TextDirection dir,
  ) {
    if (scope.variant != ShadToggleVariant.outline) return null;
    if (scope.spacing > 0 || pos == null || pos.total <= 1) return null;

    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark ? theme.colors.input : theme.colors.border;
    final side = BorderSide(color: borderColor, width: 1.0);
    final isFirst = pos.index == 0;

    if (scope.orientation == ShadToggleGroupOrientation.horizontal) {
      if (isFirst) {
        return Border.fromBorderSide(side);
      }
      final isRtl = dir == TextDirection.rtl;
      return Border(
        top: side,
        bottom: side,
        left: isRtl ? side : BorderSide.none,
        right: isRtl ? BorderSide.none : side,
      );
    } else {
      if (isFirst) {
        return Border.fromBorderSide(side);
      }
      return Border(
        left: side,
        right: side,
        bottom: side,
        top: BorderSide.none,
      );
    }
  }

  KeyEventResult _handleKeyEvent(
    _ShadToggleGroupScope scope,
    int index,
    KeyEvent event,
    TextDirection dir,
  ) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final isHorizontal =
        scope.orientation == ShadToggleGroupOrientation.horizontal;
    final isRtl = dir == TextDirection.rtl;

    if (isHorizontal) {
      if (key == LogicalKeyboardKey.arrowRight) {
        scope.moveFocus(index, isRtl ? -1 : 1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowLeft) {
        scope.moveFocus(index, isRtl ? 1 : -1);
        return KeyEventResult.handled;
      }
    } else {
      if (key == LogicalKeyboardKey.arrowDown) {
        scope.moveFocus(index, 1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        scope.moveFocus(index, -1);
        return KeyEventResult.handled;
      }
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
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final scope = _ShadToggleGroupScope.maybeOf(context);
    final pos = _ShadToggleGroupItemPosition.maybeOf(context);

    final isSelected = scope?.selectedValues.contains(widget.value) ?? false;
    final isDisabled = widget.disabled || (scope?.disabled ?? false);

    final Widget toggle = ShadToggle(
      pressed: isSelected,
      onPressedChange: scope != null
          ? (_) => scope.onToggle(widget.value)
          : null,
      variant: scope?.variant ?? ShadToggleVariant.defaultVariant,
      size: scope?.size ?? ShadToggleSize.defaultSize,
      disabled: isDisabled,
      focusNode: _effectiveFocusNode,
      padding: widget.padding,
      width: widget.width,
      height: widget.height,
      borderRadius: scope != null
          ? _resolveGroupedRadius(theme, scope, pos, dir)
          : widget.borderRadius,
      border: scope != null
          ? _resolveGroupedBorder(theme, scope, pos, dir)
          : null,
      leading: widget.leading,
      trailing: widget.trailing,
      semanticLabel: widget.semanticLabel,
      child: widget.child,
    );

    if (scope == null || pos == null) {
      return toggle;
    }

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) =>
          _handleKeyEvent(scope, pos.index, event, dir),
      child: toggle,
    );
  }
}
