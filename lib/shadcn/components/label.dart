import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Accessible form label associated with controls, matching shadcn/ui `Label`.
class ShadLabel extends StatelessWidget {
  const ShadLabel({
    super.key,
    this.child,
    this.text,
    this.disabled = false,
    this.required = false,
    this.onTap,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.padding,
    this.semanticLabel,
  }) : assert(
          (child != null) != (text != null),
          'Provide either child or text, but not both.',
        );

  final Widget? child;
  final String? text;

  /// Renders the label at reduced opacity and blocks interaction.
  final bool disabled;

  /// Appends a destructive-colored `*` indicator at the inline end.
  final bool required;

  /// Optional callback invoked when the label is tapped (ignored when [disabled]).
  final VoidCallback? onTap;

  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.label,
          color: theme.colors.foreground,
        )
        .merge(style);

    Widget content = DefaultTextStyle.merge(
      style: effectiveStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      child: child ??
          Text(
            text!,
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: overflow,
          ),
    );

    if (required) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 2.0,
        children: [
          Flexible(child: content),
          ExcludeSemantics(
            child: Text(
              '*',
              style: effectiveStyle.copyWith(color: theme.colors.destructive),
            ),
          ),
        ],
      );
    }

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    if (disabled) {
      content = Opacity(
        opacity: 0.5,
        child: MouseRegion(
          cursor: SystemMouseCursors.forbidden,
          child: content,
        ),
      );
    } else if (onTap != null) {
      content = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: content,
        ),
      );
    }

    return Semantics(
      label: semanticLabel,
      enabled: !disabled,
      onTap: (!disabled && onTap != null) ? onTap : null,
      child: content,
    );
  }
}
