import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_icons.dart';

/// Visual style variants for [ShadAlert], matching shadcn/ui `Alert`.
enum ShadAlertVariant {
  defaultVariant,
  destructive,
}

class _ShadAlertScope extends InheritedWidget {
  const _ShadAlertScope({
    required this.variant,
    required this.foregroundColor,
    required this.hasCustomForeground,
    required super.child,
  });

  final ShadAlertVariant variant;
  final Color foregroundColor;
  final bool hasCustomForeground;

  static _ShadAlertScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadAlertScope>();
  }

  @override
  bool updateShouldNotify(_ShadAlertScope oldWidget) {
    return variant != oldWidget.variant ||
        foregroundColor != oldWidget.foregroundColor ||
        hasCustomForeground != oldWidget.hasCustomForeground;
  }
}

/// Displays a callout for user attention, matching the shadcn/ui `Alert`
/// component.
///
/// Supports [ShadAlertVariant.defaultVariant] and [ShadAlertVariant.destructive]
/// variants, named composition slots ([icon], [title], [description], [action]),
/// or ordered [children] (`ShadIcon`, [ShadAlertTitle], [ShadAlertDescription],
/// [ShadAlertAction]), custom color overrides, semantic live-region support,
/// and full RTL mirroring.
class ShadAlert extends StatelessWidget {
  const ShadAlert({
    super.key,
    this.variant = ShadAlertVariant.defaultVariant,
    this.icon,
    this.title,
    this.description,
    this.action,
    this.children,
    this.backgroundColor,
    this.borderColor,
    this.foregroundColor,
    this.borderRadius,
    this.padding,
    this.width,
    this.maxWidth,
    this.gap = 4.0,
    this.iconGap = 12.0,
    this.actionGap = 12.0,
    this.liveRegion = true,
    this.semanticLabel,
  });

  /// Visual variant (`defaultVariant` or `destructive`).
  final ShadAlertVariant variant;

  /// Optional leading icon widget displayed at inline-start.
  final Widget? icon;

  /// Optional title slot (typically a [ShadAlertTitle]).
  final Widget? title;

  /// Optional description slot (typically a [ShadAlertDescription]).
  final Widget? description;

  /// Optional action slot aligned to the top-end corner (typically a
  /// [ShadAlertAction]).
  final Widget? action;

  /// Optional composable children list (`ShadIcon`, [ShadAlertTitle],
  /// [ShadAlertDescription], [ShadAlertAction]).
  final List<Widget>? children;

  /// Optional background color override (defaults to `colors.card`).
  final Color? backgroundColor;

  /// Optional border color override.
  final Color? borderColor;

  /// Optional foreground color override for icon, title, and description.
  final Color? foregroundColor;

  /// Optional corner radius override (defaults to `theme.radii.borderRadiusLg`).
  final BorderRadiusGeometry? borderRadius;

  /// Optional inner padding override (defaults to `16px` horizontal, `12px`
  /// vertical).
  final EdgeInsetsGeometry? padding;

  /// Optional explicit width.
  final double? width;

  /// Optional maximum width constraint.
  final double? maxWidth;

  /// Vertical gap between title and description. Defaults to `4.0`.
  final double gap;

  /// Horizontal gap between the leading icon and the content column.
  final double iconGap;

  /// Horizontal gap between the content column and the trailing action.
  final double actionGap;

  /// Whether assistive technologies should announce this alert as a live
  /// region (`role="alert"`). Defaults to `true`.
  final bool liveRegion;

  /// Optional semantic label for screen readers.
  final String? semanticLabel;

  bool _isIconWidget(Widget widget) => widget is ShadIcon || widget is Icon;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isDestructive = variant == ShadAlertVariant.destructive;

    final effectiveBg = backgroundColor ?? colors.card;
    final effectiveFg = foregroundColor ??
        (isDestructive ? colors.destructive : colors.cardForeground);
    final effectiveBorderColor = borderColor ??
        (isDestructive
            ? colors.destructive.withValues(alpha: 0.5)
            : colors.border);
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusLg;
    final effectivePadding = padding ??
        const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0);

    Widget? resolvedIcon = icon;
    final bodyItems = <Widget>[];
    final actionItems = <Widget>[];

    if (title != null) bodyItems.add(title!);
    if (description != null) bodyItems.add(description!);
    if (action != null) actionItems.add(action!);

    if (children != null) {
      for (final child in children!) {
        if (child is ShadAlertAction) {
          actionItems.add(child);
        } else if (resolvedIcon == null &&
            bodyItems.isEmpty &&
            _isIconWidget(child)) {
          resolvedIcon = child;
        } else {
          bodyItems.add(child);
        }
      }
    }

    final spacedBody = <Widget>[];
    for (var i = 0; i < bodyItems.length; i++) {
      if (i > 0) spacedBody.add(SizedBox(height: gap));
      spacedBody.add(bodyItems[i]);
    }

    final contentColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: spacedBody,
    );

    final rowChildren = <Widget>[];
    if (resolvedIcon != null) {
      rowChildren.add(
        Padding(
          padding: const EdgeInsets.only(top: 2.0),
          child: IconTheme(
            data: IconThemeData(
              size: 16.0,
              color: effectiveFg,
            ),
            child: resolvedIcon,
          ),
        ),
      );
      rowChildren.add(SizedBox(width: iconGap));
    }

    rowChildren.add(Expanded(child: contentColumn));

    if (actionItems.isNotEmpty) {
      rowChildren.add(SizedBox(width: actionGap));
      rowChildren.add(
        actionItems.length == 1
            ? actionItems.first
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: actionItems,
              ),
      );
    }

    Widget alertBox = DecoratedBox(
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: effectiveRadius,
        border: Border.all(
          color: effectiveBorderColor,
          width: 1.0,
        ),
      ),
      child: Padding(
        padding: effectivePadding,
        child: DefaultTextStyle.merge(
          style: theme.typography.resolve(
            theme.typography.body,
            color: effectiveFg,
          ),
          child: IconTheme(
            data: IconThemeData(
              size: 16.0,
              color: effectiveFg,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rowChildren,
            ),
          ),
        ),
      ),
    );

    alertBox = _ShadAlertScope(
      variant: variant,
      foregroundColor: effectiveFg,
      hasCustomForeground: foregroundColor != null,
      child: alertBox,
    );

    if (width != null) {
      alertBox = SizedBox(width: width, child: alertBox);
    } else if (maxWidth != null) {
      alertBox = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth!),
        child: alertBox,
      );
    }

    return Semantics(
      container: true,
      liveRegion: liveRegion,
      label: semanticLabel,
      child: alertBox,
    );
  }
}

/// Title displayed inside a [ShadAlert], matching shadcn/ui `AlertTitle`.
class ShadAlertTitle extends StatelessWidget {
  const ShadAlertTitle({
    super.key,
    required this.child,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final Widget child;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadAlertScope.maybeOf(context);
    final fg = scope?.foregroundColor ?? theme.colors.cardForeground;

    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 14.0,
            fontWeight: FontWeight.w500,
            height: 1.35,
            letterSpacing: -0.15,
          ),
          color: fg,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      maxLines: maxLines,
      overflow: overflow,
      child: child,
    );
  }
}

/// Description displayed inside a [ShadAlert], matching shadcn/ui
/// `AlertDescription`.
class ShadAlertDescription extends StatelessWidget {
  const ShadAlertDescription({
    super.key,
    required this.child,
    this.style,
  });

  final Widget child;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadAlertScope.maybeOf(context);

    final Color textColor;
    if (scope != null && scope.hasCustomForeground) {
      textColor = scope.foregroundColor.withValues(alpha: 0.9);
    } else if (scope?.variant == ShadAlertVariant.destructive) {
      textColor = theme.colors.destructive.withValues(alpha: 0.9);
    } else {
      textColor = theme.colors.mutedForeground;
    }

    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 14.0,
            fontWeight: FontWeight.w400,
            height: 1.45,
          ),
          color: textColor,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      child: child,
    );
  }
}

/// Action slot aligned to the top-end corner of a [ShadAlert] (top-right in
/// LTR, top-left in RTL), matching shadcn/ui `AlertAction`.
class ShadAlertAction extends StatelessWidget {
  const ShadAlertAction({
    super.key,
    required this.child,
    this.alignment = AlignmentDirectional.topEnd,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      widthFactor: 1.0,
      heightFactor: 1.0,
      child: child,
    );
  }
}
