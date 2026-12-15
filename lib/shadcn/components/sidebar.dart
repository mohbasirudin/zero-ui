import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import 'button.dart';
import 'separator.dart';
import 'sheet.dart';
import 'skeleton.dart';
import 'tooltip.dart';

/// Default desktop width of an expanded [ShadSidebar] (`16rem` / `256px`).
const double shadSidebarWidth = 256.0;

/// Default width of a mobile [ShadSidebar] sheet (`18rem` / `288px`).
const double shadSidebarWidthMobile = 288.0;

/// Default width of an icon-collapsed [ShadSidebar] (`3rem` / `48px`).
const double shadSidebarWidthIcon = 48.0;

/// Default viewport width breakpoint below which [ShadSidebar] switches to
/// mobile sheet mode (`768px`).
const double shadSidebarMobileBreakpoint = 768.0;

/// Physical edge on which a [ShadSidebar] is anchored.
enum ShadSidebarSide {
  left,
  right,
}

/// Visual presentation variant for [ShadSidebar].
enum ShadSidebarVariant {
  /// Standard full-height sidebar flush against the viewport edge.
  sidebar,

  /// Floating rounded card sidebar with outer padding and shadow.
  floating,

  /// Flush sidebar paired with a rounded elevated [ShadSidebarInset] surface.
  inset,
}

/// Collapse behavior of [ShadSidebar] on desktop viewports.
enum ShadSidebarCollapsible {
  /// Slides completely off-canvas when collapsed.
  offcanvas,

  /// Collapses to a compact icon rail (`48px`) showing tooltips on hover.
  icon,

  /// Always expanded; cannot be collapsed.
  none,
}

/// Expanded or collapsed desktop state of [ShadSidebar].
enum ShadSidebarState {
  expanded,
  collapsed,
}

/// Visual variants for [ShadSidebarMenuButton].
enum ShadSidebarMenuButtonVariant {
  defaultVariant,
  outline,
}

/// Size presets for [ShadSidebarMenuButton].
enum ShadSidebarMenuButtonSize {
  defaultSize,
  sm,
  lg,
}

/// Size presets for [ShadSidebarMenuSubButton].
enum ShadSidebarMenuSubButtonSize {
  sm,
  md,
}

/// Sidebar state and controls exposed via [ShadSidebar.of],
/// [ShadSidebar.maybeOf], [ShadSidebarScope.of], and [ShadSidebarScope.maybeOf]
/// — matching shadcn/ui's `useSidebar` hook.
class ShadSidebarScope extends InheritedWidget {
  const ShadSidebarScope({
    super.key,
    required this.state,
    required this.open,
    required this.setOpen,
    required this.openMobile,
    required this.setOpenMobile,
    required this.isMobile,
    required this.toggleSidebar,
    required this.sidebarWidth,
    required this.sidebarWidthMobile,
    required this.sidebarWidthIcon,
    required this.hasInsetSidebar,
    required this.primarySide,
    required super.child,
  });

  /// Current desktop state (`expanded` or `collapsed`).
  final ShadSidebarState state;

  /// Whether the desktop sidebar is currently open.
  final bool open;

  /// Updates the desktop open state.
  final ValueChanged<bool> setOpen;

  /// Whether the mobile sheet sidebar is currently open.
  final bool openMobile;

  /// Updates the mobile sheet open state.
  final ValueChanged<bool> setOpenMobile;

  /// Whether the active viewport is below the mobile breakpoint.
  final bool isMobile;

  /// Toggles the sidebar (mobile sheet on mobile, desktop state on desktop).
  final VoidCallback toggleSidebar;

  /// Configured expanded width on desktop.
  final double sidebarWidth;

  /// Configured width of the mobile sheet sidebar.
  final double sidebarWidthMobile;

  /// Configured width of the icon-collapsed desktop sidebar.
  final double sidebarWidthIcon;

  /// Whether an enclosing provider hosts a [ShadSidebarVariant.inset] sidebar.
  final bool hasInsetSidebar;

  /// Side of the primary sidebar inside the provider (used for inset margins).
  final ShadSidebarSide primarySide;

  /// Returns the nearest [ShadSidebarScope] or `null` if none exists.
  static ShadSidebarScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadSidebarScope>();
  }

  /// Returns the nearest [ShadSidebarScope], throwing if none is found.
  static ShadSidebarScope of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope == null) {
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary(
          'ShadSidebar.of() called with no ShadSidebarProvider ancestor.',
        ),
        ErrorDescription(
          'Wrap your layout in a ShadSidebarProvider before using ShadSidebar '
          'or calling ShadSidebar.of(context).',
        ),
      ]);
    }
    return scope;
  }

  @override
  bool updateShouldNotify(ShadSidebarScope oldWidget) {
    return state != oldWidget.state ||
        open != oldWidget.open ||
        openMobile != oldWidget.openMobile ||
        isMobile != oldWidget.isMobile ||
        sidebarWidth != oldWidget.sidebarWidth ||
        sidebarWidthMobile != oldWidget.sidebarWidthMobile ||
        sidebarWidthIcon != oldWidget.sidebarWidthIcon ||
        hasInsetSidebar != oldWidget.hasInsetSidebar ||
        primarySide != oldWidget.primarySide;
  }
}

class _ShadSidebarPanelScope extends InheritedWidget {
  const _ShadSidebarPanelScope({
    required this.side,
    required this.variant,
    required this.collapsible,
    required this.isMobileSheet,
    required this.isIconCollapsed,
    required super.child,
  });

  final ShadSidebarSide side;
  final ShadSidebarVariant variant;
  final ShadSidebarCollapsible collapsible;
  final bool isMobileSheet;
  final bool isIconCollapsed;

  static _ShadSidebarPanelScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadSidebarPanelScope>();
  }

  @override
  bool updateShouldNotify(_ShadSidebarPanelScope oldWidget) {
    return side != oldWidget.side ||
        variant != oldWidget.variant ||
        collapsible != oldWidget.collapsible ||
        isMobileSheet != oldWidget.isMobileSheet ||
        isIconCollapsed != oldWidget.isIconCollapsed;
  }
}

class _ShadSidebarMenuItemScope extends InheritedWidget {
  const _ShadSidebarMenuItemScope({
    required this.isHovered,
    required this.hasAction,
    required this.isActive,
    required super.child,
  });

  final bool isHovered;
  final bool hasAction;
  final bool isActive;

  static _ShadSidebarMenuItemScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadSidebarMenuItemScope>();
  }

  @override
  bool updateShouldNotify(_ShadSidebarMenuItemScope oldWidget) {
    return isHovered != oldWidget.isHovered ||
        hasAction != oldWidget.hasAction ||
        isActive != oldWidget.isActive;
  }
}

/// Manages sidebar state, responsive mobile sheet switching, and the global
/// `Ctrl+B` / `Cmd+B` toggle shortcut, matching shadcn/ui `SidebarProvider`.
class ShadSidebarProvider extends StatefulWidget {
  const ShadSidebarProvider({
    super.key,
    this.open,
    this.defaultOpen = true,
    this.onOpenChange,
    this.openMobile,
    this.defaultOpenMobile = false,
    this.onOpenMobileChange,
    this.mobileBreakpoint = shadSidebarMobileBreakpoint,
    this.sidebarWidth = shadSidebarWidth,
    this.sidebarWidthMobile = shadSidebarWidthMobile,
    this.sidebarWidthIcon = shadSidebarWidthIcon,
    this.enableKeyboardShortcut = true,
    this.shortcutKey = LogicalKeyboardKey.keyB,
    this.isMobile,
    this.backgroundColor,
    this.child,
    this.children,
  }) : assert(
          (child != null) != (children != null),
          'Provide either child or children, but not both.',
        );

  /// Controlled desktop open state. When `null`, managed internally.
  final bool? open;

  /// Initial desktop open state in uncontrolled mode (defaults to `true`).
  final bool defaultOpen;

  /// Callback notified whenever desktop open state changes.
  final ValueChanged<bool>? onOpenChange;

  /// Controlled mobile sheet open state. When `null`, managed internally.
  final bool? openMobile;

  /// Initial mobile sheet open state in uncontrolled mode (defaults to `false`).
  final bool defaultOpenMobile;

  /// Callback notified whenever mobile sheet open state changes.
  final ValueChanged<bool>? onOpenMobileChange;

  /// Viewport width threshold below which mobile sheet mode activates
  /// (defaults to `768.0`).
  final double mobileBreakpoint;

  /// Expanded desktop width of descendant sidebars (defaults to `256.0`).
  final double sidebarWidth;

  /// Mobile sheet width of descendant sidebars (defaults to `288.0`).
  final double sidebarWidthMobile;

  /// Collapsed icon-rail width of descendant sidebars (defaults to `48.0`).
  final double sidebarWidthIcon;

  /// Enables global `Ctrl+B` / `Cmd+B` toggling (defaults to `true`).
  final bool enableKeyboardShortcut;

  /// Keyboard key paired with Ctrl or Cmd (defaults to [LogicalKeyboardKey.keyB]).
  final LogicalKeyboardKey shortcutKey;

  /// Optional explicit override for responsive mobile detection.
  final bool? isMobile;

  /// Optional wrapper background color override.
  final Color? backgroundColor;

  /// Single custom child subtree.
  final Widget? child;

  /// Composable layout children (typically `[ShadSidebar, ShadSidebarInset]`).
  final List<Widget>? children;

  @override
  State<ShadSidebarProvider> createState() => _ShadSidebarProviderState();
}

class _ShadSidebarProviderState extends State<ShadSidebarProvider> {
  late bool _uncontrolledOpen;
  late bool _uncontrolledOpenMobile;
  bool _shortcutRegistered = false;
  bool _lastIsMobile = false;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;
  bool get _isOpenMobile => widget.openMobile ?? _uncontrolledOpenMobile;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.open ?? widget.defaultOpen;
    _uncontrolledOpenMobile = widget.openMobile ?? widget.defaultOpenMobile;
    if (widget.enableKeyboardShortcut) {
      _registerShortcut();
    }
  }

  @override
  void didUpdateWidget(ShadSidebarProvider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open != null && oldWidget.open == null) {
      _uncontrolledOpen = widget.open!;
    }
    if (widget.openMobile != null && oldWidget.openMobile == null) {
      _uncontrolledOpenMobile = widget.openMobile!;
    }
    if (widget.enableKeyboardShortcut && !_shortcutRegistered) {
      _registerShortcut();
    } else if (!widget.enableKeyboardShortcut && _shortcutRegistered) {
      _unregisterShortcut();
    }
  }

  void _registerShortcut() {
    if (_shortcutRegistered) return;
    HardwareKeyboard.instance.addHandler(_handleGlobalKeyEvent);
    _shortcutRegistered = true;
  }

  void _unregisterShortcut() {
    if (!_shortcutRegistered) return;
    HardwareKeyboard.instance.removeHandler(_handleGlobalKeyEvent);
    _shortcutRegistered = false;
  }

  bool _handleGlobalKeyEvent(KeyEvent event) {
    if (!widget.enableKeyboardShortcut || !mounted) return false;
    if (event is! KeyDownEvent) return false;
    if (event.logicalKey != widget.shortcutKey) return false;
    final keyboard = HardwareKeyboard.instance;
    final hasPrimaryModifier =
        keyboard.isControlPressed || keyboard.isMetaPressed;
    if (!hasPrimaryModifier || keyboard.isAltPressed) return false;
    _toggleSidebar();
    return true;
  }

  void _setOpen(bool next) {
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
    }
    widget.onOpenChange?.call(next);
  }

  void _setOpenMobile(bool next) {
    if (_isOpenMobile == next) return;
    if (widget.openMobile == null) {
      setState(() => _uncontrolledOpenMobile = next);
    }
    widget.onOpenMobileChange?.call(next);
  }

  void _toggleSidebar() {
    if (_lastIsMobile) {
      _setOpenMobile(!_isOpenMobile);
    } else {
      _setOpen(!_isOpen);
    }
  }

  @override
  void dispose() {
    _unregisterShortcut();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final viewportWidth = MediaQuery.maybeSizeOf(context)?.width ?? 1024.0;
    final isMobile = widget.isMobile ?? (viewportWidth < widget.mobileBreakpoint);
    _lastIsMobile = isMobile;
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;

    var hasInsetSidebar = false;
    var primarySide = ShadSidebarSide.left;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadSidebar) {
          primarySide = item.side;
          if (item.variant == ShadSidebarVariant.inset) {
            hasInsetSidebar = true;
          }
        }
      }
    }

    final state = _isOpen ? ShadSidebarState.expanded : ShadSidebarState.collapsed;

    Widget body;
    if (widget.child != null) {
      body = widget.child!;
    } else {
      final rawChildren = widget.children!;
      body = LayoutBuilder(
        builder: (context, constraints) {
          final leftSidebars = <Widget>[];
          final middleItems = <Widget>[];
          final rightSidebars = <Widget>[];

          for (final item in rawChildren) {
            if (item is ShadSidebar) {
              if (item.side == ShadSidebarSide.right) {
                rightSidebars.add(item);
              } else {
                leftSidebars.add(item);
              }
            } else if (item is ShadSidebarInset && constraints.hasBoundedWidth) {
              middleItems.add(
                Expanded(
                  child: Directionality(
                    textDirection: textDirection,
                    child: item,
                  ),
                ),
              );
            } else {
              middleItems.add(
                Directionality(
                  textDirection: textDirection,
                  child: item,
                ),
              );
            }
          }

          final ordered = <Widget>[
            for (final s in leftSidebars)
              Directionality(textDirection: textDirection, child: s),
            ...middleItems,
            for (final s in rightSidebars)
              Directionality(textDirection: textDirection, child: s),
          ];

          return Row(
            // Use physical LTR for left/right sidebar placement while each
            // subtree retains the ambient Directionality.
            textDirection: TextDirection.ltr,
            crossAxisAlignment: constraints.hasBoundedHeight
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            children: ordered,
          );
        },
      );
    }

    final bg = widget.backgroundColor ??
        (hasInsetSidebar ? theme.colors.sidebar : null);
    if (bg != null) {
      body = ColoredBox(color: bg, child: body);
    }

    return ShadSidebarScope(
      state: state,
      open: _isOpen,
      setOpen: _setOpen,
      openMobile: _isOpenMobile,
      setOpenMobile: _setOpenMobile,
      isMobile: isMobile,
      toggleSidebar: _toggleSidebar,
      sidebarWidth: widget.sidebarWidth,
      sidebarWidthMobile: widget.sidebarWidthMobile,
      sidebarWidthIcon: widget.sidebarWidthIcon,
      hasInsetSidebar: hasInsetSidebar,
      primarySide: primarySide,
      child: body,
    );
  }
}

/// The main collapsible sidebar panel, matching shadcn/ui `Sidebar`.
///
/// Supports `left`/`right` sides, `sidebar`/`floating`/`inset` variants,
/// `offcanvas`/`icon`/`none` collapse modes, automatic mobile sheet rendering
/// below `mobileBreakpoint`, and explicit RTL `dir` overrides.
class ShadSidebar extends StatelessWidget {
  const ShadSidebar({
    super.key,
    this.side = ShadSidebarSide.left,
    this.variant = ShadSidebarVariant.sidebar,
    this.collapsible = ShadSidebarCollapsible.offcanvas,
    this.dir,
    this.header,
    this.content,
    this.footer,
    this.rail,
    this.child,
    this.children,
    this.backgroundColor,
    this.borderColor,
    this.padding,
    this.semanticLabel = 'Sidebar',
  });

  /// Side on which the sidebar is anchored (`left` or `right`).
  final ShadSidebarSide side;

  /// Visual variant (`sidebar`, `floating`, or `inset`).
  final ShadSidebarVariant variant;

  /// Collapsible behavior (`offcanvas`, `icon`, or `none`).
  final ShadSidebarCollapsible collapsible;

  /// Optional explicit text direction applied to both desktop and mobile sheet.
  final TextDirection? dir;

  /// Optional named sticky top header slot.
  final Widget? header;

  /// Optional named scrollable middle content slot.
  final Widget? content;

  /// Optional named sticky bottom footer slot.
  final Widget? footer;

  /// Optional named [ShadSidebarRail] toggle handle slot.
  final Widget? rail;

  /// Optional single custom body child.
  final Widget? child;

  /// Composable children (typically [ShadSidebarHeader], [ShadSidebarContent],
  /// [ShadSidebarFooter], and [ShadSidebarRail]).
  final List<Widget>? children;

  /// Optional surface background color override.
  final Color? backgroundColor;

  /// Optional border color override.
  final Color? borderColor;

  /// Optional inner padding override.
  final EdgeInsetsGeometry? padding;

  /// Accessible label exposed to screen readers.
  final String? semanticLabel;

  /// Returns the closest [ShadSidebarScope], throwing if none is found.
  static ShadSidebarScope of(BuildContext context) =>
      ShadSidebarScope.of(context);

  /// Returns the closest [ShadSidebarScope], or `null` if none is found.
  static ShadSidebarScope? maybeOf(BuildContext context) =>
      ShadSidebarScope.maybeOf(context);

  Widget _buildInnerLayout(
    BuildContext context, {
    required bool hasBoundedHeight,
    required List<Widget> columnItems,
  }) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;

    Widget body;
    if (child != null && columnItems.isEmpty) {
      body = child!;
    } else {
      final arranged = <Widget>[];
      for (final item in columnItems) {
        if (item is ShadSidebarContent && hasBoundedHeight) {
          arranged.add(Expanded(child: item));
        } else {
          arranged.add(item);
        }
      }
      body = Column(
        mainAxisSize: hasBoundedHeight ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: arranged,
      );
    }

    if (padding != null) {
      body = Padding(padding: padding!, child: body);
    }

    return DefaultTextStyle.merge(
      style: theme.typography.resolve(
        theme.typography.body,
        color: colors.sidebarForeground,
      ),
      child: IconTheme(
        data: IconThemeData(
          color: colors.sidebarForeground,
          size: 16.0,
        ),
        child: body,
      ),
    );
  }

  ({List<Widget> columnItems, Widget? railWidget}) _partitionChildren() {
    final columnItems = <Widget>[];
    Widget? railWidget = rail;

    if (header != null) columnItems.add(header!);
    if (content != null) columnItems.add(content!);
    if (children != null) {
      for (final item in children!) {
        if (item is ShadSidebarRail) {
          railWidget ??= item;
        } else {
          columnItems.add(item);
        }
      }
    }
    if (footer != null) columnItems.add(footer!);

    return (columnItems: columnItems, railWidget: railWidget);
  }

  @override
  Widget build(BuildContext context) {
    final scope = ShadSidebarScope.of(context);
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final partitioned = _partitionChildren();
    final effectiveBg = backgroundColor ?? colors.sidebar;
    final effectiveBorder = borderColor ?? colors.sidebarBorder;

    Widget wrapDir(Widget w) {
      if (dir == null) return w;
      return Directionality(textDirection: dir!, child: w);
    }

    // 1. Non-collapsible sidebar renders directly at full width.
    if (collapsible == ShadSidebarCollapsible.none) {
      final panel = LayoutBuilder(
        builder: (context, constraints) {
          final inner = _buildInnerLayout(
            context,
            hasBoundedHeight: constraints.hasBoundedHeight,
            columnItems: partitioned.columnItems,
          );
          return SizedBox(
            width: scope.sidebarWidth,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: effectiveBg,
                border: variant == ShadSidebarVariant.sidebar
                    ? (side == ShadSidebarSide.left
                        ? Border(right: BorderSide(color: effectiveBorder))
                        : Border(left: BorderSide(color: effectiveBorder)))
                    : null,
              ),
              child: inner,
            ),
          );
        },
      );

      return wrapDir(
        Semantics(
          container: true,
          label: semanticLabel,
          child: _ShadSidebarPanelScope(
            side: side,
            variant: variant,
            collapsible: collapsible,
            isMobileSheet: false,
            isIconCollapsed: false,
            child: panel,
          ),
        ),
      );
    }

    // 2. Mobile viewport renders inside a directional ShadSheet overlay.
    if (scope.isMobile) {
      final sheetSide = side == ShadSidebarSide.left
          ? ShadSheetSide.left
          : ShadSheetSide.right;
      final viewportWidth = MediaQuery.maybeSizeOf(context)?.width ?? 400.0;
      final sheetWidth = math.min(scope.sidebarWidthMobile, viewportWidth);

      return ShadSheet(
        open: scope.openMobile,
        onOpenChange: scope.setOpenMobile,
        side: sheetSide,
        content: ShadSheetContent(
          side: sheetSide,
          width: sheetWidth,
          showCloseButton: false,
          padding: EdgeInsets.zero,
          backgroundColor: effectiveBg,
          borderColor: effectiveBorder,
          semanticLabel: semanticLabel,
          child: Expanded(
            child: wrapDir(
              _ShadSidebarPanelScope(
                side: side,
                variant: variant,
                collapsible: collapsible,
                isMobileSheet: true,
                isIconCollapsed: false,
                child: _buildInnerLayout(
                  context,
                  hasBoundedHeight: true,
                  columnItems: partitioned.columnItems,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // 3. Desktop collapsible sidebar (`offcanvas` or `icon`).
    final isIconCollapsed = collapsible == ShadSidebarCollapsible.icon &&
        scope.state == ShadSidebarState.collapsed;

    return wrapDir(
      Semantics(
        container: true,
        label: semanticLabel,
        child: _ShadSidebarPanelScope(
          side: side,
          variant: variant,
          collapsible: collapsible,
          isMobileSheet: false,
          isIconCollapsed: isIconCollapsed,
          child: _ShadDesktopSidebarPanel(
            open: scope.open,
            side: side,
            variant: variant,
            collapsible: collapsible,
            expandedWidth: scope.sidebarWidth,
            iconWidth: scope.sidebarWidthIcon,
            backgroundColor: effectiveBg,
            borderColor: effectiveBorder,
            rail: partitioned.railWidget,
            bodyBuilder: (context, hasBoundedHeight) => _buildInnerLayout(
              context,
              hasBoundedHeight: hasBoundedHeight,
              columnItems: partitioned.columnItems,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShadDesktopSidebarPanel extends StatefulWidget {
  const _ShadDesktopSidebarPanel({
    required this.open,
    required this.side,
    required this.variant,
    required this.collapsible,
    required this.expandedWidth,
    required this.iconWidth,
    required this.backgroundColor,
    required this.borderColor,
    required this.rail,
    required this.bodyBuilder,
  });

  final bool open;
  final ShadSidebarSide side;
  final ShadSidebarVariant variant;
  final ShadSidebarCollapsible collapsible;
  final double expandedWidth;
  final double iconWidth;
  final Color backgroundColor;
  final Color borderColor;
  final Widget? rail;
  final Widget Function(BuildContext context, bool hasBoundedHeight) bodyBuilder;

  @override
  State<_ShadDesktopSidebarPanel> createState() =>
      _ShadDesktopSidebarPanelState();
}

class _ShadDesktopSidebarPanelState extends State<_ShadDesktopSidebarPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: widget.open ? 1.0 : 0.0,
    )..addStatusListener(_handleStatus);
  }

  void _handleStatus(AnimationStatus status) {
    if (mounted &&
        (status == AnimationStatus.dismissed ||
            status == AnimationStatus.completed)) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(_ShadDesktopSidebarPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open != widget.open) {
      final disableAnimations =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (disableAnimations) {
        _controller.value = widget.open ? 1.0 : 0.0;
      } else if (widget.open) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isFloatingOrInset = widget.variant == ShadSidebarVariant.floating ||
        widget.variant == ShadSidebarVariant.inset;
    final collapsedWidth = widget.collapsible == ShadSidebarCollapsible.icon
        ? (isFloatingOrInset ? widget.iconWidth + 16.0 : widget.iconWidth)
        : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedHeight = constraints.hasBoundedHeight;
        final isOffcanvas =
            widget.collapsible == ShadSidebarCollapsible.offcanvas;

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_controller.value);
            final currentWidth =
                collapsedWidth + (widget.expandedWidth - collapsedWidth) * t;
            final fullyHiddenOffcanvas =
                isOffcanvas && !widget.open && _controller.isDismissed;

            Widget? panelContent;
            if (!fullyHiddenOffcanvas) {
              final isAnimatingIconExpand =
                  !isOffcanvas && widget.open && !_controller.isCompleted;
              final innerExpandedWidth = isFloatingOrInset
                  ? math.max(0.0, widget.expandedWidth - 16.0)
                  : widget.expandedWidth;

              Widget innerBody = widget.bodyBuilder(context, hasBoundedHeight);
              if (isAnimatingIconExpand) {
                innerBody = ClipRect(
                  child: OverflowBox(
                    minWidth: innerExpandedWidth,
                    maxWidth: innerExpandedWidth,
                    minHeight: hasBoundedHeight
                        ? math.max(
                            0.0,
                            constraints.maxHeight -
                                (isFloatingOrInset ? 16.0 : 0.0),
                          )
                        : 0.0,
                    maxHeight: hasBoundedHeight
                        ? math.max(
                            0.0,
                            constraints.maxHeight -
                                (isFloatingOrInset ? 16.0 : 0.0),
                          )
                        : double.infinity,
                    alignment: AlignmentDirectional.centerStart,
                    child: innerBody,
                  ),
                );
              }

              Widget decorated = innerBody;
              switch (widget.variant) {
                case ShadSidebarVariant.sidebar:
                  decorated = DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.backgroundColor,
                      border: widget.side == ShadSidebarSide.left
                          ? Border(right: BorderSide(color: widget.borderColor))
                          : Border(left: BorderSide(color: widget.borderColor)),
                    ),
                    child: decorated,
                  );
                case ShadSidebarVariant.floating:
                  decorated = Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ClipRRect(
                      borderRadius: theme.radii.borderRadiusLg,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: widget.backgroundColor,
                          borderRadius: theme.radii.borderRadiusLg,
                          border: Border.all(color: widget.borderColor),
                          boxShadow: theme.shadows.sm,
                        ),
                        child: decorated,
                      ),
                    ),
                  );
                case ShadSidebarVariant.inset:
                  decorated = Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ColoredBox(
                      color: widget.backgroundColor,
                      child: decorated,
                    ),
                  );
              }

              if (isOffcanvas) {
                // Keep inner layout at expandedWidth and slide off-edge so no
                // horizontal RenderFlex overflow occurs while animating to 0.
                decorated = ClipRect(
                  child: OverflowBox(
                    minWidth: widget.expandedWidth,
                    maxWidth: widget.expandedWidth,
                    minHeight: hasBoundedHeight ? constraints.maxHeight : 0.0,
                    maxHeight: hasBoundedHeight
                        ? constraints.maxHeight
                        : double.infinity,
                    alignment: widget.side == ShadSidebarSide.left
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: decorated,
                  ),
                );
              } else {
                decorated = ClipRect(child: decorated);
              }

              if (isOffcanvas && !widget.open) {
                decorated = ExcludeFocus(
                  excluding: true,
                  child: ExcludeSemantics(
                    excluding: true,
                    child: IgnorePointer(ignoring: true, child: decorated),
                  ),
                );
              }

              panelContent = decorated;
            }

            final box = SizedBox(
              width: currentWidth,
              height: hasBoundedHeight ? constraints.maxHeight : null,
              child: panelContent ?? const SizedBox.shrink(),
            );

            if (widget.rail == null) {
              return box;
            }

            return Stack(
              clipBehavior: Clip.none,
              children: [
                box,
                if (currentWidth >= 12.0)
                  Positioned(
                    top: 0.0,
                    bottom: 0.0,
                    left: widget.side == ShadSidebarSide.right ? 0.0 : null,
                    right: widget.side == ShadSidebarSide.left ? 0.0 : null,
                    child: widget.rail!,
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Main content area paired with [ShadSidebar] (especially
/// [ShadSidebarVariant.inset]), matching shadcn/ui `SidebarInset`.
class ShadSidebarInset extends StatelessWidget {
  const ShadSidebarInset({
    super.key,
    this.child,
    this.children,
    this.inset,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderRadius,
    this.shadows,
  }) : assert(
          (child != null) != (children != null),
          'Provide either child or children, but not both.',
        );

  final Widget? child;
  final List<Widget>? children;

  /// Explicitly enables/disables rounded inset card styling. When `null`,
  /// automatically activates when paired with a [ShadSidebarVariant.inset]
  /// sidebar on desktop viewports.
  final bool? inset;

  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadSidebarScope.maybeOf(context);
    final isMobile = scope?.isMobile ?? false;
    final isInset = (inset ?? (scope?.hasInsetSidebar ?? false)) && !isMobile;

    Widget content = child ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children!,
        );

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    final effectiveBg = backgroundColor ?? colors.background;

    if (!isInset) {
      final surface = DecoratedBox(
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: borderRadius,
          boxShadow: shadows,
        ),
        child: content,
      );
      return margin != null ? Padding(padding: margin!, child: surface) : surface;
    }

    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusXl;
    final effectiveMargin = margin ??
        EdgeInsets.only(
          top: 8.0,
          bottom: 8.0,
          left: (scope != null &&
                  scope.primarySide == ShadSidebarSide.left &&
                  scope.open)
              ? 0.0
              : 8.0,
          right: (scope != null &&
                  scope.primarySide == ShadSidebarSide.right &&
                  scope.open)
              ? 0.0
              : 8.0,
        );

    return Padding(
      padding: effectiveMargin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: effectiveRadius,
          boxShadow: shadows ?? theme.shadows.sm,
        ),
        child: ClipRRect(
          borderRadius: effectiveRadius,
          child: content,
        ),
      ),
    );
  }
}

/// Button that toggles the enclosing [ShadSidebar], matching shadcn/ui
/// `SidebarTrigger`. Automatically flips its icon 180° in RTL layouts.
class ShadSidebarTrigger extends StatelessWidget {
  const ShadSidebarTrigger({
    super.key,
    this.onPressed,
    this.child,
    this.variant = ShadButtonVariant.ghost,
    this.size = ShadButtonSize.iconSm,
    this.semanticLabel = 'Toggle Sidebar',
    this.focusNode,
    this.autofocus = false,
  });

  /// Optional callback invoked in addition to toggling the sidebar.
  final VoidCallback? onPressed;

  /// Optional custom icon widget replacing the default `panelLeft` icon.
  final Widget? child;

  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final String semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final scope = ShadSidebarScope.of(context);
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;

    Widget icon = child ?? const ShadIcon(ShadIconData.panelLeft, size: 16.0);
    if (child == null && isRtl) {
      icon = Transform.rotate(angle: math.pi, child: icon);
    }

    return ShadButton(
      variant: variant,
      size: size,
      width: size == ShadButtonSize.iconSm ? 28.0 : null,
      height: size == ShadButtonSize.iconSm ? 28.0 : null,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      onPressed: () {
        onPressed?.call();
        scope.toggleSidebar();
      },
      child: icon,
    );
  }
}

/// Interactive vertical edge rail that toggles the enclosing [ShadSidebar] on
/// tap and highlights the sidebar border on hover, matching shadcn/ui
/// `SidebarRail`.
class ShadSidebarRail extends StatelessWidget {
  const ShadSidebarRail({
    super.key,
    this.onPressed,
    this.width = 16.0,
    this.semanticLabel = 'Toggle Sidebar',
    this.focusNode,
  });

  final VoidCallback? onPressed;
  final double width;
  final String semanticLabel;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final scope = ShadSidebarScope.of(context);
    final panel = _ShadSidebarPanelScope.maybeOf(context);
    if (scope.isMobile ||
        panel?.collapsible == ShadSidebarCollapsible.none) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    final side = panel?.side ?? ShadSidebarSide.left;
    final isExpanded = scope.state == ShadSidebarState.expanded;
    final cursor = switch ((side, isExpanded)) {
      (ShadSidebarSide.left, true) => SystemMouseCursors.resizeLeft,
      (ShadSidebarSide.left, false) => SystemMouseCursors.resizeRight,
      (ShadSidebarSide.right, true) => SystemMouseCursors.resizeRight,
      (ShadSidebarSide.right, false) => SystemMouseCursors.resizeLeft,
    };

    return ShadInteractive(
      onTap: () {
        onPressed?.call();
        scope.toggleSidebar();
      },
      cursor: cursor,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      semanticButton: true,
      builder: (context, state) {
        final showLine = state.hovered || state.focused || state.pressed;
        return SizedBox(
          width: width,
          child: Align(
            alignment: side == ShadSidebarSide.left
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: AnimatedContainer(
              duration: theme.animationDuration,
              width: 2.0,
              color: showLine
                  ? theme.colors.sidebarBorder
                  : const Color(0x00000000),
            ),
          ),
        );
      },
    );
  }
}

/// Sticky top header section of [ShadSidebar], matching shadcn/ui
/// `SidebarHeader`.
class ShadSidebarHeader extends StatelessWidget {
  const ShadSidebarHeader({
    super.key,
    this.child,
    this.children,
    this.padding = const EdgeInsets.all(8.0),
    this.gap = 8.0,
  });

  final Widget? child;
  final List<Widget>? children;
  final EdgeInsetsGeometry padding;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (child != null) {
      body = child!;
    } else if (children != null) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: children!,
      );
    } else {
      body = const SizedBox.shrink();
    }

    return Padding(padding: padding, child: body);
  }
}

/// Sticky bottom footer section of [ShadSidebar], matching shadcn/ui
/// `SidebarFooter`.
class ShadSidebarFooter extends StatelessWidget {
  const ShadSidebarFooter({
    super.key,
    this.child,
    this.children,
    this.padding = const EdgeInsets.all(8.0),
    this.gap = 8.0,
  });

  final Widget? child;
  final List<Widget>? children;
  final EdgeInsetsGeometry padding;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (child != null) {
      body = child!;
    } else if (children != null) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: children!,
      );
    } else {
      body = const SizedBox.shrink();
    }

    return Padding(padding: padding, child: body);
  }
}

/// Horizontal divider styled with `sidebarBorder`, matching shadcn/ui
/// `SidebarSeparator`.
class ShadSidebarSeparator extends StatelessWidget {
  const ShadSidebarSeparator({
    super.key,
    this.thickness = 1.0,
    this.color,
    this.margin = const EdgeInsets.symmetric(horizontal: 8.0),
    this.decorative = true,
  });

  final double thickness;
  final Color? color;
  final EdgeInsetsGeometry margin;
  final bool decorative;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ShadSeparator.horizontal(
      thickness: thickness,
      color: color ?? theme.colors.sidebarBorder,
      margin: margin,
      decorative: decorative,
    );
  }
}

/// Scrollable content region between [ShadSidebarHeader] and [ShadSidebarFooter],
/// matching shadcn/ui `SidebarContent`.
class ShadSidebarContent extends StatelessWidget {
  const ShadSidebarContent({
    super.key,
    this.child,
    this.children,
    this.controller,
    this.padding = EdgeInsets.zero,
    this.gap = 8.0,
  });

  final Widget? child;
  final List<Widget>? children;
  final ScrollController? controller;
  final EdgeInsetsGeometry padding;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final panel = _ShadSidebarPanelScope.maybeOf(context);
    final isIconCollapsed = panel?.isIconCollapsed ?? false;

    final Widget inner;
    if (child != null) {
      inner = child!;
    } else if (children != null) {
      inner = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: children!,
      );
    } else {
      inner = const SizedBox.shrink();
    }

    return SingleChildScrollView(
      controller: controller,
      padding: padding,
      physics: isIconCollapsed ? const NeverScrollableScrollPhysics() : null,
      child: inner,
    );
  }
}

/// Section container within [ShadSidebarContent], matching shadcn/ui
/// `SidebarGroup`.
class ShadSidebarGroup extends StatelessWidget {
  const ShadSidebarGroup({
    super.key,
    this.child,
    this.children,
    this.padding = const EdgeInsets.all(8.0),
    this.hideWhenCollapsed = false,
    this.semanticLabel,
  });

  final Widget? child;
  final List<Widget>? children;
  final EdgeInsetsGeometry padding;

  /// When `true`, hides this entire group while the sidebar is collapsed to
  /// icons (matching `group-data-[collapsible=icon]:hidden`).
  final bool hideWhenCollapsed;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final panel = _ShadSidebarPanelScope.maybeOf(context);
    final isIconCollapsed = panel?.isIconCollapsed ?? false;
    if (hideWhenCollapsed && isIconCollapsed) {
      return const SizedBox.shrink();
    }

    Widget body;
    if (child != null) {
      body = child!;
    } else if (children != null) {
      final flowItems = <Widget>[];
      final actions = <Widget>[];
      for (final item in children!) {
        if (item is ShadSidebarGroupAction) {
          actions.add(item);
        } else {
          flowItems.add(item);
        }
      }

      final col = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: flowItems,
      );

      if (actions.isEmpty || isIconCollapsed) {
        body = col;
      } else {
        body = Stack(
          children: [
            col,
            PositionedDirectional(
              top: 6.0,
              end: 4.0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 2.0,
                children: actions,
              ),
            ),
          ],
        );
      }
    } else {
      body = const SizedBox.shrink();
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Padding(padding: padding, child: body),
    );
  }
}

/// Heading label for a [ShadSidebarGroup], matching shadcn/ui
/// `SidebarGroupLabel`. Hides automatically in icon-collapsed mode.
class ShadSidebarGroupLabel extends StatelessWidget {
  const ShadSidebarGroupLabel({
    super.key,
    this.text,
    this.child,
    this.trailing,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 8.0),
    this.style,
  }) : assert(
          text != null || child != null,
          'Provide either text or child.',
        );

  final String? text;
  final Widget? child;
  final Widget? trailing;

  /// Optional tap callback (for example, toggling a collapsible group).
  final VoidCallback? onTap;

  final EdgeInsetsGeometry padding;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final panel = _ShadSidebarPanelScope.maybeOf(context);
    final isIconCollapsed = panel?.isIconCollapsed ?? false;
    if (isIconCollapsed) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final labelColor = colors.sidebarForeground.withValues(alpha: 0.7);
    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w500,
            height: 1.33,
          ),
          color: labelColor,
        )
        .merge(style);

    final labelWidget = child ??
        Text(
          text!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );

    Widget content = SizedBox(
      height: 32.0,
      child: Padding(
        padding: padding,
        child: DefaultTextStyle.merge(
          style: effectiveStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: IconTheme(
            data: IconThemeData(size: 16.0, color: labelColor),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: labelWidget),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );

    if (onTap != null) {
      content = ShadInteractive(
        onTap: onTap,
        semanticButton: true,
        builder: (context, state) {
          return AnimatedContainer(
            duration: theme.animationDuration,
            decoration: BoxDecoration(
              color: state.hovered
                  ? colors.sidebarAccent
                  : const Color(0x00000000),
              borderRadius: theme.radii.borderRadiusMd,
              boxShadow: shadFocusRingShadows(theme, focused: state.focused),
            ),
            child: content,
          );
        },
      );
    }

    return content;
  }
}

/// Compact top-end action button inside [ShadSidebarGroup], matching shadcn/ui
/// `SidebarGroupAction`. Hides automatically in icon-collapsed mode.
class ShadSidebarGroupAction extends StatelessWidget {
  const ShadSidebarGroupAction({
    super.key,
    required this.child,
    this.onPressed,
    this.disabled = false,
    this.size = 20.0,
    this.semanticLabel,
    this.focusNode,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool disabled;
  final double size;
  final String? semanticLabel;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final panel = _ShadSidebarPanelScope.maybeOf(context);
    if (panel?.isIconCollapsed ?? false) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final enabled = !disabled && onPressed != null;

    return ShadInteractive(
      enabled: enabled,
      onTap: onPressed,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      semanticButton: true,
      builder: (context, state) {
        final active = state.hovered || state.pressed;
        final fg = active
            ? colors.sidebarAccentForeground
            : colors.sidebarForeground;
        Widget box = AnimatedContainer(
          duration: theme.animationDuration,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? colors.sidebarAccent : const Color(0x00000000),
            borderRadius: theme.radii.borderRadiusMd,
            boxShadow: shadFocusRingShadows(theme, focused: state.focused),
          ),
          child: IconTheme(
            data: IconThemeData(size: 16.0, color: fg),
            child: child,
          ),
        );
        if (state.disabled) {
          box = Opacity(opacity: 0.5, child: box);
        }
        return box;
      },
    );
  }
}

/// Content container within [ShadSidebarGroup], matching shadcn/ui
/// `SidebarGroupContent`.
class ShadSidebarGroupContent extends StatelessWidget {
  const ShadSidebarGroupContent({
    super.key,
    this.child,
    this.children,
    this.gap = 0.0,
  });

  final Widget? child;
  final List<Widget>? children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (child != null) return child!;
    if (children == null || children!.isEmpty) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: children!,
    );
  }
}

/// Vertical navigation menu list inside a [ShadSidebarGroup], matching
/// shadcn/ui `SidebarMenu`.
class ShadSidebarMenu extends StatelessWidget {
  const ShadSidebarMenu({
    super.key,
    required this.children,
    this.gap = 4.0,
  });

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: children,
    );
  }
}

/// Menu row container coordinating [ShadSidebarMenuButton], hover-revealed
/// [ShadSidebarMenuAction], [ShadSidebarMenuBadge], and nested
/// [ShadSidebarMenuSub], matching shadcn/ui `SidebarMenuItem`.
class ShadSidebarMenuItem extends StatefulWidget {
  const ShadSidebarMenuItem({
    super.key,
    this.child,
    this.children,
  }) : assert(
          (child != null) != (children != null),
          'Provide either child or children, but not both.',
        );

  final Widget? child;
  final List<Widget>? children;

  @override
  State<ShadSidebarMenuItem> createState() => _ShadSidebarMenuItemState();
}

class _ShadSidebarMenuItemState extends State<ShadSidebarMenuItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final panel = _ShadSidebarPanelScope.maybeOf(context);
    final isIconCollapsed = panel?.isIconCollapsed ?? false;

    final rawList = widget.children ?? <Widget>[widget.child!];
    final overlays = <Widget>[];
    final primaryFlow = <Widget>[];
    var isActive = false;

    for (final item in rawList) {
      if (item is ShadSidebarMenuAction || item is ShadSidebarMenuBadge) {
        overlays.add(item);
      } else {
        if (item is ShadSidebarMenuButton && item.isActive) {
          isActive = true;
        }
        primaryFlow.add(item);
      }
    }

    final hasAction = overlays.any((w) => w is ShadSidebarMenuAction);

    Widget buildPrimaryRow(Widget first) {
      if (overlays.isEmpty || isIconCollapsed) {
        return first;
      }
      return Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          first,
          PositionedDirectional(
            end: 4.0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 4.0,
              children: overlays,
            ),
          ),
        ],
      );
    }

    Widget content;
    if (primaryFlow.isEmpty) {
      content = overlays.isEmpty
          ? const SizedBox.shrink()
          : Row(mainAxisSize: MainAxisSize.min, children: overlays);
    } else if (primaryFlow.length == 1) {
      content = buildPrimaryRow(primaryFlow.first);
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          buildPrimaryRow(primaryFlow.first),
          ...primaryFlow.sublist(1),
        ],
      );
    }

    return MouseRegion(
      onEnter: (_) {
        if (!_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: _ShadSidebarMenuItemScope(
        isHovered: _hovered,
        hasAction: hasAction,
        isActive: isActive,
        child: content,
      ),
    );
  }
}

/// Interactive navigation button inside [ShadSidebarMenuItem], matching
/// shadcn/ui `SidebarMenuButton`.
///
/// Supports `defaultVariant`/`outline` variants, `defaultSize`/`sm`/`lg` sizes,
/// `isActive` highlighting, icon-only collapse, and collapsed-only tooltips.
class ShadSidebarMenuButton extends StatelessWidget {
  const ShadSidebarMenuButton({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.children,
    this.onPressed,
    this.isActive = false,
    this.variant = ShadSidebarMenuButtonVariant.defaultVariant,
    this.size = ShadSidebarMenuButtonSize.defaultSize,
    this.tooltip,
    this.tooltipWidget,
    this.disabled = false,
    this.focusNode,
    this.autofocus = false,
    this.padding,
    this.backgroundColor,
    this.foregroundColor,
    this.semanticLabel,
  });

  /// Primary label content (e.g., [Text]).
  final Widget? child;

  /// Optional leading icon or avatar widget.
  final Widget? leading;

  /// Optional trailing icon or chevron widget.
  final Widget? trailing;

  /// Composable inline children (`[icon, Text('Home'), chevron]`).
  final List<Widget>? children;

  final VoidCallback? onPressed;

  /// Highlights the button as the active route/item.
  final bool isActive;

  final ShadSidebarMenuButtonVariant variant;
  final ShadSidebarMenuButtonSize size;

  /// Plain-text tooltip shown only when the desktop sidebar is collapsed.
  final String? tooltip;

  /// Custom tooltip widget shown only when the desktop sidebar is collapsed.
  final Widget? tooltipWidget;

  final bool disabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final String? semanticLabel;

  double _resolvedHeight(bool isIconCollapsed) {
    if (isIconCollapsed) return 32.0;
    return switch (size) {
      ShadSidebarMenuButtonSize.defaultSize => 32.0,
      ShadSidebarMenuButtonSize.sm => 28.0,
      ShadSidebarMenuButtonSize.lg => 48.0,
    };
  }

  double _resolvedFontSize() {
    return switch (size) {
      ShadSidebarMenuButtonSize.sm => 12.0,
      ShadSidebarMenuButtonSize.defaultSize ||
      ShadSidebarMenuButtonSize.lg =>
        14.0,
    };
  }

  Widget _buildExpandedContent() {
    if (children != null && children!.isNotEmpty) {
      final rowChildren = <Widget>[];
      for (final item in children!) {
        if (item is Text) {
          rowChildren.add(Expanded(child: item));
        } else {
          rowChildren.add(item);
        }
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 8.0,
        children: rowChildren,
      );
    }

    if (leading == null && trailing == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: child ?? const SizedBox.shrink(),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 8.0,
      children: [
        ?leading,
        if (child != null) Expanded(child: child!),
        ?trailing,
      ],
    );
  }

  Widget _buildCollapsedIconContent() {
    if (leading != null) {
      return Center(child: leading);
    }
    if (children != null && children!.isNotEmpty) {
      return Center(child: children!.first);
    }
    return Center(child: child ?? const SizedBox.shrink());
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadSidebarScope.maybeOf(context);
    final panel = _ShadSidebarPanelScope.maybeOf(context);
    final itemScope = _ShadSidebarMenuItemScope.maybeOf(context);

    final isIconCollapsed = panel?.isIconCollapsed ?? false;
    final hasAction = itemScope?.hasAction ?? false;
    final effectiveHeight = _resolvedHeight(isIconCollapsed);
    final effectivePadding = padding ??
        (isIconCollapsed
            ? (size == ShadSidebarMenuButtonSize.lg
                ? EdgeInsets.zero
                : const EdgeInsets.all(8.0))
            : EdgeInsetsDirectional.only(
                start: 8.0,
                end: hasAction ? 32.0 : 8.0,
              ));

    Widget button = ShadInteractive(
      enabled: !disabled,
      onTap: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: !disabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      semanticLabel: semanticLabel ?? tooltip,
      semanticButton: true,
      semanticSelected: isActive,
      builder: (context, state) {
        final highlighted = isActive || state.hovered || state.pressed;

        final Color bg;
        final Color fg;
        BoxBorder? border;

        switch (variant) {
          case ShadSidebarMenuButtonVariant.defaultVariant:
            bg = backgroundColor ??
                (highlighted
                    ? colors.sidebarAccent
                    : const Color(0x00000000));
            fg = foregroundColor ??
                (highlighted
                    ? colors.sidebarAccentForeground
                    : colors.sidebarForeground);
            border = null;
          case ShadSidebarMenuButtonVariant.outline:
            bg = backgroundColor ??
                (highlighted ? colors.sidebarAccent : colors.background);
            fg = foregroundColor ??
                (highlighted
                    ? colors.sidebarAccentForeground
                    : colors.sidebarForeground);
            border = Border.all(
              color: highlighted ? colors.sidebarAccent : colors.sidebarBorder,
            );
        }

        final textStyle = theme.typography.resolve(
          TextStyle(
            fontSize: _resolvedFontSize(),
            fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
            height: 1.25,
          ),
          color: fg,
        );

        Widget box = AnimatedContainer(
          duration: theme.animationDuration,
          width: isIconCollapsed ? 32.0 : null,
          height: effectiveHeight,
          padding: effectivePadding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: theme.radii.borderRadiusMd,
            border: border,
            boxShadow: shadFocusRingShadows(theme, focused: state.focused),
          ),
          child: DefaultTextStyle.merge(
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: IconTheme(
              data: IconThemeData(color: fg, size: 16.0),
              child: isIconCollapsed
                  ? _buildCollapsedIconContent()
                  : _buildExpandedContent(),
            ),
          ),
        );

        if (isIconCollapsed) {
          box = Center(child: box);
        }

        if (state.disabled) {
          box = Opacity(opacity: 0.5, child: box);
        }

        return box;
      },
    );

    final showTooltip = (tooltip != null || tooltipWidget != null) &&
        scope != null &&
        scope.state == ShadSidebarState.collapsed &&
        !scope.isMobile;

    if (showTooltip) {
      final panelSide = panel?.side ?? ShadSidebarSide.left;
      final tooltipSide =
          panelSide == ShadSidebarSide.left ? ShadSide.right : ShadSide.left;
      button = ShadTooltip(
        side: tooltipSide,
        message: tooltipWidget == null ? tooltip : null,
        content: tooltipWidget != null
            ? ShadTooltipContent(child: tooltipWidget!)
            : null,
        child: button,
      );
    }

    return button;
  }
}

/// Secondary action button overlaid at the inline-end of a
/// [ShadSidebarMenuItem], matching shadcn/ui `SidebarMenuAction`.
///
/// When [showOnHover] is `true`, fades in only when the parent menu item is
/// hovered/active or when this action receives hover/focus.
class ShadSidebarMenuAction extends StatelessWidget {
  const ShadSidebarMenuAction({
    super.key,
    required this.child,
    this.onPressed,
    this.showOnHover = false,
    this.disabled = false,
    this.size = 20.0,
    this.semanticLabel,
    this.focusNode,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool showOnHover;
  final bool disabled;
  final double size;
  final String? semanticLabel;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final panel = _ShadSidebarPanelScope.maybeOf(context);
    if (panel?.isIconCollapsed ?? false) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = ShadSidebarScope.maybeOf(context);
    final itemScope = _ShadSidebarMenuItemScope.maybeOf(context);
    final enabled = !disabled && onPressed != null;

    return ShadInteractive(
      enabled: enabled,
      onTap: onPressed,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      semanticButton: true,
      builder: (context, state) {
        final visible = !showOnHover ||
            (scope?.isMobile ?? false) ||
            (itemScope?.isHovered ?? false) ||
            (itemScope?.isActive ?? false) ||
            state.hovered ||
            state.focused ||
            state.pressed;

        final highlighted = state.hovered || state.pressed;
        final fg = highlighted
            ? colors.sidebarAccentForeground
            : colors.sidebarForeground;

        Widget box = AnimatedContainer(
          duration: theme.animationDuration,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: highlighted
                ? colors.sidebarAccent
                : const Color(0x00000000),
            borderRadius: theme.radii.borderRadiusMd,
            boxShadow: shadFocusRingShadows(theme, focused: state.focused),
          ),
          child: IconTheme(
            data: IconThemeData(size: 16.0, color: fg),
            child: child,
          ),
        );

        if (state.disabled) {
          box = Opacity(opacity: 0.5, child: box);
        }

        if (showOnHover) {
          box = AnimatedOpacity(
            duration: theme.animationDuration,
            opacity: visible ? 1.0 : 0.0,
            child: box,
          );
        }

        return box;
      },
    );
  }
}

/// Non-interactive numeric or status badge displayed at the inline-end of a
/// [ShadSidebarMenuItem], matching shadcn/ui `SidebarMenuBadge`.
class ShadSidebarMenuBadge extends StatelessWidget {
  const ShadSidebarMenuBadge({
    super.key,
    this.text,
    this.child,
    this.style,
    this.padding = const EdgeInsets.symmetric(horizontal: 4.0),
  }) : assert(
          text != null || child != null,
          'Provide either text or child.',
        );

  final String? text;
  final Widget? child;
  final TextStyle? style;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final panel = _ShadSidebarPanelScope.maybeOf(context);
    if (panel?.isIconCollapsed ?? false) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final itemScope = _ShadSidebarMenuItemScope.maybeOf(context);
    final fg = (itemScope?.isHovered ?? false) || (itemScope?.isActive ?? false)
        ? colors.sidebarAccentForeground
        : colors.sidebarForeground;

    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w500,
            height: 1.0,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          color: fg,
        )
        .merge(style);

    return IgnorePointer(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 20.0, minHeight: 20.0),
        child: Padding(
          padding: padding,
          child: Center(
            child: DefaultTextStyle.merge(
              style: effectiveStyle,
              child: child ?? Text(text!),
            ),
          ),
        ),
      ),
    );
  }
}

/// Loading skeleton row for [ShadSidebarMenu], matching shadcn/ui
/// `SidebarMenuSkeleton`.
class ShadSidebarMenuSkeleton extends StatefulWidget {
  const ShadSidebarMenuSkeleton({
    super.key,
    this.showIcon = false,
    this.widthFactor,
    this.height = 32.0,
  });

  /// Displays a `16x16` icon placeholder box alongside the text bar.
  final bool showIcon;

  /// Optional explicit relative bar width (`0.0..1.0`). Defaults to a random
  /// width between `0.5` and `0.9` computed once per mount.
  final double? widthFactor;

  final double height;

  @override
  State<ShadSidebarMenuSkeleton> createState() =>
      _ShadSidebarMenuSkeletonState();
}

class _ShadSidebarMenuSkeletonState extends State<ShadSidebarMenuSkeleton> {
  late final double _defaultWidthFactor;

  @override
  void initState() {
    super.initState();
    _defaultWidthFactor = 0.5 + math.Random().nextDouble() * 0.4;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final factor = (widget.widthFactor ?? _defaultWidthFactor).clamp(0.1, 1.0);

    return SizedBox(
      height: widget.height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 8.0,
          children: [
            if (widget.showIcon)
              ShadSkeleton(
                width: 16.0,
                height: 16.0,
                borderRadius: theme.radii.borderRadiusSm,
              ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: factor,
                  child: ShadSkeleton(
                    height: 16.0,
                    borderRadius: theme.radii.borderRadiusSm,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Indented submenu list rendered beneath a [ShadSidebarMenuButton], matching
/// shadcn/ui `SidebarMenuSub`. Automatically hides in icon-collapsed mode and
/// mirrors its border in RTL layouts.
class ShadSidebarMenuSub extends StatelessWidget {
  const ShadSidebarMenuSub({
    super.key,
    required this.children,
    this.gap = 4.0,
  });

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final panel = _ShadSidebarPanelScope.maybeOf(context);
    if (panel?.isIconCollapsed ?? false) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: 14.0,
        end: 10.0,
        top: 2.0,
        bottom: 2.0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: theme.colors.sidebarBorder, width: 1.0),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 10.0,
            top: 2.0,
            bottom: 2.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Individual row wrapper inside [ShadSidebarMenuSub], matching shadcn/ui
/// `SidebarMenuSubItem`.
class ShadSidebarMenuSubItem extends StatelessWidget {
  const ShadSidebarMenuSubItem({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Interactive link/button inside [ShadSidebarMenuSubItem], matching shadcn/ui
/// `SidebarMenuSubButton`.
class ShadSidebarMenuSubButton extends StatelessWidget {
  const ShadSidebarMenuSubButton({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.children,
    this.onPressed,
    this.isActive = false,
    this.size = ShadSidebarMenuSubButtonSize.md,
    this.disabled = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  final Widget? child;
  final Widget? leading;
  final Widget? trailing;
  final List<Widget>? children;
  final VoidCallback? onPressed;
  final bool isActive;
  final ShadSidebarMenuSubButtonSize size;
  final bool disabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final fontSize = size == ShadSidebarMenuSubButtonSize.sm ? 12.0 : 14.0;

    Widget content;
    if (children != null && children!.isNotEmpty) {
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 8.0,
        children: [
          for (final item in children!)
            item is Text ? Expanded(child: item) : item,
        ],
      );
    } else if (leading != null || trailing != null) {
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 8.0,
        children: [
          ?leading,
          if (child != null) Expanded(child: child!),
          ?trailing,
        ],
      );
    } else {
      content = Align(
        alignment: AlignmentDirectional.centerStart,
        child: child ?? const SizedBox.shrink(),
      );
    }

    return ShadInteractive(
      enabled: !disabled,
      onTap: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      cursor: !disabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      semanticLabel: semanticLabel,
      semanticButton: true,
      semanticSelected: isActive,
      builder: (context, state) {
        final highlighted = isActive || state.hovered || state.pressed;
        final bg = highlighted
            ? colors.sidebarAccent
            : const Color(0x00000000);
        final fg = highlighted
            ? colors.sidebarAccentForeground
            : colors.sidebarForeground;

        Widget box = AnimatedContainer(
          duration: theme.animationDuration,
          height: 28.0,
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: theme.radii.borderRadiusMd,
            boxShadow: shadFocusRingShadows(theme, focused: state.focused),
          ),
          child: DefaultTextStyle.merge(
            style: theme.typography.resolve(
              TextStyle(
                fontSize: fontSize,
                fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                height: 1.25,
              ),
              color: fg,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: IconTheme(
              data: IconThemeData(size: 16.0, color: fg),
              child: content,
            ),
          ),
        );

        if (state.disabled) {
          box = Opacity(opacity: 0.5, child: box);
        }

        return box;
      },
    );
  }
}
