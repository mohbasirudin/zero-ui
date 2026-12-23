import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Displays textual keyboard input or shortcuts, matching shadcn/ui `Kbd`.
class ShadKbd extends StatelessWidget {
  const ShadKbd({
    super.key,
    this.text,
    this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.bordered = false,
    this.borderRadius,
    this.padding = const EdgeInsets.symmetric(horizontal: 5.0, vertical: 2.0),
    this.minWidth = 20.0,
    this.minHeight = 20.0,
    this.style,
    this.semanticLabel,
  }) : assert(
         (text != null) != (child != null),
         'Provide either text or child, but not both.',
       );

  final String? text;
  final Widget? child;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final bool bordered;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry padding;
  final double minWidth;
  final double minHeight;
  final TextStyle? style;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveBg = backgroundColor ?? theme.colors.muted;
    final effectiveFg = foregroundColor ?? theme.colors.mutedForeground;
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusXs;
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.bodyXs.copyWith(
            fontWeight: FontWeight.w500,
            height: 1.0,
          ),
          color: effectiveFg,
        )
        .merge(style);

    Widget content = Container(
      constraints: BoxConstraints(minWidth: minWidth, minHeight: minHeight),
      padding: padding,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: effectiveRadius,
        border: (bordered || borderColor != null)
            ? Border.all(color: borderColor ?? theme.colors.border)
            : null,
      ),
      child: Center(
        widthFactor: 1.0,
        heightFactor: 1.0,
        child: IconTheme(
          data: IconThemeData(size: 12.0, color: effectiveFg),
          child: DefaultTextStyle(
            style: effectiveStyle,
            child: child ?? Text(text!),
          ),
        ),
      ),
    );

    if (semanticLabel != null) {
      content = Semantics(
        label: semanticLabel,
        excludeSemantics: true,
        child: content,
      );
    }

    return content;
  }
}

/// Groups multiple [ShadKbd] keys together, matching shadcn/ui `KbdGroup`.
class ShadKbdGroup extends StatelessWidget {
  const ShadKbdGroup({
    super.key,
    required this.children,
    this.gap = 4.0,
    this.separator,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.min,
    this.textDirection,
  });

  final List<Widget> children;

  /// Spacing between items (`gap-1` = 4px).
  final double gap;

  /// Optional separator widget interleaved between each item (e.g. `Text('+')`).
  final Widget? separator;

  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0 && separator != null) {
        items.add(separator!);
      }
      items.add(children[i]);
    }

    return DefaultTextStyle.merge(
      style: theme.typography.resolve(
        theme.typography.bodyXs,
        color: theme.colors.mutedForeground,
      ),
      child: items.any((w) => w is Flexible)
          ? Row(
              mainAxisSize: mainAxisSize,
              crossAxisAlignment: crossAxisAlignment,
              textDirection: textDirection,
              spacing: gap,
              children: items,
            )
          // Wraps long key combinations instead of overflowing on phones.
          : Wrap(
              crossAxisAlignment: switch (crossAxisAlignment) {
                CrossAxisAlignment.start => WrapCrossAlignment.start,
                CrossAxisAlignment.end => WrapCrossAlignment.end,
                _ => WrapCrossAlignment.center,
              },
              textDirection: textDirection,
              spacing: gap,
              runSpacing: gap,
              children: items,
            ),
    );
  }
}
