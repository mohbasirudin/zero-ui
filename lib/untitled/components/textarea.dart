import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/uui_theme.dart';
import '../utils/uui_text_field.dart';
import 'inputs.dart';

/// Textarea sizes.
enum UuiTextareaSize { sm, md }

/// Untitled UI `TextArea`: a multi-line text field with optional label,
/// hint, and help tooltip.
class UuiTextarea extends StatelessWidget {
  const UuiTextarea({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.placeholder,
    this.label,
    this.hint,
    this.tooltip,
    this.size = UuiTextareaSize.md,
    this.rows = 4,
    this.maxRows,
    this.isInvalid = false,
    this.isDisabled = false,
    this.isRequired = false,
    this.hideRequiredIndicator = false,
    this.readOnly = false,
    this.autofocus = false,
    this.inputFormatters,
    this.onChanged,
    this.semanticLabel,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final String? placeholder;
  final String? label;
  final String? hint;
  final String? tooltip;
  final UuiTextareaSize size;

  /// Minimum visible lines.
  final int rows;

  /// Maximum lines before scrolling; `null` grows without limit.
  final int? maxRows;
  final bool isInvalid;
  final bool isDisabled;
  final bool isRequired;
  final bool hideRequiredIndicator;
  final bool readOnly;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final sm = size == UuiTextareaSize.sm;
    final style = (sm ? theme.typography.sm : theme.typography.md).copyWith(
      color: c.textPrimary,
    );
    final radius = BorderRadius.circular(8);

    final field = UuiTextFieldCore(
      controller: controller,
      focusNode: focusNode,
      initialValue: initialValue,
      placeholder: placeholder,
      style: style,
      placeholderStyle: style.copyWith(color: c.textPlaceholder),
      cursorColor: c.textPrimary,
      selectionColor: c.bgBrandSolid.withValues(alpha: 0.2),
      minLines: rows,
      maxLines: maxRows == null ? null : (maxRows! < rows ? rows : maxRows),
      enabled: !isDisabled,
      readOnly: readOnly,
      autofocus: autofocus,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      semanticLabel: semanticLabel ?? label,
      placeholderAlignment: AlignmentDirectional.topStart,
      builder: (context, focused, editable) {
        final ring = isInvalid
            ? (focused ? c.borderError : c.borderErrorSubtle)
            : (focused ? c.borderBrand : c.borderPrimary);
        Widget box = Container(
          padding: sm
              ? const EdgeInsets.all(12)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: c.bgPrimary,
            borderRadius: radius,
            boxShadow: UuiShadows.xs,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: ring, width: focused ? 2 : 1),
          ),
          child: editable,
        );
        box = Stack(
          children: [
            box,
            Positioned(
              right: 4,
              bottom: 4,
              child: IgnorePointer(
                child: CustomPaint(
                  size: const Size.square(10),
                  painter: _ResizeHandlePainter(
                    theme.isDark
                        ? const Color(0xFF373A41)
                        : const Color(0xFFD5D7DA),
                  ),
                ),
              ),
            ),
          ],
        );
        if (isDisabled) box = Opacity(opacity: 0.5, child: box);
        return box;
      },
    );

    return uuiBoundedWidth(
      UuiFormField(
        label: label,
        hint: hint,
        tooltip: tooltip,
        isRequired: isRequired && !hideRequiredIndicator,
        isInvalid: isInvalid,
        smallHint: sm,
        child: field,
      ),
    );
  }
}

/// The two diagonal strokes of the native resize grip.
class _ResizeHandlePainter extends CustomPainter {
  _ResizeHandlePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    // `M10 2L2 10` and `M11 7L7 11` in an 18×18 box, shifted to the corner.
    canvas.drawLine(const Offset(9, 1), const Offset(1, 9), paint);
    canvas.drawLine(const Offset(10, 6), const Offset(6, 10), paint);
  }

  @override
  bool shouldRepaint(_ResizeHandlePainter old) => old.color != color;
}
