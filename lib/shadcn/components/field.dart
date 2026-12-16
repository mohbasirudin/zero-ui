import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import 'label.dart';
import 'separator.dart';

/// Layout orientation for [ShadField].
enum ShadFieldOrientation {
  /// Stacks label, control, description, and error vertically (default).
  vertical,

  /// Aligns label/content and control side-by-side horizontally.
  horizontal,

  /// Automatically switches from vertical to horizontal when the enclosing
  /// [ShadFieldGroup] (or field itself) meets [ShadField.responsiveBreakpoint].
  responsive,
}

/// Visual typography variant for [ShadFieldLegend].
enum ShadFieldLegendVariant {
  /// Larger section legend heading (`16px`, `w500`).
  legend,

  /// Label-sized legend (`14px`, `w500`) useful for nested fieldsets.
  label,
}

/// Inherited container width information provided by [ShadFieldGroup] for
/// container-aware responsive [ShadField] layouts.
class _ShadFieldGroupScope extends InheritedWidget {
  const _ShadFieldGroupScope({
    required this.containerWidth,
    required this.responsiveBreakpoint,
    required super.child,
  });

  final double? containerWidth;
  final double responsiveBreakpoint;

  static _ShadFieldGroupScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadFieldGroupScope>();
  }

  @override
  bool updateShouldNotify(_ShadFieldGroupScope oldWidget) {
    return containerWidth != oldWidget.containerWidth ||
        responsiveBreakpoint != oldWidget.responsiveBreakpoint;
  }
}

/// Inherited state provided by [ShadField] to descendant [ShadFieldLabel],
/// [ShadFieldTitle], [ShadFieldDescription], and [ShadFieldError] widgets.
class ShadFieldScope extends InheritedWidget {
  const ShadFieldScope({
    super.key,
    required this.orientation,
    required this.invalid,
    required this.disabled,
    required super.child,
  });

  /// Effective resolved orientation (`vertical` or `horizontal`).
  final ShadFieldOrientation orientation;

  /// Whether the enclosing [ShadField] is in an invalid state.
  final bool invalid;

  /// Whether the enclosing [ShadField] is disabled.
  final bool disabled;

  static ShadFieldScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadFieldScope>();
  }

  static ShadFieldScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadFieldScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadFieldScope oldWidget) {
    return orientation != oldWidget.orientation ||
        invalid != oldWidget.invalid ||
        disabled != oldWidget.disabled;
  }
}

/// Semantic fieldset container that groups related form fields with a
/// [ShadFieldLegend] and optional [ShadFieldDescription], matching shadcn/ui
/// `FieldSet`.
class ShadFieldSet extends StatelessWidget {
  const ShadFieldSet({
    super.key,
    this.children,
    this.child,
    this.gap = 24.0,
    this.padding,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.semanticLabel,
  }) : assert(
          children != null || child != null,
          'Provide either children or child.',
        );

  final List<Widget>? children;
  final Widget? child;
  final double gap;
  final EdgeInsetsGeometry? padding;
  final CrossAxisAlignment crossAxisAlignment;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget content = child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: crossAxisAlignment,
          spacing: gap,
          children: children!,
        );

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: content,
    );
  }
}

/// Legend heading for a [ShadFieldSet], matching shadcn/ui `FieldLegend`.
///
/// Supports [ShadFieldLegendVariant.legend] (`16px` medium) and
/// [ShadFieldLegendVariant.label] (`14px` medium).
class ShadFieldLegend extends StatelessWidget {
  const ShadFieldLegend({
    super.key,
    this.child,
    this.text,
    this.variant = ShadFieldLegendVariant.legend,
    this.style,
    this.textAlign,
    this.padding,
    this.semanticLabel,
  }) : assert(
          (child != null) != (text != null),
          'Provide either child or text, but not both.',
        );

  final Widget? child;
  final String? text;
  final ShadFieldLegendVariant variant;
  final TextStyle? style;
  final TextAlign? textAlign;
  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final baseStyle = switch (variant) {
      ShadFieldLegendVariant.legend => const TextStyle(
          fontSize: 16.0,
          fontWeight: FontWeight.w500,
          height: 1.3,
        ),
      ShadFieldLegendVariant.label => theme.typography.label,
    };

    final effectiveStyle = theme.typography
        .resolve(baseStyle, color: theme.colors.foreground)
        .merge(style);

    Widget content = DefaultTextStyle.merge(
      style: effectiveStyle,
      textAlign: textAlign ?? TextAlign.start,
      child: child ?? Text(text!, textAlign: textAlign),
    );

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    return Semantics(
      header: true,
      label: semanticLabel,
      child: content,
    );
  }
}

/// Stacks related [ShadField] components and provides container-query width
/// information for [ShadFieldOrientation.responsive] children, matching
/// shadcn/ui `FieldGroup`.
class ShadFieldGroup extends StatelessWidget {
  const ShadFieldGroup({
    super.key,
    this.children,
    this.child,
    this.gap = 24.0,
    this.responsiveBreakpoint = 448.0,
    this.padding,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.semanticLabel,
  }) : assert(
          children != null || child != null,
          'Provide either children or child.',
        );

  final List<Widget>? children;
  final Widget? child;
  final double gap;

  /// Width threshold (in logical pixels) at which descendant responsive
  /// [ShadField] widgets switch from vertical to horizontal layout.
  /// Defaults to `448.0` (`@md` / `28rem`).
  final double responsiveBreakpoint;

  final EdgeInsetsGeometry? padding;
  final CrossAxisAlignment crossAxisAlignment;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget content = child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: crossAxisAlignment,
          spacing: gap,
          children: children!,
        );

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.hasBoundedWidth ? constraints.maxWidth : null;
        return Semantics(
          container: true,
          label: semanticLabel,
          child: _ShadFieldGroupScope(
            containerWidth: width,
            responsiveBreakpoint: responsiveBreakpoint,
            child: content,
          ),
        );
      },
    );
  }
}

/// Core wrapper for a single form field combining label, control, helper
/// description, and validation errors, matching shadcn/ui `Field`.
class ShadField extends StatelessWidget {
  const ShadField({
    super.key,
    this.orientation = ShadFieldOrientation.vertical,
    this.invalid = false,
    this.disabled = false,
    this.gap = 12.0,
    this.responsiveBreakpoint,
    this.crossAxisAlignment,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.padding,
    this.children,
    this.child,
    this.semanticLabel,
  }) : assert(
          children != null || child != null,
          'Provide either children or child.',
        );

  /// Controls whether children stack vertically, align horizontally, or switch
  /// responsively based on container width.
  final ShadFieldOrientation orientation;

  /// Switches the field and its descendant labels/titles into error styling.
  final bool invalid;

  /// Disables interaction and dims the field to 50% opacity.
  final bool disabled;

  /// Spacing between direct children (defaults to `12.0`, matching `gap-3`).
  final double gap;

  /// Optional width threshold override for [ShadFieldOrientation.responsive].
  final double? responsiveBreakpoint;

  final CrossAxisAlignment? crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;
  final EdgeInsetsGeometry? padding;
  final List<Widget>? children;
  final Widget? child;
  final String? semanticLabel;

  static ShadFieldScope of(BuildContext context) => ShadFieldScope.of(context);

  static ShadFieldScope? maybeOf(BuildContext context) =>
      ShadFieldScope.maybeOf(context);

  Widget _buildLayout(
    BuildContext context,
    ShadFieldOrientation resolved,
    bool hasBoundedWidth,
  ) {
    Widget body;
    if (child != null) {
      body = child!;
    } else if (resolved == ShadFieldOrientation.horizontal) {
      final items = children!;
      final hasFieldContent = items.any((w) => w is ShadFieldContent);
      final effectiveCross = crossAxisAlignment ??
          (hasFieldContent
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center);

      final rowChildren = <Widget>[];
      for (final item in items) {
        if (hasBoundedWidth && item is ShadFieldContent) {
          rowChildren.add(Expanded(child: item));
        } else if (hasBoundedWidth && item is ShadFieldLabel) {
          rowChildren.add(Flexible(fit: FlexFit.loose, child: item));
        } else {
          rowChildren.add(item);
        }
      }

      body = Row(
        mainAxisSize: hasBoundedWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: effectiveCross,
        children: _intersperse(rowChildren, SizedBox(width: gap)),
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.stretch,
        spacing: gap,
        children: children!,
      );
    }

    if (padding != null) {
      body = Padding(padding: padding!, child: body);
    }

    if (disabled) {
      body = ExcludeFocus(
        excluding: true,
        child: IgnorePointer(
          child: Opacity(opacity: 0.5, child: body),
        ),
      );
    }

    return Semantics(
      container: true,
      enabled: !disabled,
      label: semanticLabel,
      child: ShadFieldScope(
        orientation: resolved,
        invalid: invalid,
        disabled: disabled,
        child: body,
      ),
    );
  }

  static List<Widget> _intersperse(List<Widget> list, Widget spacer) {
    if (list.length <= 1) return list;
    final result = <Widget>[];
    for (var i = 0; i < list.length; i++) {
      if (i > 0) result.add(spacer);
      result.add(list[i]);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final groupScope = _ShadFieldGroupScope.maybeOf(context);
    final breakpoint =
        responsiveBreakpoint ?? groupScope?.responsiveBreakpoint ?? 448.0;

    if (orientation == ShadFieldOrientation.vertical) {
      return _buildLayout(context, ShadFieldOrientation.vertical, true);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedWidth = constraints.hasBoundedWidth;
        final ShadFieldOrientation resolved;
        if (orientation == ShadFieldOrientation.responsive) {
          final width = groupScope?.containerWidth ??
              (hasBoundedWidth ? constraints.maxWidth : 0.0);
          resolved = width >= breakpoint
              ? ShadFieldOrientation.horizontal
              : ShadFieldOrientation.vertical;
        } else {
          resolved = ShadFieldOrientation.horizontal;
        }
        return _buildLayout(context, resolved, hasBoundedWidth);
      },
    );
  }
}

/// Flex column that groups labels, titles, and descriptions alongside a
/// control in horizontal or responsive [ShadField] layouts, matching shadcn/ui
/// `FieldContent`.
class ShadFieldContent extends StatelessWidget {
  const ShadFieldContent({
    super.key,
    this.children,
    this.child,
    this.gap = 4.0,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  }) : assert(
          children != null || child != null,
          'Provide either children or child.',
        );

  final List<Widget>? children;
  final Widget? child;
  final double gap;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    if (child != null) return child!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      spacing: gap,
      children: children!,
    );
  }
}

/// Form label styled for both direct controls and Choice Card composition
/// (wrapping a nested [ShadField]), matching shadcn/ui `FieldLabel`.
class ShadFieldLabel extends StatelessWidget {
  const ShadFieldLabel({
    super.key,
    this.child,
    this.text,
    this.disabled = false,
    this.required = false,
    this.selected = false,
    this.invalid,
    this.onTap,
    this.style,
    this.padding,
    this.borderRadius,
    this.semanticLabel,
  }) : assert(
          (child != null) != (text != null),
          'Provide either child or text, but not both.',
        );

  final Widget? child;
  final String? text;
  final bool disabled;
  final bool required;

  /// Highlights the Choice Card border and subtle fill when wrapping a nested
  /// [ShadField].
  final bool selected;

  /// Optional explicit invalid override; falls back to enclosing [ShadField].
  final bool? invalid;

  final VoidCallback? onTap;
  final TextStyle? style;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final fieldScope = ShadFieldScope.maybeOf(context);
    final isInvalid = invalid ?? fieldScope?.invalid ?? false;
    final fieldAlreadyDisabled = fieldScope?.disabled ?? false;
    final effectiveDisabled = disabled || fieldAlreadyDisabled;

    // Choice Card mode when wrapping a nested ShadField.
    if (child is ShadField) {
      final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;
      return ShadInteractive(
        enabled: !effectiveDisabled,
        onTap: onTap,
        semanticLabel: semanticLabel,
        semanticSelected: selected,
        builder: (context, state) {
          final Color borderColor;
          if (isInvalid) {
            borderColor = colors.destructive;
          } else if (selected) {
            borderColor = colors.primary;
          } else if (state.focused) {
            borderColor = colors.ring;
          } else {
            borderColor = colors.border;
          }

          final Color bgColor = selected
              ? colors.primary.withValues(alpha: 0.05)
              : (state.hovered && onTap != null
                  ? colors.accent.withValues(alpha: 0.5)
                  : const Color(0x00000000));

          Widget card = AnimatedContainer(
            duration: theme.animationDuration,
            padding: padding ?? const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: effectiveRadius,
              border: Border.all(color: borderColor, width: 1.0),
              boxShadow: shadFocusRingShadows(
                theme,
                focused: state.focused,
                invalid: isInvalid,
              ),
            ),
            child: child,
          );

          if (disabled && !fieldAlreadyDisabled) {
            card = Opacity(opacity: 0.5, child: card);
          }

          return card;
        },
      );
    }

    final mergedStyle = isInvalid
        ? const TextStyle().copyWith(color: colors.destructive).merge(style)
        : style;

    return ShadLabel(
      text: text,
      disabled: disabled && !fieldAlreadyDisabled,
      required: required,
      onTap: effectiveDisabled ? null : onTap,
      style: mergedStyle,
      padding: padding,
      semanticLabel: semanticLabel,
      child: child,
    );
  }
}

/// Renders a label-styled title inside [ShadFieldContent], matching shadcn/ui
/// `FieldTitle`.
class ShadFieldTitle extends StatelessWidget {
  const ShadFieldTitle({
    super.key,
    this.child,
    this.text,
    this.style,
    this.textAlign,
  }) : assert(
          (child != null) != (text != null),
          'Provide either child or text, but not both.',
        );

  final Widget? child;
  final String? text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final fieldScope = ShadFieldScope.maybeOf(context);
    final isInvalid = fieldScope?.invalid ?? false;

    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.label,
          color: isInvalid ? theme.colors.destructive : theme.colors.foreground,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      textAlign: textAlign ?? TextAlign.start,
      child: child ?? Text(text!, textAlign: textAlign),
    );
  }
}

/// Helper text slot for a [ShadField] or [ShadFieldSet], matching shadcn/ui
/// `FieldDescription`.
class ShadFieldDescription extends StatelessWidget {
  const ShadFieldDescription({
    super.key,
    this.child,
    this.text,
    this.style,
    this.textAlign,
  }) : assert(
          (child != null) != (text != null),
          'Provide either child or text, but not both.',
        );

  final Widget? child;
  final String? text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.muted,
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      textAlign: textAlign ?? TextAlign.start,
      child: child ?? Text(text!, textAlign: textAlign),
    );
  }
}

/// Visual divider to separate sections inside a [ShadFieldGroup], optionally
/// displaying a centered [label] or [child], matching shadcn/ui
/// `FieldSeparator`.
class ShadFieldSeparator extends StatelessWidget {
  const ShadFieldSeparator({
    super.key,
    this.label,
    this.child,
    this.color,
    this.thickness = 1.0,
    this.margin = const EdgeInsets.symmetric(vertical: 4.0),
    this.labelPadding = const EdgeInsets.symmetric(horizontal: 8.0),
    this.style,
  }) : assert(
          label == null || child == null,
          'Provide either label or child, not both.',
        );

  final String? label;
  final Widget? child;
  final Color? color;
  final double thickness;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry labelPadding;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final hasContent = label != null || child != null;

    if (!hasContent) {
      return ShadSeparator.horizontal(
        color: color,
        thickness: thickness,
        margin: margin,
      );
    }

    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.bodySm,
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return Padding(
      padding: margin,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: ShadSeparator.horizontal(
              color: color,
              thickness: thickness,
            ),
          ),
          Padding(
            padding: labelPadding,
            child: DefaultTextStyle.merge(
              style: effectiveStyle,
              child: child ?? Text(label!),
            ),
          ),
          Expanded(
            child: ShadSeparator.horizontal(
              color: color,
              thickness: thickness,
            ),
          ),
        ],
      ),
    );
  }
}

/// Accessible validation error display supporting a single [message], a custom
/// [child], or an [errors] list with automatic deduplication and bullet-list
/// rendering, matching shadcn/ui `FieldError`.
class ShadFieldError extends StatelessWidget {
  const ShadFieldError({
    super.key,
    this.message,
    this.errors,
    this.child,
    this.style,
    this.textAlign,
  });

  /// Single validation error message.
  final String? message;

  /// List of error strings, `Map`s containing a `'message'` entry, or error
  /// objects. Null/empty entries are ignored and duplicates are removed while
  /// preserving order.
  final List<Object?>? errors;

  /// Custom error widget overriding [message] and [errors].
  final Widget? child;

  final TextStyle? style;
  final TextAlign? textAlign;

  List<String> _resolveMessages() {
    final seen = <String>{};
    final result = <String>[];

    void addCandidate(Object? entry) {
      if (entry == null) return;
      String? text;
      if (entry is String) {
        text = entry;
      } else if (entry is Map && entry['message'] is String) {
        text = entry['message'] as String;
      } else {
        text = entry.toString();
      }
      final trimmed = text.trim();
      if (trimmed.isNotEmpty && seen.add(trimmed)) {
        result.add(trimmed);
      }
    }

    addCandidate(message);
    if (errors != null) {
      for (final err in errors!) {
        addCandidate(err);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.body,
          color: theme.colors.destructive,
        )
        .merge(style);

    if (child != null) {
      return Semantics(
        liveRegion: true,
        container: true,
        child: DefaultTextStyle.merge(
          style: effectiveStyle,
          textAlign: textAlign ?? TextAlign.start,
          child: child!,
        ),
      );
    }

    final uniqueMessages = _resolveMessages();
    if (uniqueMessages.isEmpty) {
      return const SizedBox.shrink();
    }

    final Widget body;
    if (uniqueMessages.length == 1) {
      body = Text(
        uniqueMessages.first,
        style: effectiveStyle,
        textAlign: textAlign ?? TextAlign.start,
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4.0,
        children: [
          for (final msg in uniqueMessages)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6.0),
                  child: Text('•', style: effectiveStyle),
                ),
                Expanded(
                  child: Text(
                    msg,
                    style: effectiveStyle,
                    textAlign: textAlign ?? TextAlign.start,
                  ),
                ),
              ],
            ),
        ],
      );
    }

    return Semantics(
      liveRegion: true,
      container: true,
      child: body,
    );
  }
}
