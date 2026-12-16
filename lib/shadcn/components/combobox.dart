import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_portal.dart';
import 'button.dart';
import 'separator.dart';

export '../utils/shad_portal.dart' show ShadAlign, ShadSide;

class _ComboboxItemEntry {
  const _ComboboxItemEntry({
    required this.value,
    required this.label,
    required this.disabled,
  });

  final Object? value;
  final String label;
  final bool disabled;
}

class _ShadComboboxContentScope extends InheritedWidget {
  const _ShadComboboxContentScope({required super.child});

  static bool isInsideContent(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_ShadComboboxContentScope>() !=
        null;
  }

  @override
  bool updateShouldNotify(_ShadComboboxContentScope oldWidget) => false;
}

class _ShadComboboxGroupScope extends InheritedWidget {
  const _ShadComboboxGroupScope({
    required this.items,
    required super.child,
  });

  final List<Object?> items;

  static _ShadComboboxGroupScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadComboboxGroupScope>();
  }

  @override
  bool updateShouldNotify(_ShadComboboxGroupScope oldWidget) {
    if (items.length != oldWidget.items.length) return true;
    for (var i = 0; i < items.length; i++) {
      if (items[i] != oldWidget.items[i]) return true;
    }
    return false;
  }
}

/// Non-generic inherited scope connecting [ShadCombobox] with all of its
/// subcomponents (`ShadComboboxInput`, `ShadComboboxTrigger`,
/// `ShadComboboxValue`, `ShadComboboxContent`, `ShadComboboxList`,
/// `ShadComboboxItem`, `ShadComboboxGroup`, `ShadComboboxCollection`,
/// `ShadComboboxEmpty`, `ShadComboboxChips`, `ShadComboboxChip`,
/// `ShadComboboxChipsInput`).
class ShadComboboxScope extends InheritedWidget {
  const ShadComboboxScope({
    super.key,
    required this.multiple,
    required this.value,
    required this.values,
    required this.items,
    required this.filteredItems,
    required this.query,
    required this.isFiltering,
    required this.isOpen,
    required this.disabled,
    required this.invalid,
    required this.clearable,
    required this.autoHighlight,
    required this.hasVisibleItems,
    required this.highlightedValue,
    required this.hasHighlightedValue,
    required this.inputController,
    required this.inputFocusNode,
    required this.triggerFocusNode,
    required this.open,
    required this.close,
    required this.toggle,
    required this.selectValue,
    required this.removeValue,
    required this.clearSelection,
    required this.setHighlightedValue,
    required this.handleInputChanged,
    required this.handleTriggerKeyEvent,
    required this.isSelected,
    required this.itemToString,
    required this.matchesQuery,
    required this.anchorWidth,
    required this.matchTargetWidth,
    required super.child,
  });

  final bool multiple;
  final Object? value;
  final List<Object?> values;
  final List<Object?> items;
  final List<Object?> filteredItems;
  final String query;
  final bool isFiltering;
  final bool isOpen;
  final bool disabled;
  final bool invalid;
  final bool clearable;
  final bool autoHighlight;
  final bool hasVisibleItems;
  final Object? highlightedValue;
  final bool hasHighlightedValue;
  final TextEditingController inputController;
  final FocusNode inputFocusNode;
  final FocusNode triggerFocusNode;
  final VoidCallback open;
  final void Function({bool restoreFocus}) close;
  final VoidCallback toggle;
  final void Function(Object? item) selectValue;
  final void Function(Object? item) removeValue;
  final VoidCallback clearSelection;
  final void Function(Object? item) setHighlightedValue;
  final ValueChanged<String> handleInputChanged;
  final KeyEventResult Function(FocusNode node, KeyEvent event)
      handleTriggerKeyEvent;
  final bool Function(Object? item) isSelected;
  final String Function(Object? item) itemToString;
  final bool Function(Object? item, String? explicitLabel) matchesQuery;
  final double? anchorWidth;
  final bool matchTargetWidth;

  static ShadComboboxScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadComboboxScope>();
  }

  static ShadComboboxScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadComboboxScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadComboboxScope oldWidget) {
    return true;
  }
}

/// Autocomplete input and multi-select chip combobox with search filtering,
/// keyboard navigation, auto-highlighting, groups, custom item builders, and
/// RTL support, matching the shadcn/ui `Combobox` component.
class ShadCombobox<T> extends StatefulWidget {
  const ShadCombobox({
    super.key,
    this.items,
    this.multiple = false,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.values,
    this.defaultValues,
    this.onValuesChanged,
    this.inputValue,
    this.defaultInputValue,
    this.onInputValueChange,
    this.itemToString,
    this.filter,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.autoHighlight = false,
    this.clearable = false,
    this.disabled = false,
    this.invalid = false,
    this.closeOnSelect,
    this.side = ShadSide.bottom,
    this.align = ShadAlign.start,
    this.sideOffset = 4.0,
    this.alignOffset = 0.0,
    this.matchTargetWidth = true,
    this.textDirection,
    this.trigger,
    this.content,
    this.child,
    this.children,
  });

  /// Data source items for [ShadComboboxList.itemBuilder].
  final List<T>? items;

  /// Enables multi-select behavior (typically paired with [ShadComboboxChips]).
  final bool multiple;

  /// Controlled single selected value (when [multiple] is `false`).
  final T? value;

  /// Initial uncontrolled single selected value.
  final T? defaultValue;

  /// Called when the single selection changes (or is cleared to `null`).
  final ValueChanged<T?>? onChanged;

  /// Controlled selected values list (when [multiple] is `true`).
  final List<T>? values;

  /// Initial uncontrolled selected values list.
  final List<T>? defaultValues;

  /// Called whenever the multi-selection changes.
  final ValueChanged<List<T>>? onValuesChanged;

  /// Controlled search input text.
  final String? inputValue;

  /// Initial uncontrolled search input text.
  final String? defaultInputValue;

  /// Called whenever the user modifies the search input.
  final ValueChanged<String>? onInputValueChange;

  /// Converts an item of type [T] into its string representation for display
  /// and default filtering (equivalent to shadcn `itemToStringValue`).
  final String Function(T item)? itemToString;

  /// Custom filter predicate (defaults to case-insensitive substring match).
  final bool Function(T item, String query)? filter;

  /// Controlled popup open state.
  final bool? open;

  /// Initial uncontrolled popup open state.
  final bool defaultOpen;

  /// Called whenever the popup open state changes.
  final ValueChanged<bool>? onOpenChange;

  /// Automatically highlights the first matching option whenever the popup
  /// opens or the filter query changes.
  final bool autoHighlight;

  /// Enables a clear button on [ShadComboboxInput] / [ShadComboboxChips].
  final bool clearable;

  /// Disables the combobox and prevents interaction.
  final bool disabled;

  /// Marks the combobox input/chips as invalid with destructive border/ring.
  final bool invalid;

  /// Whether selecting an item closes the popup (defaults to `!multiple`).
  final bool? closeOnSelect;

  final ShadSide side;
  final ShadAlign align;
  final double sideOffset;
  final double alignOffset;
  final bool matchTargetWidth;
  final TextDirection? textDirection;

  /// Explicit anchor widget ([ShadComboboxInput], [ShadComboboxChips], or
  /// [ShadComboboxTrigger]).
  final Widget? trigger;

  /// Explicit popup content widget (typically [ShadComboboxContent]).
  final Widget? content;

  /// Convenience alias for [trigger].
  final Widget? child;

  /// Shadcn-style composition children (`[trigger, ShadComboboxContent]`).
  final List<Widget>? children;

  static ShadComboboxScope of(BuildContext context) =>
      ShadComboboxScope.of(context);

  static ShadComboboxScope? maybeOf(BuildContext context) =>
      ShadComboboxScope.maybeOf(context);

  @override
  State<ShadCombobox<T>> createState() => _ShadComboboxState<T>();
}

class _ShadComboboxState<T> extends State<ShadCombobox<T>> {
  late final TextEditingController _inputController;
  late final FocusNode _inputFocusNode;
  late final FocusNode _triggerFocusNode;
  final GlobalKey _anchorKey = GlobalKey();

  T? _uncontrolledValue;
  bool _wasSingleControlled = false;
  late List<T> _uncontrolledValues;
  late bool _uncontrolledOpen;

  bool _isFiltering = false;
  bool _hasPopupInput = false;
  int _highlightedIndex = -1;
  List<_ComboboxItemEntry> _visibleEntries = const [];

  bool get _isSingleControlled => widget.value != null || _wasSingleControlled;
  T? get _currentSingle =>
      _isSingleControlled ? widget.value : _uncontrolledValue;

  bool get _isMultiControlled => widget.values != null;
  List<T> get _currentMulti =>
      _isMultiControlled ? widget.values! : _uncontrolledValues;

  bool get _isOpen => !widget.disabled && (widget.open ?? _uncontrolledOpen);

  bool get _shouldCloseOnSelect => widget.closeOnSelect ?? !widget.multiple;

  String get _effectiveQuery => widget.inputValue ?? _inputController.text;

  String _stringify(Object? raw) {
    if (raw == null) return '';
    if (widget.itemToString != null && raw is T) {
      return widget.itemToString!(raw as T);
    }
    return raw.toString();
  }

  @override
  void initState() {
    super.initState();
    _wasSingleControlled = widget.value != null;
    _uncontrolledValue = widget.value ?? widget.defaultValue;
    _uncontrolledValues = List<T>.from(
      widget.values ?? widget.defaultValues ?? const [],
    );
    _uncontrolledOpen = widget.defaultOpen;

    final initialText = widget.inputValue ??
        widget.defaultInputValue ??
        (!widget.multiple && _currentSingle != null
            ? _stringify(_currentSingle)
            : '');
    _inputController = TextEditingController(text: initialText);
    _inputFocusNode = FocusNode(onKeyEvent: _handleInputKeyEvent);
    _triggerFocusNode = FocusNode();
  }

  @override
  void didUpdateWidget(ShadCombobox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null) {
      _wasSingleControlled = true;
    }
    if (!widget.multiple &&
        widget.value != oldWidget.value &&
        widget.inputValue == null &&
        !_hasPopupInput) {
      final label = widget.value != null ? _stringify(widget.value) : '';
      if (_inputController.text != label) {
        _inputController.value = TextEditingValue(
          text: label,
          selection: TextSelection.collapsed(offset: label.length),
        );
      }
      _isFiltering = false;
    }
    if (widget.inputValue != null &&
        widget.inputValue != _inputController.text) {
      _inputController.value = TextEditingValue(
        text: widget.inputValue!,
        selection: TextSelection.collapsed(offset: widget.inputValue!.length),
      );
    }
    if (widget.disabled && _uncontrolledOpen) {
      _uncontrolledOpen = false;
      _highlightedIndex = -1;
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocusNode.dispose();
    _triggerFocusNode.dispose();
    super.dispose();
  }

  Widget _resolveTrigger() {
    final raw = widget.trigger ?? widget.child;
    if (raw != null) return raw;
    if (widget.children != null) {
      for (final w in widget.children!) {
        if (w is ShadComboboxInput ||
            w is ShadComboboxChips ||
            w is ShadComboboxTrigger) {
          return w;
        }
      }
      for (final w in widget.children!) {
        if (w is! ShadComboboxContent) return w;
      }
    }
    return widget.multiple
        ? const ShadComboboxChips()
        : const ShadComboboxInput();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final w in widget.children!) {
        if (w is ShadComboboxContent) return w;
      }
      if (widget.children!.length > 1) {
        return widget.children![1];
      }
    }
    return null;
  }

  static bool _containsComboboxInput(Widget? node) {
    if (node == null) return false;
    if (node is ShadComboboxInput) return true;
    if (node is ShadComboboxContent) {
      if (_containsComboboxInput(node.child)) return true;
      if (node.children != null) {
        for (final c in node.children!) {
          if (_containsComboboxInput(c)) return true;
        }
      }
      return false;
    }
    if (node is MultiChildRenderObjectWidget) {
      for (final c in node.children) {
        if (_containsComboboxInput(c)) return true;
      }
    } else if (node is SingleChildRenderObjectWidget) {
      return _containsComboboxInput(node.child);
    } else if (node is ProxyWidget) {
      return _containsComboboxInput(node.child);
    }
    return false;
  }

  static String? _extractText(Widget? node) {
    if (node == null) return null;
    if (node is Text) return node.data ?? node.textSpan?.toPlainText();
    if (node is Padding) return _extractText(node.child);
    if (node is Align) return _extractText(node.child);
    if (node is Row) {
      for (final c in node.children) {
        final t = _extractText(c);
        if (t != null && t.isNotEmpty) return t;
      }
    }
    return null;
  }

  bool _matchesQuery(Object? item, String? explicitLabel) {
    if (!_isFiltering) return true;
    final q = _effectiveQuery.trim();
    if (q.isEmpty) return true;
    if (widget.filter != null && item is T) {
      return widget.filter!(item, q);
    }
    final label = explicitLabel ?? _stringify(item);
    return label.toLowerCase().contains(q.toLowerCase());
  }

  List<_ComboboxItemEntry> _collectVisibleEntries(Widget? contentNode) {
    final entries = <_ComboboxItemEntry>[];
    var foundDeclarative = false;

    void visit(Widget? w) {
      if (w == null) return;
      if (w is ShadComboboxItem) {
        foundDeclarative = true;
        final label =
            w.label ?? _extractText(w.child) ?? _stringify(w.value);
        if (_matchesQuery(w.value, label)) {
          entries.add(
            _ComboboxItemEntry(
              value: w.value,
              label: label,
              disabled: w.disabled,
            ),
          );
        }
        return;
      }
      if (w is ShadComboboxGroup) {
        if (w.items != null) {
          foundDeclarative = true;
          for (final item in w.items!) {
            final label = _stringify(item);
            if (_matchesQuery(item, label)) {
              entries.add(
                _ComboboxItemEntry(
                  value: item,
                  label: label,
                  disabled: false,
                ),
              );
            }
          }
          return;
        }
        if (w.child != null) visit(w.child);
        if (w.children != null) {
          for (final c in w.children!) {
            visit(c);
          }
        }
        return;
      }
      if (w is ShadComboboxList) {
        if (w.hasItemBuilder && widget.items != null) {
          foundDeclarative = true;
          for (final item in widget.items!) {
            final label = _stringify(item);
            if (_matchesQuery(item, label)) {
              entries.add(
                _ComboboxItemEntry(
                  value: item,
                  label: label,
                  disabled: false,
                ),
              );
            }
          }
          return;
        }
        if (w.child != null) visit(w.child);
        if (w.children != null) {
          for (final c in w.children!) {
            visit(c);
          }
        }
        return;
      }
      if (w is ShadComboboxContent) {
        if (w.child != null) visit(w.child);
        if (w.children != null) {
          for (final c in w.children!) {
            visit(c);
          }
        }
        return;
      }
      if (w is MultiChildRenderObjectWidget) {
        for (final c in w.children) {
          visit(c);
        }
      } else if (w is SingleChildRenderObjectWidget) {
        visit(w.child);
      } else if (w is ProxyWidget) {
        visit(w.child);
      }
    }

    visit(contentNode);

    if (!foundDeclarative && widget.items != null) {
      for (final item in widget.items!) {
        final label = _stringify(item);
        if (_matchesQuery(item, label)) {
          entries.add(
            _ComboboxItemEntry(
              value: item,
              label: label,
              disabled: false,
            ),
          );
        }
      }
    }

    return entries;
  }

  int _firstEnabledIndex(List<_ComboboxItemEntry> list) {
    for (var i = 0; i < list.length; i++) {
      if (!list[i].disabled) return i;
    }
    return -1;
  }

  int _initialHighlightIndex(List<_ComboboxItemEntry> list) {
    if (widget.autoHighlight) {
      return _firstEnabledIndex(list);
    }
    if (!widget.multiple && _currentSingle != null) {
      for (var i = 0; i < list.length; i++) {
        if (!list[i].disabled && list[i].value == _currentSingle) {
          return i;
        }
      }
    }
    return -1;
  }

  bool _isSelected(Object? item) {
    if (widget.multiple) {
      return _currentMulti.any((v) => v == item);
    }
    return _currentSingle != null && _currentSingle == item;
  }

  void _setOpen(bool next, {bool restoreFocus = false}) {
    if (widget.disabled && next) return;
    if (_isOpen == next) return;

    final nextHighlight =
        next ? _initialHighlightIndex(_visibleEntries) : -1;

    if (widget.open == null) {
      setState(() {
        _uncontrolledOpen = next;
        _highlightedIndex = nextHighlight;
        if (!next) {
          _isFiltering = false;
          if (_hasPopupInput && widget.inputValue == null) {
            _inputController.clear();
          }
        }
      });
    } else {
      setState(() {
        _highlightedIndex = nextHighlight;
        if (!next) {
          _isFiltering = false;
          if (_hasPopupInput && widget.inputValue == null) {
            _inputController.clear();
          }
        }
      });
    }
    widget.onOpenChange?.call(next);

    if (next && _hasPopupInput) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isOpen) {
          _inputFocusNode.requestFocus();
        }
      });
    } else if (!next && restoreFocus && !widget.disabled) {
      if (_hasPopupInput) {
        _triggerFocusNode.requestFocus();
      } else {
        _inputFocusNode.requestFocus();
      }
    }
  }

  void _openMenu() => _setOpen(true);

  void _closeMenu({bool restoreFocus = false}) =>
      _setOpen(false, restoreFocus: restoreFocus);

  void _toggleMenu() {
    if (_isOpen) {
      _closeMenu(restoreFocus: true);
    } else {
      _openMenu();
    }
  }

  void _selectValue(Object? raw) {
    if (widget.disabled) return;
    if (raw is! T) return;

    if (widget.multiple) {
      final next = List<T>.from(_currentMulti);
      final idx = next.indexOf(raw);
      if (idx >= 0) {
        next.removeAt(idx);
      } else {
        next.add(raw);
      }
      if (!_isMultiControlled) {
        setState(() {
          _uncontrolledValues = next;
          _isFiltering = false;
        });
      } else {
        setState(() => _isFiltering = false);
      }
      if (widget.inputValue == null) {
        _inputController.clear();
      }
      widget.onInputValueChange?.call('');
      widget.onValuesChanged?.call(List<T>.unmodifiable(next));
      if (_shouldCloseOnSelect) {
        _closeMenu(restoreFocus: true);
      }
    } else {
      final label = _stringify(raw);
      if (!_isSingleControlled) {
        setState(() {
          _uncontrolledValue = raw;
          _isFiltering = false;
        });
      } else {
        setState(() => _isFiltering = false);
      }
      if (widget.inputValue == null) {
        if (_hasPopupInput) {
          _inputController.clear();
        } else {
          _inputController.value = TextEditingValue(
            text: label,
            selection: TextSelection.collapsed(offset: label.length),
          );
        }
      }
      widget.onChanged?.call(raw);
      if (_shouldCloseOnSelect) {
        _closeMenu(restoreFocus: true);
      }
    }
  }

  void _removeValue(Object? raw) {
    if (widget.disabled) return;
    if (widget.multiple) {
      final next = List<T>.from(_currentMulti)..remove(raw);
      if (!_isMultiControlled) {
        setState(() => _uncontrolledValues = next);
      }
      widget.onValuesChanged?.call(List<T>.unmodifiable(next));
    } else if (_currentSingle == raw) {
      _clearSelection();
    }
  }

  void _clearSelection() {
    if (widget.disabled) return;
    if (widget.inputValue == null) {
      _inputController.clear();
    }
    widget.onInputValueChange?.call('');
    setState(() {
      _isFiltering = false;
      _highlightedIndex = -1;
      if (widget.multiple) {
        if (!_isMultiControlled) {
          _uncontrolledValues = <T>[];
        }
      } else {
        if (!_isSingleControlled) {
          _uncontrolledValue = null;
        }
      }
    });
    if (widget.multiple) {
      widget.onValuesChanged?.call(const []);
    } else {
      widget.onChanged?.call(null);
    }
  }

  void _setHighlightedValue(Object? candidate) {
    for (var i = 0; i < _visibleEntries.length; i++) {
      if (_visibleEntries[i].value == candidate &&
          !_visibleEntries[i].disabled) {
        if (_highlightedIndex != i) {
          setState(() => _highlightedIndex = i);
        }
        return;
      }
    }
  }

  void _moveHighlight(int delta) {
    if (_visibleEntries.isEmpty) {
      if (_highlightedIndex != -1) {
        setState(() => _highlightedIndex = -1);
      }
      return;
    }

    if (_highlightedIndex < 0 || _highlightedIndex >= _visibleEntries.length) {
      if (delta > 0) {
        final idx = _firstEnabledIndex(_visibleEntries);
        setState(() => _highlightedIndex = idx);
      } else {
        for (var i = _visibleEntries.length - 1; i >= 0; i--) {
          if (!_visibleEntries[i].disabled) {
            setState(() => _highlightedIndex = i);
            return;
          }
        }
      }
      return;
    }

    var next = _highlightedIndex + delta;
    while (next >= 0 && next < _visibleEntries.length) {
      if (!_visibleEntries[next].disabled) {
        setState(() => _highlightedIndex = next);
        return;
      }
      next += delta;
    }
  }

  void _handleInputChanged(String text) {
    if (widget.disabled) return;
    final wasOpen = _isOpen;
    setState(() {
      _isFiltering = text.isNotEmpty;
      if (!_isOpen && widget.open == null) {
        _uncontrolledOpen = true;
      }
      final updated = _collectVisibleEntries(_resolveContent());
      _visibleEntries = updated;
      if (widget.autoHighlight) {
        _highlightedIndex = _firstEnabledIndex(updated);
      } else if (_highlightedIndex >= updated.length) {
        _highlightedIndex = -1;
      }
      if (!widget.multiple && text.isEmpty && !_hasPopupInput) {
        if (!_isSingleControlled) {
          _uncontrolledValue = null;
        }
      }
    });
    if (!wasOpen) {
      widget.onOpenChange?.call(true);
    }
    if (!widget.multiple && text.isEmpty && !_hasPopupInput) {
      widget.onChanged?.call(null);
    }
    widget.onInputValueChange?.call(text);
  }

  KeyEventResult _handleInputKeyEvent(FocusNode node, KeyEvent event) {
    if (widget.disabled) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.arrowDown) {
      if (!_isOpen) {
        _openMenu();
      } else {
        _moveHighlight(1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      if (!_isOpen) {
        _openMenu();
      } else {
        _moveHighlight(-1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape && _isOpen) {
      _closeMenu(restoreFocus: true);
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter)) {
      if (_isOpen &&
          _highlightedIndex >= 0 &&
          _highlightedIndex < _visibleEntries.length &&
          !_visibleEntries[_highlightedIndex].disabled) {
        _selectValue(_visibleEntries[_highlightedIndex].value);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent &&
        key == LogicalKeyboardKey.backspace &&
        widget.multiple &&
        _inputController.text.isEmpty &&
        _currentMulti.isNotEmpty) {
      _removeValue(_currentMulti.last);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  KeyEventResult _handleTriggerKeyEvent(FocusNode node, KeyEvent event) {
    if (widget.disabled || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (!_isOpen &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter ||
            key == LogicalKeyboardKey.space ||
            key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowUp)) {
      _openMenu();
      return KeyEventResult.handled;
    }
    if (_isOpen && key == LogicalKeyboardKey.escape) {
      _closeMenu(restoreFocus: true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    _hasPopupInput = _containsComboboxInput(contentWidget);
    _visibleEntries = _collectVisibleEntries(contentWidget);

    if (_highlightedIndex >= _visibleEntries.length) {
      _highlightedIndex =
          widget.autoHighlight ? _firstEnabledIndex(_visibleEntries) : -1;
    } else if (_isOpen &&
        widget.autoHighlight &&
        _highlightedIndex < 0 &&
        _visibleEntries.isNotEmpty) {
      _highlightedIndex = _firstEnabledIndex(_visibleEntries);
    }

    final hasHighlight =
        _highlightedIndex >= 0 && _highlightedIndex < _visibleEntries.length;
    final highlightedVal =
        hasHighlight ? _visibleEntries[_highlightedIndex].value : null;

    final contentConfig =
        contentWidget is ShadComboboxContent ? contentWidget : null;
    final effectiveSide = contentConfig?.side ?? widget.side;
    final effectiveAlign = contentConfig?.align ?? widget.align;
    final effectiveSideOffset = contentConfig?.sideOffset ?? widget.sideOffset;
    final effectiveAlignOffset =
        contentConfig?.alignOffset ?? widget.alignOffset;
    final dir = contentConfig?.textDirection ??
        widget.textDirection ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;

    final allItems = List<Object?>.unmodifiable(widget.items ?? const []);
    final filteredItems = List<Object?>.unmodifiable(
      (widget.items ?? const []).where((item) => _matchesQuery(item, null)),
    );
    final selectedValues = List<Object?>.unmodifiable(_currentMulti);

    double? resolveAnchorWidth() {
      final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) return box.size.width;
      return null;
    }

    ShadComboboxScope buildScope(Widget child, {double? anchorWidth}) {
      return ShadComboboxScope(
        multiple: widget.multiple,
        value: _currentSingle,
        values: selectedValues,
        items: allItems,
        filteredItems: filteredItems,
        query: _effectiveQuery,
        isFiltering: _isFiltering,
        isOpen: _isOpen,
        disabled: widget.disabled,
        invalid: widget.invalid,
        clearable: widget.clearable,
        autoHighlight: widget.autoHighlight,
        hasVisibleItems: _visibleEntries.isNotEmpty,
        highlightedValue: highlightedVal,
        hasHighlightedValue: hasHighlight,
        inputController: _inputController,
        inputFocusNode: _inputFocusNode,
        triggerFocusNode: _triggerFocusNode,
        open: _openMenu,
        close: _closeMenu,
        toggle: _toggleMenu,
        selectValue: _selectValue,
        removeValue: _removeValue,
        clearSelection: _clearSelection,
        setHighlightedValue: _setHighlightedValue,
        handleInputChanged: _handleInputChanged,
        handleTriggerKeyEvent: _handleTriggerKeyEvent,
        isSelected: _isSelected,
        itemToString: _stringify,
        matchesQuery: _matchesQuery,
        anchorWidth: anchorWidth,
        matchTargetWidth: widget.matchTargetWidth,
        child: child,
      );
    }

    Widget portal = ShadPortal(
      open: _isOpen && contentWidget != null,
      side: effectiveSide,
      align: effectiveAlign,
      sideOffset: effectiveSideOffset,
      alignOffset: effectiveAlignOffset,
      matchTargetWidth: widget.matchTargetWidth,
      dismissOnTapOutside: true,
      dismissOnEscape: false,
      onDismiss: () => _closeMenu(restoreFocus: false),
      overlayBuilder: (overlayContext) {
        return Directionality(
          textDirection: dir,
          child: buildScope(
            _ShadComboboxContentScope(
              child: contentWidget ?? const SizedBox.shrink(),
            ),
            anchorWidth: resolveAnchorWidth(),
          ),
        );
      },
      child: KeyedSubtree(
        key: _anchorKey,
        child: triggerWidget,
      ),
    );

    if (widget.textDirection != null) {
      portal = Directionality(
        textDirection: widget.textDirection!,
        child: portal,
      );
    }

    return buildScope(portal);
  }
}

/// Searchable text input for [ShadCombobox], usable both as the main inline
/// anchor and inside [ShadComboboxContent] in popup mode, matching shadcn/ui
/// `ComboboxInput`.
class ShadComboboxInput extends StatefulWidget {
  const ShadComboboxInput({
    super.key,
    this.placeholder,
    this.showTrigger,
    this.showClear,
    this.disabled,
    this.invalid,
    this.leading,
    this.width,
    this.height = 36.0,
    this.padding,
    this.borderRadius,
    this.clearSemanticLabel = 'Clear selection',
    this.triggerSemanticLabel = 'Toggle options',
    this.semanticLabel,
  });

  final String? placeholder;
  final bool? showTrigger;
  final bool? showClear;
  final bool? disabled;
  final bool? invalid;
  final Widget? leading;
  final double? width;
  final double height;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final String clearSemanticLabel;
  final String triggerSemanticLabel;
  final String? semanticLabel;

  @override
  State<ShadComboboxInput> createState() => _ShadComboboxInputState();
}

class _ShadComboboxInputState extends State<ShadComboboxInput> {
  bool _focused = false;
  FocusNode? _boundFocusNode;
  TextEditingController? _boundController;

  void _syncListeners(ShadComboboxScope? scope) {
    final nextNode = scope?.inputFocusNode;
    if (_boundFocusNode != nextNode) {
      _boundFocusNode?.removeListener(_onFocusChanged);
      _boundFocusNode = nextNode;
      _boundFocusNode?.addListener(_onFocusChanged);
      _focused = _boundFocusNode?.hasFocus ?? false;
    }
    final nextController = scope?.inputController;
    if (_boundController != nextController) {
      _boundController?.removeListener(_onTextChanged);
      _boundController = nextController;
      _boundController?.addListener(_onTextChanged);
    }
  }

  void _onFocusChanged() {
    final hasFocus = _boundFocusNode?.hasFocus ?? false;
    if (hasFocus != _focused && mounted) {
      setState(() => _focused = hasFocus);
    }
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _boundFocusNode?.removeListener(_onFocusChanged);
    _boundController?.removeListener(_onTextChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final scope = ShadComboboxScope.maybeOf(context);
    final insideContent = _ShadComboboxContentScope.isInsideContent(context);
    _syncListeners(scope);

    final isDisabled = widget.disabled ?? scope?.disabled ?? false;
    final isInvalid = widget.invalid ?? scope?.invalid ?? false;
    final effectiveShowTrigger = widget.showTrigger ?? !insideContent;
    final effectiveShowClear = widget.showClear ?? scope?.clearable ?? false;

    final controller = scope?.inputController;
    final focusNode = scope?.inputFocusNode;
    final hasText = controller != null && controller.text.isNotEmpty;
    final hasSelection = scope != null &&
        (scope.multiple ? scope.values.isNotEmpty : scope.value != null);
    final showClearBtn =
        effectiveShowClear && !isDisabled && (hasText || hasSelection);

    final textStyle = theme.typography.resolve(
      theme.typography.body,
      color: c.foreground,
    );
    final placeholderStyle = textStyle.copyWith(color: c.mutedForeground);

    final Widget editable = controller != null && focusNode != null
        ? EditableText(
            controller: controller,
            focusNode: focusNode,
            readOnly: isDisabled,
            showCursor: !isDisabled,
            style: textStyle,
            cursorColor: c.foreground,
            backgroundCursorColor: c.mutedForeground,
            selectionColor: c.primary.withValues(alpha: 0.2),
            maxLines: 1,
            onChanged: isDisabled ? null : scope?.handleInputChanged,
            enableInteractiveSelection: !isDisabled,
          )
        : const SizedBox.shrink();

    final Widget textArea = Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [
        if (!hasText && widget.placeholder != null)
          IgnorePointer(
            child: ExcludeSemantics(
              child: Text(
                widget.placeholder!,
                style: placeholderStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        editable,
      ],
    );

    final rowChildren = <Widget>[
      if (widget.leading != null) ...[
        IconTheme(
          data: IconThemeData(size: 16.0, color: c.mutedForeground),
          child: widget.leading!,
        ),
        const SizedBox(width: 8.0),
      ] else if (insideContent) ...[
        ShadIcon(
          ShadIconData.search,
          size: 14.0,
          color: c.mutedForeground,
        ),
        const SizedBox(width: 8.0),
      ],
      Expanded(child: textArea),
      if (showClearBtn) ...[
        const SizedBox(width: 4.0),
        Semantics(
          button: true,
          label: widget.clearSemanticLabel,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => scope?.clearSelection(),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: ShadIcon(
                ShadIconData.x,
                size: 14.0,
                color: c.mutedForeground,
              ),
            ),
          ),
        ),
      ],
      if (effectiveShowTrigger) ...[
        const SizedBox(width: 2.0),
        Semantics(
          button: true,
          label: widget.triggerSemanticLabel,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: isDisabled
                ? null
                : () {
                    focusNode?.requestFocus();
                    scope?.toggle();
                  },
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: ShadIcon(
                ShadIconData.chevronDown,
                size: 15.0,
                color: c.mutedForeground,
              ),
            ),
          ),
        ),
      ],
    ];

    final BoxDecoration decoration;
    if (insideContent) {
      decoration = BoxDecoration(
        border: Border(
          bottom: BorderSide(color: c.border, width: 1.0),
        ),
      );
    } else {
      final borderColor = isInvalid
          ? c.destructive
          : (_focused && !isDisabled ? c.ring : c.input);
      decoration = BoxDecoration(
        color: isDark
            ? c.input.withValues(alpha: 0.3)
            : c.background,
        borderRadius: widget.borderRadius ?? theme.radii.borderRadiusMd,
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: shadFocusRingShadows(
          theme,
          focused: _focused && !isDisabled,
          invalid: isInvalid,
          baseShadows: theme.shadows.xs,
        ),
      );
    }

    Widget box = AnimatedContainer(
      duration: theme.animationDuration,
      width: widget.width,
      height: widget.height,
      padding: widget.padding ??
          EdgeInsetsDirectional.fromSTEB(
            insideContent ? 8.0 : 12.0,
            0.0,
            insideContent ? 8.0 : 6.0,
            0.0,
          ),
      decoration: decoration,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: rowChildren,
      ),
    );

    if (!insideContent && widget.width == null) {
      final innerBox = box;
      box = LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.hasBoundedWidth) return innerBox;
          return SizedBox(width: 240.0, child: innerBox);
        },
      );
    }

    if (!isDisabled) {
      box = MouseRegion(
        cursor: SystemMouseCursors.text,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            focusNode?.requestFocus();
            if (!insideContent && scope != null && !scope.isOpen) {
              scope.open();
            }
          },
          child: box,
        ),
      );
    } else {
      box = MouseRegion(
        cursor: SystemMouseCursors.forbidden,
        child: IgnorePointer(
          child: Opacity(opacity: 0.5, child: box),
        ),
      );
    }

    return Semantics(
      label: widget.semanticLabel,
      hint: widget.placeholder,
      textField: true,
      enabled: !isDisabled,
      expanded: scope?.isOpen ?? false,
      child: box,
    );
  }
}

/// Interactive trigger wrapper for popup-style [ShadCombobox] compositions,
/// matching shadcn/ui `ComboboxTrigger`.
class ShadComboboxTrigger extends StatelessWidget {
  const ShadComboboxTrigger({
    super.key,
    this.child,
    this.builder,
    this.enabled,
    this.onTap,
    this.semanticLabel,
  });

  final Widget? child;
  final Widget Function(BuildContext context, VoidCallback toggle)? builder;
  final bool? enabled;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scope = ShadComboboxScope.maybeOf(context);
    final isEnabled = enabled ?? !(scope?.disabled ?? false);

    void handleToggle() {
      if (!isEnabled) return;
      onTap?.call();
      scope?.toggle();
    }

    Widget trigger;
    if (builder != null) {
      trigger = builder!(context, handleToggle);
    } else if (child == null) {
      trigger = ShadButton(
        variant: ShadButtonVariant.outline,
        disabled: !isEnabled,
        focusNode: scope?.triggerFocusNode,
        onPressed: isEnabled ? handleToggle : null,
        trailing: const ShadIcon(ShadIconData.chevronDown, size: 14.0),
        semanticLabel: semanticLabel,
        child: const ShadComboboxValue<dynamic>(),
      );
    } else if (child is ShadButton) {
      final target = child! as ShadButton;
      final buttonEnabled = isEnabled && !target.disabled && !target.loading;
      final Widget? buttonChild =
          target.child != null &&
                  target.child is! Flexible &&
                  (target.width != null || target.fullWidth)
              ? Flexible(child: target.child!)
              : target.child;
      trigger = ShadButton(
        key: target.key,
        variant: target.variant,
        size: target.size,
        leading: target.leading,
        trailing: target.trailing ??
            const ShadIcon(ShadIconData.chevronDown, size: 14.0),
        disabled: !buttonEnabled,
        loading: target.loading,
        loadingIndicator: target.loadingIndicator,
        rounded: target.rounded,
        borderRadius: target.borderRadius,
        backgroundColor: target.backgroundColor,
        foregroundColor: target.foregroundColor,
        borderColor: target.borderColor,
        padding: target.padding,
        width: target.width,
        height: target.height,
        fullWidth: target.fullWidth,
        focusNode: target.focusNode ?? scope?.triggerFocusNode,
        autofocus: target.autofocus,
        cursor: target.cursor,
        semanticLabel: target.semanticLabel ?? semanticLabel,
        onLongPress: target.onLongPress,
        onPressed: buttonEnabled
            ? () {
                target.onPressed?.call();
                handleToggle();
              }
            : null,
        child: buttonChild,
      );
    } else {
      trigger = ShadInteractive(
        enabled: isEnabled,
        onTap: handleToggle,
        focusNode: scope?.triggerFocusNode,
        semanticLabel: semanticLabel,
        semanticButton: true,
        builder: (context, _) => child!,
      );
    }

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (!isEnabled || scope == null) return KeyEventResult.ignored;
        return scope.handleTriggerKeyEvent(node, event);
      },
      child: Semantics(
        expanded: scope?.isOpen ?? false,
        child: trigger,
      ),
    );
  }
}

/// Displays the currently selected value(s) of a [ShadCombobox], matching
/// shadcn/ui `ComboboxValue`.
class ShadComboboxValue<T> extends StatelessWidget {
  const ShadComboboxValue({
    super.key,
    this.placeholder,
    this.builder,
    this.multiBuilder,
    this.style,
    this.placeholderStyle,
  });

  final String? placeholder;
  final Widget Function(BuildContext context, T value)? builder;
  final Widget Function(BuildContext context, List<T> values)? multiBuilder;
  final TextStyle? style;
  final TextStyle? placeholderStyle;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final scope = ShadComboboxScope.maybeOf(context);
    if (scope == null) return const SizedBox.shrink();

    if (scope.multiple) {
      final typed = scope.values.whereType<T>().toList();
      if (multiBuilder != null) {
        return multiBuilder!(context, typed);
      }
      if (typed.isEmpty) {
        if (placeholder == null) return const SizedBox.shrink();
        return Text(
          placeholder!,
          style: DefaultTextStyle.of(context)
              .style
              .copyWith(color: c.mutedForeground)
              .merge(placeholderStyle),
        );
      }
      return Wrap(
        spacing: 4.0,
        runSpacing: 4.0,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final item in typed)
            ShadComboboxChip<T>(
              value: item,
              child: Text(scope.itemToString(item)),
            ),
        ],
      );
    }

    final current = scope.value;
    if (current == null) {
      if (placeholder == null) return const SizedBox.shrink();
      return Text(
        placeholder!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: DefaultTextStyle.of(context)
            .style
            .copyWith(color: c.mutedForeground)
            .merge(placeholderStyle),
      );
    }

    if (builder != null && current is T) {
      return DefaultTextStyle.merge(
        style: style,
        child: builder!(context, current as T),
      );
    }

    return Text(
      scope.itemToString(current),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}

/// Floating popup surface rendered inside [ShadCombobox]'s portal, matching
/// shadcn/ui `ComboboxContent`.
class ShadComboboxContent extends StatelessWidget {
  const ShadComboboxContent({
    super.key,
    this.child,
    this.children,
    this.side,
    this.align,
    this.sideOffset,
    this.alignOffset,
    this.width,
    this.minWidth = 180.0,
    this.maxWidth = 320.0,
    this.maxHeight = 280.0,
    this.padding = const EdgeInsets.all(4.0),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.textDirection,
    this.semanticLabel = 'Combobox options',
  });

  final Widget? child;
  final List<Widget>? children;
  final ShadSide? side;
  final ShadAlign? align;
  final double? sideOffset;
  final double? alignOffset;
  final double? width;
  final double minWidth;
  final double maxWidth;
  final double maxHeight;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;
  final TextDirection? textDirection;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final scope = ShadComboboxScope.maybeOf(context);
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;

    final Widget body = child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children ?? const [],
        );

    final double resolvedWidth;
    if (width != null) {
      resolvedWidth = width!;
    } else if (scope != null &&
        scope.matchTargetWidth &&
        scope.anchorWidth != null) {
      resolvedWidth = math.max(minWidth, scope.anchorWidth!);
    } else {
      resolvedWidth = math.max(minWidth, maxWidth);
    }

    final constraints = BoxConstraints(
      minWidth: resolvedWidth,
      maxWidth: resolvedWidth,
      maxHeight: maxHeight,
    );

    Widget surface = ConstrainedBox(
      constraints: constraints,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor ?? c.popover,
          borderRadius: effectiveRadius,
          border: Border.all(color: borderColor ?? c.border, width: 1.0),
          boxShadow: shadows ?? theme.shadows.md,
        ),
        child: ClipRRect(
          borderRadius: effectiveRadius,
          child: DefaultTextStyle.merge(
            style: theme.typography.resolve(
              theme.typography.body,
              color: c.popoverForeground,
            ),
            child: Padding(
              padding: padding,
              child: body,
            ),
          ),
        ),
      ),
    );

    if (textDirection != null) {
      surface = Directionality(textDirection: textDirection!, child: surface);
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: surface,
    );
  }
}

/// Scrollable list container for [ShadComboboxItem] or [ShadComboboxGroup]
/// entries, matching shadcn/ui `ComboboxList`.
class ShadComboboxList<T> extends StatelessWidget {
  const ShadComboboxList({
    super.key,
    this.itemBuilder,
    this.children,
    this.child,
    this.maxHeight = 220.0,
    this.scrollController,
  });

  /// Builds a widget for each filtered item from [ShadCombobox.items].
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// Non-generic helper avoiding contravariant function-field access.
  bool get hasItemBuilder => itemBuilder != null;

  /// Static children (e.g., [ShadComboboxItem], [ShadComboboxGroup],
  /// [ShadComboboxSeparator]).
  final List<Widget>? children;

  final Widget? child;
  final double maxHeight;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final scope = ShadComboboxScope.maybeOf(context);
    if (scope != null && !scope.hasVisibleItems) {
      return const SizedBox.shrink();
    }

    Widget content;
    if (itemBuilder != null && scope != null) {
      final filtered = scope.filteredItems.whereType<T>().toList();
      if (filtered.isEmpty) return const SizedBox.shrink();
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in filtered) itemBuilder!(context, item),
        ],
      );
    } else if (children != null) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children!,
      );
    } else {
      content = child ?? const SizedBox.shrink();
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        controller: scrollController,
        child: content,
      ),
    );
  }
}

/// Selectable option row inside [ShadComboboxList] or [ShadComboboxCollection],
/// matching shadcn/ui `ComboboxItem`.
class ShadComboboxItem<T> extends StatelessWidget {
  const ShadComboboxItem({
    super.key,
    required this.value,
    this.child,
    this.label,
    this.disabled = false,
    this.padding = const EdgeInsetsDirectional.fromSTEB(8.0, 6.0, 8.0, 6.0),
    this.semanticLabel,
  }) : assert(
          child != null || label != null,
          'Provide either child or label.',
        );

  final T value;
  final Widget? child;
  final String? label;
  final bool disabled;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final scope = ShadComboboxScope.maybeOf(context);

    final effectiveLabel = label ??
        (child is Text ? (child! as Text).data : null) ??
        scope?.itemToString(value);

    if (scope != null && !scope.matchesQuery(value, effectiveLabel)) {
      return const SizedBox.shrink();
    }

    final isSelected = scope?.isSelected(value) ?? false;
    final isHighlighted = !disabled &&
        scope != null &&
        scope.hasHighlightedValue &&
        scope.highlightedValue == value;

    final bg = isHighlighted ? c.accent : const Color(0x00000000);
    final fg = isHighlighted ? c.accentForeground : c.popoverForeground;

    Widget row = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: theme.radii.borderRadiusSm,
      ),
      child: DefaultTextStyle.merge(
        style: theme.typography.resolve(theme.typography.body, color: fg),
        child: IconTheme(
          data: IconThemeData(color: fg, size: 16.0),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: child ??
                    Text(
                      label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
              ),
              const SizedBox(width: 8.0),
              SizedBox(
                width: 14.0,
                height: 14.0,
                child: isSelected
                    ? ShadIcon(
                        ShadIconData.check,
                        size: 14.0,
                        color: fg,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );

    if (disabled) {
      row = Opacity(opacity: 0.5, child: row);
    }

    return Semantics(
      selected: isSelected,
      enabled: !disabled,
      label: semanticLabel ?? effectiveLabel,
      child: MouseRegion(
        cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
        onEnter: disabled ? null : (_) => scope?.setHighlightedValue(value),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: disabled ? null : () => scope?.selectValue(value),
          child: row,
        ),
      ),
    );
  }
}

/// Groups related options under a [ShadComboboxLabel] and optionally scopes
/// [items] for a descendant [ShadComboboxCollection], automatically hiding
/// itself when no items match the current search filter.
class ShadComboboxGroup<T> extends StatelessWidget {
  const ShadComboboxGroup({
    super.key,
    this.items,
    this.children,
    this.child,
    this.semanticLabel,
  }) : assert(
          children != null || child != null,
          'Provide either children or child.',
        );

  final List<T>? items;
  final List<Widget>? children;
  final Widget? child;
  final String? semanticLabel;

  bool _hasAnyMatchingStaticItem(ShadComboboxScope scope, Widget? node) {
    if (node == null) return false;
    if (node is ShadComboboxItem) {
      final lbl = node.label ??
          (node.child is Text ? (node.child! as Text).data : null) ??
          scope.itemToString(node.value);
      return scope.matchesQuery(node.value, lbl);
    }
    if (node is MultiChildRenderObjectWidget) {
      return node.children.any((c) => _hasAnyMatchingStaticItem(scope, c));
    }
    if (node is SingleChildRenderObjectWidget) {
      return _hasAnyMatchingStaticItem(scope, node.child);
    }
    if (node is ProxyWidget) {
      return _hasAnyMatchingStaticItem(scope, node.child);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final scope = ShadComboboxScope.maybeOf(context);
    List<Object?>? filteredGroupItems;

    if (items != null) {
      filteredGroupItems = items!
          .where((item) => scope == null || scope.matchesQuery(item, null))
          .cast<Object?>()
          .toList();
      if (filteredGroupItems.isEmpty) {
        return const SizedBox.shrink();
      }
    } else if (scope != null && scope.isFiltering) {
      final hasMatch = (child != null &&
              _hasAnyMatchingStaticItem(scope, child)) ||
          (children != null &&
              children!.any((c) => _hasAnyMatchingStaticItem(scope, c)));
      if (!hasMatch) {
        return const SizedBox.shrink();
      }
    }

    Widget body = child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children!,
        );

    if (filteredGroupItems != null) {
      body = _ShadComboboxGroupScope(
        items: filteredGroupItems,
        child: body,
      );
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: body,
    );
  }
}

/// Renders filtered items belonging to an enclosing [ShadComboboxGroup],
/// matching shadcn/ui `ComboboxCollection`.
class ShadComboboxCollection<T> extends StatelessWidget {
  const ShadComboboxCollection({
    super.key,
    required this.itemBuilder,
    this.items,
  });

  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Optional explicit items override; defaults to enclosing
  /// [ShadComboboxGroup.items] (or [ShadCombobox.items]).
  final List<T>? items;

  @override
  Widget build(BuildContext context) {
    final scope = ShadComboboxScope.maybeOf(context);
    final groupScope = _ShadComboboxGroupScope.maybeOf(context);

    final List<T> resolved;
    if (items != null) {
      resolved = items!
          .where((item) => scope == null || scope.matchesQuery(item, null))
          .toList();
    } else if (groupScope != null) {
      resolved = groupScope.items.whereType<T>().toList();
    } else if (scope != null) {
      resolved = scope.filteredItems.whereType<T>().toList();
    } else {
      resolved = const [];
    }

    if (resolved.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in resolved) itemBuilder(context, item),
      ],
    );
  }
}

/// Section heading inside a [ShadComboboxGroup], matching shadcn/ui
/// `ComboboxLabel`.
class ShadComboboxLabel extends StatelessWidget {
  const ShadComboboxLabel({
    super.key,
    this.child,
    this.text,
    this.padding = const EdgeInsetsDirectional.fromSTEB(8.0, 6.0, 8.0, 4.0),
    this.style,
  }) : assert(
          (child != null) != (text != null),
          'Provide either child or text, but not both.',
        );

  final Widget? child;
  final String? text;
  final EdgeInsetsGeometry padding;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w500,
            height: 1.33,
          ),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return Padding(
      padding: padding,
      child: DefaultTextStyle.merge(
        style: effectiveStyle,
        child: child ?? Text(text!),
      ),
    );
  }
}

/// Empty-state view rendered inside [ShadComboboxContent] only when zero items
/// match the current search filter, matching shadcn/ui `ComboboxEmpty`.
class ShadComboboxEmpty extends StatelessWidget {
  const ShadComboboxEmpty({
    super.key,
    this.child,
    this.text,
    this.padding = const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
    this.style,
  }) : assert(
          child != null || text != null,
          'Provide either child or text.',
        );

  final Widget? child;
  final String? text;
  final EdgeInsetsGeometry padding;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final scope = ShadComboboxScope.maybeOf(context);
    if (scope != null && scope.hasVisibleItems) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(theme.typography.muted, color: theme.colors.mutedForeground)
        .merge(style);

    return Padding(
      padding: padding,
      child: Center(
        child: DefaultTextStyle.merge(
          style: effectiveStyle,
          textAlign: TextAlign.center,
          child: child ?? Text(text!),
        ),
      ),
    );
  }
}

/// Horizontal hairline divider between combobox groups, matching shadcn/ui
/// `ComboboxSeparator`.
class ShadComboboxSeparator extends StatelessWidget {
  const ShadComboboxSeparator({
    super.key,
    this.color,
    this.margin = const EdgeInsets.symmetric(vertical: 4.0),
  });

  final Color? color;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final scope = ShadComboboxScope.maybeOf(context);
    if (scope != null && !scope.hasVisibleItems) {
      return const SizedBox.shrink();
    }
    return ShadSeparator.horizontal(color: color, margin: margin);
  }
}

/// Multi-select chip container acting as the anchor for [ShadCombobox] with
/// `multiple: true`, matching shadcn/ui `ComboboxChips`.
class ShadComboboxChips extends StatefulWidget {
  const ShadComboboxChips({
    super.key,
    this.children,
    this.placeholder,
    this.showClear,
    this.showTrigger = false,
    this.disabled,
    this.invalid,
    this.width,
    this.minHeight = 36.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
    this.borderRadius,
    this.clearSemanticLabel = 'Clear all',
    this.semanticLabel,
  });

  final List<Widget>? children;
  final String? placeholder;
  final bool? showClear;
  final bool showTrigger;
  final bool? disabled;
  final bool? invalid;
  final double? width;
  final double minHeight;
  final EdgeInsetsGeometry padding;
  final BorderRadiusGeometry? borderRadius;
  final String clearSemanticLabel;
  final String? semanticLabel;

  @override
  State<ShadComboboxChips> createState() => _ShadComboboxChipsState();
}

class _ShadComboboxChipsState extends State<ShadComboboxChips> {
  bool _focused = false;
  FocusNode? _boundFocusNode;

  void _syncFocus(FocusNode? nextNode) {
    if (_boundFocusNode != nextNode) {
      _boundFocusNode?.removeListener(_onFocusChanged);
      _boundFocusNode = nextNode;
      _boundFocusNode?.addListener(_onFocusChanged);
      _focused = _boundFocusNode?.hasFocus ?? false;
    }
  }

  void _onFocusChanged() {
    final hasFocus = _boundFocusNode?.hasFocus ?? false;
    if (hasFocus != _focused && mounted) {
      setState(() => _focused = hasFocus);
    }
  }

  @override
  void dispose() {
    _boundFocusNode?.removeListener(_onFocusChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final scope = ShadComboboxScope.maybeOf(context);
    _syncFocus(scope?.inputFocusNode);

    final isDisabled = widget.disabled ?? scope?.disabled ?? false;
    final isInvalid = widget.invalid ?? scope?.invalid ?? false;
    final effectiveShowClear = widget.showClear ?? scope?.clearable ?? false;
    final hasValues = scope != null && scope.values.isNotEmpty;

    final List<Widget> wrapItems = widget.children ??
        <Widget>[
          if (scope != null)
            for (final item in scope.values)
              ShadComboboxChip<dynamic>(
                value: item,
                child: Text(scope.itemToString(item)),
              ),
          ShadComboboxChipsInput(placeholder: widget.placeholder),
        ];

    final borderColor = isInvalid
        ? c.destructive
        : (_focused && !isDisabled ? c.ring : c.input);

    Widget container = AnimatedContainer(
      duration: theme.animationDuration,
      width: widget.width,
      constraints: BoxConstraints(minHeight: widget.minHeight),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: isDark ? c.input.withValues(alpha: 0.3) : c.background,
        borderRadius: widget.borderRadius ?? theme.radii.borderRadiusMd,
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: shadFocusRingShadows(
          theme,
          focused: _focused && !isDisabled,
          invalid: isInvalid,
          baseShadows: theme.shadows.xs,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Wrap(
              spacing: 4.0,
              runSpacing: 4.0,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: wrapItems,
            ),
          ),
          if (effectiveShowClear && hasValues && !isDisabled) ...[
            const SizedBox(width: 4.0),
            Semantics(
              button: true,
              label: widget.clearSemanticLabel,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => scope.clearSelection(),
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: ShadIcon(
                    ShadIconData.x,
                    size: 14.0,
                    color: c.mutedForeground,
                  ),
                ),
              ),
            ),
          ],
          if (widget.showTrigger) ...[
            const SizedBox(width: 2.0),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isDisabled ? null : () => scope?.toggle(),
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: ShadIcon(
                  ShadIconData.chevronDown,
                  size: 14.0,
                  color: c.mutedForeground,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (widget.width == null) {
      final innerContainer = container;
      container = LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.hasBoundedWidth) return innerContainer;
          return SizedBox(width: 240.0, child: innerContainer);
        },
      );
    }

    if (!isDisabled) {
      container = MouseRegion(
        cursor: SystemMouseCursors.text,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            scope?.inputFocusNode.requestFocus();
            if (scope != null && !scope.isOpen) {
              scope.open();
            }
          },
          child: container,
        ),
      );
    } else {
      container = MouseRegion(
        cursor: SystemMouseCursors.forbidden,
        child: IgnorePointer(
          child: Opacity(opacity: 0.5, child: container),
        ),
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      enabled: !isDisabled,
      child: container,
    );
  }
}

/// Selected value chip inside [ShadComboboxChips], with an optional remove
/// button, matching shadcn/ui `ComboboxChip`.
class ShadComboboxChip<T> extends StatelessWidget {
  const ShadComboboxChip({
    super.key,
    required this.child,
    this.value,
    this.showRemove = true,
    this.onRemove,
    this.disabled,
    this.removeSemanticLabel = 'Remove',
  });

  final Widget child;
  final T? value;
  final bool showRemove;
  final VoidCallback? onRemove;
  final bool? disabled;
  final String removeSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final scope = ShadComboboxScope.maybeOf(context);
    final isDisabled = disabled ?? scope?.disabled ?? false;

    void handleRemove() {
      if (isDisabled) return;
      onRemove?.call();
      if (value != null) {
        scope?.removeValue(value);
      }
    }

    return Container(
      height: 22.0,
      padding: EdgeInsetsDirectional.only(
        start: 6.0,
        end: showRemove ? 4.0 : 6.0,
      ),
      decoration: BoxDecoration(
        color: c.muted,
        borderRadius: theme.radii.borderRadiusXs,
      ),
      child: DefaultTextStyle.merge(
        style: theme.typography.resolve(
          const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
          color: c.foreground,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            child,
            if (showRemove) ...[
              const SizedBox(width: 4.0),
              Semantics(
                button: true,
                label: removeSemanticLabel,
                enabled: !isDisabled,
                child: MouseRegion(
                  cursor: isDisabled
                      ? SystemMouseCursors.basic
                      : SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: isDisabled ? null : handleRemove,
                    child: Padding(
                      padding: const EdgeInsets.all(1.0),
                      child: ShadIcon(
                        ShadIconData.x,
                        size: 12.0,
                        color: c.mutedForeground,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Inline borderless text input inside [ShadComboboxChips], supporting live
/// search filtering and Backspace removal of the last chip when empty,
/// matching shadcn/ui `ComboboxChipsInput`.
class ShadComboboxChipsInput extends StatefulWidget {
  const ShadComboboxChipsInput({
    super.key,
    this.placeholder,
    this.minWidth = 80.0,
    this.semanticLabel,
  });

  final String? placeholder;
  final double minWidth;
  final String? semanticLabel;

  @override
  State<ShadComboboxChipsInput> createState() => _ShadComboboxChipsInputState();
}

class _ShadComboboxChipsInputState extends State<ShadComboboxChipsInput> {
  TextEditingController? _boundController;

  void _syncController(TextEditingController? next) {
    if (_boundController != next) {
      _boundController?.removeListener(_onTextChanged);
      _boundController = next;
      _boundController?.addListener(_onTextChanged);
    }
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _boundController?.removeListener(_onTextChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final scope = ShadComboboxScope.maybeOf(context);
    _syncController(scope?.inputController);

    final isDisabled = scope?.disabled ?? false;
    final controller = scope?.inputController;
    final focusNode = scope?.inputFocusNode;
    final isEmpty = controller == null || controller.text.isEmpty;

    final textStyle = theme.typography.resolve(
      theme.typography.body,
      color: c.foreground,
    );
    final placeholderStyle = textStyle.copyWith(color: c.mutedForeground);

    final editable = controller != null && focusNode != null
        ? EditableText(
            controller: controller,
            focusNode: focusNode,
            readOnly: isDisabled,
            showCursor: !isDisabled,
            style: textStyle,
            cursorColor: c.foreground,
            backgroundCursorColor: c.mutedForeground,
            selectionColor: c.primary.withValues(alpha: 0.2),
            maxLines: 1,
            onChanged: isDisabled ? null : scope?.handleInputChanged,
            enableInteractiveSelection: !isDisabled,
          )
        : const SizedBox.shrink();

    return Semantics(
      label: widget.semanticLabel,
      hint: widget.placeholder,
      textField: true,
      enabled: !isDisabled,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minWidth,
          maxWidth: 180.0,
          minHeight: 24.0,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 2.0),
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              if (isEmpty && widget.placeholder != null)
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: Text(
                      widget.placeholder!,
                      style: placeholderStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              editable,
            ],
          ),
        ),
      ),
    );
  }
}
