import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import 'inputs.dart';

/// Verification code slot sizes, from 36px (`xxxs`) to 96px (`lg`).
enum UuiVerificationCodeSize { xxxs, xxs, xs, sm, md, lg }

/// Untitled UI `PinInput`: a row of single-character slots for one-time
/// verification codes.
///
/// Typing, pasting, and backspace are handled by one hidden text field, so
/// the platform keyboard, autofill (`oneTimeCode`), and paste all work.
class UuiVerificationCodeInput extends StatefulWidget {
  const UuiVerificationCodeInput({
    super.key,
    this.length = 4,
    this.size = UuiVerificationCodeSize.md,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.label,
    this.hint,
    this.separatorAfter = const {},
    this.isInvalid = false,
    this.isDisabled = false,
    this.digitsOnly = true,
    this.autofocus = false,
  });

  /// Number of slots.
  final int length;
  final UuiVerificationCodeSize size;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  /// Called when all slots are filled.
  final ValueChanged<String>? onCompleted;
  final String? label;
  final String? hint;

  /// Zero-based slot indexes followed by a "-" separator.
  final Set<int> separatorAfter;
  final bool isInvalid;
  final bool isDisabled;
  final bool digitsOnly;
  final bool autofocus;

  @override
  State<UuiVerificationCodeInput> createState() =>
      _UuiVerificationCodeInputState();
}

class _UuiVerificationCodeInputState extends State<UuiVerificationCodeInput>
    with SingleTickerProviderStateMixin {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
    _focus.addListener(_changed);
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _focus.removeListener(_changed);
    _ownController?.dispose();
    _ownFocus?.dispose();
    _blink.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_focus.hasFocus && !reduce) {
      if (!_blink.isAnimating) _blink.repeat();
    } else {
      _blink.stop();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final (
      double dim,
      double gap,
      double radius,
      TextStyle text,
      bool compact,
    ) = switch (widget.size) {
      UuiVerificationCodeSize.xxxs => (36, 6, 8, t.sm, true),
      UuiVerificationCodeSize.xxs => (40, 8, 8, t.md, true),
      UuiVerificationCodeSize.xs => (44, 8, 8, t.md, true),
      UuiVerificationCodeSize.sm => (64, 8, 12, t.displayLg, false),
      UuiVerificationCodeSize.md => (80, 12, 12, t.displayLg, false),
      UuiVerificationCodeSize.lg => (96, 12, 12, t.displayXl, false),
    };
    final value = _controller.text;
    final focused = _focus.hasFocus;

    Widget slot(int i) {
      final char = i < value.length ? value[i] : null;
      final active =
          focused &&
          (i == value.length ||
              (value.length == widget.length && i == widget.length - 1));
      final r = BorderRadius.circular(radius);
      Color ring = c.borderPrimary;
      double ringWidth = 1;
      if (char != null || active) {
        ring = c.borderBrand;
        ringWidth = 2;
      }
      if (widget.isInvalid) {
        ring = c.borderErrorSubtle;
        ringWidth = char != null || active ? 2 : 1;
      }
      final Color fg = widget.isInvalid
          ? c.textErrorPrimary
          : char != null
          ? c.textBrandTertiaryAlt
          : c.textPlaceholder.withValues(
              alpha: c.textPlaceholder.a * (compact ? 0.5 : 0.4),
            );
      Widget content;
      if (char != null) {
        content = Text(char, style: text.medium.withColor(fg));
      } else if (active) {
        content = FadeTransition(
          opacity: _blink.drive(
            TweenSequence([
              TweenSequenceItem(tween: ConstantTween(1.0), weight: 1),
              TweenSequenceItem(tween: ConstantTween(0.0), weight: 1),
            ]),
          ),
          child: Container(
            width: 2,
            height: (text.fontSize ?? 16),
            color: c.fgBrandPrimary,
          ),
        );
      } else {
        content = Text('0', style: text.medium.withColor(fg));
      }
      Widget box = Container(
        width: dim,
        height: dim,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.bgPrimary,
          borderRadius: r,
          boxShadow: UuiShadows.xs,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: r,
          border: Border.all(color: ring, width: ringWidth),
        ),
        child: FittedBox(fit: BoxFit.scaleDown, child: content),
      );
      box = UuiFocusOutline(
        visible: active && !widget.isInvalid,
        borderRadius: r,
        color: c.borderBrand,
        child: box,
      );
      return Semantics(
        label: 'Enter digit ${i + 1} of ${widget.length}',
        child: box,
      );
    }

    final slots = <Widget>[];
    for (var i = 0; i < widget.length; i++) {
      slots.add(slot(i));
      if (widget.separatorAfter.contains(i) && i < widget.length - 1) {
        slots.add(
          Text('-', style: t.displayXl.medium.withColor(c.utility.neutral300)),
        );
      }
    }

    // The hidden field sits under the slots and receives all typing.
    final hidden = EditableText(
      controller: _controller,
      focusNode: _focus,
      readOnly: widget.isDisabled,
      autofocus: widget.autofocus,
      style: const TextStyle(color: Color(0x00000000), fontSize: 1),
      cursorColor: const Color(0x00000000),
      backgroundCursorColor: const Color(0x00000000),
      showCursor: false,
      enableInteractiveSelection: false,
      keyboardType: widget.digitsOnly
          ? TextInputType.number
          : TextInputType.text,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [
        if (widget.digitsOnly) FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(widget.length),
      ],
      onChanged: (v) {
        widget.onChanged?.call(v);
        if (v.length == widget.length) widget.onCompleted?.call(v);
      },
    );

    Widget row = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(mainAxisSize: MainAxisSize.min, spacing: gap, children: slots),
    );
    row = Stack(
      children: [
        Positioned.fill(child: ExcludeSemantics(child: hidden)),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.isDisabled ? null : () => _focus.requestFocus(),
          child: MouseRegion(
            cursor: widget.isDisabled
                ? SystemMouseCursors.forbidden
                : SystemMouseCursors.text,
            child: row,
          ),
        ),
      ],
    );
    if (widget.isDisabled) row = Opacity(opacity: 0.5, child: row);
    row = Semantics(
      textField: true,
      label: widget.label ?? 'Enter your pin',
      value: value,
      child: row,
    );

    return UuiFormField(
      label: widget.label,
      hint: widget.hint,
      isInvalid: widget.isInvalid,
      smallHint: widget.size == UuiVerificationCodeSize.xxxs,
      child: row,
    );
  }
}
