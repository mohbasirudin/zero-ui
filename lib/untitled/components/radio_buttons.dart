import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../theme/uui_theme.dart';
import '../utils/uui_control_label.dart';
import '../utils/uui_decorations.dart';

/// Radio button sizes (`sm` = 16px, `md` = 20px).
enum UuiRadioSize { sm, md }

/// The visual circle of an Untitled UI radio button, without interaction.
class UuiRadioButtonBase extends StatelessWidget {
  const UuiRadioButtonBase({
    super.key,
    this.size = UuiRadioSize.sm,
    this.isSelected = false,
    this.isDisabled = false,
    this.isFocusVisible = false,
  });

  final UuiRadioSize size;
  final bool isSelected;
  final bool isDisabled;
  final bool isFocusVisible;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final md = size == UuiRadioSize.md;
    final dim = md ? 20.0 : 16.0;
    Widget circle = AnimatedContainer(
      duration: theme.animationDuration,
      width: dim,
      height: dim,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected
            ? c.bgBrandSolid
            : isDisabled
            ? c.bgTertiary
            : c.bgPrimary,
      ),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? c.bgBrandSolid : c.borderPrimary,
        ),
      ),
      child: AnimatedOpacity(
        duration: theme.animationDuration,
        opacity: isSelected ? 1 : 0,
        child: Container(
          width: md ? 8 : 6,
          height: md ? 8 : 6,
          decoration: BoxDecoration(color: c.fgWhite, shape: BoxShape.circle),
        ),
      ),
    );
    circle = UuiFocusOutline(
      visible: isFocusVisible,
      borderRadius: BorderRadius.circular(999),
      color: c.focusRing,
      child: circle,
    );
    return isDisabled ? Opacity(opacity: 0.5, child: circle) : circle;
  }
}

/// Untitled UI `RadioButton` with optional label and hint.
class UuiRadioButton<T> extends StatelessWidget {
  const UuiRadioButton({
    super.key,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.size = UuiRadioSize.sm,
    this.label,
    this.hint,
    this.isDisabled = false,
    this.focusNode,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final UuiRadioSize size;
  final Widget? label;
  final Widget? hint;
  final bool isDisabled;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    final enabled = !isDisabled && onChanged != null;
    return ShadInteractive(
      enabled: enabled,
      onTap: () => onChanged?.call(value),
      focusNode: focusNode,
      semanticChecked: selected,
      cursor: isDisabled ? SystemMouseCursors.forbidden : null,
      activateOnEnter: false,
      builder: (context, state) => UuiControlLabel(
        large: size == UuiRadioSize.md,
        label: label,
        hint: hint,
        control: UuiRadioButtonBase(
          size: size,
          isSelected: selected,
          isDisabled: isDisabled,
          isFocusVisible: uuiFocusVisible(state.focused),
        ),
      ),
    );
  }
}

/// One option of a [UuiRadioGroup].
@immutable
class UuiRadioItem<T> {
  const UuiRadioItem({
    required this.value,
    this.label,
    this.hint,
    this.isDisabled = false,
  });

  final T value;
  final Widget? label;
  final Widget? hint;
  final bool isDisabled;
}

/// Untitled UI `RadioGroup`: a vertical column of radio buttons with a 16px
/// gap.
class UuiRadioGroup<T> extends StatelessWidget {
  const UuiRadioGroup({
    super.key,
    required this.items,
    required this.value,
    this.onChanged,
    this.size = UuiRadioSize.sm,
    this.isDisabled = false,
    this.spacing = 16,
    this.semanticLabel,
  });

  final List<UuiRadioItem<T>> items;
  final T? value;
  final ValueChanged<T>? onChanged;
  final UuiRadioSize size;
  final bool isDisabled;
  final double spacing;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      child: FocusTraversalGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing,
          children: [
            for (final item in items)
              UuiRadioButton<T>(
                value: item.value,
                groupValue: value,
                onChanged: onChanged,
                size: size,
                label: item.label,
                hint: item.hint,
                isDisabled: isDisabled || item.isDisabled,
              ),
          ],
        ),
      ),
    );
  }
}
