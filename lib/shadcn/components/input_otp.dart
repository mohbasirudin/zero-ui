import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';

/// Matches digits only (`0-9`), matching `REGEXP_ONLY_DIGITS` from `input-otp`.
final RegExp shadOtpOnlyDigits = RegExp(r'^[0-9]+$');

/// Matches ASCII digits and letters (`0-9`, `a-z`, `A-Z`), matching
/// `REGEXP_ONLY_DIGITS_AND_CHARS` from `input-otp`.
final RegExp shadOtpOnlyDigitsAndChars = RegExp(r'^[a-zA-Z0-9]+$');

class _ShadInputOTPScope extends InheritedWidget {
  const _ShadInputOTPScope({
    required this.value,
    required this.maxLength,
    required this.isFocused,
    required this.selection,
    required this.disabled,
    required this.invalid,
    required this.obscureText,
    required this.onSlotTap,
    required super.child,
  });

  final String value;
  final int maxLength;
  final bool isFocused;
  final TextSelection selection;
  final bool disabled;
  final bool invalid;
  final bool obscureText;
  final ValueChanged<int> onSlotTap;

  static _ShadInputOTPScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadInputOTPScope>();
  }

  bool isSlotActive(int index) {
    if (!isFocused || disabled) return false;
    if (selection.isValid && !selection.isCollapsed) {
      return index >= selection.start && index < selection.end;
    }
    final offset = selection.isValid ? selection.baseOffset : value.length;
    final activeIndex = offset.clamp(0, maxLength - 1);
    return index == activeIndex;
  }

  bool hasFakeCaret(int index) {
    if (!isSlotActive(index)) return false;
    if (selection.isValid && !selection.isCollapsed) return false;
    return index >= value.length;
  }

  String? charAt(int index) {
    if (index < 0 || index >= value.length) return null;
    return value[index];
  }

  @override
  bool updateShouldNotify(_ShadInputOTPScope oldWidget) {
    return value != oldWidget.value ||
        maxLength != oldWidget.maxLength ||
        isFocused != oldWidget.isFocused ||
        selection != oldWidget.selection ||
        disabled != oldWidget.disabled ||
        invalid != oldWidget.invalid ||
        obscureText != oldWidget.obscureText;
  }
}

class _ShadInputOTPGroupSlotScope extends InheritedWidget {
  const _ShadInputOTPGroupSlotScope({
    required this.borderRadius,
    this.slotWidth,
    this.slotHeight,
    this.slotTextStyle,
    required super.child,
  });

  final BorderRadius borderRadius;
  final double? slotWidth;
  final double? slotHeight;
  final TextStyle? slotTextStyle;

  static _ShadInputOTPGroupSlotScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadInputOTPGroupSlotScope>();
  }

  @override
  bool updateShouldNotify(_ShadInputOTPGroupSlotScope oldWidget) {
    return borderRadius != oldWidget.borderRadius ||
        slotWidth != oldWidget.slotWidth ||
        slotHeight != oldWidget.slotHeight ||
        slotTextStyle != oldWidget.slotTextStyle;
  }
}

/// Accessible one-time password input with copy-paste, pattern validation,
/// backspace, active slot caret, and RTL-safe LTR digit layout, matching the
/// shadcn/ui `InputOTP` component.
class ShadInputOTP extends StatefulWidget {
  const ShadInputOTP({
    super.key,
    required this.maxLength,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.onComplete,
    this.pattern,
    this.disabled = false,
    this.invalid = false,
    this.autofocus = false,
    this.focusNode,
    this.keyboardType,
    this.textInputAction = TextInputAction.done,
    this.obscureText = false,
    this.textDirection = TextDirection.ltr,
    this.spacing = 8.0,
    this.child,
    this.children,
    this.semanticLabel,
  }) : assert(maxLength > 0, 'maxLength must be greater than zero.'),
       assert(
         child == null || children == null,
         'Provide either child or children, not both.',
       );

  /// Maximum number of characters/slots in the OTP code.
  final int maxLength;

  /// Controlled OTP value. Leave `null` for uncontrolled usage.
  final String? value;

  /// Initial value when uncontrolled.
  final String? defaultValue;

  /// Called whenever the OTP text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the OTP text reaches [maxLength] characters.
  final ValueChanged<String>? onComplete;

  /// Optional character validation pattern (e.g., [shadOtpOnlyDigits] or
  /// [shadOtpOnlyDigitsAndChars]). Characters that do not match are filtered
  /// out during typing and paste.
  final RegExp? pattern;

  /// Disables all interaction and renders slots at reduced opacity.
  final bool disabled;

  /// Displays destructive validation border and ring styling across all slots.
  final bool invalid;

  /// Whether the OTP input requests focus when mounted.
  final bool autofocus;

  /// Optional focus node for keyboard navigation and programmatic focus.
  final FocusNode? focusNode;

  /// Optional soft keyboard type override.
  final TextInputType? keyboardType;

  /// Soft keyboard action button (defaults to [TextInputAction.done]).
  final TextInputAction textInputAction;

  /// Masks entered characters with `•` when `true`.
  final bool obscureText;

  /// Text direction for OTP slot ordering (defaults to [TextDirection.ltr] so
  /// numeric/code entry remains left-to-right even inside RTL layouts).
  final TextDirection textDirection;

  /// Horizontal spacing between [children] (e.g., groups and separators).
  final double spacing;

  /// Custom layout child containing [ShadInputOTPGroup] / [ShadInputOTPSlot].
  final Widget? child;

  /// List of children (typically [ShadInputOTPGroup] and
  /// [ShadInputOTPSeparator]) rendered in a horizontal [Row].
  final List<Widget>? children;

  /// Accessible label for screen readers.
  final String? semanticLabel;

  @override
  State<ShadInputOTP> createState() => _ShadInputOTPState();
}

class _ShadInputOTPState extends State<ShadInputOTP> {
  late TextEditingController _controller;
  FocusNode? _internalFocusNode;
  bool _focused = false;
  late String _internalValue;
  String? _lastCompleted;

  bool get _isControlled => widget.value != null;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  String get _effectiveValue =>
      _sanitize(_isControlled ? widget.value! : _internalValue);

  String _sanitize(String raw) {
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length && buffer.length < widget.maxLength; i++) {
      final ch = raw[i];
      if (widget.pattern == null || widget.pattern!.hasMatch(ch)) {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }

  @override
  void initState() {
    super.initState();
    _internalValue = _sanitize(widget.defaultValue ?? '');
    final initial = _effectiveValue;
    if (initial.length == widget.maxLength) {
      _lastCompleted = initial;
    }
    _controller = TextEditingController(text: initial);
    _controller.selection = TextSelection.collapsed(offset: initial.length);
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _controller.addListener(_handleControllerSelectionOrText);
    _effectiveFocusNode.addListener(_handleFocusChange);
    _focused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(ShadInputOTP oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _handleFocusChange,
      );
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
      _effectiveFocusNode.addListener(_handleFocusChange);
      _focused = _effectiveFocusNode.hasFocus;
    }

    if (widget.disabled && _focused) {
      _effectiveFocusNode.unfocus();
    }

    final target = _effectiveValue;
    if (_controller.text != target) {
      final clampedOffset = _controller.selection.isValid
          ? _controller.selection.baseOffset.clamp(0, target.length)
          : target.length;
      _controller.value = TextEditingValue(
        text: target,
        selection: TextSelection.collapsed(offset: clampedOffset),
      );
    }
    if (target.length < widget.maxLength) {
      _lastCompleted = null;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerSelectionOrText);
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _controller.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleControllerSelectionOrText() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleFocusChange() {
    final hasFocus = _effectiveFocusNode.hasFocus;
    if (hasFocus != _focused && mounted) {
      setState(() {
        _focused = hasFocus;
        if (hasFocus && !_controller.selection.isValid) {
          _controller.selection = TextSelection.collapsed(
            offset: _controller.text.length,
          );
        }
      });
    }
  }

  void _handleEditableChanged(String raw) {
    if (widget.disabled) return;
    final sanitized = _sanitize(raw);
    final previous = _effectiveValue;

    if (!_isControlled) {
      setState(() => _internalValue = sanitized);
    }

    if (sanitized != previous) {
      widget.onChanged?.call(sanitized);
      if (sanitized.length == widget.maxLength) {
        if (_lastCompleted != sanitized) {
          _lastCompleted = sanitized;
          widget.onComplete?.call(sanitized);
        }
      } else {
        _lastCompleted = null;
      }
    }

    if (_isControlled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_isControlled) return;
        final expected = _sanitize(widget.value!);
        if (_controller.text != expected) {
          _controller.value = TextEditingValue(
            text: expected,
            selection: TextSelection.collapsed(offset: expected.length),
          );
        }
      });
    }
  }

  void _handleSlotTap(int index) {
    if (widget.disabled) return;
    if (!_effectiveFocusNode.hasFocus) {
      _effectiveFocusNode.requestFocus();
    }
    final len = _controller.text.length;
    if (index < len) {
      _controller.selection = TextSelection(
        baseOffset: index,
        extentOffset: index + 1,
      );
    } else {
      _controller.selection = TextSelection.collapsed(offset: len);
    }
    setState(() {});
  }

  void _handleContainerTap() {
    if (widget.disabled) return;
    if (!_effectiveFocusNode.hasFocus) {
      _effectiveFocusNode.requestFocus();
    }
    final len = _controller.text.length;
    _controller.selection = TextSelection.collapsed(offset: len);
    setState(() {});
  }

  TextInputType _resolveKeyboardType() {
    if (widget.keyboardType != null) return widget.keyboardType!;
    if (widget.pattern != null &&
        widget.pattern!.hasMatch('0') &&
        !widget.pattern!.hasMatch('a') &&
        !widget.pattern!.hasMatch('A')) {
      return TextInputType.number;
    }
    return TextInputType.text;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final current = _effectiveValue;

    final Widget content;
    if (widget.child != null) {
      content = widget.child!;
    } else if (widget.children != null) {
      // Scales down (never up) when the slots are wider than the screen,
      // e.g. 8-digit codes on 320px phones.
      content = FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: widget.spacing,
          children: widget.children!,
        ),
      );
    } else {
      content = ShadInputOTPGroup(
        children: [
          for (var i = 0; i < widget.maxLength; i++) ShadInputOTPSlot(index: i),
        ],
      );
    }

    final hiddenInput = Positioned(
      left: 0,
      top: 0,
      width: 1,
      height: 1,
      child: IgnorePointer(
        child: Opacity(
          opacity: 0.0,
          child: EditableText(
            controller: _controller,
            focusNode: _effectiveFocusNode,
            readOnly: widget.disabled,
            showCursor: false,
            style: theme.typography.resolve(
              theme.typography.body,
              color: theme.colors.foreground,
            ),
            cursorColor: const Color(0x00000000),
            backgroundCursorColor: const Color(0x00000000),
            keyboardType: _resolveKeyboardType(),
            textInputAction: widget.textInputAction,
            autocorrect: false,
            enableSuggestions: false,
            autofocus: widget.autofocus && !widget.disabled,
            inputFormatters: [
              _ShadOTPInputFormatter(
                maxLength: widget.maxLength,
                pattern: widget.pattern,
              ),
            ],
            onChanged: _handleEditableChanged,
          ),
        ),
      ),
    );

    Widget result = Directionality(
      textDirection: widget.textDirection,
      child: _ShadInputOTPScope(
        value: current,
        maxLength: widget.maxLength,
        isFocused: _focused,
        selection: _controller.selection,
        disabled: widget.disabled,
        invalid: widget.invalid,
        obscureText: widget.obscureText,
        onSlotTap: _handleSlotTap,
        child: TextFieldTapRegion(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: widget.disabled ? null : _handleContainerTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [hiddenInput, content],
            ),
          ),
        ),
      ),
    );

    if (widget.disabled) {
      result = MouseRegion(
        cursor: SystemMouseCursors.forbidden,
        child: ExcludeFocus(
          excluding: true,
          child: IgnorePointer(child: Opacity(opacity: 0.5, child: result)),
        ),
      );
    }

    return Semantics(
      label: widget.semanticLabel,
      value: widget.obscureText ? '•' * current.length : current,
      textField: true,
      enabled: !widget.disabled,
      child: result,
    );
  }
}

class _ShadOTPInputFormatter extends TextInputFormatter {
  const _ShadOTPInputFormatter({
    required this.maxLength,
    required this.pattern,
  });

  final int maxLength;
  final RegExp? pattern;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final buffer = StringBuffer();
    for (
      var i = 0;
      i < newValue.text.length && buffer.length < maxLength;
      i++
    ) {
      final ch = newValue.text[i];
      if (pattern == null || pattern!.hasMatch(ch)) {
        buffer.write(ch);
      }
    }
    final filtered = buffer.toString();
    final base = newValue.selection.baseOffset.clamp(0, filtered.length);
    final extent = newValue.selection.extentOffset.clamp(0, filtered.length);
    return TextEditingValue(
      text: filtered,
      selection: TextSelection(baseOffset: base, extentOffset: extent),
    );
  }
}

/// Groups adjacent [ShadInputOTPSlot] widgets together with merged corners and
/// shared 1px seams, matching shadcn/ui's `InputOTPGroup`.
class ShadInputOTPGroup extends StatelessWidget {
  const ShadInputOTPGroup({
    super.key,
    required this.children,
    this.slotWidth,
    this.slotHeight,
    this.slotTextStyle,
    this.borderRadius,
  });

  /// Slots belonging to this group.
  final List<Widget> children;

  /// Optional uniform width applied to slots in this group.
  final double? slotWidth;

  /// Optional uniform height applied to slots in this group.
  final double? slotHeight;

  /// Optional uniform text style applied to slots in this group.
  final TextStyle? slotTextStyle;

  /// Outer corner radius for the group (defaults to `theme.radii.borderRadiusMd`).
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final base = borderRadius ?? theme.radii.borderRadiusMd;
    final count = children.length;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          _wrapSlot(
            child: _ShadInputOTPGroupSlotScope(
              borderRadius: _radiusForIndex(base, i, count),
              slotWidth: slotWidth,
              slotHeight: slotHeight,
              slotTextStyle: slotTextStyle,
              child: children[i],
            ),
            overlap: i > 0,
          ),
      ],
    );
  }

  static BorderRadius _radiusForIndex(BorderRadius base, int index, int count) {
    if (count <= 1) return base;
    if (index == 0) {
      return BorderRadius.only(
        topLeft: base.topLeft,
        bottomLeft: base.bottomLeft,
      );
    }
    if (index == count - 1) {
      return BorderRadius.only(
        topRight: base.topRight,
        bottomRight: base.bottomRight,
      );
    }
    return BorderRadius.zero;
  }

  static Widget _wrapSlot({required Widget child, required bool overlap}) {
    if (!overlap) return child;
    return _ShadOTPSlotOverlap(overlap: 1.0, child: child);
  }
}

/// Renders a single character cell inside [ShadInputOTP] / [ShadInputOTPGroup],
/// matching shadcn/ui's `InputOTPSlot`.
class ShadInputOTPSlot extends StatelessWidget {
  const ShadInputOTPSlot({
    super.key,
    required this.index,
    this.invalid = false,
    this.width,
    this.height,
    this.textStyle,
    this.borderRadius,
  }) : assert(index >= 0, 'index must be non-negative.');

  /// Zero-based index of this character slot in the OTP code.
  final int index;

  /// Marks this individual slot as invalid (`aria-invalid`).
  final bool invalid;

  /// Optional width override (defaults to group override or `36.0`).
  final double? width;

  /// Optional height override (defaults to group override or `36.0`).
  final double? height;

  /// Optional character text style override.
  final TextStyle? textStyle;

  /// Optional corner radius override.
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final scope = _ShadInputOTPScope.maybeOf(context);
    final groupScope = _ShadInputOTPGroupSlotScope.maybeOf(context);

    final char = scope?.charAt(index);
    final isActive = scope?.isSlotActive(index) ?? false;
    final hasFakeCaret = scope?.hasFakeCaret(index) ?? false;
    final isDisabled = scope?.disabled ?? false;
    final isInvalid = invalid || (scope?.invalid ?? false);
    final obscure = scope?.obscureText ?? false;

    final effectiveWidth = width ?? groupScope?.slotWidth ?? 36.0;
    final effectiveHeight = height ?? groupScope?.slotHeight ?? 36.0;
    final effectiveRadius =
        borderRadius ?? groupScope?.borderRadius ?? theme.radii.borderRadiusMd;

    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 14.0,
            fontWeight: FontWeight.w500,
            height: 1.0,
          ),
          color: c.foreground,
        )
        .merge(groupScope?.slotTextStyle)
        .merge(textStyle);

    final bgColor = isDark
        ? c.input.withValues(alpha: 0.3)
        : const Color(0x00000000);
    final borderColor = isInvalid
        ? c.destructive
        : (isActive ? c.ring : c.input);

    final shadows = shadFocusRingShadows(
      theme,
      focused: isActive,
      invalid: isInvalid,
      baseShadows: theme.shadows.xs,
    );

    final displayChar = char == null ? null : (obscure ? '•' : char);

    return MouseRegion(
      cursor: isDisabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.text,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isDisabled ? null : () => scope?.onSlotTap(index),
        child: AnimatedContainer(
          duration: theme.animationDuration,
          width: effectiveWidth,
          height: effectiveHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: effectiveRadius,
            border: Border.all(color: borderColor, width: 1.0),
            boxShadow: shadows,
          ),
          child: displayChar != null
              ? Text(displayChar, style: effectiveStyle)
              : hasFakeCaret
              ? _ShadOTPFakeCaret(color: c.foreground)
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Visual separator placed between [ShadInputOTPGroup] widgets, matching
/// shadcn/ui's `InputOTPSeparator`.
class ShadInputOTPSeparator extends StatelessWidget {
  const ShadInputOTPSeparator({super.key, this.child, this.padding});

  /// Custom separator widget (defaults to a built-in minus icon).
  final Widget? child;

  /// Optional padding around the separator.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    Widget separator =
        child ??
        ShadIcon(
          ShadIconData.minus,
          size: 16.0,
          color: theme.colors.mutedForeground,
        );
    if (padding != null) {
      separator = Padding(padding: padding!, child: separator);
    }
    return ExcludeSemantics(child: separator);
  }
}

class _ShadOTPFakeCaret extends StatefulWidget {
  const _ShadOTPFakeCaret({required this.color});

  final Color color;

  @override
  State<_ShadOTPFakeCaret> createState() => _ShadOTPFakeCaretState();
}

class _ShadOTPFakeCaretState extends State<_ShadOTPFakeCaret> {
  Timer? _timer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 530), (_) {
      if (mounted) {
        setState(() => _visible = !_visible);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final opacity = disableAnimations || _visible ? 1.0 : 0.0;

    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: 1.5,
        height: 16.0,
        child: ColoredBox(color: widget.color),
      ),
    );
  }
}

class _ShadOTPSlotOverlap extends SingleChildRenderObjectWidget {
  const _ShadOTPSlotOverlap({required this.overlap, required super.child});

  final double overlap;

  @override
  _RenderShadOTPSlotOverlap createRenderObject(BuildContext context) {
    return _RenderShadOTPSlotOverlap(overlap);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShadOTPSlotOverlap renderObject,
  ) {
    renderObject.overlap = overlap;
  }
}

class _RenderShadOTPSlotOverlap extends RenderProxyBox {
  _RenderShadOTPSlotOverlap(this._overlap);

  double _overlap;
  set overlap(double value) {
    if (_overlap == value) return;
    _overlap = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    return math.max(0.0, super.computeMinIntrinsicWidth(height) - _overlap);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return math.max(0.0, super.computeMaxIntrinsicWidth(height) - _overlap);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final childSize = child.getDryLayout(constraints);
    return constraints.constrain(
      Size(math.max(0.0, childSize.width - _overlap), childSize.height),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(
      Size(math.max(0.0, child.size.width - _overlap), child.size.height),
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: Offset(-_overlap, 0.0),
      position: position,
      hitTest: (BoxHitTestResult result, Offset transformed) {
        return child.hitTest(result, position: transformed);
      },
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(-_overlap, 0.0, 0.0, 1.0);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) {
      context.paintChild(child, offset + Offset(-_overlap, 0.0));
    }
  }
}
