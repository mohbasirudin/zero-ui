import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Size presets for [ShadCard], matching shadcn/ui `Card` (`default` and `sm`).
enum ShadCardSize { defaultSize, sm }

class _ShadCardScope extends InheritedWidget {
  const _ShadCardScope({
    required this.size,
    required this.spacing,
    required super.child,
  });

  final ShadCardSize size;
  final double spacing;

  static _ShadCardScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadCardScope>();
  }

  @override
  bool updateShouldNotify(_ShadCardScope oldWidget) {
    return size != oldWidget.size || spacing != oldWidget.spacing;
  }
}

/// Displays a surface container with composable header, content, and footer
/// sections, matching the shadcn/ui `Card` component.
///
/// Mirrors shadcn's `--card-spacing` CSS variable (`16px` for [ShadCardSize.defaultSize],
/// `12px` for [ShadCardSize.sm], or custom via [spacing]). Automatically
/// removes bottom root padding when the last child is a [ShadCardFooter] and
/// removes top root padding when [flushTop] is `true` or the first child is a
/// media image.
class ShadCard extends StatelessWidget {
  const ShadCard({
    super.key,
    this.children,
    this.child,
    this.header,
    this.content,
    this.footer,
    this.size = ShadCardSize.defaultSize,
    this.spacing,
    this.backgroundColor,
    this.borderColor,
    this.border,
    this.borderRadius,
    this.shadows,
    this.padding,
    this.width,
    this.maxWidth,
    this.clipBehavior = Clip.antiAlias,
    this.flushTop = false,
    this.semanticLabel,
  });

  /// Ordered list of card sections (e.g., cover image, [ShadCardHeader],
  /// [ShadCardContent], [ShadCardFooter]).
  final List<Widget>? children;

  /// Optional single child convenience alternative to [children].
  final Widget? child;

  /// Optional header convenience slot (placed before [content] and [footer]).
  final Widget? header;

  /// Optional main body convenience slot.
  final Widget? content;

  /// Optional footer convenience slot.
  final Widget? footer;

  /// Size preset controlling the default card spacing (`defaultSize` = 16px,
  /// `sm` = 12px).
  final ShadCardSize size;

  /// Explicit spacing override equivalent to `--card-spacing`.
  final double? spacing;

  /// Optional card background color override (defaults to `colors.card`).
  final Color? backgroundColor;

  /// Optional 1px outline ring color override (defaults to `colors.border`).
  final Color? borderColor;

  /// Optional full border override.
  final BoxBorder? border;

  /// Optional corner radius override (defaults to `theme.radii.borderRadiusXl`).
  final BorderRadiusGeometry? borderRadius;

  /// Optional elevation shadows.
  final List<BoxShadow>? shadows;

  /// Optional explicit outer padding around card children. When omitted, uses
  /// vertical `--card-spacing` with automatic zero bottom padding for
  /// [ShadCardFooter] and zero top padding for leading images / [flushTop].
  final EdgeInsetsGeometry? padding;

  /// Optional explicit card width.
  final double? width;

  /// Optional maximum width constraint (equivalent to `max-w-sm` / `max-w-xs`).
  final double? maxWidth;

  /// Clip behavior for rounded corners (`overflow-hidden rounded-xl`).
  final Clip clipBehavior;

  /// Removes top padding so leading media/images sit flush with the top edge.
  final bool flushTop;

  /// Optional accessibility label for the card container.
  final String? semanticLabel;

  /// Returns the effective `--card-spacing` value from the nearest ancestor
  /// [ShadCard], defaulting to `16.0` outside a card.
  static double spacingOf(BuildContext context) {
    return _ShadCardScope.maybeOf(context)?.spacing ?? 16.0;
  }

  /// Returns the [ShadCardSize] from the nearest ancestor [ShadCard],
  /// defaulting to [ShadCardSize.defaultSize] outside a card.
  static ShadCardSize sizeOf(BuildContext context) {
    return _ShadCardScope.maybeOf(context)?.size ?? ShadCardSize.defaultSize;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;

    final effectiveSpacing =
        spacing ??
        switch (size) {
          ShadCardSize.defaultSize => theme.spacing * 4.0,
          ShadCardSize.sm => theme.spacing * 3.0,
        };

    final items = <Widget>[?header, ?content, ?footer, ?child, ...?children];

    final startsWithMedia =
        flushTop ||
        (items.isNotEmpty && (items.first is Image || items.first is RawImage));
    final endsWithFooter = items.isNotEmpty && items.last is ShadCardFooter;

    final effectivePadding =
        padding ??
        EdgeInsets.only(
          top: startsWithMedia ? 0.0 : effectiveSpacing,
          bottom: endsWithFooter ? 0.0 : effectiveSpacing,
        );

    final spacedChildren = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final current = items[i];
      spacedChildren.add(current);
      if (i < items.length - 1) {
        final omitGap = current is ShadCardContent && current.removeBottomGap;
        if (!omitGap) {
          spacedChildren.add(SizedBox(height: effectiveSpacing));
        }
      }
    }

    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusXl;
    final effectiveBorder =
        border ?? Border.all(color: borderColor ?? colors.border, width: 1.0);

    Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: spacedChildren,
    );

    if (effectivePadding != EdgeInsets.zero) {
      body = Padding(padding: effectivePadding, child: body);
    }

    Widget cardSurface = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.card,
        borderRadius: effectiveRadius,
        border: effectiveBorder,
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: effectiveRadius,
        clipBehavior: clipBehavior,
        child: DefaultTextStyle.merge(
          style: theme.typography.resolve(
            theme.typography.body,
            color: colors.cardForeground,
          ),
          child: body,
        ),
      ),
    );

    cardSurface = _ShadCardScope(
      size: size,
      spacing: effectiveSpacing,
      child: cardSurface,
    );

    if (width != null) {
      cardSurface = SizedBox(width: width, child: cardSurface);
    } else if (maxWidth != null) {
      cardSurface = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth!),
        child: cardSurface,
      );
    }

    if (semanticLabel != null) {
      cardSurface = Semantics(
        container: true,
        label: semanticLabel,
        child: cardSurface,
      );
    }

    return cardSurface;
  }
}

/// Header section of a [ShadCard] holding a [ShadCardTitle], optional
/// [ShadCardDescription], and optional [ShadCardAction].
///
/// Any [ShadCardAction] (whether passed via [action] or placed anywhere inside
/// [children]) is automatically aligned to the top-end corner of the header
/// (top-right in LTR, top-left in RTL), spanning across both title and
/// description rows exactly like shadcn's CSS grid layout.
class ShadCardHeader extends StatelessWidget {
  const ShadCardHeader({
    super.key,
    this.title,
    this.description,
    this.action,
    this.children,
    this.padding,
    this.gap = 4.0,
    this.actionGap = 8.0,
    this.showBorder = false,
    this.borderColor,
  });

  /// Optional title slot (typically a [ShadCardTitle]).
  final Widget? title;

  /// Optional description slot (typically a [ShadCardDescription]).
  final Widget? description;

  /// Optional top-end action slot (typically a [ShadCardAction] or button).
  final Widget? action;

  /// Optional composable children list (`ShadCardTitle`, `ShadCardDescription`,
  /// `ShadCardAction`).
  final List<Widget>? children;

  /// Optional padding override. Defaults to horizontal `--card-spacing` (plus
  /// bottom `--card-spacing` when [showBorder] is `true`).
  final EdgeInsetsGeometry? padding;

  /// Vertical gap between title and description. Defaults to `4.0` (`gap-1`).
  final double gap;

  /// Horizontal gap between the text column and the top-end action.
  final double actionGap;

  /// Renders a bottom divider border when `true`.
  final bool showBorder;

  /// Optional bottom border color override (defaults to `colors.border`).
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cardSpacing = ShadCard.spacingOf(context);

    final mainItems = <Widget>[];
    final actionItems = <Widget>[];

    if (title != null) mainItems.add(title!);
    if (description != null) mainItems.add(description!);
    if (action != null) actionItems.add(action!);

    if (children != null) {
      for (final child in children!) {
        if (child is ShadCardAction) {
          actionItems.add(child);
        } else {
          mainItems.add(child);
        }
      }
    }

    final spacedMain = <Widget>[];
    for (var i = 0; i < mainItems.length; i++) {
      if (i > 0) spacedMain.add(SizedBox(height: gap));
      spacedMain.add(mainItems[i]);
    }

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: spacedMain,
    );

    if (actionItems.isNotEmpty) {
      final Widget trailingAction = actionItems.length == 1
          ? actionItems.first
          : Row(mainAxisSize: MainAxisSize.min, children: actionItems);
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: content),
          SizedBox(width: actionGap),
          trailingAction,
        ],
      );
    }

    final effectivePadding =
        padding ??
        EdgeInsets.only(
          left: cardSpacing,
          right: cardSpacing,
          bottom: showBorder ? cardSpacing : 0.0,
        );

    Widget header = Padding(padding: effectivePadding, child: content);

    if (showBorder) {
      header = DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: borderColor ?? theme.colors.border,
              width: 1.0,
            ),
          ),
        ),
        child: header,
      );
    }

    return header;
  }
}

/// Title displayed inside a [ShadCardHeader], matching shadcn/ui `CardTitle`.
class ShadCardTitle extends StatelessWidget {
  const ShadCardTitle({
    super.key,
    required this.child,
    this.style,
    this.semanticHeader = true,
  });

  final Widget child;
  final TextStyle? style;
  final bool semanticHeader;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cardSize = ShadCard.sizeOf(context);
    final fontSize = cardSize == ShadCardSize.sm ? 14.0 : 16.0;

    final effectiveStyle = theme.typography
        .resolve(
          TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            height: 1.35,
            letterSpacing: -0.2,
          ),
          color: theme.colors.cardForeground,
        )
        .merge(style);

    Widget result = DefaultTextStyle.merge(style: effectiveStyle, child: child);

    if (semanticHeader) {
      result = Semantics(header: true, child: result);
    }

    return result;
  }
}

/// Helper text displayed beneath [ShadCardTitle], matching shadcn/ui
/// `CardDescription`.
class ShadCardDescription extends StatelessWidget {
  const ShadCardDescription({super.key, required this.child, this.style});

  final Widget child;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(theme.typography.muted, color: theme.colors.mutedForeground)
        .merge(style);

    return DefaultTextStyle.merge(style: effectiveStyle, child: child);
  }
}

/// Places an action (such as a link button or badge) in the top-end corner of
/// [ShadCardHeader], matching shadcn/ui `CardAction`.
class ShadCardAction extends StatelessWidget {
  const ShadCardAction({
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

/// Main body container of a [ShadCard], matching shadcn/ui `CardContent`.
class ShadCardContent extends StatelessWidget {
  const ShadCardContent({
    super.key,
    required this.child,
    this.padding,
    this.edgeToEdge = false,
    this.removeBottomGap = false,
  });

  final Widget child;

  /// Optional padding override. Defaults to horizontal `--card-spacing`, or
  /// [EdgeInsets.zero] when [edgeToEdge] is `true`.
  final EdgeInsetsGeometry? padding;

  /// Removes horizontal inset so content spans edge-to-edge inside the card.
  final bool edgeToEdge;

  /// When `true`, signals [ShadCard] to omit the spacing gap immediately after
  /// this section (equivalent to `-mb-(--card-spacing)` above a footer).
  final bool removeBottomGap;

  @override
  Widget build(BuildContext context) {
    final cardSpacing = ShadCard.spacingOf(context);
    final effectivePadding =
        padding ??
        (edgeToEdge
            ? EdgeInsets.zero
            : EdgeInsets.symmetric(horizontal: cardSpacing));

    if (effectivePadding == EdgeInsets.zero) {
      return child;
    }

    return Padding(padding: effectivePadding, child: child);
  }
}

/// Bottom footer bar of a [ShadCard], matching shadcn/ui `CardFooter`
/// (`border-t bg-muted/50 p-(--card-spacing)`).
class ShadCardFooter extends StatelessWidget {
  const ShadCardFooter({
    super.key,
    this.children,
    this.child,
    this.direction = Axis.horizontal,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment,
    this.gap = 8.0,
    this.padding,
    this.backgroundColor,
    this.showBorder = true,
    this.borderColor,
  });

  /// List of footer widgets laid out along [direction] with [gap] spacing.
  final List<Widget>? children;

  /// Optional single footer child alternative to [children].
  final Widget? child;

  /// Layout axis for [children]. Use [Axis.vertical] for stacked full-width
  /// buttons (equivalent to `flex-col gap-2`).
  final Axis direction;

  /// Main-axis alignment for [children] (e.g., [MainAxisAlignment.end]).
  final MainAxisAlignment mainAxisAlignment;

  /// Cross-axis alignment override. Defaults to [CrossAxisAlignment.center]
  /// for horizontal footers and [CrossAxisAlignment.stretch] for vertical
  /// footers.
  final CrossAxisAlignment? crossAxisAlignment;

  /// Spacing between items in [children]. Defaults to `8.0` (`gap-2`).
  final double gap;

  /// Inner padding override. Defaults to `EdgeInsets.all(--card-spacing)`.
  final EdgeInsetsGeometry? padding;

  /// Footer background color override. Defaults to `colors.muted` at 50% alpha.
  final Color? backgroundColor;

  /// Displays a 1px top border separating the footer from card content.
  final bool showBorder;

  /// Top border color override (defaults to `colors.border`).
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final cardSpacing = ShadCard.spacingOf(context);

    final effectivePadding = padding ?? EdgeInsets.all(cardSpacing);
    final effectiveBg = backgroundColor ?? colors.muted.withValues(alpha: 0.5);

    Widget content;
    if (children != null) {
      final spaced = <Widget>[];
      for (var i = 0; i < children!.length; i++) {
        if (i > 0) {
          spaced.add(
            direction == Axis.horizontal
                ? SizedBox(width: gap)
                : SizedBox(height: gap),
          );
        }
        spaced.add(children![i]);
      }

      final hasFlexChild = children!.any((c) => c is Flexible);
      if (direction == Axis.horizontal && !hasFlexChild) {
        // Wraps onto new lines instead of overflowing on narrow screens.
        content = Wrap(
          alignment: switch (mainAxisAlignment) {
            MainAxisAlignment.start => WrapAlignment.start,
            MainAxisAlignment.end => WrapAlignment.end,
            MainAxisAlignment.center => WrapAlignment.center,
            MainAxisAlignment.spaceBetween => WrapAlignment.spaceBetween,
            MainAxisAlignment.spaceAround => WrapAlignment.spaceAround,
            MainAxisAlignment.spaceEvenly => WrapAlignment.spaceEvenly,
          },
          crossAxisAlignment: switch (crossAxisAlignment) {
            CrossAxisAlignment.start => WrapCrossAlignment.start,
            CrossAxisAlignment.end => WrapCrossAlignment.end,
            _ => WrapCrossAlignment.center,
          },
          spacing: gap,
          runSpacing: gap,
          children: children!,
        );
      } else if (direction == Axis.horizontal) {
        content = Row(
          mainAxisAlignment: mainAxisAlignment,
          crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.center,
          children: spaced,
        );
      } else {
        content = Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: mainAxisAlignment,
          crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.stretch,
          children: spaced,
        );
      }
    } else {
      content = child ?? const SizedBox.shrink();
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: effectiveBg,
        border: showBorder
            ? Border(
                top: BorderSide(
                  color: borderColor ?? colors.border,
                  width: 1.0,
                ),
              )
            : null,
      ),
      child: Padding(padding: effectivePadding, child: content),
    );
  }
}
