import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import 'button.dart';

/// A single-line text input built purely on [EditableText] (zero Material
/// dependency), matching the shadcn/ui `Input` component.
///
/// Supports controlled ([controller]) and uncontrolled ([initialValue]) state,
/// [placeholder], [leading] and [trailing] slots, [obscureText], [readOnly],
/// [enabled], [invalid] destructive border/ring, [borderless] mode for
/// composition inside `InputGroup`, [ShadButtonGroupScope] corner merging,
/// RTL layout mirroring, and full keyboard/clipboard interaction.
class ShadInput extends StatefulWidget {
  const ShadInput({
    super.key,
    this.controller,
    this.initialValue,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.enabled = true,
    this.readOnly = false,
    this.invalid = false,
    this.obscureText = false,
    this.obscuringCharacter = '•',
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.inputFormatters,
    this.maxLength,
    this.autofocus = false,
    this.focusNode,
    this.leading,
    this.trailing,
    this.height,
    this.width,
    this.padding,
    this.borderRadius,
    this.borderless = false,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.style,
    this.placeholderStyle,
    this.backgroundColor,
    this.borderColor,
    this.cursorColor,
    this.selectionColor,
    this.semanticLabel,
  })  : assert(
          controller == null || initialValue == null,
          'Cannot provide both controller and initialValue.',
        ),
        assert(
          maxLength == null || maxLength > 0,
          'maxLength must be greater than zero.',
        ),
        assert(
          obscuringCharacter.length == 1,
          'obscuringCharacter must be a single character.',
        );

  /// Optional external controller for reading and mutating the input text.
  final TextEditingController? controller;

  /// Initial text value when no [controller] is provided.
  final String? initialValue;

  /// Hint text displayed when the input is empty.
  final String? placeholder;

  /// Called whenever the user modifies the text.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the input (e.g., presses Enter/Done).
  final ValueChanged<String>? onSubmitted;

  /// Called when editing is completed.
  final VoidCallback? onEditingComplete;

  /// Called when the input field is tapped while [enabled].
  final VoidCallback? onTap;

  /// Whether the input accepts user interaction and focus.
  final bool enabled;

  /// Prevents text editing while still allowing focus and selection.
  final bool readOnly;

  /// Displays destructive border and focus ring styling (`aria-invalid`).
  final bool invalid;

  /// Masks entered text (e.g., for passwords or API keys).
  final bool obscureText;

  /// Character used when [obscureText] is `true` (defaults to `•`).
  final String obscuringCharacter;

  /// Soft keyboard type hint.
  final TextInputType? keyboardType;

  /// Action button hint on the soft keyboard.
  final TextInputAction? textInputAction;

  /// Capitalization behavior for text input.
  final TextCapitalization textCapitalization;

  /// Whether autocorrect is enabled.
  final bool autocorrect;

  /// Whether input suggestions are enabled.
  final bool enableSuggestions;

  /// Optional list of [TextInputFormatter]s applied to input changes.
  final List<TextInputFormatter>? inputFormatters;

  /// Optional maximum character length enforced via
  /// [LengthLimitingTextInputFormatter].
  final int? maxLength;

  /// Whether this input requests focus when mounted.
  final bool autofocus;

  /// Optional focus node for keyboard navigation and programmatic focus.
  final FocusNode? focusNode;

  /// Optional widget displayed at the inline-start inside the input box.
  final Widget? leading;

  /// Optional widget displayed at the inline-end inside the input box.
  final Widget? trailing;

  /// Height of the input box (defaults to `36.0`, matching shadcn `h-9`).
  final double? height;

  /// Optional explicit width of the input box.
  final double? width;

  /// Inner padding of the input box (defaults to `horizontal: 12.0`).
  final EdgeInsetsGeometry? padding;

  /// Corner radius override (defaults to [ShadButtonGroupScope.borderRadius]
  /// or `theme.radii.borderRadiusMd`).
  final BorderRadiusGeometry? borderRadius;

  /// Removes outer border, background fill, and focus ring (useful inside
  /// composite containers like `InputGroup`).
  final bool borderless;

  /// Horizontal text alignment within the input.
  final TextAlign textAlign;

  /// Explicit text direction for the editable text.
  final TextDirection? textDirection;

  /// Custom text style merged with `theme.typography.body`.
  final TextStyle? style;

  /// Custom placeholder text style merged with muted foreground body style.
  final TextStyle? placeholderStyle;

  /// Optional background color override.
  final Color? backgroundColor;

  /// Optional resting border color override.
  final Color? borderColor;

  /// Optional cursor color override.
  final Color? cursorColor;

  /// Optional selection highlight color override.
  final Color? selectionColor;

  /// Accessible label for screen readers.
  final String? semanticLabel;

  @override
  State<ShadInput> createState() => _ShadInputState();
}

class _ShadInputState extends State<ShadInput> {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
  bool _focused = false;
  late bool _isEmpty;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController(text: widget.initialValue);
    }
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _isEmpty = _effectiveController.text.isEmpty;
    _effectiveController.addListener(_handleControllerChanged);
    _effectiveFocusNode.addListener(_handleFocusChanged);
    _focused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(ShadInput oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _internalController)
          ?.removeListener(_handleControllerChanged);
      if (oldWidget.controller == null && widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      } else if (oldWidget.controller != null && widget.controller == null) {
        _internalController = TextEditingController(text: widget.initialValue);
      }
      _effectiveController.addListener(_handleControllerChanged);
      _isEmpty = _effectiveController.text.isEmpty;
    }

    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)
          ?.removeListener(_handleFocusChanged);
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
      _effectiveFocusNode.addListener(_handleFocusChanged);
      _focused = _effectiveFocusNode.hasFocus;
    }

    if (!widget.enabled && _focused) {
      _effectiveFocusNode.unfocus();
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    final nowEmpty = _effectiveController.text.isEmpty;
    if (nowEmpty != _isEmpty && mounted) {
      setState(() => _isEmpty = nowEmpty);
    }
  }

  void _handleFocusChanged() {
    final hasFocus = _effectiveFocusNode.hasFocus;
    if (hasFocus != _focused && mounted) {
      setState(() => _focused = hasFocus);
    }
  }

  void _handleTapContainer() {
    if (!widget.enabled) return;
    if (!_effectiveFocusNode.hasFocus) {
      _effectiveFocusNode.requestFocus();
    }
    widget.onTap?.call();
  }

  AlignmentGeometry _placeholderAlignment() {
    return switch (widget.textAlign) {
      TextAlign.center => Alignment.center,
      TextAlign.end => AlignmentDirectional.centerEnd,
      TextAlign.right => Alignment.centerRight,
      TextAlign.left => Alignment.centerLeft,
      TextAlign.start || TextAlign.justify => AlignmentDirectional.centerStart,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final groupScope = ShadButtonGroupScope.maybeOf(context);

    final effectiveHeight = widget.height ?? 36.0;
    final effectivePadding =
        widget.padding ?? const EdgeInsets.symmetric(horizontal: 12.0);
    final effectiveRadius = widget.borderRadius ??
        groupScope?.borderRadius ??
        theme.radii.borderRadiusMd;

    final effectiveTextStyle = theme.typography
        .resolve(theme.typography.body, color: c.foreground)
        .merge(widget.style);

    final effectivePlaceholderStyle = effectiveTextStyle
        .copyWith(color: c.mutedForeground)
        .merge(widget.placeholderStyle);

    final List<TextInputFormatter>? formatters =
        (widget.inputFormatters != null || widget.maxLength != null)
            ? <TextInputFormatter>[
                ...?widget.inputFormatters,
                if (widget.maxLength != null)
                  LengthLimitingTextInputFormatter(widget.maxLength),
              ]
            : null;

    final Color bgColor;
    final BoxBorder? border;
    final List<BoxShadow>? shadows;

    if (widget.borderless) {
      bgColor = widget.backgroundColor ?? const Color(0x00000000);
      border = null;
      shadows = null;
    } else {
      bgColor = widget.backgroundColor ??
          (isDark ? c.input.withValues(alpha: 0.3) : const Color(0x00000000));
      final resolvedBorderColor = widget.invalid
          ? c.destructive
          : (_focused && widget.enabled
              ? c.ring
              : (widget.borderColor ?? c.input));
      border = Border.all(color: resolvedBorderColor, width: 1.0);
      shadows = shadFocusRingShadows(
        theme,
        focused: _focused && widget.enabled,
        invalid: widget.invalid,
        baseShadows: theme.shadows.xs,
      );
    }

    final editable = EditableText(
      controller: _effectiveController,
      focusNode: _effectiveFocusNode,
      readOnly: !widget.enabled || widget.readOnly,
      showCursor: widget.enabled && !widget.readOnly,
      style: effectiveTextStyle,
      cursorColor: widget.cursorColor ?? c.foreground,
      backgroundCursorColor: c.mutedForeground,
      selectionColor: widget.selectionColor ?? c.primary.withValues(alpha: 0.2),
      obscureText: widget.obscureText,
      obscuringCharacter: widget.obscuringCharacter,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      maxLines: 1,
      autofocus: widget.autofocus && widget.enabled,
      inputFormatters: formatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      enableInteractiveSelection: widget.enabled,
    );

    final Widget textArea = Stack(
      alignment: _placeholderAlignment(),
      children: [
        if (_isEmpty && widget.placeholder != null)
          IgnorePointer(
            child: ExcludeSemantics(
              child: Text(
                widget.placeholder!,
                style: effectivePlaceholderStyle,
                textAlign: widget.textAlign,
                textDirection: widget.textDirection,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        editable,
      ],
    );

    final slotIconTheme = IconThemeData(
      size: 16.0,
      color: c.mutedForeground,
    );
    final slotTextStyle = effectiveTextStyle.copyWith(color: c.mutedForeground);

    Widget content = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.leading != null) ...[
          IconTheme(
            data: slotIconTheme,
            child: DefaultTextStyle.merge(
              style: slotTextStyle,
              child: widget.leading!,
            ),
          ),
          const SizedBox(width: 8.0),
        ],
        Expanded(child: textArea),
        if (widget.trailing != null) ...[
          const SizedBox(width: 8.0),
          IconTheme(
            data: slotIconTheme,
            child: DefaultTextStyle.merge(
              style: slotTextStyle,
              child: widget.trailing!,
            ),
          ),
        ],
      ],
    );

    Widget box = AnimatedContainer(
      duration: theme.animationDuration,
      width: widget.width,
      height: effectiveHeight,
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: widget.borderless ? null : effectiveRadius,
        border: border,
        boxShadow: shadows,
      ),
      alignment: AlignmentDirectional.centerStart,
      child: content,
    );

    if (widget.width == null) {
      box = _ShadInputWidthGuard(
        fallbackWidth: 220.0,
        intrinsicHeight: effectiveHeight,
        child: box,
      );
    }

    box = TextFieldTapRegion(
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.forbidden,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: widget.enabled ? _handleTapContainer : null,
          child: box,
        ),
      ),
    );

    if (!widget.enabled) {
      box = MouseRegion(
        cursor: SystemMouseCursors.forbidden,
        child: ExcludeFocus(
          excluding: true,
          child: IgnorePointer(
            child: Opacity(opacity: 0.5, child: box),
          ),
        ),
      );
    }

    return Semantics(
      label: widget.semanticLabel,
      hint: widget.placeholder,
      textField: true,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      obscured: widget.obscureText,
      child: box,
    );
  }
}

/// Provides a safe finite width when [ShadInput] is placed inside an unbounded
/// horizontal parent (e.g., `Row` or `ShadButtonGroup`) while preserving full
/// width expansion when bounded and remaining compatible with `IntrinsicHeight`.
class _ShadInputWidthGuard extends SingleChildRenderObjectWidget {
  const _ShadInputWidthGuard({
    required this.fallbackWidth,
    required this.intrinsicHeight,
    required super.child,
  });

  final double fallbackWidth;
  final double intrinsicHeight;

  @override
  _RenderShadInputWidthGuard createRenderObject(BuildContext context) {
    return _RenderShadInputWidthGuard(fallbackWidth, intrinsicHeight);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShadInputWidthGuard renderObject,
  ) {
    renderObject
      ..fallbackWidth = fallbackWidth
      ..intrinsicHeight = intrinsicHeight;
  }
}

class _RenderShadInputWidthGuard extends RenderProxyBox {
  _RenderShadInputWidthGuard(this._fallbackWidth, this._intrinsicHeight);

  double _fallbackWidth;
  set fallbackWidth(double value) {
    if (_fallbackWidth == value) return;
    _fallbackWidth = value;
    markNeedsLayout();
  }

  double _intrinsicHeight;
  set intrinsicHeight(double value) {
    if (_intrinsicHeight == value) return;
    _intrinsicHeight = value;
    markNeedsLayout();
  }

  BoxConstraints _resolveConstraints(BoxConstraints constraints) {
    if (constraints.hasBoundedWidth) return constraints;
    final bounded = math.max(constraints.minWidth, _fallbackWidth);
    return constraints.copyWith(maxWidth: bounded);
  }

  @override
  double computeMinIntrinsicWidth(double height) => _fallbackWidth;

  @override
  double computeMaxIntrinsicWidth(double height) => _fallbackWidth;

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight;

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return child.getDryLayout(_resolveConstraints(constraints));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_resolveConstraints(constraints), parentUsesSize: true);
    size = child.size;
  }
}
