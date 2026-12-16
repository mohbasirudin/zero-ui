import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';

/// Visual treatment variants for [ShadBubble], matching all 7 shadcn/ui
/// `Bubble` variants.
enum ShadBubbleVariant {
  /// Strong primary bubble, typically for the current user.
  defaultVariant,

  /// Standard neutral bubble for conversation content.
  secondary,

  /// Lower-emphasis bubble for quiet supporting content.
  muted,

  /// Subtle primary-tinted bubble.
  tinted,

  /// Bordered bubble for secondary or rich content.
  outline,

  /// Unframed full-width content for assistant text or markdown.
  ghost,

  /// Destructive bubble for errors or failed actions.
  destructive,
}

/// Inline alignment for [ShadBubble], automatically mirroring in RTL layouts.
enum ShadBubbleAlign {
  start,
  end,
}

/// Vertical anchor edge for [ShadBubbleReactions].
enum ShadBubbleReactionsSide {
  top,
  bottom,
}

/// Inline alignment for [ShadBubbleReactions] along the bubble edge.
enum ShadBubbleReactionsAlign {
  start,
  end,
}

class _ShadBubbleGroupPositionScope extends InheritedWidget {
  const _ShadBubbleGroupPositionScope({
    required this.connectTop,
    required this.connectBottom,
    required super.child,
  });

  final bool connectTop;
  final bool connectBottom;

  static _ShadBubbleGroupPositionScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadBubbleGroupPositionScope>();
  }

  @override
  bool updateShouldNotify(_ShadBubbleGroupPositionScope oldWidget) {
    return connectTop != oldWidget.connectTop ||
        connectBottom != oldWidget.connectBottom;
  }
}

class _ShadBubbleScope extends InheritedWidget {
  const _ShadBubbleScope({
    required this.variant,
    required this.align,
    required this.borderRadius,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.border,
    required this.padding,
    required super.child,
  });

  final ShadBubbleVariant variant;
  final ShadBubbleAlign align;
  final BorderRadiusGeometry borderRadius;
  final Color backgroundColor;
  final Color foregroundColor;
  final BoxBorder? border;
  final EdgeInsetsGeometry padding;

  static _ShadBubbleScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadBubbleScope>();
  }

  @override
  bool updateShouldNotify(_ShadBubbleScope oldWidget) {
    return variant != oldWidget.variant ||
        align != oldWidget.align ||
        borderRadius != oldWidget.borderRadius ||
        backgroundColor != oldWidget.backgroundColor ||
        foregroundColor != oldWidget.foregroundColor ||
        border != oldWidget.border ||
        padding != oldWidget.padding;
  }
}

/// Displays framed conversational content with 7 visual variants, RTL-aware
/// start/end alignment, automatic 80% max-width (full width for `ghost`),
/// grouped corner radii inside [ShadBubbleGroup], and edge-anchored
/// [ShadBubbleReactions], matching the shadcn/ui `Bubble` component.
class ShadBubble extends StatelessWidget {
  const ShadBubble({
    super.key,
    this.variant = ShadBubbleVariant.defaultVariant,
    this.align = ShadBubbleAlign.start,
    this.maxWidth,
    this.maxWidthFactor,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.padding,
    this.content,
    this.reactions,
    this.child,
    this.children,
    this.semanticLabel,
    this.textDirection,
  });

  /// Visual variant of the bubble.
  final ShadBubbleVariant variant;

  /// Inline alignment (`start` or `end`), mirroring automatically in RTL.
  final ShadBubbleAlign align;

  /// Optional explicit max width in logical pixels. When omitted, framed
  /// variants cap at `80%` of container width and `ghost` spans `100%`.
  final double? maxWidth;

  /// Optional max width fraction (`0.0..1.0`) relative to available container
  /// width. Defaults to `1.0` for [ShadBubbleVariant.ghost] and `0.8`
  /// otherwise.
  final double? maxWidthFactor;

  final BorderRadiusGeometry? borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;

  /// Optional named content slot (typically [ShadBubbleContent]).
  final Widget? content;

  /// Optional named reactions slot (typically [ShadBubbleReactions]).
  final Widget? reactions;

  /// Single child widget (e.g., [ShadBubbleContent]).
  final Widget? child;

  /// Composable shadcn-style children (`[ShadBubbleContent, ShadBubbleReactions]`).
  final List<Widget>? children;

  final String? semanticLabel;
  final TextDirection? textDirection;

  BorderRadiusGeometry _computeGroupedRadius(
    _ShadBubbleGroupPositionScope? groupPos,
  ) {
    if (borderRadius != null) return borderRadius!;
    if (variant == ShadBubbleVariant.ghost) return BorderRadius.zero;

    const large = Radius.circular(18.0);
    const tight = Radius.circular(6.0);

    final connectTop = groupPos?.connectTop ?? false;
    final connectBottom = groupPos?.connectBottom ?? false;

    if (!connectTop && !connectBottom) {
      return const BorderRadiusDirectional.all(large);
    }

    if (align == ShadBubbleAlign.end) {
      return BorderRadiusDirectional.only(
        topStart: large,
        bottomStart: large,
        topEnd: connectTop ? tight : large,
        bottomEnd: connectBottom ? tight : large,
      );
    }

    return BorderRadiusDirectional.only(
      topStart: connectTop ? tight : large,
      bottomStart: connectBottom ? tight : large,
      topEnd: large,
      bottomEnd: large,
    );
  }

  ({Color bg, Color fg, BoxBorder? border}) _resolveColors(
    ShadThemeData theme,
  ) {
    final c = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    switch (variant) {
      case ShadBubbleVariant.defaultVariant:
        return (
          bg: backgroundColor ?? c.primary,
          fg: foregroundColor ?? c.primaryForeground,
          border: borderColor != null ? Border.all(color: borderColor!) : null,
        );
      case ShadBubbleVariant.secondary:
        return (
          bg: backgroundColor ?? c.secondary,
          fg: foregroundColor ?? c.secondaryForeground,
          border: borderColor != null ? Border.all(color: borderColor!) : null,
        );
      case ShadBubbleVariant.muted:
        return (
          bg: backgroundColor ?? c.muted,
          fg: foregroundColor ?? c.foreground,
          border: borderColor != null ? Border.all(color: borderColor!) : null,
        );
      case ShadBubbleVariant.tinted:
        return (
          bg: backgroundColor ??
              c.primary.withValues(alpha: isDark ? 0.16 : 0.1),
          fg: foregroundColor ?? c.primary,
          border: borderColor != null ? Border.all(color: borderColor!) : null,
        );
      case ShadBubbleVariant.outline:
        return (
          bg: backgroundColor ?? const Color(0x00000000),
          fg: foregroundColor ?? c.foreground,
          border: Border.all(color: borderColor ?? c.border, width: 1.0),
        );
      case ShadBubbleVariant.ghost:
        return (
          bg: backgroundColor ?? const Color(0x00000000),
          fg: foregroundColor ?? c.foreground,
          border: borderColor != null ? Border.all(color: borderColor!) : null,
        );
      case ShadBubbleVariant.destructive:
        return (
          bg: backgroundColor ??
              c.destructive.withValues(alpha: isDark ? 0.2 : 0.1),
          fg: foregroundColor ?? c.destructive,
          border: Border.all(
            color: borderColor ?? c.destructive.withValues(alpha: 0.25),
            width: 1.0,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final groupPos = _ShadBubbleGroupPositionScope.maybeOf(context);
    final resolvedRadius = _computeGroupedRadius(groupPos);
    final colors = _resolveColors(theme);
    final effectivePadding = padding ??
        (variant == ShadBubbleVariant.ghost
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0));

    Widget? resolvedContent = content ?? child;
    ShadBubbleReactions? resolvedReactions =
        reactions is ShadBubbleReactions ? reactions as ShadBubbleReactions : null;
    Widget? customReactions =
        reactions is ShadBubbleReactions ? null : reactions;
    final bodyParts = <Widget>[];

    if (children != null) {
      for (final item in children!) {
        if (item is ShadBubbleReactions &&
            resolvedReactions == null &&
            customReactions == null) {
          resolvedReactions = item;
        } else {
          bodyParts.add(item);
        }
      }
    }

    final Widget mainContent;
    if (resolvedContent != null && bodyParts.isEmpty) {
      mainContent = resolvedContent;
    } else if (bodyParts.length == 1 && resolvedContent == null) {
      mainContent = bodyParts.first;
    } else {
      mainContent = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?resolvedContent,
          ...bodyParts,
        ],
      );
    }

    final Widget? reactionsWidget = resolvedReactions ?? customReactions;
    final reactionSide =
        resolvedReactions?.side ?? ShadBubbleReactionsSide.bottom;
    final reactionAlign =
        resolvedReactions?.align ?? ShadBubbleReactionsAlign.end;

    // Reserve 14px on the reaction edge so overlapped reactions remain inside
    // Stack bounds for reliable hit-testing on buttons/tooltips/popovers.
    final Widget assembled;
    if (reactionsWidget != null) {
      const overlapInset = 14.0;
      assembled = Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: reactionSide == ShadBubbleReactionsSide.top
                  ? overlapInset
                  : 0.0,
              bottom: reactionSide == ShadBubbleReactionsSide.bottom
                  ? overlapInset
                  : 0.0,
            ),
            child: mainContent,
          ),
          PositionedDirectional(
            top: reactionSide == ShadBubbleReactionsSide.top ? 0.0 : null,
            bottom:
                reactionSide == ShadBubbleReactionsSide.bottom ? 0.0 : null,
            start: reactionAlign == ShadBubbleReactionsAlign.start ? 8.0 : null,
            end: reactionAlign == ShadBubbleReactionsAlign.end ? 8.0 : null,
            child: reactionsWidget,
          ),
        ],
      );
    } else {
      assembled = mainContent;
    }

    final Widget scopedBubble = _ShadBubbleScope(
      variant: variant,
      align: align,
      borderRadius: resolvedRadius,
      backgroundColor: colors.bg,
      foregroundColor: colors.fg,
      border: colors.border,
      padding: effectivePadding,
      child: assembled,
    );

    final effectiveFactor =
        maxWidthFactor ?? (variant == ShadBubbleVariant.ghost ? 1.0 : 0.8);
    final alignment = align == ShadBubbleAlign.end
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;

    Widget result = LayoutBuilder(
      builder: (context, constraints) {
        final double? resolvedMaxW;
        if (maxWidth != null) {
          resolvedMaxW = maxWidth;
        } else if (constraints.hasBoundedWidth) {
          resolvedMaxW = constraints.maxWidth * effectiveFactor.clamp(0.1, 1.0);
        } else {
          resolvedMaxW = null;
        }

        final Widget constrained = resolvedMaxW != null
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: variant == ShadBubbleVariant.ghost &&
                          constraints.hasBoundedWidth &&
                          maxWidth == null
                      ? constraints.maxWidth
                      : 0.0,
                  maxWidth: resolvedMaxW,
                ),
                child: scopedBubble,
              )
            : scopedBubble;

        if (constraints.hasBoundedWidth) {
          return SizedBox(
            width: constraints.maxWidth,
            child: Align(
              alignment: alignment,
              child: constrained,
            ),
          );
        }
        return Align(
          alignment: alignment,
          widthFactor: 1.0,
          child: constrained,
        );
      },
    );

    result = Semantics(
      container: true,
      label: semanticLabel,
      child: result,
    );

    if (textDirection != null) {
      result = Directionality(
        textDirection: textDirection!,
        child: result,
      );
    }

    return result;
  }
}

/// Framed content container inside [ShadBubble], matching shadcn/ui
/// `BubbleContent`.
///
/// Provide [onTap] (and optionally [isLink]) to render an interactive
/// button/link bubble with hover feedback, keyboard Enter/Space activation,
/// and a visible focus ring.
class ShadBubbleContent extends StatelessWidget {
  const ShadBubbleContent({
    super.key,
    this.text,
    this.child,
    this.onTap,
    this.onLongPress,
    this.disabled = false,
    this.isLink = false,
    this.focusNode,
    this.autofocus = false,
    this.cursor,
    this.padding,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.border,
    this.style,
    this.semanticLabel,
  }) : assert(
          (text != null) != (child != null),
          'Provide either text or child, but not both.',
        );

  final String? text;
  final Widget? child;

  /// Makes this bubble interactive as a button or link when non-null.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool disabled;

  /// Exposes link semantics instead of button semantics when interactive.
  final bool isLink;

  final FocusNode? focusNode;
  final bool autofocus;
  final MouseCursor? cursor;
  final EdgeInsetsGeometry? padding;
  final BorderRadiusGeometry? borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BoxBorder? border;
  final TextStyle? style;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadBubbleScope.maybeOf(context);
    final effectiveBg = backgroundColor ??
        scope?.backgroundColor ??
        theme.colors.primary;
    final effectiveFg = foregroundColor ??
        scope?.foregroundColor ??
        theme.colors.primaryForeground;
    final effectiveRadius =
        borderRadius ?? scope?.borderRadius ?? const BorderRadius.all(Radius.circular(18.0));
    final effectiveBorder = border ?? scope?.border;
    final effectivePadding = padding ??
        scope?.padding ??
        const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0);

    final textStyle = theme.typography
        .resolve(
          theme.typography.body,
          color: effectiveFg,
        )
        .merge(style);

    final innerContent = DefaultTextStyle.merge(
      style: textStyle,
      child: IconTheme(
        data: IconThemeData(color: effectiveFg, size: 16.0),
        child: child ?? Text(text!),
      ),
    );

    final isInteractive = onTap != null || onLongPress != null;
    if (!isInteractive) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: effectiveRadius,
          border: effectiveBorder,
        ),
        child: Padding(
          padding: effectivePadding,
          child: innerContent,
        ),
      );
    }

    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    Widget interactive = ShadInteractive(
      enabled: !disabled,
      onTap: onTap,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: cursor ?? SystemMouseCursors.click,
      semanticLabel: semanticLabel,
      semanticButton: !isLink,
      builder: (context, state) {
        final hoverTint = (state.hovered || state.pressed)
            ? Color.alphaBlend(
                effectiveFg.withValues(alpha: state.pressed ? 0.12 : 0.06),
                effectiveBg,
              )
            : effectiveBg;

        Widget box = AnimatedContainer(
          duration:
              disableAnimations ? Duration.zero : theme.animationDuration,
          padding: effectivePadding,
          decoration: BoxDecoration(
            color: hoverTint,
            borderRadius: effectiveRadius,
            border: effectiveBorder,
            boxShadow: shadFocusRingShadows(theme, focused: state.focused),
          ),
          child: innerContent,
        );

        if (state.disabled) {
          box = Opacity(opacity: 0.5, child: box);
        }
        return box;
      },
    );

    if (isLink) {
      interactive = Semantics(link: true, child: interactive);
    }

    return interactive;
  }
}

/// Groups consecutive [ShadBubble] widgets from the same sender with tight
/// vertical spacing and automatically tightened adjacent inner corner radii,
/// matching shadcn/ui `BubbleGroup`.
class ShadBubbleGroup extends StatelessWidget {
  const ShadBubbleGroup({
    super.key,
    required this.children,
    this.gap = 4.0,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.semanticLabel,
  });

  final List<Widget> children;

  /// Tight vertical spacing between grouped bubbles (defaults to `4.0`).
  final double gap;

  final CrossAxisAlignment crossAxisAlignment;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final wrapped = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      final current = children[i];
      var connectTop = false;
      var connectBottom = false;

      if (current is ShadBubble) {
        if (i > 0 && children[i - 1] is ShadBubble) {
          connectTop = (children[i - 1] as ShadBubble).align == current.align;
        }
        if (i < children.length - 1 && children[i + 1] is ShadBubble) {
          connectBottom =
              (children[i + 1] as ShadBubble).align == current.align;
        }
      } else if (children.length > 1) {
        connectTop = i > 0;
        connectBottom = i < children.length - 1;
      }

      wrapped.add(
        _ShadBubbleGroupPositionScope(
          connectTop: connectTop,
          connectBottom: connectBottom,
          child: current,
        ),
      );
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        spacing: gap,
        children: wrapped,
      ),
    );
  }
}

/// Edge-anchored reaction pill or quick-action row for [ShadBubble], matching
/// shadcn/ui `BubbleReactions`.
///
/// Set [isImageSemantics] to `true` with a descriptive [semanticLabel] for
/// non-interactive emoji rows (equivalent to `role="img" aria-label="..."`) so
/// screen readers announce the summary once rather than each individual glyph.
class ShadBubbleReactions extends StatelessWidget {
  const ShadBubbleReactions({
    super.key,
    this.side = ShadBubbleReactionsSide.bottom,
    this.align = ShadBubbleReactionsAlign.end,
    this.child,
    this.children,
    this.gap = 4.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.isImageSemantics = false,
    this.semanticLabel,
  }) : assert(
          (child != null) != (children != null),
          'Provide either child or children, but not both.',
        );

  /// Bubble edge to anchor the reactions (`top` or `bottom`).
  final ShadBubbleReactionsSide side;

  /// Inline alignment along the bubble edge (`start` or `end`).
  final ShadBubbleReactionsAlign align;

  final Widget? child;
  final List<Widget>? children;
  final double gap;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;

  /// Groups non-interactive emoji reactions as a single accessible image
  /// (`role="img"`), excluding raw glyph text from assistive tech.
  final bool isImageSemantics;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusFull;

    final Widget inner = child ??
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: gap,
          children: children!,
        );

    final pill = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.background,
        borderRadius: effectiveRadius,
        border: Border.all(color: borderColor ?? colors.border, width: 1.0),
        boxShadow: theme.shadows.xs,
      ),
      child: Padding(
        padding: padding,
        child: DefaultTextStyle.merge(
          style: theme.typography.resolve(
            const TextStyle(
              fontSize: 12.0,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
            color: colors.foreground,
          ),
          child: inner,
        ),
      ),
    );

    if (isImageSemantics) {
      return Semantics(
        container: true,
        image: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: pill,
      );
    }

    if (semanticLabel != null) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: pill,
      );
    }

    return pill;
  }
}
