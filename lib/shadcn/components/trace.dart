import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_shimmer.dart';
import 'collapsible.dart';

/// Lifecycle status of a [ShadTraceLine], matching shadcn/ui `TraceLine`.
enum ShadTraceStatus {
  /// Completed work (default).
  none,

  /// Work in progress — displays shimmer on [ShadTraceTitle].
  running,

  /// Failed work — renders in destructive error styling.
  error,

  /// Work that has not started yet — renders in muted/dimmed styling.
  pending,
}

class _ShadTraceLineScope extends InheritedWidget {
  const _ShadTraceLineScope({
    required this.status,
    required this.hovered,
    required super.child,
  });

  final ShadTraceStatus status;
  final bool hovered;

  static _ShadTraceLineScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadTraceLineScope>();
  }

  @override
  bool updateShouldNotify(_ShadTraceLineScope oldWidget) {
    return status != oldWidget.status || hovered != oldWidget.hovered;
  }
}

class _ShadTraceTriggerHoverScope extends InheritedWidget {
  const _ShadTraceTriggerHoverScope({
    required this.hovered,
    required super.child,
  });

  final bool hovered;

  static _ShadTraceTriggerHoverScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadTraceTriggerHoverScope>();
  }

  @override
  bool updateShouldNotify(_ShadTraceTriggerHoverScope oldWidget) {
    return hovered != oldWidget.hovered;
  }
}

/// Vertical list of agent trace rows ([ShadTraceLine], [ShadTraceCollapsible],
/// or link/dialog-wrapped lines), matching the shadcn/ui `Trace` component.
class ShadTrace extends StatelessWidget {
  const ShadTrace({
    super.key,
    required this.children,
    this.gap = 6.0,
    this.padding,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  /// Trace lines and collapsible trace rows.
  final List<Widget> children;

  /// Vertical spacing between trace rows (defaults to `6.0`).
  final double gap;

  /// Optional padding around the trace list.
  final EdgeInsetsGeometry? padding;

  /// Cross-axis alignment of the rows.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    Widget column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      spacing: gap,
      children: children,
    );

    if (padding != null) {
      column = Padding(padding: padding!, child: column);
    }

    return column;
  }
}

/// A single horizontal trace row containing an optional leading [ShadTraceIcon],
/// [ShadTraceTitle], optional [ShadTraceDescription], and optional trailing
/// [ShadTraceIcon], matching shadcn/ui `TraceLine`.
///
/// Standalone lines are non-interactive text rows. Wrap in
/// [ShadTraceCollapsibleTrigger] (or provide [onTap]) to make a row
/// interactive.
class ShadTraceLine extends StatefulWidget {
  const ShadTraceLine({
    super.key,
    this.status = ShadTraceStatus.none,
    this.icon,
    this.title,
    this.description,
    this.trailing,
    this.children,
    this.gap = 8.0,
    this.padding = const EdgeInsets.symmetric(vertical: 2.0),
    this.onTap,
    this.semanticLabel,
  });

  /// Execution status (`none`, `running`, `error`, `pending`).
  final ShadTraceStatus status;

  /// Optional leading icon slot (typically [ShadTraceIcon]).
  final Widget? icon;

  /// Optional title slot (typically [ShadTraceTitle]).
  final Widget? title;

  /// Optional description slot (typically [ShadTraceDescription]).
  final Widget? description;

  /// Optional trailing icon or indicator slot (typically [ShadTraceIcon]).
  final Widget? trailing;

  /// Compositional row children (`ShadTraceIcon`, `ShadTraceTitle`,
  /// `ShadTraceDescription`, trailing `ShadTraceIcon`).
  final List<Widget>? children;

  /// Horizontal gap between line slots (defaults to `8.0`).
  final double gap;

  /// Padding around the row.
  final EdgeInsetsGeometry padding;

  /// Optional tap handler for standalone link/action trace lines.
  final VoidCallback? onTap;

  /// Optional semantic label when [onTap] is provided.
  final String? semanticLabel;

  @override
  State<ShadTraceLine> createState() => _ShadTraceLineState();
}

class _ShadTraceLineState extends State<ShadTraceLine> {
  bool _hovered = false;

  Color _resolveForeground(ShadThemeData theme, bool hovered) {
    return switch (widget.status) {
      ShadTraceStatus.error => theme.colors.destructive,
      ShadTraceStatus.pending =>
        theme.colors.mutedForeground.withValues(alpha: 0.7),
      ShadTraceStatus.running => theme.colors.mutedForeground,
      ShadTraceStatus.none =>
        hovered ? theme.colors.foreground : theme.colors.mutedForeground,
    };
  }

  Widget _buildRow(
    BuildContext context,
    ShadThemeData theme,
    bool hovered,
  ) {
    final fg = _resolveForeground(theme, hovered);
    final rawItems = <Widget>[];
    if (widget.icon != null) rawItems.add(widget.icon!);
    if (widget.title != null) rawItems.add(widget.title!);
    if (widget.description != null) rawItems.add(widget.description!);
    if (widget.trailing != null) rawItems.add(widget.trailing!);
    if (widget.children != null) rawItems.addAll(widget.children!);

    Widget row = LayoutBuilder(
      builder: (context, constraints) {
        final canFlex = constraints.hasBoundedWidth;
        final builtItems = rawItems.map<Widget>((item) {
          if (canFlex && item is ShadTraceTitle) {
            return Flexible(child: item);
          }
          return item;
        }).toList();

        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: widget.gap,
          children: builtItems,
        );
      },
    );

    row = Padding(
      padding: widget.padding,
      child: DefaultTextStyle(
        style: theme.typography.resolve(theme.typography.bodySm, color: fg),
        child: IconTheme(
          data: IconThemeData(size: 14.0, color: fg),
          child: row,
        ),
      ),
    );

    if (widget.status == ShadTraceStatus.pending) {
      row = Opacity(opacity: 0.6, child: row);
    }

    return _ShadTraceLineScope(
      status: widget.status,
      hovered: hovered,
      child: row,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final triggerHovered =
        _ShadTraceTriggerHoverScope.maybeOf(context)?.hovered ?? false;

    if (widget.onTap != null) {
      return ShadInteractive(
        onTap: widget.onTap,
        semanticButton: true,
        semanticLabel: widget.semanticLabel,
        onHoverChange: (hovered) {
          if (_hovered != hovered) setState(() => _hovered = hovered);
        },
        builder: (context, state) {
          final isHovered = state.hovered || _hovered || triggerHovered;
          return AnimatedContainer(
            duration: theme.animationDuration,
            decoration: BoxDecoration(
              borderRadius: theme.radii.borderRadiusSm,
              boxShadow: shadFocusRingShadows(theme, focused: state.focused),
            ),
            child: _buildRow(context, theme, isHovered),
          );
        },
      );
    }

    return _buildRow(context, theme, triggerHovered);
  }
}

/// Decorative icon slot inside [ShadTraceLine], excluded from assistive tech
/// so [ShadTraceTitle] serves as the accessible row name.
class ShadTraceIcon extends StatelessWidget {
  const ShadTraceIcon({
    super.key,
    required this.child,
    this.size = 14.0,
    this.color,
  });

  /// Icon widget (e.g. [ShadIcon]).
  final Widget child;

  /// Slot size in logical pixels (defaults to `14.0`).
  final double size;

  /// Optional explicit icon color override.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final lineScope = _ShadTraceLineScope.maybeOf(context);
    final inheritedColor = IconTheme.of(context).color;
    final effectiveColor = color ??
        (lineScope?.status == ShadTraceStatus.error
            ? theme.colors.destructive
            : inheritedColor ?? theme.colors.mutedForeground);

    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: IconTheme(
            data: IconThemeData(size: size, color: effectiveColor),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Single-line title for [ShadTraceLine] that truncates with ellipsis and
/// sweeps a highlight shimmer via [ShadShimmer] while the line's status is
/// [ShadTraceStatus.running].
class ShadTraceTitle extends StatelessWidget {
  const ShadTraceTitle({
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

  /// Plain text title describing what happened or is happening.
  final String? text;

  /// Optional custom widget child.
  final Widget? child;

  /// Optional text style override.
  final TextStyle? style;

  /// Maximum line count before truncating (defaults to `1`).
  final int maxLines;

  /// Overflow handling (defaults to [TextOverflow.ellipsis]).
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final lineScope = _ShadTraceLineScope.maybeOf(context);
    final status = lineScope?.status ?? ShadTraceStatus.none;
    final hovered = lineScope?.hovered ?? false;

    final Color textColor = switch (status) {
      ShadTraceStatus.error => theme.colors.destructive,
      ShadTraceStatus.pending =>
        theme.colors.mutedForeground.withValues(alpha: 0.75),
      ShadTraceStatus.running => theme.colors.mutedForeground,
      ShadTraceStatus.none =>
        hovered ? theme.colors.foreground : theme.colors.mutedForeground,
    };

    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.bodySm.copyWith(fontWeight: FontWeight.w500),
          color: textColor,
        )
        .merge(style);

    Widget titleWidget = child != null
        ? DefaultTextStyle(
            style: effectiveStyle,
            maxLines: maxLines,
            overflow: overflow,
            child: child!,
          )
        : Text(
            text!,
            style: effectiveStyle,
            maxLines: maxLines,
            overflow: overflow,
            softWrap: false,
          );

    if (status == ShadTraceStatus.running) {
      titleWidget = ShadShimmer(
        enabled: true,
        child: titleWidget,
      );
    }

    return titleWidget;
  }
}

/// Non-truncating secondary metadata placed after [ShadTraceTitle] (such as a
/// diff stat, duration, or count).
class ShadTraceDescription extends StatelessWidget {
  const ShadTraceDescription({
    super.key,
    this.text,
    this.child,
    this.style,
    this.monospace = false,
  }) : assert(
          (text != null) != (child != null),
          'Provide either text or child, but not both.',
        );

  /// Plain text description (e.g. `'+48 −12'`, `'14s'`, `'8 results'`).
  final String? text;

  /// Custom widget child.
  final Widget? child;

  /// Optional text style override.
  final TextStyle? style;

  /// Uses the theme's monospace font family (helpful for diff stats).
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.bodyXs.copyWith(
            fontFamily: monospace ? theme.typography.monoFontFamily : null,
          ),
          color: theme.colors.mutedForeground.withValues(alpha: 0.8),
        )
        .merge(style);

    if (child != null) {
      return DefaultTextStyle(style: effectiveStyle, child: child!);
    }

    return Text(
      text!,
      style: effectiveStyle,
      softWrap: false,
    );
  }
}

/// Expandable trace row wrapping [ShadCollapsible], matching shadcn/ui
/// `TraceCollapsible`.
class ShadTraceCollapsible extends StatelessWidget {
  const ShadTraceCollapsible({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.disabled = false,
    this.trigger,
    this.content,
    this.children,
    this.child,
    this.spacing = 4.0,
  }) : assert(
          child == null || children == null,
          'Provide either child or children, not both.',
        );

  /// Controlled open state.
  final bool? open;

  /// Initial open state when uncontrolled (defaults to `false`).
  final bool defaultOpen;

  /// Called when the expanded state changes.
  final ValueChanged<bool>? onOpenChange;

  /// Disables toggling when `true`.
  final bool disabled;

  /// Optional trigger slot (typically [ShadTraceCollapsibleTrigger]).
  final Widget? trigger;

  /// Optional content slot (typically [ShadTraceCollapsibleContent]).
  final Widget? content;

  /// Compositional list (`[ShadTraceCollapsibleTrigger(...), ShadTraceCollapsibleContent(...)]`).
  final List<Widget>? children;

  /// Single custom child subtree.
  final Widget? child;

  /// Vertical gap between trigger and expanded content (defaults to `4.0`).
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (child != null && trigger == null && content == null) {
      return ShadCollapsible(
        open: open,
        defaultOpen: defaultOpen,
        onOpenChange: onOpenChange,
        disabled: disabled,
        child: child,
      );
    }

    final list = <Widget>[];
    if (trigger != null) list.add(trigger!);
    if (content != null) list.add(content!);
    if (children != null) list.addAll(children!);

    return ShadCollapsible(
      open: open,
      defaultOpen: defaultOpen,
      onOpenChange: onOpenChange,
      disabled: disabled,
      spacing: spacing,
      children: list,
    );
  }
}

/// Button trigger for [ShadTraceCollapsible] that wraps a [ShadTraceLine] and
/// appends an animated open/closed chevron indicator.
class ShadTraceCollapsibleTrigger extends StatefulWidget {
  const ShadTraceCollapsibleTrigger({
    super.key,
    required this.child,
    this.showChevron = true,
    this.chevronIcon,
    this.gap = 6.0,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  /// Typically a [ShadTraceLine].
  final Widget child;

  /// Appends a rotating chevron after [child] when `true`.
  final bool showChevron;

  /// Custom chevron widget override.
  final Widget? chevronIcon;

  /// Gap between [child] and the trailing chevron.
  final double gap;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Requests focus on mount when `true`.
  final bool autofocus;

  /// Optional accessible label override.
  final String? semanticLabel;

  @override
  State<ShadTraceCollapsibleTrigger> createState() =>
      _ShadTraceCollapsibleTriggerState();
}

class _ShadTraceCollapsibleTriggerState
    extends State<ShadTraceCollapsibleTrigger> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return ShadCollapsibleTrigger(
      semanticLabel: widget.semanticLabel,
      builder: (context, isOpen, toggle) {
        return ShadInteractive(
          enabled: toggle != null,
          onTap: toggle,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          semanticButton: true,
          onHoverChange: (hovered) {
            if (_hovered != hovered) setState(() => _hovered = hovered);
          },
          builder: (context, state) {
            final isHovered = state.hovered || _hovered;
            final chevronColor = isHovered
                ? theme.colors.foreground
                : theme.colors.mutedForeground;
            final rotationTurns = isOpen ? (isRtl ? -0.25 : 0.25) : 0.0;

            return AnimatedContainer(
              duration: theme.animationDuration,
              decoration: BoxDecoration(
                borderRadius: theme.radii.borderRadiusSm,
                boxShadow: shadFocusRingShadows(theme, focused: state.focused),
              ),
              child: _ShadTraceTriggerHoverScope(
                hovered: isHovered,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final innerChild = constraints.hasBoundedWidth
                        ? Flexible(child: widget.child)
                        : widget.child;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      spacing: widget.gap,
                      children: [
                        innerChild,
                        if (widget.showChevron)
                          ExcludeSemantics(
                            child: AnimatedRotation(
                              turns: rotationTurns,
                              duration: theme.animationDuration,
                              child: widget.chevronIcon ??
                                  ShadIcon(
                                    isRtl
                                        ? ShadIconData.chevronLeft
                                        : ShadIconData.chevronRight,
                                    size: 13.0,
                                    color: chevronColor,
                                  ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Expandable detail panel for [ShadTraceCollapsible], wrapping
/// [ShadCollapsibleContent] with an indented guide line and muted default text
/// styling.
class ShadTraceCollapsibleContent extends StatelessWidget {
  const ShadTraceCollapsibleContent({
    super.key,
    required this.child,
    this.keepMounted = false,
    this.showGuideLine = true,
    this.padding,
    this.indent = 6.0,
    this.duration,
    this.curve = Curves.easeInOut,
  });

  /// Detail content (e.g., reasoning text, [ShadCodeBlock], or nested [ShadTrace]).
  final Widget child;

  /// Preserves child state offstage while collapsed (maps to
  /// `ShadCollapsibleContent.maintainState`), so nested trace rows retain open
  /// state.
  final bool keepMounted;

  /// Displays a subtle vertical guide border along inline-start when `true`.
  final bool showGuideLine;

  /// Optional inner padding override.
  final EdgeInsetsGeometry? padding;

  /// Horizontal indent offset in logical pixels before the guide line.
  final double indent;

  /// Optional animation duration override.
  final Duration? duration;

  /// Animation curve for expand/collapse transition.
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveIndent = math.max(0.0, indent);

    return ShadCollapsibleContent(
      maintainState: keepMounted,
      duration: duration,
      curve: curve,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: effectiveIndent,
          top: 2.0,
          bottom: 4.0,
        ),
        child: Container(
          padding: padding ??
              const EdgeInsetsDirectional.only(
                start: 14.0,
                top: 2.0,
                bottom: 2.0,
              ),
          decoration: showGuideLine
              ? BoxDecoration(
                  border: BorderDirectional(
                    start: BorderSide(color: theme.colors.border),
                  ),
                )
              : null,
          child: DefaultTextStyle(
            style: theme.typography.resolve(
              theme.typography.bodySm,
              color: theme.colors.mutedForeground,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
