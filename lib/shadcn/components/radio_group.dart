import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';

class _ShadRadioEntry {
  _ShadRadioEntry({
    required this.value,
    required this.focusNode,
    required this.isDisabled,
  });

  Object? value;
  FocusNode focusNode;
  bool isDisabled;
}

class _ShadRadioGroupScope extends InheritedWidget {
  const _ShadRadioGroupScope({
    required this.groupValue,
    required this.disabled,
    required this.invalid,
    required this.orientation,
    required this.onSelect,
    required this.onArrowStep,
    required this.registerEntry,
    required this.unregisterEntry,
    required super.child,
  });

  final Object? groupValue;
  final bool disabled;
  final bool invalid;
  final Axis orientation;
  final ValueChanged<Object?> onSelect;
  final void Function(_ShadRadioEntry current, int delta) onArrowStep;
  final void Function(_ShadRadioEntry entry) registerEntry;
  final void Function(_ShadRadioEntry entry) unregisterEntry;

  static _ShadRadioGroupScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadRadioGroupScope>();
  }

  @override
  bool updateShouldNotify(_ShadRadioGroupScope oldWidget) {
    return groupValue != oldWidget.groupValue ||
        disabled != oldWidget.disabled ||
        invalid != oldWidget.invalid ||
        orientation != oldWidget.orientation;
  }
}

/// A set of mutually exclusive radio controls where at most one option can be
/// checked at a time, matching the shadcn/ui `RadioGroup` component.
///
/// Supports controlled ([value] + [onChanged]) and uncontrolled
/// ([defaultValue]) selection, vertical or horizontal [orientation], group-wide
/// [disabled] and [invalid] states, WAI-ARIA arrow-key navigation across items
/// (RTL-aware), Space/Enter selection, and custom composition via [child] or
/// [children].
class ShadRadioGroup<T> extends StatefulWidget {
  const ShadRadioGroup({
    super.key,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.disabled = false,
    this.invalid = false,
    this.orientation = Axis.vertical,
    this.gap = 12.0,
    this.children,
    this.child,
    this.semanticLabel,
  })  : assert(
          (children != null) != (child != null),
          'Provide either children or child, but not both.',
        ),
        assert(gap >= 0, 'gap must be non-negative.');

  /// Controlled selected value. Leave `null` for uncontrolled selection
  /// initialized from [defaultValue].
  final T? value;

  /// Initial selected value when uncontrolled.
  final T? defaultValue;

  /// Called when the user selects a different option.
  final ValueChanged<T>? onChanged;

  /// Disables all radio items within this group.
  final bool disabled;

  /// Marks all radio items within this group as invalid (`aria-invalid`).
  final bool invalid;

  /// Layout direction when using [children] (defaults to [Axis.vertical]).
  final Axis orientation;

  /// Spacing between [children] (defaults to `12.0`, matching shadcn `gap-3`).
  final double gap;

  /// Radio items or wrapped rows laid out along [orientation].
  final List<Widget>? children;

  /// Custom layout subtree containing [ShadRadioGroupItem] widgets.
  final Widget? child;

  /// Accessible label for the radio group container.
  final String? semanticLabel;

  @override
  State<ShadRadioGroup<T>> createState() => _ShadRadioGroupState<T>();
}

class _ShadRadioGroupState<T> extends State<ShadRadioGroup<T>> {
  T? _internalValue;
  final List<_ShadRadioEntry> _entries = [];

  bool get _isControlled => widget.value != null;

  T? get _effectiveValue => _isControlled ? widget.value : _internalValue;

  @override
  void initState() {
    super.initState();
    _internalValue = widget.defaultValue;
  }

  @override
  void didUpdateWidget(ShadRadioGroup<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != oldWidget.value) {
      _internalValue = widget.value;
    }
  }

  void _registerEntry(_ShadRadioEntry entry) {
    if (!_entries.contains(entry)) {
      _entries.add(entry);
    }
  }

  void _unregisterEntry(_ShadRadioEntry entry) {
    _entries.remove(entry);
  }

  void _handleSelect(Object? rawValue) {
    if (widget.disabled) return;
    if (rawValue is! T) return;
    if (rawValue == _effectiveValue) return;
    if (!_isControlled) {
      setState(() => _internalValue = rawValue);
    }
    widget.onChanged?.call(rawValue);
  }

  void _handleArrowStep(_ShadRadioEntry current, int delta) {
    if (widget.disabled) return;
    final enabled = _entries.where((e) => !e.isDisabled).toList();
    if (enabled.isEmpty) return;
    final currentIdx = enabled.indexOf(current);
    final nextIdx = currentIdx < 0
        ? 0
        : (currentIdx + delta) % enabled.length;
    final target = enabled[nextIdx < 0 ? nextIdx + enabled.length : nextIdx];
    target.focusNode.requestFocus();
    _handleSelect(target.value);
  }

  @override
  Widget build(BuildContext context) {
    final Widget layout = widget.child ??
        (widget.orientation == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: widget.gap,
                children: widget.children!,
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: widget.gap,
                children: widget.children!,
              ));

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: _ShadRadioGroupScope(
        groupValue: _effectiveValue,
        disabled: widget.disabled,
        invalid: widget.invalid,
        orientation: widget.orientation,
        onSelect: _handleSelect,
        onArrowStep: _handleArrowStep,
        registerEntry: _registerEntry,
        unregisterEntry: _unregisterEntry,
        child: layout,
      ),
    );
  }
}

/// An individual selectable radio button inside a [ShadRadioGroup], matching
/// shadcn/ui's `RadioGroupItem`.
class ShadRadioGroupItem<T> extends StatefulWidget {
  const ShadRadioGroupItem({
    super.key,
    required this.value,
    this.disabled = false,
    this.invalid = false,
    this.child,
    this.label,
    this.size = 16.0,
    this.gap = 8.0,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  })  : assert(
          child == null || label == null,
          'Provide either child or label, not both.',
        ),
        assert(size > 0, 'size must be greater than zero.');

  /// Option value represented by this radio item.
  final T value;

  /// Disables this specific radio item.
  final bool disabled;

  /// Displays destructive border and ring styling (`aria-invalid`).
  final bool invalid;

  /// Optional custom label widget rendered inline after the radio indicator.
  final Widget? child;

  /// Optional convenience text label rendered inline after the radio indicator.
  final String? label;

  /// Diameter of the outer radio circle in logical pixels (defaults to `16.0`).
  final double size;

  /// Horizontal gap between the radio circle and optional [child]/[label].
  final double gap;

  /// Optional focus node for keyboard navigation and programmatic focus.
  final FocusNode? focusNode;

  /// Whether this radio item requests focus when mounted.
  final bool autofocus;

  /// Accessible label announced by screen readers.
  final String? semanticLabel;

  @override
  State<ShadRadioGroupItem<T>> createState() => _ShadRadioGroupItemState<T>();
}

class _ShadRadioGroupItemState<T> extends State<ShadRadioGroupItem<T>> {
  FocusNode? _internalFocusNode;
  _ShadRadioGroupScope? _scope;
  late _ShadRadioEntry _entry;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _entry = _ShadRadioEntry(
      value: widget.value,
      focusNode: _effectiveFocusNode,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = _ShadRadioGroupScope.maybeOf(context);
    if (nextScope != _scope) {
      _scope?.unregisterEntry(_entry);
      _scope = nextScope;
      _entry
        ..value = widget.value
        ..focusNode = _effectiveFocusNode
        ..isDisabled = widget.disabled || (_scope?.disabled ?? false);
      _scope?.registerEntry(_entry);
    } else {
      _entry.isDisabled = widget.disabled || (_scope?.disabled ?? false);
    }
  }

  @override
  void didUpdateWidget(ShadRadioGroupItem<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }
    _entry
      ..value = widget.value
      ..focusNode = _effectiveFocusNode
      ..isDisabled = widget.disabled || (_scope?.disabled ?? false);
  }

  @override
  void dispose() {
    _scope?.unregisterEntry(_entry);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  KeyEventResult _handleArrowKeys(
    TextDirection textDirection,
    KeyEvent event,
  ) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final scope = _scope;
    if (scope == null || _entry.isDisabled) return KeyEventResult.ignored;

    final key = event.logicalKey;
    final isRtl = textDirection == TextDirection.rtl;

    if (key == LogicalKeyboardKey.arrowDown) {
      scope.onArrowStep(_entry, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      scope.onArrowStep(_entry, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      scope.onArrowStep(_entry, isRtl ? -1 : 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      scope.onArrowStep(_entry, isRtl ? 1 : -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final textDirection = Directionality.of(context);
    final scope = _ShadRadioGroupScope.maybeOf(context);

    final isSelected = scope != null && scope.groupValue == widget.value;
    final effectiveDisabled = widget.disabled || (scope?.disabled ?? false);
    final effectiveInvalid = widget.invalid || (scope?.invalid ?? false);
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final animDuration =
        disableAnimations ? Duration.zero : theme.animationDuration;

    final Widget interactive = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _handleArrowKeys(textDirection, event),
      child: ShadInteractive(
        enabled: !effectiveDisabled,
        onTap: () => scope?.onSelect(widget.value),
        focusNode: _effectiveFocusNode,
        autofocus: widget.autofocus,
        cursor: effectiveDisabled
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
        semanticLabel: widget.semanticLabel ?? widget.label,
        activateOnSpace: true,
        activateOnEnter: true,
        builder: (context, state) {
          final bgColor = isDark
              ? c.input.withValues(alpha: 0.3)
              : const Color(0x00000000);
          final borderColor = effectiveInvalid
              ? c.destructive
              : (isSelected
                  ? c.primary
                  : (state.focused ? c.ring : c.input));
          final dotColor = effectiveInvalid ? c.destructive : c.primary;

          final shadows = shadFocusRingShadows(
            theme,
            focused: !effectiveDisabled && state.focused,
            invalid: effectiveInvalid,
            baseShadows: theme.shadows.xs,
          );

          final indicator = AnimatedContainer(
            duration: animDuration,
            width: widget.size,
            height: widget.size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 1.0),
              boxShadow: shadows,
            ),
            child: AnimatedScale(
              duration: animDuration,
              scale: isSelected ? 1.0 : 0.0,
              curve: Curves.easeOut,
              child: Container(
                width: widget.size * 0.5,
                height: widget.size * 0.5,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );

          final Widget? labelWidget = widget.child ??
              (widget.label != null ? Text(widget.label!) : null);

          Widget content = indicator;
          if (labelWidget != null) {
            content = Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: widget.gap,
              children: [
                indicator,
                DefaultTextStyle.merge(
                  style: theme.typography.resolve(
                    theme.typography.label,
                    color: c.foreground,
                  ),
                  child: labelWidget,
                ),
              ],
            );
          }

          if (state.disabled) {
            content = Opacity(opacity: 0.5, child: content);
          }

          return content;
        },
      ),
    );

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      enabled: !effectiveDisabled,
      child: interactive,
    );
  }
}
