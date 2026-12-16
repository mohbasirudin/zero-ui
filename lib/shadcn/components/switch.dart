import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';

/// Size presets for [ShadSwitch], matching shadcn/ui `Switch`.
enum ShadSwitchSize { sm, defaultSize }

/// A toggle switch control allowing the user to switch between checked and
/// unchecked states, matching the shadcn/ui `Switch` component.
///
/// Supports controlled ([checked] + [onChanged]) and uncontrolled
/// ([defaultChecked]) state, [ShadSwitchSize.sm] and
/// [ShadSwitchSize.defaultSize], [disabled] and [invalid] states, smooth
/// RTL-aware thumb animation, Space/Enter keyboard toggling, focus ring, and
/// toggle semantics.
class ShadSwitch extends StatefulWidget {
  const ShadSwitch({
    super.key,
    this.checked,
    this.defaultChecked = false,
    this.onChanged,
    this.disabled = false,
    this.invalid = false,
    this.size = ShadSwitchSize.defaultSize,
    this.focusNode,
    this.autofocus = false,
    this.activeColor,
    this.inactiveColor,
    this.thumbColor,
    this.semanticLabel,
  });

  /// Controlled checked state. Leave `null` for uncontrolled usage initialized
  /// by [defaultChecked].
  final bool? checked;

  /// Initial checked state when uncontrolled.
  final bool defaultChecked;

  /// Called when the user toggles the switch.
  final ValueChanged<bool>? onChanged;

  /// Prevents interaction and renders the switch at reduced opacity.
  final bool disabled;

  /// Displays destructive border and ring styling (`aria-invalid`).
  final bool invalid;

  /// Size preset (`sm` or `defaultSize`).
  final ShadSwitchSize size;

  /// Optional focus node for keyboard navigation and programmatic focus.
  final FocusNode? focusNode;

  /// Whether this switch requests focus when mounted.
  final bool autofocus;

  /// Optional checked track color override.
  final Color? activeColor;

  /// Optional unchecked track color override.
  final Color? inactiveColor;

  /// Optional thumb color override.
  final Color? thumbColor;

  /// Accessible label announced by screen readers.
  final String? semanticLabel;

  @override
  State<ShadSwitch> createState() => _ShadSwitchState();
}

class _ShadSwitchState extends State<ShadSwitch> {
  late bool _internalChecked;

  bool get _isControlled => widget.checked != null;

  bool get _effectiveChecked =>
      _isControlled ? widget.checked! : _internalChecked;

  @override
  void initState() {
    super.initState();
    _internalChecked = widget.defaultChecked;
  }

  void _handleToggle() {
    if (widget.disabled) return;
    final next = !_effectiveChecked;
    if (!_isControlled) {
      setState(() => _internalChecked = next);
    }
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final isChecked = _effectiveChecked;

    final double trackWidth;
    final double trackHeight;
    final double thumbSize;
    switch (widget.size) {
      case ShadSwitchSize.sm:
        trackWidth = 28.0;
        trackHeight = 16.0;
        thumbSize = 12.0;
      case ShadSwitchSize.defaultSize:
        trackWidth = 36.0;
        trackHeight = 20.0;
        thumbSize = 16.0;
    }

    final trackColor = isChecked
        ? (widget.activeColor ?? c.primary)
        : (widget.inactiveColor ??
              (isDark ? c.input.withValues(alpha: 0.8) : c.input));

    final resolvedThumbColor =
        widget.thumbColor ??
        (isDark
            ? (isChecked ? c.primaryForeground : c.foreground)
            : c.background);

    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final animDuration = disableAnimations
        ? Duration.zero
        : theme.animationDuration;

    return Semantics(
      toggled: isChecked,
      child: ShadInteractive(
        enabled: !widget.disabled,
        onTap: _handleToggle,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        cursor: widget.disabled
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
        semanticLabel: widget.semanticLabel,
        activateOnSpace: true,
        activateOnEnter: true,
        builder: (context, state) {
          final shadows = shadFocusRingShadows(
            theme,
            focused: !widget.disabled && state.focused,
            invalid: widget.invalid,
            baseShadows: theme.shadows.xs,
          );

          final borderColor = widget.invalid
              ? c.destructive
              : const Color(0x00000000);

          final thumb = AnimatedContainer(
            duration: animDuration,
            width: thumbSize,
            height: thumbSize,
            decoration: BoxDecoration(
              color: resolvedThumbColor,
              shape: BoxShape.circle,
              boxShadow: theme.shadows.sm,
            ),
          );

          Widget track = AnimatedContainer(
            duration: animDuration,
            width: trackWidth,
            height: trackHeight,
            padding: const EdgeInsets.all(1.0),
            decoration: BoxDecoration(
              color: trackColor,
              borderRadius: theme.radii.borderRadiusFull,
              border: Border.all(color: borderColor, width: 1.0),
              boxShadow: shadows,
            ),
            child: AnimatedAlign(
              duration: animDuration,
              curve: Curves.easeInOut,
              alignment: isChecked
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: thumb,
            ),
          );

          if (state.disabled) {
            track = Opacity(opacity: 0.5, child: track);
          }

          return track;
        },
      ),
    );
  }
}
