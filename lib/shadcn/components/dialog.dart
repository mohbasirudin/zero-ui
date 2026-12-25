import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_responsive_layout.dart';
import 'button.dart';

/// Controller interface exposed via [ShadDialog.of] / [ShadDialog.maybeOf] for
/// programmatically opening or closing a dialog.
class ShadDialogScope extends InheritedWidget {
  const ShadDialogScope({
    super.key,
    required this.isOpen,
    required this.open,
    required this.close,
    required super.child,
  });

  final bool isOpen;
  final VoidCallback open;
  final void Function([Object? result]) close;

  static ShadDialogScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadDialogScope>();
  }

  static ShadDialogScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadDialogScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadDialogScope oldWidget) {
    return isOpen != oldWidget.isOpen;
  }
}

/// Imperatively presents a modal shadcn/ui dialog using [showGeneralDialog]
/// with backdrop tap dismissal (`barrierDismissible: true`) and Escape key
/// dismissal.
Future<T?> showShadDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
  bool dismissOnEscape = true,
  Color? barrierColor,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Duration transitionDuration = const Duration(milliseconds: 200),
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

      Widget dialogBody = FocusScope(
        autofocus: true,
        child: Focus(
          autofocus: true,
          canRequestFocus: true,
          child: ShadKeyboardInsets(
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: builder(dialogContext),
                ),
              ),
            ),
          ),
        ),
      );

      if (dismissOnEscape) {
        dialogBody = CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.escape): handleClose,
          },
          child: dialogBody,
        );
      } else {
        dialogBody = PopScope(canPop: false, child: dialogBody);
      }

      return ShadTheme(
        data: theme,
        child: Directionality(
          textDirection: textDirection,
          child: ShadDialogScope(
            isOpen: true,
            open: () {},
            close: handleClose,
            child: dialogBody,
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// A window overlaid on either the primary window or another dialog window,
/// rendering the content underneath inert, matching the shadcn/ui `Dialog`
/// component.
///
/// Supports controlled ([open] + [onOpenChange]) and uncontrolled
/// ([defaultOpen]) state, declarative [trigger] + [content] (or [children])
/// composition, backdrop and Escape key dismissal, and imperative usage via
/// [showShadDialog].
class ShadDialog extends StatefulWidget {
  const ShadDialog({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.trigger,
    this.content,
    this.children,
    this.barrierDismissible = true,
    this.dismissOnEscape = true,
    this.barrierColor,
    this.transitionDuration = const Duration(milliseconds: 200),
  });

  /// Controlled open state.
  final bool? open;

  /// Initial open state in uncontrolled mode. Defaults to `false`.
  final bool defaultOpen;

  /// Callback notified whenever the dialog requests an open state transition.
  final ValueChanged<bool>? onOpenChange;

  /// Trigger widget that opens the dialog when activated.
  final Widget? trigger;

  /// Modal content widget (typically [ShadDialogContent]).
  final Widget? content;

  /// Optional shadcn-style children (`[ShadDialogTrigger, ShadDialogContent]`).
  final List<Widget>? children;

  /// Whether tapping the dimmed backdrop closes the dialog. Defaults to `true`.
  final bool barrierDismissible;

  /// Whether pressing Escape closes the dialog. Defaults to `true`.
  final bool dismissOnEscape;

  /// Optional backdrop scrim color (defaults to 50% black).
  final Color? barrierColor;

  /// Duration of open/close animations.
  final Duration transitionDuration;

  static ShadDialogScope of(BuildContext context) =>
      ShadDialogScope.of(context);

  static ShadDialogScope? maybeOf(BuildContext context) =>
      ShadDialogScope.maybeOf(context);

  @override
  State<ShadDialog> createState() => _ShadDialogState();
}

class _ShadDialogState extends State<ShadDialog>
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
  void didUpdateWidget(ShadDialog oldWidget) {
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

  Widget? _resolveTrigger() {
    if (widget.trigger != null) {
      return widget.trigger is ShadDialogTrigger
          ? widget.trigger
          : ShadDialogTrigger(child: widget.trigger!);
    }
    if (widget.children != null) {
      for (final child in widget.children!) {
        if (child is ShadDialogTrigger) return child;
      }
    }
    return null;
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final child in widget.children!) {
        if (child is ShadDialogContent) return child;
      }
      for (final child in widget.children!) {
        if (child is! ShadDialogTrigger) return child;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final triggerWidget = _resolveTrigger() ?? const SizedBox.shrink();
    final contentWidget = _resolveContent();
    final scrimColor = widget.barrierColor ?? const Color(0x80000000);

    return ShadDialogScope(
      isOpen: _isOpen,
      open: _handleOpen,
      close: _handleClose,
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
              Positioned.fill(
                child: ShadKeyboardInsets(
                  child: SafeArea(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: FadeTransition(
                          opacity: curved,
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.95,
                              end: 1.0,
                            ).animate(curved),
                            child: contentWidget,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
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

          return ShadDialogScope(
            isOpen: _isOpen,
            open: _handleOpen,
            close: _handleClose,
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

/// Trigger element that opens an enclosing [ShadDialog] when activated.
class ShadDialogTrigger extends StatelessWidget {
  const ShadDialogTrigger({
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
    final scope = ShadDialogScope.maybeOf(context);
    void handleOpen() {
      if (!enabled) return;
      onTap?.call();
      scope?.open();
    }

    if (builder != null) {
      return builder!(context, handleOpen);
    }

    return _wrapDialogButtonOrInteractive(
      child!,
      enabled: enabled,
      onActivate: handleOpen,
    );
  }
}

/// Styled modal container for [ShadDialog], matching shadcn/ui `DialogContent`.
///
/// Renders a top-end close (`X`) button by default ([showCloseButton] = `true`),
/// constrains width via [maxWidth] (default `512.0`), and supports scrollable
/// body content with sticky [ShadDialogHeader] and [ShadDialogFooter] when
/// [scrollable] is `true`.
class ShadDialogContent extends StatelessWidget {
  const ShadDialogContent({
    super.key,
    this.showCloseButton = true,
    this.maxWidth = 512.0,
    this.maxHeight,
    this.scrollable = false,
    this.header,
    this.footer,
    this.child,
    this.children,
    this.padding = const EdgeInsets.all(24.0),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.gap = 16.0,
    this.closeButtonSemanticLabel = 'Close',
    this.semanticLabel,
  });

  /// Shows the built-in top-end `X` close button when `true`. Defaults to
  /// `true`.
  final bool showCloseButton;

  /// Maximum width of the dialog surface (`sm:max-w-lg` = `512.0`).
  final double maxWidth;

  /// Optional maximum height of the dialog surface (especially useful when
  /// [scrollable] is `true`).
  final double? maxHeight;

  /// Makes the dialog body scrollable while keeping any [ShadDialogHeader] and
  /// [ShadDialogFooter] sticky.
  final bool scrollable;

  /// Optional header convenience slot.
  final Widget? header;

  /// Optional footer convenience slot.
  final Widget? footer;

  /// Optional single body child.
  final Widget? child;

  /// Optional composable children (`ShadDialogHeader`, body,
  /// `ShadDialogFooter`).
  final List<Widget>? children;

  /// Inner padding around content. Defaults to `EdgeInsets.all(24.0)`.
  final EdgeInsetsGeometry padding;

  /// Surface background color override (defaults to `colors.background`).
  final Color? backgroundColor;

  /// Border color override (defaults to `colors.border`).
  final Color? borderColor;

  /// Corner radius override (defaults to `theme.radii.borderRadiusXl`).
  final BorderRadiusGeometry? borderRadius;

  /// Elevation shadows override (defaults to `theme.shadows.lg`).
  final List<BoxShadow>? shadows;

  /// Vertical gap between sections. Defaults to `16.0`.
  final double gap;

  /// Accessibility label for the built-in close button.
  final String closeButtonSemanticLabel;

  /// Accessibility label for the dialog container.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadDialogScope.maybeOf(context);
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusXl;
    final viewportHeight = MediaQuery.maybeSizeOf(context)?.height ?? 800.0;
    final resolvedMaxHeight =
        maxHeight ?? (scrollable ? viewportHeight * 0.85 : null);

    Widget buildBody() {
      if (!scrollable) {
        final items = <Widget>[?header, ?child, ...?children, ?footer];
        final spaced = <Widget>[];
        for (var i = 0; i < items.length; i++) {
          if (i > 0) spaced.add(SizedBox(height: gap));
          spaced.add(items[i]);
        }
        // Scrolls only when the dialog is taller than the viewport (short
        // phone screens, landscape, or with the keyboard open).
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: spaced,
          ),
        );
      }

      // Sticky header & footer with scrollable middle section.
      Widget? resolvedHeader = header;
      Widget? resolvedFooter = footer;
      final bodyItems = <Widget>[?child];

      if (children != null) {
        for (final item in children!) {
          if (item is ShadDialogHeader && resolvedHeader == null) {
            resolvedHeader = item;
          } else if (item is ShadDialogFooter && resolvedFooter == null) {
            resolvedFooter = item;
          } else {
            bodyItems.add(item);
          }
        }
      }

      final spacedMiddle = <Widget>[];
      for (var i = 0; i < bodyItems.length; i++) {
        if (i > 0) spacedMiddle.add(SizedBox(height: gap));
        spacedMiddle.add(bodyItems[i]);
      }

      final sections = <Widget>[];
      if (resolvedHeader != null) {
        sections.add(resolvedHeader);
      }
      if (spacedMiddle.isNotEmpty) {
        if (sections.isNotEmpty) sections.add(SizedBox(height: gap));
        sections.add(
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: spacedMiddle,
              ),
            ),
          ),
        );
      }
      if (resolvedFooter != null) {
        if (sections.isNotEmpty) sections.add(SizedBox(height: gap));
        sections.add(resolvedFooter);
      }

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: sections,
      );
    }

    Widget surface = Padding(padding: padding, child: buildBody());

    if (showCloseButton) {
      surface = Stack(
        children: [
          surface,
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

    return Semantics(
      container: true,
      explicitChildNodes: true,
      scopesRoute: true,
      namesRoute: semanticLabel != null,
      label: semanticLabel,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: resolvedMaxHeight ?? double.infinity,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor ?? colors.background,
            borderRadius: effectiveRadius,
            border: Border.all(color: borderColor ?? colors.border, width: 1.0),
            boxShadow: shadows ?? theme.shadows.lg,
          ),
          child: ClipRRect(
            borderRadius: effectiveRadius,
            child: DefaultTextStyle.merge(
              style: theme.typography.resolve(
                theme.typography.body,
                color: colors.foreground,
              ),
              child: surface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Header section of [ShadDialogContent], matching shadcn/ui `DialogHeader`.
class ShadDialogHeader extends StatelessWidget {
  const ShadDialogHeader({
    super.key,
    this.title,
    this.description,
    this.children,
    this.gap = 6.0,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final Widget? title;
  final Widget? description;
  final List<Widget>? children;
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
      padding: const EdgeInsetsDirectional.only(end: 24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: spaced,
      ),
    );
  }
}

/// Title displayed inside [ShadDialogHeader], matching shadcn/ui `DialogTitle`.
class ShadDialogTitle extends StatelessWidget {
  const ShadDialogTitle({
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
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
            height: 1.25,
            letterSpacing: -0.25,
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

/// Description displayed inside [ShadDialogHeader], matching shadcn/ui
/// `DialogDescription`.
class ShadDialogDescription extends StatelessWidget {
  const ShadDialogDescription({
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

/// Action footer of [ShadDialogContent], matching shadcn/ui `DialogFooter`.
class ShadDialogFooter extends StatelessWidget {
  const ShadDialogFooter({
    super.key,
    this.children,
    this.child,
    this.showCloseButton = false,
    this.closeButtonLabel = 'Close',
    this.gap = 8.0,
    this.mainAxisAlignment = MainAxisAlignment.end,
  });

  final List<Widget>? children;
  final Widget? child;

  /// Appends a built-in outline [ShadDialogClose] button when `true`.
  /// Defaults to `false`.
  final bool showCloseButton;

  /// Label for the optional built-in close button. Defaults to `'Close'`.
  final String closeButtonLabel;

  final double gap;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      ?child,
      ...?children,
      if (showCloseButton)
        ShadDialogClose(
          child: ShadButton(
            variant: ShadButtonVariant.outline,
            child: Text(closeButtonLabel),
          ),
        ),
    ];

    // shadcn/ui: `flex-col-reverse gap-2 sm:flex-row sm:justify-end`.
    return ShadResponsiveActions(
      gap: gap,
      mainAxisAlignment: mainAxisAlignment,
      children: items,
    );
  }
}

/// Wraps a button or interactive element to close the enclosing [ShadDialog]
/// when activated, matching shadcn/ui `DialogClose`.
class ShadDialogClose extends StatelessWidget {
  const ShadDialogClose({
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
    final scope = ShadDialogScope.maybeOf(context);
    void handleClose() {
      if (!enabled) return;
      onPressed?.call();
      scope?.close(result);
    }

    if (builder != null) {
      return builder!(context, handleClose);
    }

    return _wrapDialogButtonOrInteractive(
      child!,
      enabled: enabled,
      onActivate: handleClose,
    );
  }
}

Widget _wrapDialogButtonOrInteractive(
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
