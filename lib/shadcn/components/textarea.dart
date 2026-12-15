import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';

/// Displays a multi-line form textarea built on pure [EditableText],
/// matching the shadcn/ui `Textarea` component.
///
/// Supports controlled ([controller]) and uncontrolled ([initialValue]) text
/// state, [placeholder], [minLines] / [maxLines] sizing, [maxLength] limiting,
/// [disabled], [readOnly], [invalid], [borderless] (for input groups), focus
/// and validation rings, and automatic RTL alignment.
class ShadTextarea extends StatefulWidget {
  const ShadTextarea({
    super.key,
    this.controller,
    this.initialValue,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.minLines = 3,
    this.maxLines,
    this.disabled = false,
    this.readOnly = false,
    this.invalid = false,
    this.maxLength,
    this.autofocus = false,
    this.focusNode,
    this.padding,
    this.borderRadius,
    this.borderless = false,
    this.style,
    this.placeholderStyle,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.scrollController,
    this.semanticLabel,
  }) : assert(
          controller == null || initialValue == null,
          'Cannot provide both a controller and an initialValue.',
        );

  /// Optional external controller for managing the text value.
  final TextEditingController? controller;

  /// Initial text value when [controller] is not provided.
  final String? initialValue;

  /// Hint text shown when the textarea is empty.
  final String? placeholder;

  /// Called whenever the user changes the text in the textarea.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the textarea via the input action.
  final ValueChanged<String>? onSubmitted;

  /// Minimum number of visible text lines (defaults to `3`).
  final int? minLines;

  /// Maximum number of visible text lines. Defaults to `null` (grows freely).
  final int? maxLines;

  /// Disables text editing, focus, and pointer interaction with 50% opacity.
  final bool disabled;

  /// Prevents modifying text while still allowing focus and text selection.
  final bool readOnly;

  /// Marks the textarea as invalid, applying destructive border & ring styles.
  final bool invalid;

  /// Optional maximum character count enforced via [LengthLimitingTextInputFormatter].
  final int? maxLength;

  /// Whether the textarea should automatically request focus when mounted.
  final bool autofocus;

  /// Optional focus node for keyboard focus management.
  final FocusNode? focusNode;

  /// Inner padding around the text content (defaults to `12px` horizontal, `8px` vertical).
  final EdgeInsetsGeometry? padding;

  /// Corner radius override (defaults to `theme.radii.borderRadiusMd`).
  final BorderRadiusGeometry? borderRadius;

  /// Removes outer border, background fill, and focus ring shadows — useful
  /// when embedding inside composite containers such as `ShadInputGroup`.
  final bool borderless;

  /// Optional text style override for entered text.
  final TextStyle? style;

  /// Optional text style override for [placeholder].
  final TextStyle? placeholderStyle;

  /// Horizontal text alignment within the textarea.
  final TextAlign textAlign;

  /// Explicit text direction override (defaults to ambient [Directionality]).
  final TextDirection? textDirection;

  /// Keyboard type (defaults to [TextInputType.multiline]).
  final TextInputType? keyboardType;

  /// Soft keyboard action button.
  final TextInputAction? textInputAction;

  /// Additional input formatters applied alongside [maxLength].
  final List<TextInputFormatter>? inputFormatters;

  /// Optional scroll controller for the underlying [EditableText].
  final ScrollController? scrollController;

  /// Accessible label exposed to screen readers.
  final String? semanticLabel;

  @override
  State<ShadTextarea> createState() => _ShadTextareaState();
}

class _ShadTextareaState extends State<ShadTextarea> {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
  bool _focused = false;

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
      _internalFocusNode = FocusNode(canRequestFocus: !widget.disabled);
    }
    _effectiveController.addListener(_handleTextChange);
    _effectiveFocusNode.addListener(_handleFocusChange);
    _focused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(ShadTextarea oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController)
          ?.removeListener(_handleTextChange);
      if (oldWidget.controller == null && widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      } else if (oldWidget.controller != null && widget.controller == null) {
        _internalController = TextEditingController(text: widget.initialValue);
      }
      _effectiveController.addListener(_handleTextChange);
    }

    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)
          ?.removeListener(_handleFocusChange);
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode(canRequestFocus: !widget.disabled);
      }
      _effectiveFocusNode.addListener(_handleFocusChange);
      _focused = _effectiveFocusNode.hasFocus;
    }

    if (oldWidget.disabled != widget.disabled) {
      if (_internalFocusNode != null) {
        _internalFocusNode!.canRequestFocus = !widget.disabled;
      }
      if (widget.disabled && _effectiveFocusNode.hasFocus) {
        _effectiveFocusNode.unfocus();
      }
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleTextChange);
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleTextChange() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleFocusChange() {
    final hasFocus = _effectiveFocusNode.hasFocus;
    if (widget.disabled && hasFocus) {
      _effectiveFocusNode.unfocus();
      return;
    }
    if (_focused != hasFocus && mounted) {
      setState(() => _focused = hasFocus);
    }
  }

  void _handleContainerTap() {
    if (widget.disabled) return;
    if (!_effectiveFocusNode.hasFocus) {
      _effectiveFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final effectiveDirection =
        widget.textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr;

    final baseStyle = theme.typography.resolve(
      theme.typography.body,
      color: c.foreground,
    );
    final effectiveStyle =
        widget.style != null ? baseStyle.merge(widget.style) : baseStyle;

    final basePlaceholderStyle = theme.typography.resolve(
      theme.typography.body,
      color: c.mutedForeground,
    );
    final effectivePlaceholderStyle = widget.placeholderStyle != null
        ? basePlaceholderStyle.merge(widget.placeholderStyle)
        : basePlaceholderStyle;

    final effectiveMinLines =
        (widget.maxLines != null &&
                widget.minLines != null &&
                widget.minLines! > widget.maxLines!)
            ? widget.maxLines
            : widget.minLines;

    final List<TextInputFormatter>? effectiveFormatters =
        (widget.maxLength != null || widget.inputFormatters != null)
            ? <TextInputFormatter>[
                if (widget.maxLength != null)
                  LengthLimitingTextInputFormatter(widget.maxLength),
                ...?widget.inputFormatters,
              ]
            : null;

    final effectiveBorderRadius =
        widget.borderRadius ?? theme.radii.borderRadiusMd;
    final effectivePadding = widget.padding ??
        const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0);

    final Color borderColor;
    if (widget.invalid) {
      borderColor = c.destructive;
    } else if (_focused && !widget.disabled) {
      borderColor = c.ring;
    } else {
      borderColor = c.input;
    }

    final BoxDecoration decoration;
    if (widget.borderless) {
      decoration = BoxDecoration(
        color: const Color(0x00000000),
        borderRadius: effectiveBorderRadius,
      );
    } else {
      decoration = BoxDecoration(
        color: isDark ? c.input.withValues(alpha: 0.3) : const Color(0x00000000),
        borderRadius: effectiveBorderRadius,
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: shadFocusRingShadows(
          theme,
          focused: _focused && !widget.disabled,
          invalid: widget.invalid,
          baseShadows: theme.shadows.xs,
        ),
      );
    }

    final showPlaceholder =
        widget.placeholder != null && _effectiveController.text.isEmpty;

    final editable = EditableText(
      controller: _effectiveController,
      focusNode: _effectiveFocusNode,
      style: effectiveStyle,
      cursorColor: c.foreground,
      backgroundCursorColor: c.muted,
      selectionColor: c.primary.withValues(alpha: 0.2),
      readOnly: widget.disabled || widget.readOnly,
      showCursor: !widget.disabled,
      autofocus: widget.autofocus && !widget.disabled,
      minLines: effectiveMinLines,
      maxLines: widget.maxLines,
      keyboardType: widget.keyboardType ?? TextInputType.multiline,
      textInputAction: widget.textInputAction,
      textAlign: widget.textAlign,
      textDirection: effectiveDirection,
      inputFormatters: effectiveFormatters,
      scrollController: widget.scrollController,
      rendererIgnoresPointer: widget.disabled,
      onChanged: widget.disabled ? null : widget.onChanged,
      onSubmitted: widget.disabled ? null : widget.onSubmitted,
    );

    Widget content = Stack(
      alignment: AlignmentDirectional.topStart,
      children: [
        if (showPlaceholder)
          Positioned.fill(
            child: IgnorePointer(
              child: Text(
                widget.placeholder!,
                style: effectivePlaceholderStyle,
                textAlign: widget.textAlign,
                textDirection: effectiveDirection,
                maxLines: widget.maxLines,
                overflow: widget.maxLines != null
                    ? TextOverflow.ellipsis
                    : TextOverflow.clip,
              ),
            ),
          ),
        editable,
      ],
    );

    Widget box = AnimatedContainer(
      duration: theme.animationDuration,
      padding: effectivePadding,
      decoration: decoration,
      child: content,
    );

    if (widget.disabled) {
      box = Opacity(opacity: 0.5, child: box);
    }

    box = MouseRegion(
      cursor: widget.disabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.text,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: widget.disabled ? null : _handleContainerTap,
        child: IgnorePointer(
          ignoring: widget.disabled,
          child: box,
        ),
      ),
    );

    if (widget.textDirection != null) {
      box = Directionality(
        textDirection: widget.textDirection!,
        child: box,
      );
    }

    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      multiline: true,
      enabled: !widget.disabled,
      readOnly: widget.readOnly,
      child: box,
    );
  }
}
