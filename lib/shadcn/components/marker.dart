import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_shimmer.dart';
import 'separator.dart';

/// Layout variants for [ShadMarker], matching shadcn/ui `Marker`.
enum ShadMarkerVariant {
  /// Inline marker for status updates, system notes, and actions.
  defaultVariant,

  /// Default marker alignment with a subtle bottom border under the row.
  border,

  /// Centered label flanked by decorative horizontal divider lines.
  separator,
}

/// Optional explicit ARIA/semantic role for [ShadMarker].
///
/// By default ([ShadMarkerRole.none]), a marker is presentational — including
/// labeled [ShadMarkerVariant.separator] markers so assistive tech reads their
/// text naturally. Use [ShadMarkerRole.status] (or `status: true`) for
/// streaming/in-progress announcements.
enum ShadMarkerRole {
  /// Presentational marker (default).
  none,

  /// Live status region (`role="status"`).
  status,

  /// Assertive live alert region (`role="alert"`).
  alert,

  /// Semantic divider (`role="separator"`), reserved for unlabeled dividers.
  separator,
}

/// Resolved visual tokens for a [ShadMarker] state, equivalent to shadcn/ui's
/// `markerVariants` helper for composing marker styles into custom widgets.
@immutable
class ShadMarkerStyle {
  const ShadMarkerStyle({
    required this.textStyle,
    required this.foregroundColor,
    required this.borderColor,
    required this.iconSize,
    required this.gap,
    required this.padding,
    this.border,
  });

  final TextStyle textStyle;
  final Color foregroundColor;
  final Color borderColor;
  final double iconSize;
  final double gap;
  final EdgeInsetsGeometry padding;
  final BoxBorder? border;
}

/// Computes [ShadMarkerStyle] for a given [variant] and interactive state —
/// equivalent to shadcn/ui's `markerVariants(...)`.
ShadMarkerStyle shadMarkerStyle(
  ShadThemeData theme, {
  ShadMarkerVariant variant = ShadMarkerVariant.defaultVariant,
  bool hovered = false,
  bool focused = false,
  Color? foregroundColor,
  Color? borderColor,
  EdgeInsetsGeometry? padding,
}) {
  final c = theme.colors;
  final fg = foregroundColor ?? (hovered ? c.foreground : c.mutedForeground);
  final resolvedBorderColor = borderColor ?? c.border;

  final defaultPadding = switch (variant) {
    ShadMarkerVariant.defaultVariant => EdgeInsets.zero,
    ShadMarkerVariant.border => const EdgeInsets.only(bottom: 12.0),
    ShadMarkerVariant.separator => EdgeInsets.zero,
  };

  final border = variant == ShadMarkerVariant.border
      ? Border(bottom: BorderSide(color: resolvedBorderColor, width: 1.0))
      : null;

  final textStyle = theme.typography.resolve(
    const TextStyle(
      fontSize: 12.0,
      fontWeight: FontWeight.w400,
      height: 1.35,
    ),
    color: fg,
  );

  return ShadMarkerStyle(
    textStyle: textStyle,
    foregroundColor: fg,
    borderColor: resolvedBorderColor,
    iconSize: 14.0,
    gap: 8.0,
    padding: padding ?? defaultPadding,
    border: border,
  );
}

class _ShadMarkerScope extends InheritedWidget {
  const _ShadMarkerScope({
    required this.variant,
    required this.foregroundColor,
    required this.shimmer,
    required this.iconSize,
    required super.child,
  });

  final ShadMarkerVariant variant;
  final Color foregroundColor;
  final bool shimmer;
  final double iconSize;

  static _ShadMarkerScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadMarkerScope>();
  }

  @override
  bool updateShouldNotify(_ShadMarkerScope oldWidget) {
    return variant != oldWidget.variant ||
        foregroundColor != oldWidget.foregroundColor ||
        shimmer != oldWidget.shimmer ||
        iconSize != oldWidget.iconSize;
  }
}

/// Displays an inline conversation marker, bordered status row, or labeled
/// separator with optional [ShadShimmer] streaming text and live status
/// semantics, matching the shadcn/ui `Marker` component.
class ShadMarker extends StatelessWidget {
  const ShadMarker({
    super.key,
    this.variant = ShadMarkerVariant.defaultVariant,
    this.status = false,
    this.role = ShadMarkerRole.none,
    this.shimmer = false,
    this.direction = Axis.horizontal,
    this.icon,
    this.content,
    this.child,
    this.children,
    this.onTap,
    this.onLongPress,
    this.disabled = false,
    this.isLink = false,
    this.focusNode,
    this.autofocus = false,
    this.cursor,
    this.gap,
    this.padding,
    this.foregroundColor,
    this.borderColor,
    this.semanticLabel,
    this.textDirection,
  });

  /// Layout variant (`defaultVariant`, `border`, or `separator`).
  final ShadMarkerVariant variant;

  /// Convenience flag setting live status region semantics (`role="status"`).
  final bool status;

  /// Explicit ARIA/semantic role (`none`, `status`, `alert`, `separator`).
  final ShadMarkerRole role;

  /// Applies [ShadShimmer] animation to descendant [ShadMarkerContent] when
  /// `true`.
  final bool shimmer;

  /// Arranges icon and content horizontally (`Axis.horizontal`, default) or
  /// stacks the icon above content (`Axis.vertical`).
  final Axis direction;

  /// Optional named icon slot (typically [ShadMarkerIcon]).
  final Widget? icon;

  /// Optional named content slot (typically [ShadMarkerContent]).
  final Widget? content;

  /// Optional single custom child.
  final Widget? child;

  /// Composable shadcn-style children (`[ShadMarkerIcon, ShadMarkerContent]`).
  final List<Widget>? children;

  /// Makes this marker interactive as a button or link when non-null.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool disabled;

  /// Exposes link semantics instead of button semantics when interactive.
  final bool isLink;

  final FocusNode? focusNode;
  final bool autofocus;
  final MouseCursor? cursor;
  final double? gap;
  final EdgeInsetsGeometry? padding;
  final Color? foregroundColor;
  final Color? borderColor;
  final String? semanticLabel;
  final TextDirection? textDirection;

  bool get _isLiveStatus =>
      status || role == ShadMarkerRole.status || role == ShadMarkerRole.alert;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final rawItems = <Widget>[
      ?icon,
      ?content,
      ?child,
      ...?children,
    ];

    Widget buildCluster(ShadMarkerStyle resolvedStyle) {
      final effectiveGap = gap ?? resolvedStyle.gap;
      final Widget cluster;
      if (rawItems.length == 1) {
        cluster = rawItems.first;
      } else if (direction == Axis.vertical) {
        cluster = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: effectiveGap,
          children: rawItems,
        );
      } else {
        cluster = Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: effectiveGap,
          children: [
            for (final item in rawItems)
              if (item is! ShadMarkerIcon && item is! Flexible)
                Flexible(fit: FlexFit.loose, child: item)
              else
                item,
          ],
        );
      }

      return _ShadMarkerScope(
        variant: variant,
        foregroundColor: resolvedStyle.foregroundColor,
        shimmer: shimmer,
        iconSize: resolvedStyle.iconSize,
        child: DefaultTextStyle.merge(
          style: resolvedStyle.textStyle,
          child: IconTheme(
            data: IconThemeData(
              size: resolvedStyle.iconSize,
              color: resolvedStyle.foregroundColor,
            ),
            child: cluster,
          ),
        ),
      );
    }

    Widget buildPresentation({
      required bool hovered,
      required bool focused,
    }) {
      final resolvedStyle = shadMarkerStyle(
        theme,
        variant: variant,
        hovered: hovered,
        focused: focused,
        foregroundColor: foregroundColor,
        borderColor: borderColor,
        padding: padding,
      );

      final Widget cluster = buildCluster(resolvedStyle);

      Widget body;
      switch (variant) {
        case ShadMarkerVariant.defaultVariant:
          body = Padding(padding: resolvedStyle.padding, child: cluster);
        case ShadMarkerVariant.border:
          body = Container(
            width: double.infinity,
            padding: resolvedStyle.padding,
            decoration: BoxDecoration(border: resolvedStyle.border),
            alignment: AlignmentDirectional.centerStart,
            child: cluster,
          );
        case ShadMarkerVariant.separator:
          final line = ExcludeSemantics(
            child: ShadSeparator.horizontal(
              color: resolvedStyle.borderColor,
              decorative: true,
            ),
          );
          final innerCluster = cluster;
          body = LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.hasBoundedWidth) {
                final maxLabelWidth = math.max(0.0, constraints.maxWidth - 48.0);
                return Padding(
                  padding: resolvedStyle.padding,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: 12.0,
                    children: [
                      Expanded(child: line),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxLabelWidth),
                        child: innerCluster,
                      ),
                      Expanded(child: line),
                    ],
                  ),
                );
              }
              return Padding(
                padding: resolvedStyle.padding,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 12.0,
                  children: [
                    SizedBox(width: 24.0, child: line),
                    innerCluster,
                    SizedBox(width: 24.0, child: line),
                  ],
                ),
              );
            },
          );
      }

      if (focused) {
        body = AnimatedContainer(
          duration:
              disableAnimations ? Duration.zero : theme.animationDuration,
          decoration: BoxDecoration(
            borderRadius: theme.radii.borderRadiusSm,
            boxShadow: shadFocusRingShadows(theme, focused: true),
          ),
          child: body,
        );
      }

      return body;
    }

    final isInteractive = onTap != null || onLongPress != null;
    Widget result;
    if (isInteractive) {
      result = ShadInteractive(
        enabled: !disabled,
        onTap: onTap,
        onLongPress: onLongPress,
        focusNode: focusNode,
        autofocus: autofocus,
        cursor: cursor ?? SystemMouseCursors.click,
        semanticLabel: semanticLabel,
        semanticButton: !isLink,
        builder: (context, state) {
          Widget rendered = buildPresentation(
            hovered: state.hovered || state.pressed,
            focused: state.focused,
          );
          if (state.disabled) {
            rendered = Opacity(opacity: 0.5, child: rendered);
          }
          return rendered;
        },
      );
      if (isLink) {
        result = Semantics(link: true, child: result);
      }
    } else {
      result = buildPresentation(hovered: false, focused: false);
    }

    if (_isLiveStatus) {
      result = Semantics(
        container: true,
        liveRegion: true,
        label: semanticLabel,
        child: result,
      );
    } else if (role == ShadMarkerRole.separator) {
      result = Semantics(
        container: true,
        label: semanticLabel ?? 'Separator',
        excludeSemantics: semanticLabel != null,
        child: result,
      );
    } else if (semanticLabel != null && !isInteractive) {
      result = Semantics(
        container: true,
        label: semanticLabel,
        child: result,
      );
    }

    if (textDirection != null) {
      result = Directionality(
        textDirection: textDirection!,
        child: result,
      );
    }

    return result;
  }
}

/// Decorative icon slot inside [ShadMarker], automatically excluded from
/// assistive technology (`aria-hidden`), matching shadcn/ui `MarkerIcon`.
class ShadMarkerIcon extends StatelessWidget {
  const ShadMarkerIcon({
    super.key,
    required this.child,
    this.size,
    this.color,
  });

  final Widget child;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadMarkerScope.maybeOf(context);
    final effectiveSize = size ?? scope?.iconSize ?? 14.0;
    final effectiveColor =
        color ?? scope?.foregroundColor ?? theme.colors.mutedForeground;

    return ExcludeSemantics(
      child: SizedBox(
        width: effectiveSize,
        height: effectiveSize,
        child: Center(
          child: IconTheme(
            data: IconThemeData(
              size: effectiveSize,
              color: effectiveColor,
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: effectiveColor),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Text content slot inside [ShadMarker] with optional [ShadShimmer] streaming
/// animation, matching shadcn/ui `MarkerContent`.
class ShadMarkerContent extends StatelessWidget {
  const ShadMarkerContent({
    super.key,
    this.text,
    this.child,
    this.shimmer,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  }) : assert(
          (text != null) != (child != null),
          'Provide either text or child, but not both.',
        );

  final String? text;
  final Widget? child;

  /// Explicitly enables or disables [ShadShimmer]. Falls back to the enclosing
  /// [ShadMarker.shimmer] value (defaults to `false`).
  final bool? shimmer;

  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadMarkerScope.maybeOf(context);
    final effectiveColor =
        scope?.foregroundColor ?? theme.colors.mutedForeground;
    final shouldShimmer = shimmer ?? scope?.shimmer ?? false;

    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w400,
            height: 1.35,
          ),
          color: effectiveColor,
        )
        .merge(style);

    Widget content = DefaultTextStyle.merge(
      style: effectiveStyle,
      maxLines: maxLines,
      overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
      textAlign: textAlign,
      child: child ??
          Text(
            text!,
            maxLines: maxLines,
            overflow: overflow,
            textAlign: textAlign,
          ),
    );

    if (shouldShimmer) {
      content = ShadShimmer(enabled: true, child: content);
    }

    return content;
  }
}
