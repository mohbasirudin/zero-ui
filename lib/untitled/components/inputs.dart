import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_text_field.dart';
import 'tooltip.dart';

/// Input sizes: `sm` (36px), `md` (40px), `lg` (44px).
enum UuiInputSize { sm, md, lg }

/// Untitled UI form `Label` with optional required asterisk and help
/// tooltip.
class UuiLabel extends StatelessWidget {
  const UuiLabel(
    this.text, {
    super.key,
    this.isRequired = false,
    this.isInvalid = false,
    this.tooltip,
    this.tooltipDescription,
  });

  final String text;
  final bool isRequired;

  /// Tints the asterisk with the error color.
  final bool isInvalid;
  final String? tooltip;
  final String? tooltipDescription;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Flexible(
          child: Text(
            text,
            style: theme.typography.sm.medium.withColor(c.textSecondary),
          ),
        ),
        if (isRequired)
          Text(
            '*',
            style: theme.typography.sm.medium.withColor(
              isInvalid ? c.textErrorPrimary : c.textBrandTertiary,
            ),
          ),
        if (tooltip != null)
          UuiHelpIcon(tooltip: tooltip!, description: tooltipDescription),
      ],
    );
  }
}

/// A 16px help icon that shows a [UuiTooltip] on hover or focus.
class UuiHelpIcon extends StatelessWidget {
  const UuiHelpIcon({
    super.key,
    required this.tooltip,
    this.description,
    this.strokeWidth = 2,
  });

  final String tooltip;
  final String? description;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return UuiTooltip(
      title: tooltip,
      description: description,
      child: ShadInteractive(
        onTap: () {},
        semanticLabel: tooltip,
        builder: (context, state) => UuiIcon(
          UuiIcons.helpCircle,
          size: 16,
          strokeWidth: strokeWidth,
          color: state.hovered || state.focused
              ? c.fgQuaternaryHover
              : c.fgQuaternary,
        ),
      ),
    );
  }
}

/// Untitled UI `HintText`: helper or error text under a field.
class UuiHintText extends StatelessWidget {
  const UuiHintText(
    this.text, {
    super.key,
    this.isInvalid = false,
    this.small = false,
  });

  final String text;
  final bool isInvalid;

  /// `text-xs` instead of `text-sm`.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    return Text(
      text,
      style: (small ? theme.typography.xs : theme.typography.sm).withColor(
        isInvalid ? c.textErrorPrimary : c.textTertiary,
      ),
    );
  }
}

/// Stacks an optional [UuiLabel], a field, and an optional [UuiHintText]
/// with Untitled UI's 6px gap.
class UuiFormField extends StatelessWidget {
  const UuiFormField({
    super.key,
    required this.child,
    this.label,
    this.hint,
    this.isRequired = false,
    this.isInvalid = false,
    this.tooltip,
    this.tooltipDescription,
    this.smallHint = false,
  });

  final Widget child;
  final String? label;
  final String? hint;
  final bool isRequired;
  final bool isInvalid;

  /// Help tooltip shown next to the label.
  final String? tooltip;
  final String? tooltipDescription;
  final bool smallHint;

  @override
  Widget build(BuildContext context) {
    if (label == null && hint == null) return child;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (label != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: UuiLabel(
              label!,
              isRequired: isRequired,
              isInvalid: isInvalid,
              tooltip: tooltip,
              tooltipDescription: tooltipDescription,
            ),
          ),
        child,
        if (hint != null)
          UuiHintText(hint!, isInvalid: isInvalid, small: smallHint),
      ],
    );
  }
}

/// Untitled UI `Input`: a single-line text field with optional label, hint,
/// leading icon, help tooltip, keyboard shortcut chip, and password
/// visibility toggle.
///
/// ```dart
/// UuiInput(
///   label: 'Email',
///   placeholder: 'olivia@untitledui.com',
///   icon: const UuiIcon(UuiIcons.mail01),
///   hint: 'This is a hint text to help user.',
/// )
/// ```
class UuiInput extends StatefulWidget {
  const UuiInput({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.placeholder,
    this.label,
    this.hint,
    this.size = UuiInputSize.md,
    this.icon,
    this.leading,
    this.trailing,
    this.tooltip,
    this.shortcut,
    this.isPassword = false,
    this.isInvalid = false,
    this.isDisabled = false,
    this.isRequired = false,
    this.hideRequiredIndicator = false,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.semanticLabel,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final String? placeholder;
  final String? label;
  final String? hint;
  final UuiInputSize size;

  /// Leading icon inside the field (16px for `sm`, 20px otherwise).
  final Widget? icon;

  /// Custom leading content (for example a payment icon or a prefix), placed
  /// after [icon].
  final Widget? leading;

  /// Custom trailing content, placed before the tooltip or shortcut.
  final Widget? trailing;

  /// Help tooltip shown as a trailing icon.
  final String? tooltip;

  /// Keyboard shortcut chip such as `⌘K`.
  final String? shortcut;

  /// Obscures the text and shows an eye toggle.
  final bool isPassword;
  final bool isInvalid;
  final bool isDisabled;
  final bool isRequired;
  final bool hideRequiredIndicator;
  final bool readOnly;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? semanticLabel;

  @override
  State<UuiInput> createState() => _UuiInputState();
}

class _UuiInputState extends State<UuiInput> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final size = widget.size;
    final sm = size == UuiInputSize.sm;
    final lg = size == UuiInputSize.lg;
    final textStyle = (sm ? t.sm : t.md).withColor(c.textPrimary);
    final px = lg ? 14.0 : 12.0;
    final py = lg ? 10.0 : 8.0;
    final radius = BorderRadius.circular(8);

    Widget? trailingIcon;
    if (widget.isPassword) {
      trailingIcon = ShadInteractive(
        onTap: () => setState(() => _visible = !_visible),
        semanticButton: true,
        semanticLabel: 'Toggle password visibility',
        builder: (context, state) => UuiIcon(
          _visible ? UuiIcons.eyeOff : UuiIcons.eye,
          size: 16,
          strokeWidth: 2.25,
          color: state.hovered || state.focused
              ? c.fgQuaternaryHover
              : c.fgQuaternary,
        ),
      );
    } else if (widget.isInvalid) {
      trailingIcon = UuiIcon(
        UuiIcons.infoCircle,
        size: 16,
        strokeWidth: 2.25,
        color: c.fgErrorSecondary,
      );
    } else if (widget.tooltip != null) {
      trailingIcon = UuiHelpIcon(tooltip: widget.tooltip!, strokeWidth: 2.25);
    }

    final field = UuiTextFieldCore(
      controller: widget.controller,
      focusNode: widget.focusNode,
      initialValue: widget.initialValue,
      placeholder: widget.placeholder,
      style: textStyle,
      placeholderStyle: textStyle.copyWith(color: c.textPlaceholder),
      cursorColor: c.textPrimary,
      selectionColor: c.bgBrandSolid.withValues(alpha: 0.2),
      obscureText: widget.isPassword && !_visible,
      enabled: !widget.isDisabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      semanticLabel: widget.semanticLabel ?? widget.label,
      builder: (context, focused, editable) {
        final ring = widget.isInvalid
            ? (focused ? c.borderError : c.borderErrorSubtle)
            : (focused ? c.borderBrand : c.borderPrimary);
        Widget box = Container(
          padding: EdgeInsets.symmetric(horizontal: px, vertical: py),
          decoration: BoxDecoration(
            color: c.bgPrimary,
            borderRadius: radius,
            boxShadow: UuiShadows.xs,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: ring, width: focused ? 2 : 1),
          ),
          child: IconTheme.merge(
            data: IconThemeData(size: sm ? 16 : 20, color: c.fgQuaternary),
            child: Row(
              spacing: 8,
              children: [
                if (widget.icon != null)
                  sm ? _thin(widget.icon!) : widget.icon!,
                ?widget.leading,
                Expanded(child: editable),
                ?widget.trailing,
                ?trailingIcon,
                if (widget.shortcut != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: c.borderSecondary),
                    ),
                    child: Text(
                      widget.shortcut!,
                      style: t.xs.medium.withColor(c.textQuaternary),
                    ),
                  ),
              ],
            ),
          ),
        );
        if (widget.isDisabled) box = Opacity(opacity: 0.5, child: box);
        return box;
      },
    );

    return uuiBoundedWidth(
      UuiFormField(
        label: widget.label,
        hint: widget.hint,
        isRequired: widget.isRequired && !widget.hideRequiredIndicator,
        isInvalid: widget.isInvalid,
        smallHint: sm,
        child: field,
      ),
    );
  }

  /// `size-4 stroke-[2.25px]` for small inputs.
  Widget _thin(Widget icon) => icon is UuiIcon
      ? UuiIcon(
          icon.icon,
          size: icon.size,
          color: icon.color,
          strokeWidth: 2.25,
          semanticLabel: icon.semanticLabel,
        )
      : icon;
}

/// Gives text fields a 320px default width when placed in a horizontally
/// unbounded parent such as a [Row], instead of throwing a layout error.
Widget uuiBoundedWidth(Widget child, {double fallback = 320}) => LayoutBuilder(
  builder: (context, constraints) => constraints.hasBoundedWidth
      ? child
      : SizedBox(width: fallback, child: child),
);
