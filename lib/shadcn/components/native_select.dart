import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_portal.dart';

/// Size presets for [ShadNativeSelect], matching shadcn/ui `NativeSelect`.
enum ShadNativeSelectSize {
  sm,
  defaultSize,
}

/// Base type for entries accepted by [ShadNativeSelect] (`options`/`children`).
sealed class ShadNativeSelectEntry<T> {
  const ShadNativeSelectEntry();
}

/// Represents an individual selectable option within [ShadNativeSelect].
@immutable
class ShadNativeSelectOption<T> extends ShadNativeSelectEntry<T> {
  const ShadNativeSelectOption({
    required this.value,
    required this.label,
    this.disabled = false,
  });

  /// Value emitted when this option is selected.
  final T value;

  /// Human-readable label shown in the trigger and dropdown menu.
  final String label;

  /// Disables selection of this option when `true`.
  final bool disabled;
}

/// Groups related [ShadNativeSelectOption] items under a heading inside
/// [ShadNativeSelect].
@immutable
class ShadNativeSelectOptGroup<T> extends ShadNativeSelectEntry<T> {
  const ShadNativeSelectOptGroup({
    required this.label,
    required this.options,
    this.disabled = false,
  });

  /// Group category label displayed above [options].
  final String label;

  /// Options belonging to this group.
  final List<ShadNativeSelectOption<T>> options;

  /// Disables every option in this group when `true`.
  final bool disabled;
}

class _FlattenedNativeOption<T> {
  const _FlattenedNativeOption({
    required this.option,
    required this.disabled,
  });

  final ShadNativeSelectOption<T> option;
  final bool disabled;
}

/// A styled native-select equivalent with shadcn/ui design system integration,
/// supporting [ShadNativeSelectOption] and [ShadNativeSelectOptGroup] entries,
/// `sm` and `defaultSize` sizes, [disabled] and [invalid] states, [placeholder],
/// [ShadPortal] dropdown popup, keyboard navigation, and RTL layout.
class ShadNativeSelect<T> extends StatefulWidget {
  const ShadNativeSelect({
    super.key,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.size = ShadNativeSelectSize.defaultSize,
    this.disabled = false,
    this.invalid = false,
    this.placeholder,
    this.options,
    this.children,
    this.focusNode,
    this.autofocus = false,
    this.width,
    this.maxMenuHeight = 280.0,
    this.semanticLabel,
  }) : assert(
          options == null || children == null,
          'Provide either options or children, not both.',
        );

  /// Controlled selected value. When non-null, overrides internal state.
  final T? value;

  /// Initial selected value when uncontrolled.
  final T? defaultValue;

  /// Called when the user chooses an option.
  final ValueChanged<T>? onChanged;

  /// Size preset (`sm` or `defaultSize`).
  final ShadNativeSelectSize size;

  /// Disables interaction and renders at 50% opacity.
  final bool disabled;

  /// Marks the select as invalid, applying destructive border & ring styles.
  final bool invalid;

  /// Placeholder label shown when no option matches the current value.
  final String? placeholder;

  /// Entries to display ([ShadNativeSelectOption] and/or [ShadNativeSelectOptGroup]).
  final List<ShadNativeSelectEntry<T>>? options;

  /// Alias for [options] supporting [ShadNativeSelectOption] and [ShadNativeSelectOptGroup].
  final List<ShadNativeSelectEntry<T>>? children;

  /// Optional focus node for the select trigger.
  final FocusNode? focusNode;

  /// Whether the select trigger should request focus when mounted.
  final bool autofocus;

  /// Optional explicit width for the select trigger.
  final double? width;

  /// Maximum scrollable height of the dropdown popup menu.
  final double maxMenuHeight;

  /// Accessible label for screen readers.
  final String? semanticLabel;

  @override
  State<ShadNativeSelect<T>> createState() => _ShadNativeSelectState<T>();
}

class _ShadNativeSelectState<T> extends State<ShadNativeSelect<T>> {
  FocusNode? _internalFocusNode;
  final FocusNode _menuFocusNode = FocusNode();
  T? _internalValue;
  bool _open = false;
  bool _hovered = false;
  bool _focused = false;
  int _highlightedIndex = -1;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  List<ShadNativeSelectEntry<T>> get _entries =>
      widget.options ?? widget.children ?? const [];

  bool get _isControlled => widget.value != null;

  T? get _currentValue => _isControlled ? widget.value : _internalValue;

  List<_FlattenedNativeOption<T>> _flattenEntries() {
    final result = <_FlattenedNativeOption<T>>[];
    for (final entry in _entries) {
      switch (entry) {
        case ShadNativeSelectOption<T>():
          result.add(
            _FlattenedNativeOption<T>(
              option: entry,
              disabled: entry.disabled,
            ),
          );
        case ShadNativeSelectOptGroup<T>():
          for (final opt in entry.options) {
            result.add(
              _FlattenedNativeOption<T>(
                option: opt,
                disabled: entry.disabled || opt.disabled,
              ),
            );
          }
      }
    }
    return result;
  }

  ShadNativeSelectOption<T>? _findSelectedOption(
    List<_FlattenedNativeOption<T>> flat,
  ) {
    final current = _currentValue;
    if (current == null) return null;
    for (final item in flat) {
      if (item.option.value == current) {
        return item.option;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _internalValue = widget.value ?? widget.defaultValue;
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
  }

  @override
  void didUpdateWidget(ShadNativeSelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }
    if (oldWidget.value != null && widget.value == null) {
      _internalValue = null;
    }
    if (widget.disabled && _open) {
      _open = false;
    }
  }

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    _menuFocusNode.dispose();
    super.dispose();
  }

  int _initialHighlightIndex(List<_FlattenedNativeOption<T>> flat) {
    final current = _currentValue;
    if (current != null) {
      for (var i = 0; i < flat.length; i++) {
        if (!flat[i].disabled && flat[i].option.value == current) {
          return i;
        }
      }
    }
    for (var i = 0; i < flat.length; i++) {
      if (!flat[i].disabled) return i;
    }
    return -1;
  }

  void _openMenu() {
    if (widget.disabled) return;
    final flat = _flattenEntries();
    setState(() {
      _open = true;
      _highlightedIndex = _initialHighlightIndex(flat);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _open) {
        _menuFocusNode.requestFocus();
      }
    });
  }

  void _closeMenu({bool restoreFocus = false}) {
    if (!_open) return;
    setState(() {
      _open = false;
      _highlightedIndex = -1;
    });
    if (restoreFocus && !widget.disabled) {
      _effectiveFocusNode.requestFocus();
    }
  }

  void _toggleMenu() {
    if (_open) {
      _closeMenu(restoreFocus: true);
    } else {
      _openMenu();
    }
  }

  void _selectOption(ShadNativeSelectOption<T> option) {
    if (widget.disabled || option.disabled) return;
    if (!_isControlled) {
      setState(() {
        _internalValue = option.value;
      });
    }
    widget.onChanged?.call(option.value);
    _closeMenu(restoreFocus: true);
  }

  void _moveHighlight(List<_FlattenedNativeOption<T>> flat, int delta) {
    if (flat.isEmpty) return;
    if (_highlightedIndex == -1) {
      final first = _initialHighlightIndex(flat);
      if (first != -1) setState(() => _highlightedIndex = first);
      return;
    }
    var next = _highlightedIndex + delta;
    while (next >= 0 && next < flat.length) {
      if (!flat[next].disabled) {
        setState(() => _highlightedIndex = next);
        return;
      }
      next += delta;
    }
  }

  void _highlightEdge(
    List<_FlattenedNativeOption<T>> flat, {
    required bool first,
  }) {
    if (flat.isEmpty) return;
    if (first) {
      for (var i = 0; i < flat.length; i++) {
        if (!flat[i].disabled) {
          setState(() => _highlightedIndex = i);
          return;
        }
      }
    } else {
      for (var i = flat.length - 1; i >= 0; i--) {
        if (!flat[i].disabled) {
          setState(() => _highlightedIndex = i);
          return;
        }
      }
    }
  }

  KeyEventResult _handleTriggerKeyEvent(FocusNode node, KeyEvent event) {
    if (widget.disabled) {
      return KeyEventResult.ignored;
    }
    if (_open) {
      return _handleMenuKeyEvent(_flattenEntries(), event);
    }
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      _openMenu();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _handleMenuKeyEvent(
    List<_FlattenedNativeOption<T>> flat,
    KeyEvent event,
  ) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      _closeMenu(restoreFocus: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _moveHighlight(flat, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _moveHighlight(flat, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _highlightEdge(flat, first: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _highlightEdge(flat, first: false);
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter ||
            key == LogicalKeyboardKey.space)) {
      if (_highlightedIndex >= 0 &&
          _highlightedIndex < flat.length &&
          !flat[_highlightedIndex].disabled) {
        _selectOption(flat[_highlightedIndex].option);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _buildOptionRow({
    required ShadThemeData theme,
    required _FlattenedNativeOption<T> item,
    required int flatIndex,
    required bool isSelected,
    required bool indented,
  }) {
    final c = theme.colors;
    final isHighlighted = !item.disabled && _highlightedIndex == flatIndex;

    final Color bg =
        isHighlighted ? c.accent : const Color(0x00000000);
    final Color fg = isHighlighted ? c.accentForeground : c.popoverForeground;

    Widget row = Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        indented ? 16.0 : 8.0,
        6.0,
        8.0,
        6.0,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: theme.radii.borderRadiusSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          Expanded(
            child: Text(
              item.option.label,
              style: theme.typography.resolve(
                theme.typography.body,
                color: fg,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isSelected) ...[
            const SizedBox(width: 8.0),
            ShadIcon(
              ShadIconData.check,
              size: 14.0,
              color: fg,
            ),
          ],
        ],
      ),
    );

    if (item.disabled) {
      row = Opacity(opacity: 0.5, child: row);
    }

    return Semantics(
      selected: isSelected,
      enabled: !item.disabled,
      label: item.option.label,
      child: MouseRegion(
        cursor: item.disabled
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        onEnter: item.disabled
            ? null
            : (_) {
                if (_highlightedIndex != flatIndex) {
                  setState(() => _highlightedIndex = flatIndex);
                }
              },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: item.disabled ? null : () => _selectOption(item.option),
          child: row,
        ),
      ),
    );
  }

  Widget _buildMenu(
    BuildContext context,
    ShadThemeData theme,
    TextDirection dir,
    List<_FlattenedNativeOption<T>> flat,
  ) {
    final c = theme.colors;
    final current = _currentValue;
    final menuChildren = <Widget>[];
    var flatCursor = 0;

    for (var eIdx = 0; eIdx < _entries.length; eIdx++) {
      final entry = _entries[eIdx];
      switch (entry) {
        case ShadNativeSelectOption<T>():
          final item = flat[flatCursor];
          final isSelected = current != null && item.option.value == current;
          menuChildren.add(
            _buildOptionRow(
              theme: theme,
              item: item,
              flatIndex: flatCursor,
              isSelected: isSelected,
              indented: false,
            ),
          );
          flatCursor++;
        case ShadNativeSelectOptGroup<T>():
          if (eIdx > 0) {
            menuChildren.add(
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: SizedBox(
                  height: 1.0,
                  child: ColoredBox(color: c.border),
                ),
              ),
            );
          }
          Widget groupHeader = Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8.0, 4.0, 8.0, 4.0),
            child: Text(
              entry.label,
              style: theme.typography.resolve(
                const TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w600,
                  height: 1.33,
                ),
                color: c.mutedForeground,
              ),
            ),
          );
          if (entry.disabled) {
            groupHeader = Opacity(opacity: 0.5, child: groupHeader);
          }
          menuChildren.add(groupHeader);

          for (var oIdx = 0; oIdx < entry.options.length; oIdx++) {
            final item = flat[flatCursor];
            final isSelected = current != null && item.option.value == current;
            menuChildren.add(
              _buildOptionRow(
                theme: theme,
                item: item,
                flatIndex: flatCursor,
                isSelected: isSelected,
                indented: true,
              ),
            );
            flatCursor++;
          }
      }
    }

    return Directionality(
      textDirection: dir,
      child: Focus(
        focusNode: _menuFocusNode,
        autofocus: true,
        canRequestFocus: true,
        onKeyEvent: (node, event) => _handleMenuKeyEvent(flat, event),
        child: Container(
          constraints: BoxConstraints(
            minWidth: 160.0,
            maxHeight: widget.maxMenuHeight,
          ),
          decoration: BoxDecoration(
            color: c.popover,
            borderRadius: theme.radii.borderRadiusMd,
            border: Border.all(color: c.border, width: 1.0),
            boxShadow: theme.shadows.md,
          ),
          padding: const EdgeInsets.all(4.0),
          child: SingleChildScrollView(
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: menuChildren,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;

    final flat = _flattenEntries();
    final selectedOption = _findSelectedOption(flat);
    final displayText = selectedOption?.label ?? widget.placeholder ?? '';
    final isShowingPlaceholder = selectedOption == null;

    final double height;
    final double fontSize;
    final double iconSize;
    final EdgeInsetsGeometry padding;

    switch (widget.size) {
      case ShadNativeSelectSize.sm:
        height = 32.0;
        fontSize = 13.0;
        iconSize = 14.0;
        padding = const EdgeInsetsDirectional.fromSTEB(10.0, 0.0, 10.0, 0.0);
      case ShadNativeSelectSize.defaultSize:
        height = 36.0;
        fontSize = 14.0;
        iconSize = 16.0;
        padding = const EdgeInsetsDirectional.fromSTEB(12.0, 0.0, 10.0, 0.0);
    }

    final Color borderColor;
    if (widget.invalid) {
      borderColor = c.destructive;
    } else if ((_focused || _open) && !widget.disabled) {
      borderColor = c.ring;
    } else {
      borderColor = c.input;
    }

    final Color bg;
    if (isDark) {
      bg = !widget.disabled && _hovered
          ? c.input.withValues(alpha: 0.5)
          : c.input.withValues(alpha: 0.3);
    } else {
      bg = c.background;
    }

    final decoration = BoxDecoration(
      color: bg,
      borderRadius: theme.radii.borderRadiusMd,
      border: Border.all(color: borderColor, width: 1.0),
      boxShadow: shadFocusRingShadows(
        theme,
        focused: (_focused || _open) && !widget.disabled,
        invalid: widget.invalid,
        baseShadows: theme.shadows.xs,
      ),
    );

    final textStyle = theme.typography.resolve(
      TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        height: 1.2,
      ),
      color: isShowingPlaceholder ? c.mutedForeground : c.foreground,
    );

    Widget trigger = AnimatedContainer(
      duration: theme.animationDuration,
      width: widget.width,
      height: height,
      padding: padding,
      decoration: decoration,
      child: Row(
        mainAxisSize: widget.width != null ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              displayText,
              style: textStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8.0),
          ShadIcon(
            ShadIconData.chevronDown,
            size: iconSize,
            color: c.mutedForeground,
          ),
        ],
      ),
    );

    if (widget.disabled) {
      trigger = Opacity(opacity: 0.5, child: trigger);
    }

    trigger = Focus(
      focusNode: _effectiveFocusNode,
      autofocus: widget.autofocus && !widget.disabled,
      canRequestFocus: !widget.disabled,
      onFocusChange: (focused) {
        if (_focused != focused) {
          setState(() => _focused = focused);
        }
      },
      onKeyEvent: _handleTriggerKeyEvent,
      child: MouseRegion(
        cursor: widget.disabled
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.disabled ? null : _toggleMenu,
          child: Semantics(
            button: true,
            enabled: !widget.disabled,
            expanded: _open,
            label: widget.semanticLabel ?? widget.placeholder,
            value: selectedOption?.label,
            child: trigger,
          ),
        ),
      ),
    );

    return ShadPortal(
      open: _open,
      side: ShadSide.bottom,
      align: ShadAlign.start,
      sideOffset: 4.0,
      matchTargetWidth: true,
      dismissOnTapOutside: true,
      dismissOnEscape: true,
      onDismiss: () => _closeMenu(restoreFocus: false),
      overlayBuilder: (overlayContext) =>
          _buildMenu(overlayContext, theme, dir, flat),
      child: trigger,
    );
  }
}
