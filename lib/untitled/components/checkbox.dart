import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../theme/uui_theme.dart';
import '../utils/uui_control_label.dart';
import '../utils/uui_decorations.dart';

/// Checkbox sizes (`sm` = 16px box, `md` = 20px box).
enum UuiCheckboxSize { sm, md }

/// The visual box of an Untitled UI checkbox, without interaction. Used by
/// [UuiCheckbox], tags, tables, and selects.
class UuiCheckboxBase extends StatelessWidget {
  const UuiCheckboxBase({
    super.key,
    this.isSelected = false,
    this.isIndeterminate = false,
    this.isDisabled = false,
    this.isFocusVisible = false,
    this.boxSize = 16,
    this.borderRadius = 4,
    this.iconSize = 12,
  });

  /// Box for [UuiCheckboxSize].
  const UuiCheckboxBase.sized(
    UuiCheckboxSize size, {
    super.key,
    this.isSelected = false,
    this.isIndeterminate = false,
    this.isDisabled = false,
    this.isFocusVisible = false,
  }) : boxSize = size == UuiCheckboxSize.md ? 20 : 16,
       borderRadius = size == UuiCheckboxSize.md ? 6 : 4,
       iconSize = size == UuiCheckboxSize.md ? 14 : 12;

  final bool isSelected;

  /// Shows a dash instead of the tick.
  final bool isIndeterminate;
  final bool isDisabled;
  final bool isFocusVisible;
  final double boxSize;
  final double borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final on = isSelected || isIndeterminate;
    final radius = BorderRadius.circular(borderRadius);
    Widget box = AnimatedContainer(
      duration: theme.animationDuration,
      width: boxSize,
      height: boxSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: on
            ? c.bgBrandSolid
            : isDisabled
            ? c.bgTertiary
            : c.bgPrimary,
        borderRadius: radius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: on ? c.bgBrandSolid : c.borderPrimary),
      ),
      child: AnimatedOpacity(
        duration: theme.animationDuration,
        opacity: on ? 1 : 0,
        child: CustomPaint(
          size: Size.square(iconSize),
          painter: _MarkPainter(c.fgWhite, dash: isIndeterminate),
        ),
      ),
    );
    box = UuiFocusOutline(
      visible: isFocusVisible,
      borderRadius: radius,
      color: c.focusRing,
      child: box,
    );
    return isDisabled ? Opacity(opacity: 0.5, child: box) : box;
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.color, {required this.dash});

  final Color color;
  final bool dash;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 14;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (dash) {
      canvas.drawLine(
        Offset(2.917 * s, 7 * s),
        Offset(11.083 * s, 7 * s),
        paint,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(11.667 * s, 3.5 * s)
          ..lineTo(5.25 * s, 9.917 * s)
          ..lineTo(2.333 * s, 7 * s),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.color != color || old.dash != dash;
}

/// Untitled UI `Checkbox` with optional label and hint text.
///
/// [value] `null` renders the indeterminate (mixed) state.
class UuiCheckbox extends StatelessWidget {
  const UuiCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.size = UuiCheckboxSize.sm,
    this.label,
    this.hint,
    this.isDisabled = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// `true`, `false`, or `null` (indeterminate).
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final UuiCheckboxSize size;
  final Widget? label;
  final Widget? hint;
  final bool isDisabled;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final md = size == UuiCheckboxSize.md;
    final enabled = !isDisabled && onChanged != null;
    return ShadInteractive(
      enabled: enabled,
      onTap: () => onChanged?.call(!(value ?? false)),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticChecked: value ?? false,
      cursor: isDisabled ? SystemMouseCursors.forbidden : null,
      activateOnEnter: false,
      builder: (context, state) {
        final box = UuiCheckboxBase.sized(
          size,
          isSelected: value ?? false,
          isIndeterminate: value == null,
          isDisabled: isDisabled,
          isFocusVisible: uuiFocusVisible(state.focused),
        );
        return UuiControlLabel(
          control: box,
          label: label,
          hint: hint,
          large: md,
        );
      },
    );
  }
}
