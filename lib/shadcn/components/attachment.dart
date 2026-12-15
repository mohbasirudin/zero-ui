import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_scroll_fade.dart';
import '../utils/shad_shimmer.dart';
import 'button.dart';

/// Upload lifecycle state for [ShadAttachment], matching shadcn/ui `Attachment`.
enum ShadAttachmentState {
  /// Selected and queued, ready to upload.
  idle,

  /// Actively uploading; shimmers [ShadAttachmentTitle] and displays optional
  /// progress.
  uploading,

  /// Uploaded and being processed; shimmers [ShadAttachmentTitle].
  processing,

  /// Failed upload; switches card, media, and text to a destructive treatment.
  error,

  /// Ready / completed attachment (default).
  done,
}

/// Size presets for [ShadAttachment], matching shadcn/ui `Attachment`.
enum ShadAttachmentSize {
  /// Standard attachment card.
  defaultSize,

  /// Compact attachment card.
  sm,

  /// Extra-compact pill/chip attachment.
  xs,
}

/// Layout direction for [ShadAttachment], placing media beside or above
/// content.
enum ShadAttachmentOrientation {
  horizontal,
  vertical,
}

/// Surface variants for [ShadAttachment].
enum ShadAttachmentVariant {
  /// Default bordered card surface (`bg-card border`).
  defaultVariant,

  /// Transparent surface with a 1px border.
  outline,

  /// Subtle muted fill (`bg-muted/50`) with border.
  muted,

  /// Borderless transparent surface.
  ghost,
}

/// Media slot presentation for [ShadAttachmentMedia].
enum ShadAttachmentMediaVariant {
  /// Framed icon box.
  icon,

  /// Clipped rounded image preview.
  image,
}

/// Inherited state shared by [ShadAttachment] with its composable slots.
class ShadAttachmentScope extends InheritedWidget {
  const ShadAttachmentScope({
    super.key,
    required this.state,
    required this.size,
    required this.orientation,
    required this.variant,
    required this.progress,
    required super.child,
  });

  final ShadAttachmentState state;
  final ShadAttachmentSize size;
  final ShadAttachmentOrientation orientation;
  final ShadAttachmentVariant variant;
  final double? progress;

  bool get isInProgress =>
      state == ShadAttachmentState.uploading ||
      state == ShadAttachmentState.processing;

  bool get isError => state == ShadAttachmentState.error;

  static ShadAttachmentScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadAttachmentScope>();
  }

  static ShadAttachmentScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadAttachmentScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadAttachmentScope oldWidget) {
    return state != oldWidget.state ||
        size != oldWidget.size ||
        orientation != oldWidget.orientation ||
        variant != oldWidget.variant ||
        progress != oldWidget.progress;
  }
}

/// Displays a file or image attachment with media, title, description, upload
/// state, optional progress bar, actions, and an optional full-card
/// [ShadAttachmentTrigger], matching the shadcn/ui `Attachment` component.
class ShadAttachment extends StatelessWidget {
  const ShadAttachment({
    super.key,
    this.state = ShadAttachmentState.done,
    this.size = ShadAttachmentSize.defaultSize,
    this.orientation = ShadAttachmentOrientation.horizontal,
    this.variant = ShadAttachmentVariant.defaultVariant,
    this.progress,
    this.width,
    this.maxWidth,
    this.padding,
    this.gap,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.media,
    this.content,
    this.actions,
    this.trigger,
    this.child,
    this.children,
    this.semanticLabel,
    this.textDirection,
  });

  /// Upload lifecycle state (`idle`, `uploading`, `processing`, `error`, `done`).
  final ShadAttachmentState state;

  /// Density preset (`defaultSize`, `sm`, `xs`).
  final ShadAttachmentSize size;

  /// Places media beside (`horizontal`) or above (`vertical`) content.
  final ShadAttachmentOrientation orientation;

  /// Surface visual variant (`defaultVariant`, `outline`, `muted`, `ghost`).
  final ShadAttachmentVariant variant;

  /// Optional upload progress fraction (`0.0..1.0`) rendered as a subtle bottom
  /// progress indicator.
  final double? progress;

  final double? width;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;
  final double? gap;
  final BorderRadiusGeometry? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;

  /// Optional named slot for [ShadAttachmentMedia].
  final Widget? media;

  /// Optional named slot for [ShadAttachmentContent].
  final Widget? content;

  /// Optional named slot for [ShadAttachmentActions].
  final Widget? actions;

  /// Optional named slot for [ShadAttachmentTrigger].
  final Widget? trigger;

  /// Optional single custom body child.
  final Widget? child;

  /// Composable shadcn-style children (`ShadAttachmentMedia`,
  /// `ShadAttachmentContent`, `ShadAttachmentActions`, `ShadAttachmentTrigger`).
  final List<Widget>? children;

  final String? semanticLabel;
  final TextDirection? textDirection;

  EdgeInsetsGeometry _defaultPadding() {
    if (orientation == ShadAttachmentOrientation.vertical) {
      return switch (size) {
        ShadAttachmentSize.defaultSize => const EdgeInsets.all(8.0),
        ShadAttachmentSize.sm => const EdgeInsets.all(6.0),
        ShadAttachmentSize.xs => const EdgeInsets.all(4.0),
      };
    }
    return switch (size) {
      ShadAttachmentSize.defaultSize =>
        const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      ShadAttachmentSize.sm =>
        const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      ShadAttachmentSize.xs =>
        const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
    };
  }

  double _defaultGap() {
    return switch (size) {
      ShadAttachmentSize.defaultSize => 10.0,
      ShadAttachmentSize.sm => 8.0,
      ShadAttachmentSize.xs => 6.0,
    };
  }

  BorderRadiusGeometry _defaultBorderRadius(ShadThemeData theme) {
    return switch (size) {
      ShadAttachmentSize.defaultSize => theme.radii.borderRadiusLg,
      ShadAttachmentSize.sm => theme.radii.borderRadiusMd,
      ShadAttachmentSize.xs => theme.radii.borderRadiusSm,
    };
  }

  double _defaultVerticalWidth() {
    return switch (size) {
      ShadAttachmentSize.defaultSize => 144.0,
      ShadAttachmentSize.sm => 120.0,
      ShadAttachmentSize.xs => 96.0,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final effectivePadding = padding ?? _defaultPadding();
    final effectiveGap = gap ?? _defaultGap();
    final effectiveRadius = borderRadius ?? _defaultBorderRadius(theme);
    final isError = state == ShadAttachmentState.error;

    Color resolvedBg;
    Color resolvedBorder;
    if (isError) {
      resolvedBg = backgroundColor ??
          colors.destructive.withValues(alpha: isDark ? 0.14 : 0.06);
      resolvedBorder =
          borderColor ?? colors.destructive.withValues(alpha: 0.45);
    } else {
      switch (variant) {
        case ShadAttachmentVariant.defaultVariant:
          resolvedBg = backgroundColor ?? colors.card;
          resolvedBorder = borderColor ?? colors.border;
        case ShadAttachmentVariant.outline:
          resolvedBg = backgroundColor ?? const Color(0x00000000);
          resolvedBorder = borderColor ?? colors.border;
        case ShadAttachmentVariant.muted:
          resolvedBg = backgroundColor ?? colors.muted.withValues(alpha: 0.5);
          resolvedBorder = borderColor ?? colors.border;
        case ShadAttachmentVariant.ghost:
          resolvedBg = backgroundColor ?? const Color(0x00000000);
          resolvedBorder = borderColor ?? const Color(0x00000000);
      }
    }

    // Partition composable slots so trigger sits behind actions cleanly.
    Widget? resolvedMedia = media;
    Widget? resolvedContent = content;
    Widget? resolvedActions = actions;
    Widget? resolvedTrigger = trigger;
    final extraItems = <Widget>[];

    if (children != null) {
      for (final item in children!) {
        if (item is ShadAttachmentTrigger && resolvedTrigger == null) {
          resolvedTrigger = item;
        } else if (item is ShadAttachmentActions && resolvedActions == null) {
          resolvedActions = item;
        } else if (item is ShadAttachmentMedia && resolvedMedia == null) {
          resolvedMedia = item;
        } else if (item is ShadAttachmentContent && resolvedContent == null) {
          resolvedContent = item;
        } else {
          extraItems.add(item);
        }
      }
    }

    final hasTrigger = resolvedTrigger != null;

    Widget maybeIgnoreForTrigger(Widget w) {
      return hasTrigger ? IgnorePointer(child: w) : w;
    }

    final Widget innerLayout;
    if (child != null) {
      innerLayout = Padding(
        padding: effectivePadding,
        child: maybeIgnoreForTrigger(child!),
      );
    } else if (orientation == ShadAttachmentOrientation.vertical) {
      final verticalChildren = <Widget>[
        if (resolvedMedia != null) maybeIgnoreForTrigger(resolvedMedia),
        if (resolvedContent != null) maybeIgnoreForTrigger(resolvedContent),
        for (final extra in extraItems) maybeIgnoreForTrigger(extra),
      ];
      final columnBody = Padding(
        padding: effectivePadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: effectiveGap,
          children: verticalChildren,
        ),
      );
      if (resolvedActions != null) {
        innerLayout = Stack(
          children: [
            columnBody,
            PositionedDirectional(
              top: 6.0,
              end: 6.0,
              child: resolvedActions,
            ),
          ],
        );
      } else {
        innerLayout = columnBody;
      }
    } else {
      final mediaWidget =
          resolvedMedia != null ? maybeIgnoreForTrigger(resolvedMedia) : null;
      final contentWidget = resolvedContent != null
          ? maybeIgnoreForTrigger(resolvedContent)
          : null;
      final actionsWidget = resolvedActions;
      final extraWidgets = [
        for (final extra in extraItems) maybeIgnoreForTrigger(extra),
      ];

      innerLayout = LayoutBuilder(
        builder: (context, constraints) {
          final boundedWidth = width != null || constraints.hasBoundedWidth;
          final rowItems = <Widget>[
            ?mediaWidget,
            if (contentWidget != null)
              boundedWidth
                  ? Expanded(child: contentWidget)
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180.0),
                      child: contentWidget,
                    ),
            ...extraWidgets,
            ?actionsWidget,
          ];
          return Padding(
            padding: effectivePadding,
            child: Row(
              mainAxisSize: boundedWidth ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: effectiveGap,
              children: rowItems,
            ),
          );
        },
      );
    }

    final double? clampedProgress = progress?.clamp(0.0, 1.0);
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final Widget cardCore = Stack(
      children: [
        if (resolvedTrigger != null) Positioned.fill(child: resolvedTrigger),
        innerLayout,
        if (clampedProgress != null)
          Positioned(
            left: 0.0,
            right: 0.0,
            bottom: 0.0,
            height: 2.0,
            child: IgnorePointer(
              child: ColoredBox(
                color: (isError ? colors.destructive : colors.primary)
                    .withValues(alpha: 0.15),
                child: AnimatedFractionallySizedBox(
                  duration: disableAnimations
                      ? Duration.zero
                      : theme.animationDuration,
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: clampedProgress,
                  heightFactor: 1.0,
                  child: ColoredBox(
                    color: isError ? colors.destructive : colors.primary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    final effectiveWidth = width ??
        (orientation == ShadAttachmentOrientation.vertical
            ? _defaultVerticalWidth()
            : null);

    Widget surface = ClipRRect(
      borderRadius: effectiveRadius,
      child: AnimatedContainer(
        duration: disableAnimations ? Duration.zero : theme.animationDuration,
        width: effectiveWidth,
        constraints: maxWidth != null
            ? BoxConstraints(maxWidth: maxWidth!)
            : null,
        decoration: BoxDecoration(
          color: resolvedBg,
          borderRadius: effectiveRadius,
          border: Border.all(color: resolvedBorder, width: 1.0),
        ),
        child: DefaultTextStyle.merge(
          style: theme.typography.resolve(
            theme.typography.bodySm,
            color: isError ? colors.destructive : colors.foreground,
          ),
          child: cardCore,
        ),
      ),
    );

    surface = ShadAttachmentScope(
      state: state,
      size: size,
      orientation: orientation,
      variant: variant,
      progress: clampedProgress,
      child: Semantics(
        container: true,
        label: semanticLabel,
        child: surface,
      ),
    );

    if (textDirection != null) {
      surface = Directionality(
        textDirection: textDirection!,
        child: surface,
      );
    }

    return surface;
  }
}

/// Media slot for an icon or image preview inside [ShadAttachment], matching
/// shadcn/ui `AttachmentMedia`.
class ShadAttachmentMedia extends StatelessWidget {
  const ShadAttachmentMedia({
    super.key,
    required this.child,
    this.variant = ShadAttachmentMediaVariant.icon,
    this.size,
    this.width,
    this.height,
    this.iconSize,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
  });

  final Widget child;

  /// Whether this media slot renders a framed icon or a clipped image preview.
  final ShadAttachmentMediaVariant variant;

  final double? size;
  final double? width;
  final double? height;
  final double? iconSize;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadAttachmentScope.maybeOf(context);
    final attachmentSize = scope?.size ?? ShadAttachmentSize.defaultSize;
    final orientation =
        scope?.orientation ?? ShadAttachmentOrientation.horizontal;
    final isError = scope?.isError ?? false;
    final isVertical = orientation == ShadAttachmentOrientation.vertical;

    final effectiveRadius = borderRadius ??
        (attachmentSize == ShadAttachmentSize.xs
            ? theme.radii.borderRadiusXs
            : theme.radii.borderRadiusSm);

    if (variant == ShadAttachmentMediaVariant.image) {
      final defaultH = isVertical
          ? switch (attachmentSize) {
              ShadAttachmentSize.defaultSize => 104.0,
              ShadAttachmentSize.sm => 84.0,
              ShadAttachmentSize.xs => 64.0,
            }
          : switch (attachmentSize) {
              ShadAttachmentSize.defaultSize => 40.0,
              ShadAttachmentSize.sm => 32.0,
              ShadAttachmentSize.xs => 20.0,
            };
      final effectiveW = width ?? (isVertical ? double.infinity : (size ?? defaultH));
      final effectiveH = height ?? size ?? defaultH;

      return ClipRRect(
        borderRadius: effectiveRadius,
        child: ColoredBox(
          color: backgroundColor ?? colors.muted,
          child: SizedBox(
            width: effectiveW,
            height: effectiveH,
            child: child,
          ),
        ),
      );
    }

    final defaultBox = switch (attachmentSize) {
      ShadAttachmentSize.defaultSize => 36.0,
      ShadAttachmentSize.sm => 28.0,
      ShadAttachmentSize.xs => 20.0,
    };
    final defaultIcon = switch (attachmentSize) {
      ShadAttachmentSize.defaultSize => 16.0,
      ShadAttachmentSize.sm => 14.0,
      ShadAttachmentSize.xs => 12.0,
    };

    final effectiveBg = backgroundColor ??
        (isError
            ? colors.destructive.withValues(alpha: 0.12)
            : colors.muted);
    final effectiveFg = foregroundColor ??
        (isError ? colors.destructive : colors.mutedForeground);

    final effectiveW = width ?? (isVertical ? double.infinity : (size ?? defaultBox));
    final effectiveH = height ??
        size ??
        (isVertical ? math.max(defaultBox * 2, 64.0) : defaultBox);

    return Container(
      width: effectiveW,
      height: effectiveH,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: effectiveRadius,
      ),
      child: IconTheme(
        data: IconThemeData(
          size: iconSize ?? defaultIcon,
          color: effectiveFg,
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: effectiveFg),
          child: child,
        ),
      ),
    );
  }
}

/// Wraps [ShadAttachmentTitle] and [ShadAttachmentDescription], matching
/// shadcn/ui `AttachmentContent`.
class ShadAttachmentContent extends StatelessWidget {
  const ShadAttachmentContent({
    super.key,
    this.child,
    this.children,
    this.gap = 2.0,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  }) : assert(
          (child != null) != (children != null),
          'Provide either child or children, but not both.',
        );

  final Widget? child;
  final List<Widget>? children;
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

/// Primary attachment title that automatically shimmers via [ShadShimmer] while
/// the enclosing [ShadAttachment] is in `uploading` or `processing` state,
/// matching shadcn/ui `AttachmentTitle`.
class ShadAttachmentTitle extends StatelessWidget {
  const ShadAttachmentTitle({
    super.key,
    this.text,
    this.child,
    this.style,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
    this.shimmer,
  }) : assert(
          (text != null) != (child != null),
          'Provide either text or child, but not both.',
        );

  final String? text;
  final Widget? child;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow overflow;

  /// Explicitly enables or disables title shimmer. Defaults to `true` when
  /// the enclosing [ShadAttachment] state is `uploading` or `processing`.
  final bool? shimmer;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadAttachmentScope.maybeOf(context);
    final attachmentSize = scope?.size ?? ShadAttachmentSize.defaultSize;
    final isError = scope?.isError ?? false;
    final shouldShimmer = shimmer ?? (scope?.isInProgress ?? false);

    final fontSize = switch (attachmentSize) {
      ShadAttachmentSize.defaultSize => 13.5,
      ShadAttachmentSize.sm => 13.0,
      ShadAttachmentSize.xs => 12.0,
    };

    final effectiveStyle = theme.typography
        .resolve(
          TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
          color: isError ? colors.destructive : colors.foreground,
        )
        .merge(style);

    Widget content = DefaultTextStyle.merge(
      style: effectiveStyle,
      maxLines: maxLines,
      overflow: overflow,
      child: child ??
          Text(
            text!,
            maxLines: maxLines,
            overflow: overflow,
          ),
    );

    if (shouldShimmer) {
      content = ShadShimmer(enabled: true, child: content);
    }

    return content;
  }
}

/// Secondary attachment metadata (file type, size, or error reason), matching
/// shadcn/ui `AttachmentDescription`.
class ShadAttachmentDescription extends StatelessWidget {
  const ShadAttachmentDescription({
    super.key,
    this.text,
    this.child,
    this.style,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  }) : assert(
          (text != null) != (child != null),
          'Provide either text or child, but not both.',
        );

  final String? text;
  final Widget? child;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadAttachmentScope.maybeOf(context);
    final attachmentSize = scope?.size ?? ShadAttachmentSize.defaultSize;
    final isError = scope?.isError ?? false;

    final fontSize = switch (attachmentSize) {
      ShadAttachmentSize.defaultSize => 12.0,
      ShadAttachmentSize.sm => 11.5,
      ShadAttachmentSize.xs => 11.0,
    };

    final effectiveStyle = theme.typography
        .resolve(
          TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w400,
            height: 1.3,
          ),
          color: isError
              ? colors.destructive.withValues(alpha: 0.85)
              : colors.mutedForeground,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      maxLines: maxLines,
      overflow: overflow,
      child: child ??
          Text(
            text!,
            maxLines: maxLines,
            overflow: overflow,
          ),
    );
  }
}

/// Container for one or more [ShadAttachmentAction] buttons aligned to the end
/// of a [ShadAttachment], matching shadcn/ui `AttachmentActions`.
class ShadAttachmentActions extends StatelessWidget {
  const ShadAttachmentActions({
    super.key,
    this.child,
    this.children,
    this.gap = 2.0,
  }) : assert(
          (child != null) != (children != null),
          'Provide either child or children, but not both.',
        );

  final Widget? child;
  final List<Widget>? children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (child != null) return child!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: gap,
      children: children!,
    );
  }
}

/// Action button inside [ShadAttachmentActions], wrapping [ShadButton] with a
/// default `iconXs` size, matching shadcn/ui `AttachmentAction`.
class ShadAttachmentAction extends StatelessWidget {
  const ShadAttachmentAction({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = ShadButtonVariant.ghost,
    this.size = ShadButtonSize.iconXs,
    this.disabled = false,
    this.loading = false,
    this.rounded = false,
    this.backgroundColor,
    this.foregroundColor,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final bool disabled;
  final bool loading;
  final bool rounded;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = ShadAttachmentScope.maybeOf(context);
    final isVertical = scope?.orientation == ShadAttachmentOrientation.vertical;
    final effectiveBg = backgroundColor ??
        (isVertical ? theme.colors.background.withValues(alpha: 0.85) : null);

    return ShadButton(
      variant: variant,
      size: size,
      disabled: disabled,
      loading: loading,
      rounded: rounded || isVertical,
      backgroundColor: effectiveBg,
      foregroundColor: foregroundColor,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      onPressed: onPressed,
      child: child,
    );
  }
}

/// Full-card interactive overlay inside [ShadAttachment] that activates the
/// attachment while sitting behind [ShadAttachmentActions] so actions remain
/// independently clickable and focusable, matching shadcn/ui
/// `AttachmentTrigger`.
class ShadAttachmentTrigger extends StatelessWidget {
  const ShadAttachmentTrigger({
    super.key,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.cursor,
    this.borderRadius,
    this.semanticLabel,
    this.builder,
  });

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final MouseCursor? cursor;
  final BorderRadiusGeometry? borderRadius;
  final String? semanticLabel;

  /// Optional custom builder receiving `(context, interactiveState)`.
  final Widget Function(BuildContext context, ShadInteractiveState state)?
      builder;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = ShadAttachmentScope.maybeOf(context);
    final effectiveRadius = borderRadius ??
        switch (scope?.size ?? ShadAttachmentSize.defaultSize) {
          ShadAttachmentSize.defaultSize => theme.radii.borderRadiusLg,
          ShadAttachmentSize.sm => theme.radii.borderRadiusMd,
          ShadAttachmentSize.xs => theme.radii.borderRadiusSm,
        };

    return ShadInteractive(
      enabled: enabled,
      onTap: onTap,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: cursor ?? SystemMouseCursors.click,
      semanticLabel: semanticLabel,
      semanticButton: true,
      builder: (context, state) {
        if (builder != null) {
          return builder!(context, state);
        }
        final hoverColor = (state.hovered || state.pressed)
            ? theme.colors.accent.withValues(alpha: 0.35)
            : const Color(0x00000000);
        return AnimatedContainer(
          duration: theme.animationDuration,
          decoration: BoxDecoration(
            color: hoverColor,
            borderRadius: effectiveRadius,
            border: state.focused
                ? Border.all(color: theme.colors.ring, width: 1.5)
                : null,
            boxShadow: shadFocusRingShadows(theme, focused: state.focused),
          ),
        );
      },
    );
  }
}

/// Horizontally scrollable, optionally snapping row of [ShadAttachment] cards
/// with scroll-aware edge fading via [ShadScrollFade], matching shadcn/ui
/// `AttachmentGroup`.
class ShadAttachmentGroup extends StatefulWidget {
  const ShadAttachmentGroup({
    super.key,
    required this.children,
    this.gap = 8.0,
    this.padding,
    this.controller,
    this.fadeEdges = true,
    this.snap = true,
    this.snapExtent,
    this.focusable = false,
    this.focusNode,
    this.semanticLabel,
  });

  final List<Widget> children;

  /// Horizontal spacing between attachments (defaults to `8.0`).
  final double gap;

  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;

  /// Applies scroll-aware edge fading when `true` (defaults to `true`).
  final bool fadeEdges;

  /// Enables item snapping physics when [snapExtent] is specified.
  final bool snap;

  /// Optional per-item stride in logical pixels used for scroll snapping.
  final double? snapExtent;

  /// Makes the group itself keyboard-focusable with Left/Right arrow scrolling
  /// (useful for presentational attachment rows without inner buttons).
  final bool focusable;

  final FocusNode? focusNode;
  final String? semanticLabel;

  @override
  State<ShadAttachmentGroup> createState() => _ShadAttachmentGroupState();
}

class _ShadAttachmentGroupState extends State<ShadAttachmentGroup> {
  ScrollController? _ownedController;

  ScrollController get _controller =>
      widget.controller ?? (_ownedController ??= ScrollController());

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    if (!_controller.hasClients) return;
    final pos = _controller.position;
    final target = (pos.pixels + delta).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final ScrollPhysics? physics = (widget.snap && widget.snapExtent != null)
        ? _ShadAttachmentSnapPhysics(itemExtent: widget.snapExtent! + widget.gap)
        : null;

    Widget scrollable = SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      physics: physics,
      padding: widget.padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: widget.gap,
        children: widget.children,
      ),
    );

    if (widget.fadeEdges) {
      scrollable = ShadScrollFade(
        axis: ShadScrollFadeAxis.horizontal,
        enabled: true,
        child: scrollable,
      );
    }

    if (widget.focusable) {
      final step = widget.snapExtent ?? 160.0;
      scrollable = Focus(
        focusNode: widget.focusNode,
        canRequestFocus: true,
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            _scrollBy(isRtl ? -step : step);
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            _scrollBy(isRtl ? step : -step);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: scrollable,
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: scrollable,
    );
  }
}

class _ShadAttachmentSnapPhysics extends ScrollPhysics {
  const _ShadAttachmentSnapPhysics({
    required this.itemExtent,
    super.parent,
  });

  final double itemExtent;

  @override
  _ShadAttachmentSnapPhysics applyTo(ScrollPhysics? ancestor) {
    return _ShadAttachmentSnapPhysics(
      itemExtent: itemExtent,
      parent: buildParent(ancestor),
    );
  }

  double _targetPixels(ScrollMetrics position, double velocity) {
    if (itemExtent <= 0) return position.pixels;
    double page = position.pixels / itemExtent;
    if (velocity < -toleranceFor(position).velocity) {
      page -= 0.5;
    } else if (velocity > toleranceFor(position).velocity) {
      page += 0.5;
    }
    return (page.roundToDouble() * itemExtent)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0.0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0.0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final target = _targetPixels(position, velocity);
    if ((target - position.pixels).abs() < tolerance.distance) {
      return null;
    }
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}
