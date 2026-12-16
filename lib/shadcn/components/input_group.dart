import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import 'button.dart';
import 'input.dart';
import 'textarea.dart';

/// Positioning of a [ShadInputGroupAddon] relative to the input control.
enum ShadInputGroupAddonAlign {
  /// Inline before the input (left in LTR, right in RTL). Default.
  inlineStart,

  /// Inline after the input (right in LTR, left in RTL).
  inlineEnd,

  /// Full-width header row positioned above the input/textarea.
  blockStart,

  /// Full-width footer row positioned below the input/textarea.
  blockEnd,
}

/// Compact button size presets designed for [ShadInputGroupButton].
enum ShadInputGroupButtonSize {
  /// Extra-small text button (`height: 24px`). Default.
  xs,

  /// Small text button (`height: 32px`).
  sm,

  /// Square extra-small icon button (`24x24`).
  iconXs,

  /// Square small icon button (`32x32`).
  iconSm,
}

/// Inherited coordinator connecting [ShadInputGroup] with its inner controls
/// ([ShadInputGroupInput], [ShadInputGroupTextarea]) and addons.
class ShadInputGroupScope extends InheritedWidget {
  const ShadInputGroupScope({
    super.key,
    required this.focused,
    required this.invalid,
    required this.disabled,
    required this.hasInlineStart,
    required this.hasInlineEnd,
    required this.registerControlFocusNode,
    required this.unregisterControlFocusNode,
    required this.setControlFocused,
    required this.setControlInvalid,
    required this.requestControlFocus,
    required super.child,
  });

  final bool focused;
  final bool invalid;
  final bool disabled;
  final bool hasInlineStart;
  final bool hasInlineEnd;
  final void Function(FocusNode node) registerControlFocusNode;
  final void Function(FocusNode node) unregisterControlFocusNode;
  final void Function(bool focused) setControlFocused;
  final void Function(bool invalid) setControlInvalid;
  final VoidCallback requestControlFocus;

  static ShadInputGroupScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadInputGroupScope>();
  }

  @override
  bool updateShouldNotify(ShadInputGroupScope oldWidget) {
    return focused != oldWidget.focused ||
        invalid != oldWidget.invalid ||
        disabled != oldWidget.disabled ||
        hasInlineStart != oldWidget.hasInlineStart ||
        hasInlineEnd != oldWidget.hasInlineEnd;
  }
}

/// Unified container wrapping a text input or textarea together with inline
/// and/or block addons, buttons, icons, and helper text, matching shadcn/ui
/// `InputGroup`.
///
/// Automatically renders a unified border, background, focus ring whenever the
/// inner [ShadInputGroupInput] or [ShadInputGroupTextarea] gains focus, and
/// destructive validation ring when [invalid] is `true`.
class ShadInputGroup extends StatefulWidget {
  const ShadInputGroup({
    super.key,
    required this.children,
    this.invalid = false,
    this.disabled = false,
    this.width,
    this.minHeight,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.semanticLabel,
  });

  final List<Widget> children;

  /// Renders destructive border and focus ring styling.
  final bool invalid;

  /// Disables the entire input group and dims it to 50% opacity.
  final bool disabled;

  /// Optional explicit width constraint.
  final double? width;

  /// Optional minimum height override (defaults to `36.0` for single-line
  /// groups).
  final double? minHeight;

  /// Corner radius override (defaults to `theme.radii.borderRadiusMd`).
  final BorderRadiusGeometry? borderRadius;

  /// Optional background color override.
  final Color? backgroundColor;

  /// Optional resting border color override.
  final Color? borderColor;

  /// Optional accessible group label.
  final String? semanticLabel;

  @override
  State<ShadInputGroup> createState() => _ShadInputGroupState();
}

class _ShadInputGroupState extends State<ShadInputGroup> {
  final Set<FocusNode> _controlNodes = <FocusNode>{};
  bool _controlFocused = false;
  bool _controlInvalid = false;

  void _registerControlFocusNode(FocusNode node) {
    _controlNodes.add(node);
  }

  void _unregisterControlFocusNode(FocusNode node) {
    _controlNodes.remove(node);
  }

  void _setControlFocused(bool focused) {
    if (_controlFocused != focused && mounted) {
      setState(() => _controlFocused = focused);
    }
  }

  void _setControlInvalid(bool invalid) {
    if (_controlInvalid != invalid && mounted) {
      setState(() => _controlInvalid = invalid);
    }
  }

  void _requestControlFocus() {
    if (widget.disabled) return;
    for (final node in _controlNodes) {
      if (node.canRequestFocus) {
        node.requestFocus();
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;

    final effectiveInvalid = widget.invalid || _controlInvalid;
    final effectiveFocused = _controlFocused && !widget.disabled;

    final blockStart = <Widget>[];
    final blockEnd = <Widget>[];
    final inlineStart = <Widget>[];
    final inlineEnd = <Widget>[];
    final controls = <Widget>[];

    final hasExplicitControl = widget.children.any(
      (w) => w is ShadInputGroupInput || w is ShadInputGroupTextarea,
    );
    var seenControl = false;

    for (final child in widget.children) {
      if (child is ShadInputGroupAddon) {
        switch (child.align) {
          case ShadInputGroupAddonAlign.blockStart:
            blockStart.add(child);
          case ShadInputGroupAddonAlign.blockEnd:
            blockEnd.add(child);
          case ShadInputGroupAddonAlign.inlineStart:
            inlineStart.add(child);
          case ShadInputGroupAddonAlign.inlineEnd:
            inlineEnd.add(child);
        }
      } else if (child is ShadInputGroupInput ||
          child is ShadInputGroupTextarea) {
        seenControl = true;
        controls.add(child);
      } else if (!hasExplicitControl) {
        controls.add(child);
      } else if (!seenControl) {
        inlineStart.add(child);
      } else {
        inlineEnd.add(child);
      }
    }

    final hasBlock = blockStart.isNotEmpty || blockEnd.isNotEmpty;
    final hasTextarea =
        widget.children.any((w) => w is ShadInputGroupTextarea);
    final effectiveMinHeight =
        widget.minHeight ?? ((hasBlock || hasTextarea) ? 0.0 : 36.0);
    final effectiveRadius = widget.borderRadius ?? theme.radii.borderRadiusMd;

    final Color resolvedBorderColor;
    if (effectiveInvalid) {
      resolvedBorderColor = c.destructive;
    } else if (effectiveFocused) {
      resolvedBorderColor = c.ring;
    } else {
      resolvedBorderColor = widget.borderColor ?? c.input;
    }

    final bgColor = widget.backgroundColor ??
        (isDark ? c.input.withValues(alpha: 0.3) : const Color(0x00000000));

    Widget buildMiddleRow(bool hasBoundedWidth) {
      if (inlineStart.isEmpty && inlineEnd.isEmpty && controls.length == 1) {
        return controls.first;
      }

      final rowItems = <Widget>[
        ...inlineStart,
        for (final ctrl in controls)
          hasBoundedWidth
              ? Expanded(child: ctrl)
              : Flexible(fit: FlexFit.loose, child: ctrl),
        ...inlineEnd,
      ];

      return Row(
        mainAxisSize: hasBoundedWidth ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: rowItems,
      );
    }

    Widget body = LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedWidth =
            widget.width != null || constraints.hasBoundedWidth;
        final middle = buildMiddleRow(hasBoundedWidth);

        if (!hasBlock) {
          return middle;
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...blockStart,
            middle,
            ...blockEnd,
          ],
        );
      },
    );

    Widget container = AnimatedContainer(
      duration: theme.animationDuration,
      width: widget.width,
      constraints: effectiveMinHeight > 0
          ? BoxConstraints(minHeight: effectiveMinHeight)
          : null,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: effectiveRadius,
        border: Border.all(color: resolvedBorderColor, width: 1.0),
        boxShadow: shadFocusRingShadows(
          theme,
          focused: effectiveFocused,
          invalid: effectiveInvalid,
          baseShadows: theme.shadows.xs,
        ),
      ),
      child: ClipRRect(
        borderRadius: effectiveRadius,
        child: body,
      ),
    );

    if (widget.disabled) {
      container = ExcludeFocus(
        excluding: true,
        child: IgnorePointer(
          child: Opacity(opacity: 0.5, child: container),
        ),
      );
    }

    return Semantics(
      container: true,
      enabled: !widget.disabled,
      label: widget.semanticLabel,
      child: ShadInputGroupScope(
        focused: effectiveFocused,
        invalid: effectiveInvalid,
        disabled: widget.disabled,
        hasInlineStart: inlineStart.isNotEmpty,
        hasInlineEnd: inlineEnd.isNotEmpty,
        registerControlFocusNode: _registerControlFocusNode,
        unregisterControlFocusNode: _unregisterControlFocusNode,
        setControlFocused: _setControlFocused,
        setControlInvalid: _setControlInvalid,
        requestControlFocus: _requestControlFocus,
        child: container,
      ),
    );
  }
}

/// Displays icons, text, buttons, spinners, or keyboard hints aligned relative
/// to the control inside a [ShadInputGroup], matching shadcn/ui
/// `InputGroupAddon`.
class ShadInputGroupAddon extends StatelessWidget {
  const ShadInputGroupAddon({
    super.key,
    this.align = ShadInputGroupAddonAlign.inlineStart,
    this.child,
    this.children,
    this.gap = 8.0,
    this.padding,
    this.showBorder = false,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  }) : assert(
          child != null || children != null,
          'Provide either child or children.',
        );

  /// Visual alignment relative to the input or textarea.
  final ShadInputGroupAddonAlign align;

  final Widget? child;
  final List<Widget>? children;
  final double gap;
  final EdgeInsetsGeometry? padding;

  /// Adds a hairline divider border separating block addons from the control
  /// (`border-b` for `blockStart`, `border-t` for `blockEnd`).
  final bool showBorder;

  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;

  bool get _isBlock =>
      align == ShadInputGroupAddonAlign.blockStart ||
      align == ShadInputGroupAddonAlign.blockEnd;

  EdgeInsetsGeometry _defaultPadding() {
    return switch (align) {
      ShadInputGroupAddonAlign.inlineStart =>
        const EdgeInsetsDirectional.fromSTEB(10.0, 0.0, 4.0, 0.0),
      ShadInputGroupAddonAlign.inlineEnd =>
        const EdgeInsetsDirectional.fromSTEB(4.0, 0.0, 10.0, 0.0),
      ShadInputGroupAddonAlign.blockStart =>
        const EdgeInsets.fromLTRB(12.0, 8.0, 12.0, 8.0),
      ShadInputGroupAddonAlign.blockEnd =>
        const EdgeInsets.fromLTRB(12.0, 8.0, 12.0, 8.0),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadInputGroupScope.maybeOf(context);

    final textStyle = theme.typography.resolve(
      const TextStyle(
        fontSize: 13.0,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
      color: colors.mutedForeground,
    );

    final Widget content;
    if (children != null) {
      content = Row(
        mainAxisSize: _isBlock ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        spacing: gap,
        children: children!,
      );
    } else {
      content = child!;
    }

    BoxBorder? border;
    if (showBorder && align == ShadInputGroupAddonAlign.blockStart) {
      border = Border(bottom: BorderSide(color: colors.border, width: 1.0));
    } else if (showBorder && align == ShadInputGroupAddonAlign.blockEnd) {
      border = Border(top: BorderSide(color: colors.border, width: 1.0));
    }

    Widget box = Container(
      padding: padding ?? _defaultPadding(),
      decoration: border != null ? BoxDecoration(border: border) : null,
      child: DefaultTextStyle.merge(
        style: textStyle,
        child: IconTheme(
          data: IconThemeData(color: colors.mutedForeground, size: 16.0),
          child: content,
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: scope?.requestControlFocus,
      child: box,
    );
  }
}

/// Compact button designed for placement inside [ShadInputGroupAddon],
/// matching shadcn/ui `InputGroupButton`.
class ShadInputGroupButton extends StatelessWidget {
  const ShadInputGroupButton({
    super.key,
    this.child,
    this.onPressed,
    this.onLongPress,
    this.size = ShadInputGroupButtonSize.xs,
    this.variant = ShadButtonVariant.ghost,
    this.leading,
    this.trailing,
    this.disabled = false,
    this.loading = false,
    this.rounded = false,
    this.borderRadius,
    this.padding,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  final Widget? child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final ShadInputGroupButtonSize size;
  final ShadButtonVariant variant;
  final Widget? leading;
  final Widget? trailing;
  final bool disabled;
  final bool loading;
  final bool rounded;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  ShadButtonSize get _buttonSize => switch (size) {
        ShadInputGroupButtonSize.xs => ShadButtonSize.xs,
        ShadInputGroupButtonSize.sm => ShadButtonSize.sm,
        ShadInputGroupButtonSize.iconXs => ShadButtonSize.iconXs,
        ShadInputGroupButtonSize.iconSm => ShadButtonSize.iconSm,
      };

  @override
  Widget build(BuildContext context) {
    final scope = ShadInputGroupScope.maybeOf(context);
    final effectiveDisabled = disabled || (scope?.disabled ?? false);

    return ShadButton(
      variant: variant,
      size: _buttonSize,
      onPressed: onPressed,
      onLongPress: onLongPress,
      leading: leading,
      trailing: trailing,
      disabled: effectiveDisabled,
      loading: loading,
      rounded: rounded,
      borderRadius: borderRadius,
      padding: padding,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}

/// Displays static muted text (and optional icons) inside a
/// [ShadInputGroupAddon], matching shadcn/ui `InputGroupText`.
class ShadInputGroupText extends StatelessWidget {
  const ShadInputGroupText({
    super.key,
    this.child,
    this.text,
    this.leading,
    this.trailing,
    this.style,
    this.gap = 6.0,
  }) : assert(
          (child != null) != (text != null),
          'Provide either child or text, but not both.',
        );

  final Widget? child;
  final String? text;
  final Widget? leading;
  final Widget? trailing;
  final TextStyle? style;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.body,
          color: colors.mutedForeground,
        )
        .merge(style);

    final mainWidget = child ?? Text(text!);
    final Widget content = (leading != null || trailing != null)
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: gap,
            children: [
              ?leading,
              mainWidget,
              ?trailing,
            ],
          )
        : mainWidget;

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      child: IconTheme(
        data: IconThemeData(color: colors.mutedForeground, size: 16.0),
        child: content,
      ),
    );
  }
}

/// Borderless single-line input bound to an enclosing [ShadInputGroup] for
/// unified focus and validation ring coordination, matching shadcn/ui
/// `InputGroupInput`.
class ShadInputGroupInput extends StatefulWidget {
  const ShadInputGroupInput({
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
    this.height,
    this.padding,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.style,
    this.placeholderStyle,
    this.semanticLabel,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onTap;
  final bool enabled;
  final bool readOnly;
  final bool invalid;
  final bool obscureText;
  final String obscuringCharacter;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool enableSuggestions;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final bool autofocus;
  final FocusNode? focusNode;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final TextAlign textAlign;
  final TextDirection? textDirection;
  final TextStyle? style;
  final TextStyle? placeholderStyle;
  final String? semanticLabel;

  @override
  State<ShadInputGroupInput> createState() => _ShadInputGroupInputState();
}

class _ShadInputGroupInputState extends State<ShadInputGroupInput> {
  FocusNode? _internalFocusNode;
  ShadInputGroupScope? _scope;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _effectiveFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = ShadInputGroupScope.maybeOf(context);
    if (_scope != nextScope) {
      _scope?.unregisterControlFocusNode(_effectiveFocusNode);
      _scope = nextScope;
      _scope?.registerControlFocusNode(_effectiveFocusNode);
    }
    _syncInvalidToScope();
  }

  @override
  void didUpdateWidget(ShadInputGroupInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      final oldNode = oldWidget.focusNode ?? _internalFocusNode;
      oldNode?.removeListener(_handleFocusChange);
      if (oldNode != null) {
        _scope?.unregisterControlFocusNode(oldNode);
      }
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
      _effectiveFocusNode.addListener(_handleFocusChange);
      _scope?.registerControlFocusNode(_effectiveFocusNode);
      _handleFocusChange();
    }
    if (oldWidget.invalid != widget.invalid) {
      _syncInvalidToScope();
    }
  }

  void _syncInvalidToScope() {
    final scope = _scope;
    if (scope == null) return;
    if (widget.invalid != scope.invalid && widget.invalid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scope?.setControlInvalid(widget.invalid);
      });
    } else if (!widget.invalid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scope?.setControlInvalid(false);
      });
    }
  }

  void _handleFocusChange() {
    _scope?.setControlFocused(_effectiveFocusNode.hasFocus);
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _scope?.unregisterControlFocusNode(_effectiveFocusNode);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = ShadInputGroupScope.maybeOf(context);
    final effectiveEnabled = widget.enabled && !(scope?.disabled ?? false);

    final effectivePadding = widget.padding ??
        EdgeInsetsDirectional.fromSTEB(
          (scope?.hasInlineStart ?? false) ? 6.0 : 12.0,
          0.0,
          (scope?.hasInlineEnd ?? false) ? 6.0 : 12.0,
          0.0,
        );

    return ShadInput(
      controller: widget.controller,
      initialValue: widget.initialValue,
      placeholder: widget.placeholder,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onTap: widget.onTap,
      enabled: effectiveEnabled,
      readOnly: widget.readOnly,
      invalid: widget.invalid,
      obscureText: widget.obscureText,
      obscuringCharacter: widget.obscuringCharacter,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      inputFormatters: widget.inputFormatters,
      maxLength: widget.maxLength,
      autofocus: widget.autofocus,
      focusNode: _effectiveFocusNode,
      height: widget.height,
      padding: effectivePadding,
      borderless: true,
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      style: widget.style,
      placeholderStyle: widget.placeholderStyle,
      semanticLabel: widget.semanticLabel,
    );
  }
}

/// Borderless multi-line textarea bound to an enclosing [ShadInputGroup] for
/// unified focus and validation ring coordination, matching shadcn/ui
/// `InputGroupTextarea`.
class ShadInputGroupTextarea extends StatefulWidget {
  const ShadInputGroupTextarea({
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
    this.style,
    this.placeholderStyle,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.scrollController,
    this.semanticLabel,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int? minLines;
  final int? maxLines;
  final bool disabled;
  final bool readOnly;
  final bool invalid;
  final int? maxLength;
  final bool autofocus;
  final FocusNode? focusNode;
  final EdgeInsetsGeometry? padding;
  final TextStyle? style;
  final TextStyle? placeholderStyle;
  final TextAlign textAlign;
  final TextDirection? textDirection;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ScrollController? scrollController;
  final String? semanticLabel;

  @override
  State<ShadInputGroupTextarea> createState() => _ShadInputGroupTextareaState();
}

class _ShadInputGroupTextareaState extends State<ShadInputGroupTextarea> {
  FocusNode? _internalFocusNode;
  ShadInputGroupScope? _scope;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _effectiveFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = ShadInputGroupScope.maybeOf(context);
    if (_scope != nextScope) {
      _scope?.unregisterControlFocusNode(_effectiveFocusNode);
      _scope = nextScope;
      _scope?.registerControlFocusNode(_effectiveFocusNode);
    }
    _syncInvalidToScope();
  }

  @override
  void didUpdateWidget(ShadInputGroupTextarea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      final oldNode = oldWidget.focusNode ?? _internalFocusNode;
      oldNode?.removeListener(_handleFocusChange);
      if (oldNode != null) {
        _scope?.unregisterControlFocusNode(oldNode);
      }
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
      _effectiveFocusNode.addListener(_handleFocusChange);
      _scope?.registerControlFocusNode(_effectiveFocusNode);
      _handleFocusChange();
    }
    if (oldWidget.invalid != widget.invalid) {
      _syncInvalidToScope();
    }
  }

  void _syncInvalidToScope() {
    final scope = _scope;
    if (scope == null) return;
    if (widget.invalid != scope.invalid && widget.invalid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scope?.setControlInvalid(widget.invalid);
      });
    } else if (!widget.invalid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scope?.setControlInvalid(false);
      });
    }
  }

  void _handleFocusChange() {
    _scope?.setControlFocused(_effectiveFocusNode.hasFocus);
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _scope?.unregisterControlFocusNode(_effectiveFocusNode);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = ShadInputGroupScope.maybeOf(context);
    final effectiveDisabled = widget.disabled || (scope?.disabled ?? false);

    return ShadTextarea(
      controller: widget.controller,
      initialValue: widget.initialValue,
      placeholder: widget.placeholder,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      disabled: effectiveDisabled,
      readOnly: widget.readOnly,
      invalid: widget.invalid,
      maxLength: widget.maxLength,
      autofocus: widget.autofocus,
      focusNode: _effectiveFocusNode,
      padding: widget.padding ??
          const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      borderless: true,
      style: widget.style,
      placeholderStyle: widget.placeholderStyle,
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      scrollController: widget.scrollController,
      semanticLabel: widget.semanticLabel,
    );
  }
}
