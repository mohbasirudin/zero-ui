import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Current interactive states passed to [ShadInteractive.builder].
@immutable
class ShadInteractiveState {
  const ShadInteractiveState({
    this.hovered = false,
    this.focused = false,
    this.pressed = false,
    this.disabled = false,
  });

  final bool hovered;
  final bool focused;
  final bool pressed;
  final bool disabled;
}

/// Reusable interactive primitive providing hover, press, keyboard focus,
/// Enter/Space activation, cursor management, and semantics for shadcn widgets.
class ShadInteractive extends StatefulWidget {
  const ShadInteractive({
    super.key,
    required this.builder,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTapDown,
    this.onHoverChange,
    this.onFocusChange,
    this.enabled = true,
    this.canRequestFocus = true,
    this.autofocus = false,
    this.focusNode,
    this.cursor,
    this.semanticLabel,
    this.semanticButton = false,
    this.semanticChecked,
    this.semanticSelected,
    this.activateOnSpace = true,
    this.activateOnEnter = true,
  });

  final Widget Function(BuildContext context, ShadInteractiveState state)
      builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final GestureTapDownCallback? onSecondaryTapDown;
  final ValueChanged<bool>? onHoverChange;
  final ValueChanged<bool>? onFocusChange;
  final bool enabled;
  final bool canRequestFocus;
  final bool autofocus;
  final FocusNode? focusNode;
  final MouseCursor? cursor;
  final String? semanticLabel;
  final bool semanticButton;
  final bool? semanticChecked;
  final bool? semanticSelected;
  final bool activateOnSpace;
  final bool activateOnEnter;

  @override
  State<ShadInteractive> createState() => _ShadInteractiveState();
}

class _ShadInteractiveState extends State<ShadInteractive> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _isInteractive => widget.enabled;

  void _handleActivate() {
    if (_isInteractive) {
      widget.onTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveCursor = widget.cursor ??
        (_isInteractive
            ? (widget.onTap != null
                ? SystemMouseCursors.click
                : MouseCursor.defer)
            : SystemMouseCursors.basic);

    final state = ShadInteractiveState(
      hovered: _isInteractive && _hovered,
      focused: _isInteractive && _focused,
      pressed: _isInteractive && _pressed,
      disabled: !widget.enabled,
    );

    Widget child = widget.builder(context, state);

    child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _isInteractive ? widget.onTap : null,
      onLongPress: _isInteractive ? widget.onLongPress : null,
      onSecondaryTapDown: _isInteractive ? widget.onSecondaryTapDown : null,
      onTapDown: _isInteractive ? (_) => setState(() => _pressed = true) : null,
      onTapUp: _isInteractive ? (_) => setState(() => _pressed = false) : null,
      onTapCancel:
          _isInteractive ? () => setState(() => _pressed = false) : null,
      child: child,
    );

    child = Focus(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      canRequestFocus: _isInteractive && widget.canRequestFocus,
      onKeyEvent: (node, event) {
        if (!_isInteractive || widget.onTap == null) {
          return KeyEventResult.ignored;
        }
        if (event is KeyDownEvent) {
          final key = event.logicalKey;
          if ((widget.activateOnEnter &&
                  (key == LogicalKeyboardKey.enter ||
                      key == LogicalKeyboardKey.numpadEnter)) ||
              (widget.activateOnSpace && key == LogicalKeyboardKey.space)) {
            _handleActivate();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      onFocusChange: (focused) {
        if (_focused != focused) {
          setState(() => _focused = focused);
          widget.onFocusChange?.call(focused);
        }
      },
      child: MouseRegion(
        cursor: effectiveCursor,
        onEnter: (_) {
          if (!_hovered) {
            setState(() => _hovered = true);
            widget.onHoverChange?.call(true);
          }
        },
        onExit: (_) {
          if (_hovered) {
            setState(() => _hovered = false);
            widget.onHoverChange?.call(false);
          }
        },
        child: child,
      ),
    );

    return Semantics(
      label: widget.semanticLabel,
      button: widget.semanticButton,
      enabled: widget.enabled,
      checked: widget.semanticChecked,
      selected: widget.semanticSelected,
      child: child,
    );
  }
}

/// Builds a subtle outer focus/validation ring matching shadcn/ui `ring-[3px]`.
List<BoxShadow>? shadFocusRingShadows(
  ShadThemeData theme, {
  required bool focused,
  bool invalid = false,
  List<BoxShadow>? baseShadows,
}) {
  if (!focused && !invalid) return baseShadows;
  final ringColor = invalid
      ? theme.colors.destructive.withValues(alpha: 0.25)
      : theme.colors.ring.withValues(alpha: 0.5);
  return [
    ...?baseShadows,
    BoxShadow(
      color: ringColor,
      spreadRadius: 3.0,
      blurRadius: 0.0,
    ),
  ];
}
