import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_breakpoints.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import 'button.dart';

/// Root navigation landmark for page navigation controls, matching the
/// shadcn/ui `Pagination` component.
///
/// Compose with [ShadPaginationContent], [ShadPaginationItem],
/// [ShadPaginationPrevious], [ShadPaginationLink], [ShadPaginationEllipsis],
/// and [ShadPaginationNext].
class ShadPagination extends StatelessWidget {
  const ShadPagination({
    super.key,
    this.child,
    this.children,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.min,
    this.semanticLabel = 'Pagination',
    this.textDirection,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  /// Typically a [ShadPaginationContent].
  final Widget? child;

  /// Convenience list of pagination items wrapped in [ShadPaginationContent].
  final List<Widget>? children;

  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final String? semanticLabel;

  /// Optional explicit reading direction override for RTL layouts.
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final inner = child ?? ShadPaginationContent(children: children!);
    Widget content = LayoutBuilder(
      builder: (context, constraints) {
        // Scrolls horizontally instead of overflowing when there are more
        // page links than fit on narrow screens.
        final fitted = constraints.hasBoundedWidth
            ? Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: inner,
                ),
              )
            : inner;
        return Row(
          mainAxisSize: mainAxisSize,
          mainAxisAlignment: mainAxisAlignment,
          children: [fitted],
        );
      },
    );

    if (textDirection != null) {
      content = Directionality(textDirection: textDirection!, child: content);
    }

    return Semantics(container: true, label: semanticLabel, child: content);
  }
}

/// Horizontal list of pagination controls (`flex flex-row items-center gap-1`),
/// matching shadcn/ui `PaginationContent`.
class ShadPaginationContent extends StatelessWidget {
  const ShadPaginationContent({
    super.key,
    required this.children,
    this.spacing = 4.0,
    this.wrap = false,
    this.runSpacing = 4.0,
    this.mainAxisAlignment = MainAxisAlignment.center,
  });

  final List<Widget> children;

  /// Gap between pagination items (defaults to `4.0` / `gap-1`).
  final double spacing;

  /// When `true`, wraps overflowing pagination controls onto multiple lines.
  final bool wrap;

  final double runSpacing;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    if (wrap) {
      return Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: spacing,
        runSpacing: runSpacing,
        children: children,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: spacing,
      children: children,
    );
  }
}

/// Wrapper for an individual pagination control (`<li>`), matching shadcn/ui
/// `PaginationItem`.
class ShadPaginationItem extends StatelessWidget {
  const ShadPaginationItem({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Interactive page link styled using [shadButtonStyle], matching shadcn/ui
/// `PaginationLink`.
///
/// Renders with [ShadButtonVariant.outline] when [isActive] is `true` and
/// [ShadButtonVariant.ghost] otherwise.
class ShadPaginationLink extends StatelessWidget {
  const ShadPaginationLink({
    super.key,
    required this.child,
    this.isActive = false,
    this.size = ShadButtonSize.icon,
    this.onTap,
    this.disabled = false,
    this.leading,
    this.trailing,
    this.padding,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  final Widget child;

  /// Marks this page as the currently active page (`aria-current="page"`).
  final bool isActive;

  /// Button size preset (defaults to [ShadButtonSize.icon]).
  final ShadButtonSize size;

  /// Callback invoked when tapped or activated with Enter/Space.
  final VoidCallback? onTap;

  /// Explicitly disables interaction and renders at 50% opacity.
  final bool disabled;

  /// Optional inline-start widget placed before [child].
  final Widget? leading;

  /// Optional inline-end widget placed after [child].
  final Widget? trailing;

  /// Optional padding override.
  final EdgeInsetsGeometry? padding;

  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  bool get _canActivate => !disabled && onTap != null;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final variant = isActive
        ? ShadButtonVariant.outline
        : ShadButtonVariant.ghost;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = disableAnimations
        ? Duration.zero
        : theme.animationDuration;

    Widget result = ShadInteractive(
      enabled: !disabled,
      onTap: _canActivate ? onTap : null,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: disabled
          ? SystemMouseCursors.basic
          : (_canActivate ? SystemMouseCursors.click : MouseCursor.defer),
      semanticLabel: semanticLabel,
      semanticButton: true,
      semanticSelected: isActive,
      activateOnEnter: false,
      activateOnSpace: false,
      builder: (context, state) {
        final style = shadButtonStyle(
          theme,
          variant: variant,
          size: size,
          hovered: _canActivate && state.hovered,
          focused: !disabled && state.focused,
          pressed: _canActivate && state.pressed,
          disabled: disabled,
          padding: padding,
        );

        Widget content;
        if (size.isIcon && leading == null && trailing == null) {
          content = child;
        } else {
          final items = <Widget>[?leading, child, ?trailing];
          content = Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 4.0,
            children: items,
          );
        }

        Widget box = AnimatedContainer(
          duration: duration,
          width: style.width,
          height: style.height,
          padding: style.padding,
          decoration: style.decoration,
          alignment: Alignment.center,
          child: DefaultTextStyle.merge(
            style: style.textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: IconTheme(
              data: IconThemeData(
                color: style.foregroundColor,
                size: style.iconSize,
              ),
              child: content,
            ),
          ),
        );

        if (disabled) {
          box = Opacity(opacity: 0.5, child: box);
        }

        return box;
      },
    );

    if (_canActivate) {
      result = CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.enter): onTap!,
          const SingleActivator(LogicalKeyboardKey.space): onTap!,
        },
        child: result,
      );
    }

    return result;
  }
}

/// Previous-page navigation control with RTL-aware chevron icon, matching
/// shadcn/ui `PaginationPrevious`.
class ShadPaginationPrevious extends StatelessWidget {
  const ShadPaginationPrevious({
    super.key,
    this.label = 'Previous',
    this.iconOnly,
    this.disabled = false,
    this.onTap,
    this.size,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel = 'Go to previous page',
  });

  /// Visible button text when [iconOnly] is `false` (defaults to `'Previous'`).
  final String label;

  /// Renders only the chevron icon when `true` and always shows the label
  /// when `false`. When `null` (the default) the label is hidden on windows
  /// narrower than [ShadBreakpoints.sm], matching shadcn/ui's
  /// `hidden sm:block`.
  final bool? iconOnly;

  /// Disables the button when `true`.
  final bool disabled;

  /// Callback invoked when activated.
  final VoidCallback? onTap;

  /// Optional size override.
  final ShadButtonSize? size;

  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final chevron = ShadIcon(
      isRtl ? ShadIconData.chevronRight : ShadIconData.chevronLeft,
      size: 16.0,
    );

    if (iconOnly ?? !context.shadIsSmUp) {
      return ShadPaginationLink(
        size: size ?? ShadButtonSize.icon,
        disabled: disabled,
        onTap: onTap,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        child: chevron,
      );
    }

    return ShadPaginationLink(
      size: size ?? ShadButtonSize.defaultSize,
      disabled: disabled,
      onTap: onTap,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      padding: const EdgeInsetsDirectional.only(start: 10.0, end: 14.0),
      leading: chevron,
      child: Text(label),
    );
  }
}

/// Next-page navigation control with RTL-aware chevron icon, matching shadcn/ui
/// `PaginationNext`.
class ShadPaginationNext extends StatelessWidget {
  const ShadPaginationNext({
    super.key,
    this.label = 'Next',
    this.iconOnly,
    this.disabled = false,
    this.onTap,
    this.size,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel = 'Go to next page',
  });

  /// Visible button text when [iconOnly] is `false` (defaults to `'Next'`).
  final String label;

  /// Renders only the chevron icon when `true` and always shows the label
  /// when `false`. When `null` (the default) the label is hidden on windows
  /// narrower than [ShadBreakpoints.sm], matching shadcn/ui's
  /// `hidden sm:block`.
  final bool? iconOnly;

  /// Disables the button when `true`.
  final bool disabled;

  /// Callback invoked when activated.
  final VoidCallback? onTap;

  /// Optional size override.
  final ShadButtonSize? size;

  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final chevron = ShadIcon(
      isRtl ? ShadIconData.chevronLeft : ShadIconData.chevronRight,
      size: 16.0,
    );

    if (iconOnly ?? !context.shadIsSmUp) {
      return ShadPaginationLink(
        size: size ?? ShadButtonSize.icon,
        disabled: disabled,
        onTap: onTap,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        child: chevron,
      );
    }

    return ShadPaginationLink(
      size: size ?? ShadButtonSize.defaultSize,
      disabled: disabled,
      onTap: onTap,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      padding: const EdgeInsetsDirectional.only(start: 14.0, end: 10.0),
      trailing: chevron,
      child: Text(label),
    );
  }
}

/// Collapsed page-range indicator (`...`), matching shadcn/ui
/// `PaginationEllipsis`.
class ShadPaginationEllipsis extends StatelessWidget {
  const ShadPaginationEllipsis({
    super.key,
    this.size = 36.0,
    this.iconSize = 16.0,
    this.color,
    this.semanticLabel = 'More pages',
  });

  final double size;
  final double iconSize;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveColor = color ?? theme.colors.foreground;

    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: ShadIcon(
            ShadIconData.moreHorizontal,
            size: iconSize,
            color: effectiveColor,
          ),
        ),
      ),
    );
  }
}
