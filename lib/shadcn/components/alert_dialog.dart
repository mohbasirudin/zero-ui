import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_responsive_layout.dart';
import 'button.dart';

/// Size presets for [ShadAlertDialogContent], matching shadcn/ui `AlertDialog`
/// (`default` and `sm`).
enum ShadAlertDialogSize { defaultSize, sm }

/// Controller interface exposed via [ShadAlertDialog.of] /
/// [ShadAlertDialog.maybeOf] for programmatically opening or closing an alert
/// dialog.
class ShadAlertDialogScope extends InheritedWidget {
  const ShadAlertDialogScope({
    super.key,
    required this.isOpen,
    required this.open,
    required this.close,
    required super.child,
  });

  final bool isOpen;
  final VoidCallback open;
  final void Function([Object? result]) close;

  static ShadAlertDialogScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadAlertDialogScope>();
  }

  static ShadAlertDialogScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadAlertDialogScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadAlertDialogScope oldWidget) {
    return isOpen != oldWidget.isOpen;
  }
}

class _ShadAlertDialogSizeScope extends InheritedWidget {
  const _ShadAlertDialogSizeScope({required this.size, required super.child});

  final ShadAlertDialogSize size;

  static ShadAlertDialogSize of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_ShadAlertDialogSizeScope>()
            ?.size ??
        ShadAlertDialogSize.defaultSize;
  }

  @override
  bool updateShouldNotify(_ShadAlertDialogSizeScope oldWidget) {
    return size != oldWidget.size;
  }
}

/// Imperatively presents a modal shadcn/ui alert dialog using
/// [showGeneralDialog] with `barrierDismissible: false`.
///
/// Unlike [showShadDialog], an alert dialog interrupts the user and requires an
/// explicit response via [ShadAlertDialogAction] or [ShadAlertDialogCancel].
/// Tapping the dimmed backdrop or pressing Escape does not dismiss it.
Future<T?> showShadAlertDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? barrierColor,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Duration transitionDuration = const Duration(milliseconds: 200),
}) {
  final theme = ShadTheme.of(context);
  final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierColor: barrierColor ?? const Color(0x80000000),
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    transitionDuration: transitionDuration,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return ShadTheme(
        data: theme,
        child: Directionality(
          textDirection: textDirection,
          child: PopScope(
            canPop: false,
            child: ShadAlertDialogScope(
              isOpen: true,
              open: () {},
              close: ([Object? result]) {
                final navigator = Navigator.of(
                  dialogContext,
                  rootNavigator: useRootNavigator,
                );
                if (navigator.canPop()) {
                  navigator.pop(result);
                }
              },
              child: FocusScope(
                autofocus: true,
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
            ),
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

/// A modal alert dialog that interrupts the user with important content and
/// expects an explicit response, matching the shadcn/ui `AlertDialog`
/// component.
///
/// Supports controlled ([open] + [onOpenChange]) and uncontrolled
/// ([defaultOpen]) state, declarative [trigger] + [content] (or [children])
/// composition, and imperative usage via [showShadAlertDialog].
class ShadAlertDialog extends StatefulWidget {
  const ShadAlertDialog({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.trigger,
    this.content,
    this.children,
    this.barrierColor,
    this.transitionDuration = const Duration(milliseconds: 200),
  });

  /// Controlled open state. When non-null, updates must be driven via
  /// [onOpenChange].
  final bool? open;

  /// Initial open state for uncontrolled mode. Defaults to `false`.
  final bool defaultOpen;

  /// Called when the alert dialog requests a change in open state.
  final ValueChanged<bool>? onOpenChange;

  /// Trigger widget that opens the alert dialog when activated.
  final Widget? trigger;

  /// Content widget rendered inside the modal overlay (typically
  /// [ShadAlertDialogContent]).
  final Widget? content;

  /// Optional shadcn-style children list (`[ShadAlertDialogTrigger,
  /// ShadAlertDialogContent]`).
  final List<Widget>? children;

  /// Optional backdrop scrim color (defaults to 50% black).
  final Color? barrierColor;

  /// Duration of entrance/exit fade and scale transitions.
  final Duration transitionDuration;

  static ShadAlertDialogScope of(BuildContext context) =>
      ShadAlertDialogScope.of(context);

  static ShadAlertDialogScope? maybeOf(BuildContext context) =>
      ShadAlertDialogScope.maybeOf(context);

  @override
  State<ShadAlertDialog> createState() => _ShadAlertDialogState();
}

class _ShadAlertDialogState extends State<ShadAlertDialog>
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
  void didUpdateWidget(ShadAlertDialog oldWidget) {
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
      return widget.trigger is ShadAlertDialogTrigger
          ? widget.trigger
          : ShadAlertDialogTrigger(child: widget.trigger!);
    }
    if (widget.children != null) {
      for (final child in widget.children!) {
        if (child is ShadAlertDialogTrigger) return child;
      }
    }
    return null;
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final child in widget.children!) {
        if (child is ShadAlertDialogContent) return child;
      }
      for (final child in widget.children!) {
        if (child is! ShadAlertDialogTrigger) return child;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final triggerWidget = _resolveTrigger() ?? const SizedBox.shrink();
    final contentWidget = _resolveContent();
    final scrimColor = widget.barrierColor ?? const Color(0x80000000);

    return ShadAlertDialogScope(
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

          return ShadAlertDialogScope(
            isOpen: _isOpen,
            open: _handleOpen,
            close: _handleClose,
            child: Positioned.fill(
              child: IgnorePointer(
                ignoring: !_isOpen,
                child: Stack(
                  children: [
                    // Non-dismissible barrier absorbs all pointer events.
                    Positioned.fill(
                      child: FadeTransition(
                        opacity: curved,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {},
                          child: ColoredBox(color: scrimColor),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: FocusScope(
                        autofocus: true,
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
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        child: triggerWidget,
      ),
    );
  }
}

/// Trigger element that opens an enclosing [ShadAlertDialog] when activated.
class ShadAlertDialogTrigger extends StatelessWidget {
  const ShadAlertDialogTrigger({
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
    final scope = ShadAlertDialogScope.maybeOf(context);
    void handleOpen() {
      if (!enabled) return;
      onTap?.call();
      scope?.open();
    }

    if (builder != null) {
      return builder!(context, handleOpen);
    }

    return _wrapTriggerChild(child!, enabled: enabled, onActivate: handleOpen);
  }
}

/// Styled modal surface for a [ShadAlertDialog], matching shadcn/ui
/// `AlertDialogContent`.
class ShadAlertDialogContent extends StatelessWidget {
  const ShadAlertDialogContent({
    super.key,
    this.size = ShadAlertDialogSize.defaultSize,
    this.header,
    this.footer,
    this.child,
    this.children,
    this.maxWidth,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.gap = 16.0,
    this.semanticLabel,
  });

  /// Size preset (`defaultSize` or `sm`).
  final ShadAlertDialogSize size;

  /// Optional header convenience slot (typically [ShadAlertDialogHeader]).
  final Widget? header;

  /// Optional footer convenience slot (typically [ShadAlertDialogFooter]).
  final Widget? footer;

  /// Optional single body child.
  final Widget? child;

  /// Optional composable children (`ShadAlertDialogHeader`, body,
  /// `ShadAlertDialogFooter`).
  final List<Widget>? children;

  /// Maximum dialog width override. Defaults to `512.0` (`defaultSize`) or
  /// `320.0` (`sm`).
  final double? maxWidth;

  /// Inner padding override. Defaults to `24.0` (`defaultSize`) or `16.0`
  /// (`sm`).
  final EdgeInsetsGeometry? padding;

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

  /// Accessible label for the alert dialog container.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isSm = size == ShadAlertDialogSize.sm;

    final effectiveMaxWidth = maxWidth ?? (isSm ? 320.0 : 512.0);
    final effectivePadding = padding ?? EdgeInsets.all(isSm ? 16.0 : 24.0);
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusXl;

    final items = <Widget>[?header, ?child, ...?children, ?footer];

    final spaced = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) spaced.add(SizedBox(height: gap));
      spaced.add(items[i]);
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      scopesRoute: true,
      namesRoute: semanticLabel != null,
      label: semanticLabel,
      child: _ShadAlertDialogSizeScope(
        size: size,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: backgroundColor ?? colors.background,
              borderRadius: effectiveRadius,
              border: Border.all(
                color: borderColor ?? colors.border,
                width: 1.0,
              ),
              boxShadow: shadows ?? theme.shadows.lg,
            ),
            child: ClipRRect(
              borderRadius: effectiveRadius,
              child: DefaultTextStyle.merge(
                style: theme.typography.resolve(
                  theme.typography.body,
                  color: colors.foreground,
                ),
                child: SingleChildScrollView(
                  padding: effectivePadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: spaced,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header section of a [ShadAlertDialogContent] holding optional
/// [ShadAlertDialogMedia], [ShadAlertDialogTitle], and
/// [ShadAlertDialogDescription].
class ShadAlertDialogHeader extends StatelessWidget {
  const ShadAlertDialogHeader({
    super.key,
    this.media,
    this.title,
    this.description,
    this.children,
    this.gap = 8.0,
    this.mediaGap = 16.0,
    this.crossAxisAlignment,
  });

  final Widget? media;
  final Widget? title;
  final Widget? description;
  final List<Widget>? children;
  final double gap;
  final double mediaGap;
  final CrossAxisAlignment? crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final size = _ShadAlertDialogSizeScope.of(context);
    final isSm = size == ShadAlertDialogSize.sm;

    Widget? resolvedMedia = media;
    final textItems = <Widget>[];

    if (title != null) textItems.add(title!);
    if (description != null) textItems.add(description!);

    if (children != null) {
      for (final child in children!) {
        if (child is ShadAlertDialogMedia && resolvedMedia == null) {
          resolvedMedia = child;
        } else {
          textItems.add(child);
        }
      }
    }

    final effectiveAlignment =
        crossAxisAlignment ??
        (isSm ? CrossAxisAlignment.center : CrossAxisAlignment.start);

    final spacedText = <Widget>[];
    for (var i = 0; i < textItems.length; i++) {
      if (i > 0) spacedText.add(SizedBox(height: gap));
      spacedText.add(textItems[i]);
    }

    final textColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: effectiveAlignment,
      children: spacedText,
    );

    if (resolvedMedia == null) {
      return textColumn;
    }

    if (isSm) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: effectiveAlignment,
        children: [
          resolvedMedia,
          SizedBox(height: mediaGap * 0.75),
          textColumn,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        resolvedMedia,
        SizedBox(width: mediaGap),
        Expanded(child: textColumn),
      ],
    );
  }
}

/// Media badge container displayed inside [ShadAlertDialogHeader] for icons or
/// illustrations, matching shadcn/ui `AlertDialogMedia`.
class ShadAlertDialogMedia extends StatelessWidget {
  const ShadAlertDialogMedia({
    super.key,
    required this.child,
    this.size = 40.0,
    this.iconSize = 20.0,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
    this.destructive = false,
  });

  final Widget child;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadiusGeometry? borderRadius;

  /// Applies subtle destructive tinting (`bg-destructive/10 text-destructive`).
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isDark = theme.brightness == Brightness.dark;

    final effectiveBg =
        backgroundColor ??
        (destructive
            ? colors.destructive.withValues(alpha: isDark ? 0.2 : 0.1)
            : colors.muted);
    final effectiveFg =
        foregroundColor ??
        (destructive ? colors.destructive : colors.foreground);
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusLg;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: effectiveRadius,
      ),
      alignment: Alignment.center,
      child: IconTheme(
        data: IconThemeData(size: iconSize, color: effectiveFg),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: effectiveFg),
          child: child,
        ),
      ),
    );
  }
}

/// Title displayed inside [ShadAlertDialogHeader], matching shadcn/ui
/// `AlertDialogTitle`.
class ShadAlertDialogTitle extends StatelessWidget {
  const ShadAlertDialogTitle({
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
    final dialogSize = _ShadAlertDialogSizeScope.of(context);
    final isSm = dialogSize == ShadAlertDialogSize.sm;

    final effectiveStyle = theme.typography
        .resolve(
          TextStyle(
            fontSize: isSm ? 16.0 : 18.0,
            fontWeight: FontWeight.w600,
            height: 1.3,
            letterSpacing: -0.25,
          ),
          color: theme.colors.foreground,
        )
        .merge(style);

    return Semantics(
      header: true,
      child: DefaultTextStyle.merge(
        style: effectiveStyle,
        textAlign: textAlign ?? (isSm ? TextAlign.center : TextAlign.start),
        child: child,
      ),
    );
  }
}

/// Description displayed beneath [ShadAlertDialogTitle], matching shadcn/ui
/// `AlertDialogDescription`.
class ShadAlertDialogDescription extends StatelessWidget {
  const ShadAlertDialogDescription({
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
    final dialogSize = _ShadAlertDialogSizeScope.of(context);
    final isSm = dialogSize == ShadAlertDialogSize.sm;

    final effectiveStyle = theme.typography
        .resolve(theme.typography.muted, color: theme.colors.mutedForeground)
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      textAlign: textAlign ?? (isSm ? TextAlign.center : TextAlign.start),
      child: child,
    );
  }
}

/// Action footer of [ShadAlertDialogContent], matching shadcn/ui
/// `AlertDialogFooter`.
class ShadAlertDialogFooter extends StatelessWidget {
  const ShadAlertDialogFooter({
    super.key,
    required this.children,
    this.gap = 8.0,
    this.mainAxisAlignment,
  });

  final List<Widget> children;
  final double gap;
  final MainAxisAlignment? mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final dialogSize = _ShadAlertDialogSizeScope.of(context);
    final isSm = dialogSize == ShadAlertDialogSize.sm;

    // shadcn/ui: `flex-col-reverse gap-2 sm:flex-row sm:justify-end`, and a
    // two-column grid for the `sm` size on every screen.
    return ShadResponsiveActions(
      gap: gap,
      mainAxisAlignment:
          mainAxisAlignment ??
          (isSm ? MainAxisAlignment.center : MainAxisAlignment.end),
      stackOnMobile: !isSm,
      expandInRow: isSm,
      children: children,
    );
  }
}

/// Primary confirmation button inside a [ShadAlertDialogFooter], matching
/// shadcn/ui `AlertDialogAction`.
class ShadAlertDialogAction extends StatelessWidget {
  const ShadAlertDialogAction({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = ShadButtonVariant.defaultVariant,
    this.size = ShadButtonSize.defaultSize,
    this.closeOnPressed = true,
    this.result = true,
    this.disabled = false,
    this.loading = false,
    this.leading,
    this.trailing,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final bool closeOnPressed;
  final Object? result;
  final bool disabled;
  final bool loading;
  final Widget? leading;
  final Widget? trailing;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scope = ShadAlertDialogScope.maybeOf(context);
    final dialogSize = _ShadAlertDialogSizeScope.of(context);

    return ShadButton(
      variant: variant,
      size: size,
      disabled: disabled,
      loading: loading,
      leading: leading,
      trailing: trailing,
      fullWidth: dialogSize == ShadAlertDialogSize.sm,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      onPressed: disabled || loading
          ? null
          : () {
              onPressed?.call();
              if (closeOnPressed) {
                scope?.close(result);
              }
            },
      child: child,
    );
  }
}

/// Cancel button inside a [ShadAlertDialogFooter], defaulting to
/// [ShadButtonVariant.outline], matching shadcn/ui `AlertDialogCancel`.
class ShadAlertDialogCancel extends StatelessWidget {
  const ShadAlertDialogCancel({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = ShadButtonVariant.outline,
    this.size = ShadButtonSize.defaultSize,
    this.closeOnPressed = true,
    this.result = false,
    this.disabled = false,
    this.leading,
    this.trailing,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final bool closeOnPressed;
  final Object? result;
  final bool disabled;
  final Widget? leading;
  final Widget? trailing;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scope = ShadAlertDialogScope.maybeOf(context);
    final dialogSize = _ShadAlertDialogSizeScope.of(context);

    return ShadButton(
      variant: variant,
      size: size,
      disabled: disabled,
      leading: leading,
      trailing: trailing,
      fullWidth: dialogSize == ShadAlertDialogSize.sm,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      onPressed: disabled
          ? null
          : () {
              onPressed?.call();
              if (closeOnPressed) {
                scope?.close(result);
              }
            },
      child: child,
    );
  }
}

Widget _wrapTriggerChild(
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
