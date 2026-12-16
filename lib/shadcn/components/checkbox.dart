import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';

/// A control that allows the user to toggle between checked, unchecked, and
/// optional indeterminate states, matching the shadcn/ui `Checkbox` component.
///
/// Supports controlled ([checked] + [onChanged]) and uncontrolled
/// ([defaultChecked]) usage, [tristate] cycling (`false` -> `true` -> `null` ->
/// `false`), explicit [indeterminate] display, [disabled] and [invalid] states,
/// Space/Enter keyboard toggling, focus ring, and semantics.
class ShadCheckbox extends StatefulWidget {
  const ShadCheckbox({
    super.key,
    this.checked,
    this.defaultChecked = false,
    this.tristate = false,
    this.indeterminate = false,
    this.onChanged,
    this.disabled = false,
    this.invalid = false,
    this.size = 16.0,
    this.borderRadius,
    this.activeColor,
    this.checkColor,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : assert(size > 0, 'size must be greater than zero');

  /// Controlled checked value (`true`, `false`, or `null` for indeterminate
  /// when [tristate] is `true`). Leave `null` (with [tristate] `false` or
  /// without external state) for uncontrolled usage.
  final bool? checked;

  /// Initial checked state when uncontrolled.
  final bool defaultChecked;

  /// When `true`, tapping or pressing Space/Enter cycles through
  /// `false` -> `true` -> `null` (indeterminate) -> `false`.
  final bool tristate;

  /// Explicitly displays the indeterminate (minus icon) state.
  final bool indeterminate;

  /// Called when the user toggles the checkbox.
  final ValueChanged<bool?>? onChanged;

  /// Prevents interaction and renders the checkbox at reduced opacity.
  final bool disabled;

  /// Displays destructive validation border and ring styling (`aria-invalid`).
  final bool invalid;

  /// Width and height of the checkbox box in logical pixels (defaults to 16).
  final double size;

  /// Corner radius override (defaults to `theme.radii.borderRadiusXs`, 4px).
  final BorderRadiusGeometry? borderRadius;

  /// Optional fill/border color when checked or indeterminate.
  final Color? activeColor;

  /// Optional icon color for the check / minus indicator.
  final Color? checkColor;

  /// Optional focus node for keyboard navigation and programmatic focus.
  final FocusNode? focusNode;

  /// Whether this checkbox requests focus when mounted.
  final bool autofocus;

  /// Accessible label announced by screen readers.
  final String? semanticLabel;

  @override
  State<ShadCheckbox> createState() => _ShadCheckboxState();
}

class _ShadCheckboxState extends State<ShadCheckbox> {
  late bool? _internalValue;
  bool _wasControlled = false;

  bool get _isControlled {
    if (widget.checked != null) return true;
    if (widget.tristate && _wasControlled) return true;
    return false;
  }

  bool? get _effectiveValue {
    if (widget.indeterminate) return null;
    return _isControlled ? widget.checked : _internalValue;
  }

  @override
  void initState() {
    super.initState();
    _wasControlled = widget.checked != null;
    _internalValue = widget.indeterminate ? null : widget.defaultChecked;
  }

  @override
  void didUpdateWidget(ShadCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.checked != null) {
      _wasControlled = true;
    } else if (!widget.tristate) {
      _wasControlled = false;
    }
    if (oldWidget.indeterminate != widget.indeterminate && !_isControlled) {
      _internalValue = widget.indeterminate ? null : widget.defaultChecked;
    }
  }

  void _handleToggle() {
    if (widget.disabled) return;

    final current = _effectiveValue;
    final bool? nextValue;
    if (widget.tristate) {
      nextValue = switch (current) {
        false => true,
        true => null,
        null => false,
      };
    } else {
      nextValue = current != true;
    }

    if (!_isControlled) {
      setState(() => _internalValue = nextValue);
    }
    widget.onChanged?.call(nextValue);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;

    final value = _effectiveValue;
    final isIndeterminate = value == null;
    final isChecked = value == true;
    final isFilled = isChecked || isIndeterminate;

    final effectiveRadius = widget.borderRadius ?? theme.radii.borderRadiusXs;
    final fillColor = widget.activeColor ?? c.primary;
    final iconColor = widget.checkColor ?? c.primaryForeground;

    final Widget control = ShadInteractive(
      enabled: !widget.disabled,
      onTap: _handleToggle,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      cursor: widget.disabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      semanticLabel: widget.semanticLabel,
      semanticChecked: isIndeterminate ? null : isChecked,
      activateOnSpace: true,
      activateOnEnter: true,
      builder: (context, state) {
        final Color bgColor;
        final Color borderColor;

        if (isFilled) {
          bgColor = fillColor;
          borderColor = widget.invalid ? c.destructive : fillColor;
        } else {
          bgColor = isDark
              ? c.input.withValues(alpha: 0.3)
              : const Color(0x00000000);
          borderColor = widget.invalid
              ? c.destructive
              : (state.focused ? c.ring : c.input);
        }

        final shadows = shadFocusRingShadows(
          theme,
          focused: !widget.disabled && state.focused,
          invalid: widget.invalid,
          baseShadows: theme.shadows.xs,
        );

        Widget box = AnimatedContainer(
          duration: theme.animationDuration,
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: effectiveRadius,
            border: Border.all(color: borderColor, width: 1.0),
            boxShadow: shadows,
          ),
          alignment: Alignment.center,
          child: isIndeterminate
              ? ShadIcon(
                  ShadIconData.minus,
                  size: widget.size * 0.75,
                  color: iconColor,
                  strokeWidth: 2.5,
                )
              : isChecked
                  ? ShadIcon(
                      ShadIconData.check,
                      size: widget.size * 0.75,
                      color: iconColor,
                      strokeWidth: 2.5,
                    )
                  : const SizedBox.shrink(),
        );

        if (state.disabled) {
          box = Opacity(opacity: 0.5, child: box);
        }

        return box;
      },
    );

    if (isIndeterminate) {
      return Semantics(
        mixed: true,
        child: control,
      );
    }

    return control;
  }
}
