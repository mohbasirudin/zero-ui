import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../theme/uui_theme.dart';
import '../utils/uui_control_label.dart';
import '../utils/uui_decorations.dart';

/// Toggle sizes.
enum UuiToggleSize { sm, md }

/// The visual track and knob of an Untitled UI toggle, without interaction.
class UuiToggleBase extends StatelessWidget {
  const UuiToggleBase({
    super.key,
    this.size = UuiToggleSize.sm,
    this.slim = false,
    this.isSelected = false,
    this.isHovered = false,
    this.isDisabled = false,
    this.isFocusVisible = false,
  });

  final UuiToggleSize size;

  /// Compact variant: an unpadded track with a bordered knob.
  final bool slim;
  final bool isSelected;
  final bool isHovered;
  final bool isDisabled;
  final bool isFocusVisible;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final md = size == UuiToggleSize.md;
    final knob = md ? 20.0 : 16.0;
    final (double w, double h, double pad) = slim
        ? (md ? 40.0 : 32.0, knob, 0.0)
        : (md ? 44.0 : 36.0, md ? 24.0 : 20.0, 2.0);
    final track = isSelected
        ? (isHovered ? c.bgBrandSolidHover : c.bgBrandSolid)
        : c.bgTertiary;
    final ring = slim
        ? (isSelected ? const Color(0x00000000) : c.borderSecondary)
        : c.borderSecondary;
    final radius = BorderRadius.circular(999);
    const duration = Duration(milliseconds: 150);

    Widget toggle = AnimatedContainer(
      duration: duration,
      width: w,
      height: h,
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(color: track, borderRadius: radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: ring, width: slim ? 1 : 0.5),
      ),
      child: AnimatedAlign(
        duration: duration,
        curve: Curves.easeInOut,
        alignment: isSelected ? Alignment.centerRight : Alignment.centerLeft,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: knob,
          height: knob,
          decoration: BoxDecoration(
            color: c.fgWhite,
            shape: BoxShape.circle,
            boxShadow: slim ? UuiShadows.xs : UuiShadows.sm,
            border: slim
                ? Border.all(
                    color: isSelected
                        ? (isHovered
                              ? c.toggleSlimBorderPressedHover
                              : c.toggleSlimBorderPressed)
                        : c.toggleBorder,
                  )
                : null,
          ),
        ),
      ),
    );
    toggle = UuiFocusOutline(
      visible: isFocusVisible,
      borderRadius: radius,
      color: c.focusRing,
      child: toggle,
    );
    return isDisabled ? Opacity(opacity: 0.5, child: toggle) : toggle;
  }
}

/// Untitled UI `Toggle` (switch) with optional label and hint.
class UuiToggle extends StatelessWidget {
  const UuiToggle({
    super.key,
    required this.value,
    this.onChanged,
    this.size = UuiToggleSize.sm,
    this.slim = false,
    this.label,
    this.hint,
    this.isDisabled = false,
    this.focusNode,
    this.autofocus = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final UuiToggleSize size;
  final bool slim;
  final Widget? label;
  final Widget? hint;
  final bool isDisabled;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final enabled = !isDisabled && onChanged != null;
    return Semantics(
      toggled: value,
      child: ShadInteractive(
        enabled: enabled,
        onTap: () => onChanged?.call(!value),
        focusNode: focusNode,
        autofocus: autofocus,
        cursor: isDisabled ? SystemMouseCursors.forbidden : null,
        activateOnEnter: false,
        builder: (context, state) => UuiControlLabel(
          large: size == UuiToggleSize.md,
          label: label,
          hint: hint,
          controlTopPadding: slim ? 2 : 0,
          control: UuiToggleBase(
            size: size,
            slim: slim,
            isSelected: value,
            isHovered: state.hovered,
            isDisabled: isDisabled,
            isFocusVisible: uuiFocusVisible(state.focused),
          ),
        ),
      ),
    );
  }
}
