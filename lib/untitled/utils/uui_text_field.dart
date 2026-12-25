import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Builds the decorated shell around an [EditableText]: receives whether the
/// field is focused and the ready-made text area (editable + placeholder).
typedef UuiTextFieldBuilder = Widget Function(
  BuildContext context,
  bool focused,
  Widget field,
);

/// Material-free text editing core shared by Untitled UI inputs, textareas,
/// and selects. Owns the controller and focus node lifecycle, draws the
/// placeholder, and delegates decoration to [builder].
class UuiTextFieldCore extends StatefulWidget {
  const UuiTextFieldCore({
    super.key,
    required this.builder,
    required this.style,
    required this.placeholderStyle,
    required this.cursorColor,
    required this.selectionColor,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.placeholder,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.textAlign = TextAlign.start,
    this.semanticLabel,
    this.placeholderAlignment = AlignmentDirectional.centerStart,
    this.showCursor,
  });

  final UuiTextFieldBuilder builder;
  final TextStyle style;
  final TextStyle placeholderStyle;
  final Color cursorColor;
  final Color selectionColor;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final String? placeholder;
  final bool obscureText;

  /// `1` for single-line, `null` for unlimited lines.
  final int? maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final TextAlign textAlign;
  final String? semanticLabel;
  final AlignmentGeometry placeholderAlignment;
  final bool? showCursor;

  @override
  State<UuiTextFieldCore> createState() => _UuiTextFieldCoreState();
}

class _UuiTextFieldCoreState extends State<UuiTextFieldCore> {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  bool _focused = false;
  bool _empty = true;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownController ??= TextEditingController(text: widget.initialValue));
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
    _focusNode.addListener(_onFocus);
    _empty = _controller.text.isEmpty;
    _focused = _focusNode.hasFocus;
  }

  @override
  void didUpdateWidget(UuiTextFieldCore old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _ownController)?.removeListener(_onText);
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      _controller.addListener(_onText);
      _empty = _controller.text.isEmpty;
    }
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocusNode)?.removeListener(_onFocus);
      if (widget.focusNode != null) {
        _ownFocusNode?.dispose();
        _ownFocusNode = null;
      }
      _focusNode.addListener(_onFocus);
      _focused = _focusNode.hasFocus;
    }
    if (!widget.enabled && _focusNode.hasFocus) _focusNode.unfocus();
  }

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _focusNode.removeListener(_onFocus);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _onText() {
    final empty = _controller.text.isEmpty;
    if (empty != _empty && mounted) setState(() => _empty = empty);
  }

  void _onFocus() {
    final f = _focusNode.hasFocus;
    if (f != _focused && mounted) setState(() => _focused = f);
  }

  @override
  Widget build(BuildContext context) {
    final editable = EditableText(
      controller: _controller,
      focusNode: _focusNode,
      readOnly: !widget.enabled || widget.readOnly,
      showCursor: widget.showCursor ?? (widget.enabled && !widget.readOnly),
      style: widget.style,
      cursorColor: widget.cursorColor,
      backgroundCursorColor:
          widget.placeholderStyle.color ?? widget.cursorColor,
      selectionColor: widget.selectionColor,
      obscureText: widget.obscureText,
      keyboardType:
          widget.keyboardType ??
          (widget.maxLines == 1 ? TextInputType.text : TextInputType.multiline),
      textInputAction: widget.textInputAction,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      autofocus: widget.autofocus && widget.enabled,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textAlign: widget.textAlign,
      enableInteractiveSelection: widget.enabled,
      rendererIgnoresPointer: false,
    );

    final field = Stack(
      alignment: widget.placeholderAlignment,
      children: [
        if (_empty && widget.placeholder != null)
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Align(
                  alignment: widget.placeholderAlignment,
                  child: Text(
                    widget.placeholder!,
                    style: widget.placeholderStyle,
                    textAlign: widget.textAlign,
                    maxLines: widget.maxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
        editable,
      ],
    );

    Widget result = TextFieldTapRegion(
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.forbidden,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: widget.enabled ? () => _focusNode.requestFocus() : null,
          child: widget.builder(context, _focused && widget.enabled, field),
        ),
      ),
    );
    if (!widget.enabled) {
      result = ExcludeFocus(child: IgnorePointer(child: result));
    }
    return Semantics(
      label: widget.semanticLabel,
      hint: widget.placeholder,
      textField: true,
      enabled: widget.enabled,
      obscured: widget.obscureText,
      child: result,
    );
  }
}
