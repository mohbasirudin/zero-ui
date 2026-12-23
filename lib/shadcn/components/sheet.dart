import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_responsive_layout.dart';
import 'button.dart';

/// Screen edge from which a [ShadSheet] slides into view.
enum ShadSheetSide { top, right, bottom, left }

/// Controller interface exposed via [ShadSheet.of] / [ShadSheet.maybeOf].
class ShadSheetScope extends InheritedWidget {
  const ShadSheetScope({
    super.key,
    required this.isOpen,
    required this.open,
    required this.close,
    required this.side,
    required super.child,
  });

  final bool isOpen;
  final VoidCallback open;
  final void Function([Object? result]) close;
  final ShadSheetSide side;

  static ShadSheetScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadSheetScope>();
  }

  static ShadSheetScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadSheetScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadSheetScope oldWidget) {
    return isOpen != oldWidget.isOpen || side != oldWidget.side;
  }
}

Alignment _sheetAlignment(ShadSheetSide side) {
  return switch (side) {
    ShadSheetSide.top => Alignment.topCenter,
    ShadSheetSide.right => Alignment.centerRight,
    ShadSheetSide.bottom => Alignment.bottomCenter,
    ShadSheetSide.left => Alignment.centerLeft,
  };
}

Offset _sheetSlideBegin(ShadSheetSide side) {
  return switch (side) {
    ShadSheetSide.top => const Offset(0.0, -1.0),
    ShadSheetSide.right => const Offset(1.0, 0.0),
    ShadSheetSide.bottom => const Offset(0.0, 1.0),
    ShadSheetSide.left => const Offset(-1.0, 0.0),
  };
}

/// Imperatively presents a shadcn/ui side sheet using [showGeneralDialog] with
/// a directional slide transition from [side], backdrop dismissal, Escape
/// dismissal, and RTL-aware content layout.
Future<T?> showShadSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  ShadSheetSide side = ShadSheetSide.right,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
  bool dismissOnEscape = true,
  Color? barrierColor,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Duration transitionDuration = const Duration(milliseconds: 250),
}) {
  final theme = ShadTheme.of(context);
  final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierDismissible ? barrierLabel : null,
    barrierColor: barrierColor ?? const Color(0x80000000),
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    transitionDuration: transitionDuration,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      void handleClose([Object? result]) {
        final navigator = Navigator.of(
          dialogContext,
          rootNavigator: useRootNavigator,
        );
        if (navigator.canPop()) {
          navigator.pop(result);
        }
      }

      final built = builder(dialogContext);
      final resolvedSide = built is ShadSheetContent
          ? (built.side ?? side)
          : side;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      Widget sheetBody = ShadKeyboardInsets(
        child: Align(
          alignment: _sheetAlignment(resolvedSide),
          child: SlideTransition(
            // Use LTR so physical left/right offsets always match the chosen edge.
            textDirection: TextDirection.ltr,
            position: Tween<Offset>(
              begin: _sheetSlideBegin(resolvedSide),
              end: Offset.zero,
            ).animate(curved),
            child: FocusScope(
              autofocus: true,
              child: Focus(
                autofocus: true,
                canRequestFocus: true,
                child: built,
              ),
            ),
          ),
        ),
      );

      if (dismissOnEscape) {
        sheetBody = CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.escape): handleClose,
          },
          child: sheetBody,
        );
      } else {
        sheetBody = PopScope(canPop: false, child: sheetBody);
      }

      return ShadTheme(
        data: theme,
        child: Directionality(
          textDirection: textDirection,
          child: ShadSheetScope(
            isOpen: true,
            open: () {},
            close: handleClose,
            side: resolvedSide,
            child: sheetBody,
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) => child,
  );
}

/// Extends the dialog pattern to display edge-anchored side panels that
/// complement the primary screen, matching the shadcn/ui `Sheet` component.
class ShadSheet extends StatefulWidget {
  const ShadSheet({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.side = ShadSheetSide.right,
    this.barrierDismissible = true,
    this.dismissOnEscape = true,
    this.trigger,
    this.content,
    this.children,
    this.barrierColor,
    this.transitionDuration = const Duration(milliseconds: 250),
  });

  /// Controlled open state.
  final bool? open;

  /// Initial open state for uncontrolled mode. Defaults to `false`.
  final bool defaultOpen;

  /// Callback notified whenever the sheet requests an open state change.
  final ValueChanged<bool>? onOpenChange;

  /// Default screen edge (`top`, `right`, `bottom`, `left`). Defaults to
  /// [ShadSheetSide.right]. Can be overridden on [ShadSheetContent].
  final ShadSheetSide side;

  /// Whether tapping the dimmed backdrop closes the sheet. Defaults to `true`.
  final bool barrierDismissible;

  /// Whether pressing Escape closes the sheet. Defaults to `true`.
  final bool dismissOnEscape;

  /// Trigger widget that opens the sheet when activated.
  final Widget? trigger;

  /// Sheet content widget (typically [ShadSheetContent]).
  final Widget? content;

  /// Optional shadcn-style children (`[ShadSheetTrigger, ShadSheetContent]`).
  final List<Widget>? children;

  /// Optional backdrop scrim color (defaults to 50% black).
  final Color? barrierColor;

  /// Duration of open/close slide transitions.
  final Duration transitionDuration;

  static ShadSheetScope of(BuildContext context) => ShadSheetScope.of(context);

  static ShadSheetScope? maybeOf(BuildContext context) =>
      ShadSheetScope.maybeOf(context);

  @override
  State<ShadSheet> createState() => _ShadSheetState();
}

class _ShadSheetState extends State<ShadSheet>
    with SingleTickerProviderStateMixin {
  final OverlayPortalController _portalController = OverlayPortalController();
  late final AnimationController _animationController;
  late bool _uncontrolledOpen;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.defaultOpen;
    _animationController = AnimationController(
      vsync: this,
      duration: widget.transitionDuration,
      value: _isOpen ? 1.0 : 0.0,
    )..addStatusListener(_handleAnimationStatus);
    _portalController.show();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(ShadSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transitionDuration != widget.transitionDuration) {
      _animationController.duration = widget.transitionDuration;
    }
    final wasOpen = oldWidget.open ?? _uncontrolledOpen;
    final nowOpen = _isOpen;
    if (wasOpen != nowOpen) {
      _animateTo(nowOpen);
    }
  }

  void _animateTo(bool open) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _animationController.value = open ? 1.0 : 0.0;
      if (mounted) setState(() {});
      return;
    }
    if (open) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  void _setOpen(bool next) {
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
      _animateTo(next);
    }
    widget.onOpenChange?.call(next);
  }

  void _handleOpen() => _setOpen(true);

  void _handleClose([Object? result]) => _setOpen(false);

  @override
  void dispose() {
    _animationController.removeStatusListener(_handleAnimationStatus);
    _animationController.dispose();
    super.dispose();
  }

  Widget _resolveTrigger() {
    if (widget.trigger != null) {
      return widget.trigger is ShadSheetTrigger
          ? widget.trigger!
          : ShadSheetTrigger(child: widget.trigger!);
    }
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadSheetTrigger) return item;
      }
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadSheetContent) return item;
      }
      for (final item in widget.children!) {
        if (item is! ShadSheetTrigger) return item;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    final effectiveSide = contentWidget is ShadSheetContent
        ? (contentWidget.side ?? widget.side)
        : widget.side;
    final scrimColor = widget.barrierColor ?? const Color(0x80000000);

    return ShadSheetScope(
      isOpen: _isOpen,
      open: _handleOpen,
      close: _handleClose,
      side: effectiveSide,
      child: OverlayPortal(
        controller: _portalController,
        overlayChildBuilder: (overlayContext) {
          if (!_isOpen && _animationController.isDismissed) {
            return const SizedBox.shrink();
          }
          if (contentWidget == null) {
            return const SizedBox.shrink();
          }

          final curved = CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

          Widget panel = ShadKeyboardInsets(
            child: Align(
              alignment: _sheetAlignment(effectiveSide),
              child: SlideTransition(
                textDirection: TextDirection.ltr,
                position: Tween<Offset>(
                  begin: _sheetSlideBegin(effectiveSide),
                  end: Offset.zero,
                ).animate(curved),
                child: contentWidget,
              ),
            ),
          );

          Widget modalLayer = Stack(
            children: [
              Positioned.fill(
                child: FadeTransition(
                  opacity: curved,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.barrierDismissible ? _handleClose : () {},
                    child: ColoredBox(color: scrimColor),
                  ),
                ),
              ),
              Positioned.fill(child: panel),
            ],
          );

          modalLayer = FocusScope(
            autofocus: true,
            child: Focus(
              autofocus: true,
              canRequestFocus: true,
              child: modalLayer,
            ),
          );

          if (widget.dismissOnEscape) {
            modalLayer = CallbackShortcuts(
              bindings: <ShortcutActivator, VoidCallback>{
                const SingleActivator(LogicalKeyboardKey.escape): _handleClose,
              },
              child: modalLayer,
            );
          }

          return ShadSheetScope(
            isOpen: _isOpen,
            open: _handleOpen,
            close: _handleClose,
            side: effectiveSide,
            child: Positioned.fill(
              child: IgnorePointer(ignoring: !_isOpen, child: modalLayer),
            ),
          );
        },
        child: triggerWidget,
      ),
    );
  }
}

/// Trigger element that opens an enclosing [ShadSheet] when activated.
class ShadSheetTrigger extends StatelessWidget {
  const ShadSheetTrigger({
    super.key,
    this.child,
    this.builder,
    this.enabled = true,
    this.onTap,
  }) : assert(
         child != null || builder != null,
         'Either child or builder must be provided.',
       );

  final Widget? child;
  final Widget Function(BuildContext context, VoidCallback open)? builder;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scope = ShadSheetScope.maybeOf(context);
    void handleOpen() {
      if (!enabled) return;
      onTap?.call();
      scope?.open();
    }

    if (builder != null) {
      return builder!(context, handleOpen);
    }

    return _wrapSheetButtonOrInteractive(
      child!,
      enabled: enabled,
      onActivate: handleOpen,
    );
  }
}

/// Styled edge-anchored surface for [ShadSheet], matching shadcn/ui
/// `SheetContent`.
///
/// Renders a directional top-end close (`X`) button when [showCloseButton] is
/// `true` (default), flipping to top-left automatically in RTL layouts.
class ShadSheetContent extends StatelessWidget {
  const ShadSheetContent({
    super.key,
    this.side,
    this.showCloseButton = true,
    this.header,
    this.footer,
    this.child,
    this.children,
    this.width,
    this.maxWidth,
    this.height,
    this.maxHeight,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.shadows,
    this.closeButtonSemanticLabel = 'Close',
    this.semanticLabel,
  });

  /// Screen edge override (`top`, `right`, `bottom`, `left`).
  final ShadSheetSide? side;

  /// Shows the built-in top-end `X` close button when `true`. Defaults to
  /// `true`.
  final bool showCloseButton;

  final Widget? header;
  final Widget? footer;
  final Widget? child;
  final List<Widget>? children;
  final double? width;
  final double? maxWidth;
  final double? height;
  final double? maxHeight;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final List<BoxShadow>? shadows;
  final String closeButtonSemanticLabel;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadSheetScope.maybeOf(context);
    final resolvedSide = side ?? scope?.side ?? ShadSheetSide.right;
    final isHorizontal =
        resolvedSide == ShadSheetSide.left ||
        resolvedSide == ShadSheetSide.right;

    final edgeBorder = BorderSide(
      color: borderColor ?? colors.border,
      width: 1.0,
    );
    final border = switch (resolvedSide) {
      ShadSheetSide.right => Border(left: edgeBorder),
      ShadSheetSide.left => Border(right: edgeBorder),
      ShadSheetSide.top => Border(bottom: edgeBorder),
      ShadSheetSide.bottom => Border(top: edgeBorder),
    };

    final items = <Widget>[?header, ?child, ...?children, ?footer];

    final hasFlexChild = items.any((w) => w is Flexible);
    final columnChildren = <Widget>[];
    if (hasFlexChild) {
      columnChildren.addAll(items);
    } else {
      // Sticky header & footer with a scrollable middle so long content
      // never overflows on short screens (landscape phones, split-screen
      // windows, or with the on-screen keyboard open).
      final leading = <Widget>[];
      final middle = <Widget>[];
      final trailing = <Widget>[];
      for (final item in items) {
        if (trailing.isEmpty &&
            middle.isEmpty &&
            (identical(item, header) || item is ShadSheetHeader)) {
          leading.add(item);
        } else if (identical(item, footer) || item is ShadSheetFooter) {
          trailing.add(item);
        } else {
          middle.add(item);
        }
      }
      columnChildren.addAll(leading);
      final scrollBody = SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: middle,
        ),
      );
      if (isHorizontal) {
        // Fills the height so the footer stays pinned to the bottom.
        columnChildren.add(Expanded(child: scrollBody));
      } else if (middle.isNotEmpty) {
        columnChildren.add(Flexible(child: scrollBody));
      }
      columnChildren.addAll(trailing);
    }

    Widget body = Column(
      mainAxisSize: isHorizontal ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: columnChildren,
    );

    if (padding != null) {
      body = Padding(padding: padding!, child: body);
    }

    if (showCloseButton) {
      body = Stack(
        children: [
          body,
          PositionedDirectional(
            top: 12.0,
            end: 12.0,
            child: ShadButton(
              variant: ShadButtonVariant.ghost,
              size: ShadButtonSize.iconXs,
              semanticLabel: closeButtonSemanticLabel,
              onPressed: () => scope?.close(),
              child: ShadIcon(
                ShadIconData.x,
                size: 14.0,
                color: colors.mutedForeground,
              ),
            ),
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, layout) {
        // Size against the space actually available to the sheet (window
        // minus the on-screen keyboard), falling back to the window size.
        final windowSize =
            MediaQuery.maybeSizeOf(context) ?? const Size(800, 600);
        final viewport = Size(
          layout.hasBoundedWidth ? layout.maxWidth : windowSize.width,
          layout.hasBoundedHeight ? layout.maxHeight : windowSize.height,
        );
        final BoxConstraints constraints;
        if (isHorizontal) {
          final defaultW = math.min(viewport.width * 0.75, 384.0);
          final resolvedW =
              width ??
              (maxWidth != null ? math.min(defaultW, maxWidth!) : defaultW);
          constraints = BoxConstraints(
            minWidth: resolvedW,
            maxWidth: maxWidth ?? resolvedW,
            minHeight: viewport.height,
            maxHeight: viewport.height,
          );
        } else {
          final resolvedMaxH = maxHeight ?? viewport.height * 0.85;
          constraints = BoxConstraints(
            minWidth: width ?? viewport.width,
            maxWidth: maxWidth ?? viewport.width,
            minHeight: height ?? 0.0,
            maxHeight: height ?? resolvedMaxH,
          );
        }

        return Semantics(
          container: true,
          explicitChildNodes: true,
          scopesRoute: true,
          namesRoute: semanticLabel != null,
          label: semanticLabel,
          child: ConstrainedBox(
            constraints: constraints,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: backgroundColor ?? colors.background,
                border: border,
                boxShadow: shadows ?? theme.shadows.lg,
              ),
              child: DefaultTextStyle.merge(
                style: theme.typography.resolve(
                  theme.typography.body,
                  color: colors.foreground,
                ),
                child: SafeArea(
                  top: resolvedSide != ShadSheetSide.bottom,
                  bottom: resolvedSide != ShadSheetSide.top,
                  left: resolvedSide != ShadSheetSide.right,
                  right: resolvedSide != ShadSheetSide.left,
                  child: body,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Header section of [ShadSheetContent], matching shadcn/ui `SheetHeader`.
class ShadSheetHeader extends StatelessWidget {
  const ShadSheetHeader({
    super.key,
    this.title,
    this.description,
    this.children,
    this.padding = const EdgeInsetsDirectional.fromSTEB(16.0, 16.0, 44.0, 16.0),
    this.gap = 6.0,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final Widget? title;
  final Widget? description;
  final List<Widget>? children;
  final EdgeInsetsGeometry padding;
  final double gap;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[?title, ?description, ...?children];
    final spaced = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) spaced.add(SizedBox(height: gap));
      spaced.add(items[i]);
    }
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: spaced,
      ),
    );
  }
}

/// Title displayed inside [ShadSheetHeader], matching shadcn/ui `SheetTitle`.
class ShadSheetTitle extends StatelessWidget {
  const ShadSheetTitle({
    super.key,
    required this.child,
    this.style,
    this.textAlign,
  });

  final Widget child;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
            height: 1.3,
            letterSpacing: -0.2,
          ),
          color: theme.colors.foreground,
        )
        .merge(style);

    return Semantics(
      header: true,
      child: DefaultTextStyle.merge(
        style: effectiveStyle,
        textAlign: textAlign ?? TextAlign.start,
        child: child,
      ),
    );
  }
}

/// Description displayed inside [ShadSheetHeader], matching shadcn/ui
/// `SheetDescription`.
class ShadSheetDescription extends StatelessWidget {
  const ShadSheetDescription({
    super.key,
    required this.child,
    this.style,
    this.textAlign,
  });

  final Widget child;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(theme.typography.muted, color: theme.colors.mutedForeground)
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      textAlign: textAlign ?? TextAlign.start,
      child: child,
    );
  }
}

/// Footer section of [ShadSheetContent], matching shadcn/ui `SheetFooter`.
class ShadSheetFooter extends StatelessWidget {
  const ShadSheetFooter({
    super.key,
    this.children,
    this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.gap = 8.0,
    this.direction = Axis.vertical,
    this.mainAxisAlignment = MainAxisAlignment.end,
  });

  final List<Widget>? children;
  final Widget? child;
  final EdgeInsetsGeometry padding;
  final double gap;
  final Axis direction;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (children != null) {
      final spaced = <Widget>[];
      for (var i = 0; i < children!.length; i++) {
        if (i > 0) {
          spaced.add(
            direction == Axis.vertical
                ? SizedBox(height: gap)
                : SizedBox(width: gap),
          );
        }
        spaced.add(children![i]);
      }
      body = direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: spaced,
            )
          : Row(
              mainAxisAlignment: mainAxisAlignment,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: spaced,
            );
    } else {
      body = child ?? const SizedBox.shrink();
    }

    return Padding(padding: padding, child: body);
  }
}

/// Wraps a button or interactive element to close the enclosing [ShadSheet]
/// when activated, matching shadcn/ui `SheetClose`.
class ShadSheetClose extends StatelessWidget {
  const ShadSheetClose({
    super.key,
    this.child,
    this.builder,
    this.onPressed,
    this.result,
    this.enabled = true,
  }) : assert(
         child != null || builder != null,
         'Either child or builder must be provided.',
       );

  final Widget? child;
  final Widget Function(BuildContext context, VoidCallback close)? builder;
  final VoidCallback? onPressed;
  final Object? result;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scope = ShadSheetScope.maybeOf(context);
    void handleClose() {
      if (!enabled) return;
      onPressed?.call();
      scope?.close(result);
    }

    if (builder != null) {
      return builder!(context, handleClose);
    }

    return _wrapSheetButtonOrInteractive(
      child!,
      enabled: enabled,
      onActivate: handleClose,
    );
  }
}

Widget _wrapSheetButtonOrInteractive(
  Widget child, {
  required bool enabled,
  required VoidCallback onActivate,
}) {
  if (child is ShadButton) {
    final buttonEnabled = enabled && !child.disabled && !child.loading;
    return ShadButton(
      key: child.key,
      variant: child.variant,
      size: child.size,
      leading: child.leading,
      trailing: child.trailing,
      disabled: !buttonEnabled,
      loading: child.loading,
      loadingIndicator: child.loadingIndicator,
      rounded: child.rounded,
      borderRadius: child.borderRadius,
      backgroundColor: child.backgroundColor,
      foregroundColor: child.foregroundColor,
      borderColor: child.borderColor,
      padding: child.padding,
      width: child.width,
      height: child.height,
      fullWidth: child.fullWidth,
      focusNode: child.focusNode,
      autofocus: child.autofocus,
      cursor: child.cursor,
      semanticLabel: child.semanticLabel,
      onLongPress: child.onLongPress,
      onPressed: buttonEnabled
          ? () {
              child.onPressed?.call();
              onActivate();
            }
          : null,
      child: child.child,
    );
  }

  return ShadInteractive(
    enabled: enabled,
    onTap: onActivate,
    semanticButton: true,
    builder: (context, _) => child,
  );
}
