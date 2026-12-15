import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_portal.dart';
import 'separator.dart';

export '../utils/shad_portal.dart' show ShadAlign, ShadSide;

/// Size presets for [ShadSelectTrigger].
enum ShadSelectSize {
  sm,
  defaultSize,
}

class _SelectItemMeta {
  const _SelectItemMeta({
    required this.value,
    required this.disabled,
    required this.label,
    required this.child,
  });

  final Object? value;
  final bool disabled;
  final String? label;
  final Widget? child;
}

/// Non-generic inherited scope shared between [ShadSelect] and its trigger,
/// value display, content popup, and item subcomponents.
class ShadSelectScope extends InheritedWidget {
  const ShadSelectScope({
    super.key,
    required this.value,
    required this.isOpen,
    required this.disabled,
    required this.invalid,
    required this.highlightedValue,
    required this.hasHighlightedValue,
    required this.open,
    required this.close,
    required this.toggle,
    required this.selectValue,
    required this.setHighlightedValue,
    required this.handleTriggerKeyEvent,
    required this.handleMenuKeyEvent,
    required this.triggerFocusNode,
    required this.menuFocusNode,
    required this.resolveLabel,
    required this.resolveChild,
    required super.child,
  });

  final Object? value;
  final bool isOpen;
  final bool disabled;
  final bool invalid;
  final Object? highlightedValue;
  final bool hasHighlightedValue;
  final VoidCallback open;
  final void Function({bool restoreFocus}) close;
  final VoidCallback toggle;
  final void Function(Object? next) selectValue;
  final void Function(Object? candidate) setHighlightedValue;
  final KeyEventResult Function(FocusNode node, KeyEvent event)
      handleTriggerKeyEvent;
  final KeyEventResult Function(FocusNode node, KeyEvent event)
      handleMenuKeyEvent;
  final FocusNode triggerFocusNode;
  final FocusNode menuFocusNode;
  final String? Function(Object? value) resolveLabel;
  final Widget? Function(Object? value) resolveChild;

  static ShadSelectScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadSelectScope>();
  }

  static ShadSelectScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadSelectScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadSelectScope oldWidget) {
    return value != oldWidget.value ||
        isOpen != oldWidget.isOpen ||
        disabled != oldWidget.disabled ||
        invalid != oldWidget.invalid ||
        highlightedValue != oldWidget.highlightedValue ||
        hasHighlightedValue != oldWidget.hasHighlightedValue;
  }
}

/// Displays a list of selectable options in an anchored portal triggered by
/// [ShadSelectTrigger], matching the shadcn/ui `Select` component.
///
/// Supports controlled ([value], [open]) and uncontrolled ([defaultValue],
/// [defaultOpen]) state, [disabled] and [invalid] states, grouped items with
/// [ShadSelectGroup], [ShadSelectLabel], and [ShadSelectSeparator], scrollable
/// content, keyboard navigation (ArrowUp/Down/Home/End/Enter/Space/Escape),
/// and RTL alignment mirroring.
class ShadSelect<T> extends StatefulWidget {
  const ShadSelect({
    super.key,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.disabled = false,
    this.invalid = false,
    this.side = ShadSide.bottom,
    this.align = ShadAlign.start,
    this.sideOffset = 4.0,
    this.alignOffset = 0.0,
    this.matchTargetWidth = true,
    this.itemLabels,
    this.trigger,
    this.content,
    this.child,
    this.children,
  });

  /// Controlled selected value.
  final T? value;

  /// Initial selected value in uncontrolled mode.
  final T? defaultValue;

  /// Called when the user selects an option.
  final ValueChanged<T>? onChanged;

  /// Controlled open state for the dropdown popup.
  final bool? open;

  /// Initial open state for uncontrolled mode. Defaults to `false`.
  final bool defaultOpen;

  /// Called whenever the dropdown requests an open state change.
  final ValueChanged<bool>? onOpenChange;

  /// Disables the select trigger and prevents opening the menu.
  final bool disabled;

  /// Marks the select trigger as invalid with destructive border and ring.
  final bool invalid;

  /// Preferred side of the trigger on which to position the popup.
  final ShadSide side;

  /// Cross-axis alignment relative to the trigger.
  final ShadAlign align;

  /// Distance between trigger and popup in logical pixels.
  final double sideOffset;

  /// Cross-axis offset in logical pixels.
  final double alignOffset;

  /// Ensures the popup is at least as wide as the trigger.
  final bool matchTargetWidth;

  /// Optional explicit label mapping used by [ShadSelectValue] before/after
  /// opening.
  final Map<T, String>? itemLabels;

  /// Explicit trigger widget (typically [ShadSelectTrigger]).
  final Widget? trigger;

  /// Explicit popup content widget (typically [ShadSelectContent]).
  final Widget? content;

  /// Convenience alias for [trigger].
  final Widget? child;

  /// Shadcn-style composition children (`[ShadSelectTrigger, ShadSelectContent]`).
  final List<Widget>? children;

  static ShadSelectScope of(BuildContext context) =>
      ShadSelectScope.of(context);

  static ShadSelectScope? maybeOf(BuildContext context) =>
      ShadSelectScope.maybeOf(context);

  @override
  State<ShadSelect<T>> createState() => _ShadSelectState<T>();
}

class _ShadSelectState<T> extends State<ShadSelect<T>> {
  final FocusNode _triggerFocusNode = FocusNode();
  final FocusNode _menuFocusNode = FocusNode();

  T? _uncontrolledValue;
  late bool _uncontrolledOpen;
  int _highlightedIndex = -1;
  List<_SelectItemMeta> _cachedItems = const [];

  bool get _isValueControlled => widget.value != null;
  T? get _currentValue =>
      _isValueControlled ? widget.value : _uncontrolledValue;
  bool get _isOpen => !widget.disabled && (widget.open ?? _uncontrolledOpen);

  @override
  void initState() {
    super.initState();
    _uncontrolledValue = widget.value ?? widget.defaultValue;
    _uncontrolledOpen = widget.defaultOpen;
  }

  @override
  void didUpdateWidget(ShadSelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != null && widget.value == null) {
      _uncontrolledValue = null;
    }
    if (widget.disabled && _uncontrolledOpen) {
      _uncontrolledOpen = false;
      _highlightedIndex = -1;
    }
  }

  @override
  void dispose() {
    _triggerFocusNode.dispose();
    _menuFocusNode.dispose();
    super.dispose();
  }

  Widget _resolveTrigger() {
    final raw = widget.trigger ?? widget.child;
    if (raw != null) return raw;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadSelectTrigger) return item;
      }
      for (final item in widget.children!) {
        if (item is! ShadSelectContent) return item;
      }
    }
    return const ShadSelectTrigger();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadSelectContent) return item;
      }
      if (widget.children!.length > 1) {
        return widget.children![1];
      }
    }
    return null;
  }

  static String? _extractText(Widget? widget) {
    if (widget == null) return null;
    if (widget is Text) return widget.data ?? widget.textSpan?.toPlainText();
    if (widget is Padding) return _extractText(widget.child);
    if (widget is Align) return _extractText(widget.child);
    if (widget is Row) {
      for (final c in widget.children) {
        final t = _extractText(c);
        if (t != null && t.isNotEmpty) return t;
      }
    }
    return null;
  }

  List<_SelectItemMeta> _extractItems(Widget? node) {
    final items = <_SelectItemMeta>[];
    void visit(Widget? w) {
      if (w == null) return;
      if (w is ShadSelectItem) {
        items.add(
          _SelectItemMeta(
            value: w.value,
            disabled: w.disabled,
            label: w.label ?? _extractText(w.child),
            child: w.child,
          ),
        );
        return;
      }
      if (w is ShadSelectContent) {
        if (w.child != null) visit(w.child);
        if (w.children != null) {
          for (final c in w.children!) {
            visit(c);
          }
        }
        return;
      }
      if (w is ShadSelectGroup) {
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

    visit(node);
    return items;
  }

  String? _resolveLabel(Object? val) {
    if (val == null) return null;
    if (widget.itemLabels != null && val is T) {
      final explicit = widget.itemLabels![val];
      if (explicit != null) return explicit;
    }
    for (final item in _cachedItems) {
      if (item.value == val && item.label != null) {
        return item.label;
      }
    }
    return null;
  }

  Widget? _resolveChild(Object? val) {
    if (val == null) return null;
    for (final item in _cachedItems) {
      if (item.value == val) return item.child;
    }
    return null;
  }

  int _initialHighlightIndex() {
    final current = _currentValue;
    if (current != null) {
      for (var i = 0; i < _cachedItems.length; i++) {
        if (!_cachedItems[i].disabled && _cachedItems[i].value == current) {
          return i;
        }
      }
    }
    for (var i = 0; i < _cachedItems.length; i++) {
      if (!_cachedItems[i].disabled) return i;
    }
    return -1;
  }

  void _setOpen(bool next, {bool restoreFocus = false}) {
    if (widget.disabled && next) return;
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() {
        _uncontrolledOpen = next;
        _highlightedIndex = next ? _initialHighlightIndex() : -1;
      });
    } else if (next) {
      setState(() => _highlightedIndex = _initialHighlightIndex());
    } else {
      setState(() => _highlightedIndex = -1);
    }
    widget.onOpenChange?.call(next);

    if (next) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isOpen) {
          _menuFocusNode.requestFocus();
        }
      });
    } else if (restoreFocus && !widget.disabled) {
      _triggerFocusNode.requestFocus();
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

  void _selectValue(Object? next) {
    if (widget.disabled) return;
    if (next is! T) return;
    if (!_isValueControlled) {
      setState(() => _uncontrolledValue = next);
    }
    widget.onChanged?.call(next);
    _closeMenu(restoreFocus: true);
  }

  void _setHighlightedValue(Object? candidate) {
    for (var i = 0; i < _cachedItems.length; i++) {
      if (_cachedItems[i].value == candidate && !_cachedItems[i].disabled) {
        if (_highlightedIndex != i) {
          setState(() => _highlightedIndex = i);
        }
        return;
      }
    }
  }

  void _moveHighlight(int delta) {
    if (_cachedItems.isEmpty) return;
    if (_highlightedIndex == -1) {
      final initial = _initialHighlightIndex();
      if (initial != -1) setState(() => _highlightedIndex = initial);
      return;
    }
    var next = _highlightedIndex + delta;
    while (next >= 0 && next < _cachedItems.length) {
      if (!_cachedItems[next].disabled) {
        setState(() => _highlightedIndex = next);
        return;
      }
      next += delta;
    }
  }

  void _highlightEdge({required bool first}) {
    if (_cachedItems.isEmpty) return;
    if (first) {
      for (var i = 0; i < _cachedItems.length; i++) {
        if (!_cachedItems[i].disabled) {
          setState(() => _highlightedIndex = i);
          return;
        }
      }
    } else {
      for (var i = _cachedItems.length - 1; i >= 0; i--) {
        if (!_cachedItems[i].disabled) {
          setState(() => _highlightedIndex = i);
          return;
        }
      }
    }
  }

  KeyEventResult _handleTriggerKeyEvent(FocusNode node, KeyEvent event) {
    if (widget.disabled) return KeyEventResult.ignored;
    if (_isOpen) return _handleMenuKeyEvent(node, event);
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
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

  KeyEventResult _handleMenuKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      _closeMenu(restoreFocus: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _moveHighlight(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _moveHighlight(-1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _highlightEdge(first: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _highlightEdge(first: false);
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter ||
            key == LogicalKeyboardKey.space)) {
      if (_highlightedIndex >= 0 &&
          _highlightedIndex < _cachedItems.length &&
          !_cachedItems[_highlightedIndex].disabled) {
        _selectValue(_cachedItems[_highlightedIndex].value);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    _cachedItems = _extractItems(contentWidget);

    final contentConfig =
        contentWidget is ShadSelectContent ? contentWidget : null;
    final effectiveSide = contentConfig?.side ?? widget.side;
    final effectiveAlign = contentConfig?.align ?? widget.align;
    final effectiveSideOffset = contentConfig?.sideOffset ?? widget.sideOffset;
    final effectiveAlignOffset =
        contentConfig?.alignOffset ?? widget.alignOffset;
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;

    final hasHighlight =
        _highlightedIndex >= 0 && _highlightedIndex < _cachedItems.length;
    final highlightedVal =
        hasHighlight ? _cachedItems[_highlightedIndex].value : null;

    ShadSelectScope buildScope(Widget child) {
      return ShadSelectScope(
        value: _currentValue,
        isOpen: _isOpen,
        disabled: widget.disabled,
        invalid: widget.invalid,
        highlightedValue: highlightedVal,
        hasHighlightedValue: hasHighlight,
        open: _openMenu,
        close: _closeMenu,
        toggle: _toggleMenu,
        selectValue: _selectValue,
        setHighlightedValue: _setHighlightedValue,
        handleTriggerKeyEvent: _handleTriggerKeyEvent,
        handleMenuKeyEvent: _handleMenuKeyEvent,
        triggerFocusNode: _triggerFocusNode,
        menuFocusNode: _menuFocusNode,
        resolveLabel: _resolveLabel,
        resolveChild: _resolveChild,
        child: child,
      );
    }

    return buildScope(
      ShadPortal(
        open: _isOpen && contentWidget != null,
        side: effectiveSide,
        align: effectiveAlign,
        sideOffset: effectiveSideOffset,
        alignOffset: effectiveAlignOffset,
        matchTargetWidth: widget.matchTargetWidth,
        dismissOnTapOutside: true,
        dismissOnEscape: true,
        onDismiss: () => _closeMenu(restoreFocus: false),
        overlayBuilder: (overlayContext) {
          return Directionality(
            textDirection: dir,
            child: buildScope(contentWidget ?? const SizedBox.shrink()),
          );
        },
        child: triggerWidget,
      ),
    );
  }
}

/// Interactive button trigger for opening a [ShadSelect] menu, matching
/// shadcn/ui `SelectTrigger`.
class ShadSelectTrigger extends StatefulWidget {
  const ShadSelectTrigger({
    super.key,
    this.size = ShadSelectSize.defaultSize,
    this.child,
    this.disabled,
    this.invalid,
    this.width,
    this.focusNode,
    this.autofocus = false,
    this.trailingIcon,
    this.semanticLabel,
  });

  /// Height and typography preset (`sm` = `32px`, `defaultSize` = `36px`).
  final ShadSelectSize size;

  /// Content displayed inside the trigger (defaults to [ShadSelectValue]).
  final Widget? child;

  /// Optional disabled override (falls back to enclosing [ShadSelect]).
  final bool? disabled;

  /// Optional invalid override (falls back to enclosing [ShadSelect]).
  final bool? invalid;

  /// Optional explicit trigger width.
  final double? width;

  final FocusNode? focusNode;
  final bool autofocus;
  final Widget? trailingIcon;
  final String? semanticLabel;

  @override
  State<ShadSelectTrigger> createState() => _ShadSelectTriggerState();
}

class _ShadSelectTriggerState extends State<ShadSelectTrigger> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final scope = ShadSelectScope.maybeOf(context);

    final isDisabled = widget.disabled ?? scope?.disabled ?? false;
    final isInvalid = widget.invalid ?? scope?.invalid ?? false;
    final isOpen = scope?.isOpen ?? false;
    final effectiveFocusNode = widget.focusNode ?? scope?.triggerFocusNode;

    final double height;
    final double fontSize;
    final double iconSize;
    final EdgeInsetsGeometry padding;

    switch (widget.size) {
      case ShadSelectSize.sm:
        height = 32.0;
        fontSize = 13.0;
        iconSize = 14.0;
        padding = const EdgeInsetsDirectional.fromSTEB(10.0, 0.0, 10.0, 0.0);
      case ShadSelectSize.defaultSize:
        height = 36.0;
        fontSize = 14.0;
        iconSize = 16.0;
        padding = const EdgeInsetsDirectional.fromSTEB(12.0, 0.0, 10.0, 0.0);
    }

    final Color borderColor;
    if (isInvalid) {
      borderColor = c.destructive;
    } else if ((_focused || isOpen) && !isDisabled) {
      borderColor = c.ring;
    } else {
      borderColor = c.input;
    }

    final Color bg;
    if (isDark) {
      bg = !isDisabled && _hovered
          ? c.input.withValues(alpha: 0.5)
          : c.input.withValues(alpha: 0.3);
    } else {
      bg = const Color(0x00000000);
    }

    final textStyle = theme.typography.resolve(
      TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        height: 1.2,
      ),
      color: c.foreground,
    );

    Widget box = AnimatedContainer(
      duration: theme.animationDuration,
      width: widget.width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: theme.radii.borderRadiusMd,
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: shadFocusRingShadows(
          theme,
          focused: (_focused || isOpen) && !isDisabled,
          invalid: isInvalid,
          baseShadows: theme.shadows.xs,
        ),
      ),
      child: DefaultTextStyle.merge(
        style: textStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: Row(
          mainAxisSize:
              widget.width != null ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: widget.child ?? const ShadSelectValue<dynamic>(),
            ),
            const SizedBox(width: 8.0),
            widget.trailingIcon ??
                ShadIcon(
                  ShadIconData.chevronDown,
                  size: iconSize,
                  color: c.mutedForeground,
                ),
          ],
        ),
      ),
    );

    if (isDisabled) {
      box = Opacity(opacity: 0.5, child: box);
    }

    return Focus(
      focusNode: effectiveFocusNode,
      autofocus: widget.autofocus && !isDisabled,
      canRequestFocus: !isDisabled,
      onFocusChange: (focused) {
        if (_focused != focused) {
          setState(() => _focused = focused);
        }
      },
      onKeyEvent: (node, event) {
        if (isDisabled || scope == null) return KeyEventResult.ignored;
        return scope.handleTriggerKeyEvent(node, event);
      },
      child: MouseRegion(
        cursor: isDisabled
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isDisabled ? null : scope?.toggle,
          child: Semantics(
            button: true,
            enabled: !isDisabled,
            expanded: isOpen,
            label: widget.semanticLabel,
            value: scope?.resolveLabel(scope.value),
            child: box,
          ),
        ),
      ),
    );
  }
}

/// Displays the currently selected value or [placeholder] inside
/// [ShadSelectTrigger], matching shadcn/ui `SelectValue`.
class ShadSelectValue<T> extends StatelessWidget {
  const ShadSelectValue({
    super.key,
    this.placeholder,
    this.builder,
    this.style,
    this.placeholderStyle,
  });

  /// Placeholder text displayed when no value is selected.
  final String? placeholder;

  /// Optional custom renderer for the selected value.
  final Widget Function(BuildContext context, T value)? builder;

  final TextStyle? style;
  final TextStyle? placeholderStyle;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadSelectScope.maybeOf(context);
    final current = scope?.value;

    if (current == null) {
      if (placeholder == null) {
        return const SizedBox.shrink();
      }
      final effectivePlaceholderStyle = DefaultTextStyle.of(context)
          .style
          .copyWith(color: colors.mutedForeground)
          .merge(placeholderStyle);
      return Text(
        placeholder!,
        style: effectivePlaceholderStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    if (builder != null && current is T) {
      return DefaultTextStyle.merge(
        style: style,
        child: builder!(context, current as T),
      );
    }

    final resolvedLabel = scope?.resolveLabel(current);
    if (resolvedLabel != null) {
      return Text(
        resolvedLabel,
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final resolvedChild = scope?.resolveChild(current);
    if (resolvedChild != null) {
      return DefaultTextStyle.merge(
        style: style,
        child: resolvedChild,
      );
    }

    return Text(
      current.toString(),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Scrollable floating menu surface displaying [ShadSelectGroup],
/// [ShadSelectLabel], [ShadSelectItem], and [ShadSelectSeparator] children,
/// matching shadcn/ui `SelectContent`.
class ShadSelectContent extends StatelessWidget {
  const ShadSelectContent({
    super.key,
    this.child,
    this.children,
    this.side,
    this.align,
    this.sideOffset,
    this.alignOffset,
    this.maxHeight = 280.0,
    this.minWidth = 128.0,
    this.padding = const EdgeInsets.all(4.0),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.scrollController,
    this.semanticLabel,
  });

  final Widget? child;
  final List<Widget>? children;
  final ShadSide? side;
  final ShadAlign? align;
  final double? sideOffset;
  final double? alignOffset;

  /// Maximum scrollable height of the popup list (defaults to `280.0`).
  final double maxHeight;

  /// Minimum width of the popup surface (defaults to `128.0`).
  final double minWidth;

  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;
  final ScrollController? scrollController;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadSelectScope.maybeOf(context);
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;

    final Widget listBody = child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children ?? const [],
        );

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Focus(
        focusNode: scope?.menuFocusNode,
        autofocus: true,
        canRequestFocus: true,
        onKeyEvent: (node, event) {
          if (scope == null) return KeyEventResult.ignored;
          return scope.handleMenuKeyEvent(node, event);
        },
        child: Container(
          constraints: BoxConstraints(
            minWidth: minWidth,
            maxHeight: maxHeight,
          ),
          decoration: BoxDecoration(
            color: backgroundColor ?? colors.popover,
            borderRadius: effectiveRadius,
            border: Border.all(
              color: borderColor ?? colors.border,
              width: 1.0,
            ),
            boxShadow: shadows ?? theme.shadows.md,
          ),
          child: ClipRRect(
            borderRadius: effectiveRadius,
            child: DefaultTextStyle.merge(
              style: theme.typography.resolve(
                theme.typography.body,
                color: colors.popoverForeground,
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                padding: padding,
                child: IntrinsicWidth(child: listBody),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Groups related [ShadSelectItem]s under an optional [ShadSelectLabel],
/// matching shadcn/ui `SelectGroup`.
class ShadSelectGroup extends StatelessWidget {
  const ShadSelectGroup({
    super.key,
    this.children,
    this.child,
    this.semanticLabel,
  }) : assert(
          children != null || child != null,
          'Provide either children or child.',
        );

  final List<Widget>? children;
  final Widget? child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final body = child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children!,
        );
    return Semantics(
      container: true,
      label: semanticLabel,
      child: body,
    );
  }
}

/// Section heading inside a [ShadSelectGroup], matching shadcn/ui
/// `SelectLabel`.
class ShadSelectLabel extends StatelessWidget {
  const ShadSelectLabel({
    super.key,
    this.child,
    this.text,
    this.padding = const EdgeInsetsDirectional.fromSTEB(8.0, 6.0, 8.0, 6.0),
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

/// Individual selectable option inside [ShadSelectContent], displaying a check
/// icon when selected, matching shadcn/ui `SelectItem`.
class ShadSelectItem<T> extends StatelessWidget {
  const ShadSelectItem({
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
    final scope = ShadSelectScope.maybeOf(context);

    final isSelected = scope != null && scope.value == value;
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
      label: semanticLabel ?? label,
      child: MouseRegion(
        cursor:
            disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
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

/// Horizontal hairline divider between groups inside [ShadSelectContent],
/// matching shadcn/ui `SelectSeparator`.
class ShadSelectSeparator extends StatelessWidget {
  const ShadSelectSeparator({
    super.key,
    this.color,
    this.margin = const EdgeInsets.symmetric(vertical: 4.0),
  });

  final Color? color;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return ShadSeparator.horizontal(
      color: color,
      margin: margin,
    );
  }
}
