import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_portal.dart';
import 'button.dart';
import 'separator.dart';

export '../utils/shad_portal.dart' show ShadAlign, ShadSide;

/// Visual style variants for [ShadDropdownMenuItem].
enum ShadDropdownMenuItemVariant { defaultVariant, destructive }

/// Controller scope exposed via [ShadDropdownMenu.of] /
/// [ShadDropdownMenu.maybeOf] for inspecting or controlling a dropdown menu.
class ShadDropdownMenuScope extends InheritedWidget {
  const ShadDropdownMenuScope({
    super.key,
    required this.isOpen,
    required this.open,
    required this.close,
    required this.toggle,
    required this.groupId,
    required super.child,
  });

  final bool isOpen;
  final VoidCallback open;
  final VoidCallback close;
  final VoidCallback toggle;
  final Object groupId;

  static ShadDropdownMenuScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadDropdownMenuScope>();
  }

  static ShadDropdownMenuScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadDropdownMenuScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadDropdownMenuScope oldWidget) {
    return isOpen != oldWidget.isOpen || groupId != oldWidget.groupId;
  }
}

class _DropdownMenuFocusEntry {
  _DropdownMenuFocusEntry({required this.focusNode, required this.isDisabled});

  FocusNode focusNode;
  bool isDisabled;
}

class _DropdownMenuListScope extends InheritedWidget {
  const _DropdownMenuListScope({
    required this.registerEntry,
    required this.unregisterEntry,
    required this.stepFocus,
    required this.focusEdge,
    required this.notifyItemHover,
    required this.registerOpenSubmenu,
    required this.unregisterOpenSubmenu,
    this.onCloseSubmenu,
    required super.child,
  });

  final void Function(_DropdownMenuFocusEntry entry) registerEntry;
  final void Function(_DropdownMenuFocusEntry entry) unregisterEntry;
  final void Function(_DropdownMenuFocusEntry? current, int delta) stepFocus;
  final void Function({required bool first}) focusEdge;
  final void Function(Object? activeSubmenuId) notifyItemHover;
  final void Function(Object id, VoidCallback close) registerOpenSubmenu;
  final void Function(Object id) unregisterOpenSubmenu;
  final VoidCallback? onCloseSubmenu;

  static _DropdownMenuListScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_DropdownMenuListScope>();
  }

  @override
  bool updateShouldNotify(_DropdownMenuListScope oldWidget) {
    return onCloseSubmenu != oldWidget.onCloseSubmenu;
  }
}

class _DropdownMenuListHost extends StatefulWidget {
  const _DropdownMenuListHost({required this.child, this.onCloseSubmenu});

  final Widget child;
  final VoidCallback? onCloseSubmenu;

  @override
  State<_DropdownMenuListHost> createState() => _DropdownMenuListHostState();
}

class _DropdownMenuListHostState extends State<_DropdownMenuListHost> {
  final List<_DropdownMenuFocusEntry> _entries = [];
  final FocusNode _containerFocusNode = FocusNode();
  Object? _activeSubmenuId;
  VoidCallback? _activeSubmenuClose;

  @override
  void initState() {
    super.initState();
    if (widget.onCloseSubmenu != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _containerFocusNode.requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    _containerFocusNode.dispose();
    super.dispose();
  }

  void _registerEntry(_DropdownMenuFocusEntry entry) {
    if (!_entries.contains(entry)) {
      _entries.add(entry);
    }
  }

  void _unregisterEntry(_DropdownMenuFocusEntry entry) {
    _entries.remove(entry);
  }

  void _stepFocus(_DropdownMenuFocusEntry? current, int delta) {
    final enabled = _entries.where((e) => !e.isDisabled).toList();
    if (enabled.isEmpty) return;
    if (current == null) {
      (delta >= 0 ? enabled.first : enabled.last).focusNode.requestFocus();
      return;
    }
    final idx = enabled.indexOf(current);
    final nextIdx = idx < 0 ? 0 : (idx + delta) % enabled.length;
    final target = enabled[nextIdx < 0 ? nextIdx + enabled.length : nextIdx];
    target.focusNode.requestFocus();
  }

  void _focusEdge({required bool first}) {
    final enabled = _entries.where((e) => !e.isDisabled).toList();
    if (enabled.isEmpty) return;
    (first ? enabled.first : enabled.last).focusNode.requestFocus();
  }

  void _notifyItemHover(Object? submenuId) {
    if (_activeSubmenuId != null && _activeSubmenuId != submenuId) {
      final close = _activeSubmenuClose;
      _activeSubmenuId = null;
      _activeSubmenuClose = null;
      close?.call();
    }
  }

  void _registerOpenSubmenu(Object id, VoidCallback close) {
    if (_activeSubmenuId != null && _activeSubmenuId != id) {
      _activeSubmenuClose?.call();
    }
    _activeSubmenuId = id;
    _activeSubmenuClose = close;
  }

  void _unregisterOpenSubmenu(Object id) {
    if (_activeSubmenuId == id) {
      _activeSubmenuId = null;
      _activeSubmenuClose = null;
    }
  }

  KeyEventResult _handleKeyEvent(BuildContext context, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;

    if (key == LogicalKeyboardKey.arrowDown) {
      _stepFocus(null, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _stepFocus(null, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _focusEdge(first: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _focusEdge(first: false);
      return KeyEventResult.handled;
    }
    if (widget.onCloseSubmenu != null &&
        ((!isRtl && key == LogicalKeyboardKey.arrowLeft) ||
            (isRtl && key == LogicalKeyboardKey.arrowRight))) {
      widget.onCloseSubmenu!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _containerFocusNode,
      autofocus: true,
      onKeyEvent: (_, event) => _handleKeyEvent(context, event),
      child: _DropdownMenuListScope(
        registerEntry: _registerEntry,
        unregisterEntry: _unregisterEntry,
        stepFocus: _stepFocus,
        focusEdge: _focusEdge,
        notifyItemHover: _notifyItemHover,
        registerOpenSubmenu: _registerOpenSubmenu,
        unregisterOpenSubmenu: _unregisterOpenSubmenu,
        onCloseSubmenu: widget.onCloseSubmenu,
        child: widget.child,
      ),
    );
  }
}

class _DropdownMenuRadioScope extends InheritedWidget {
  const _DropdownMenuRadioScope({
    required this.groupValue,
    required this.onSelect,
    required super.child,
  });

  final Object? groupValue;
  final ValueChanged<Object?> onSelect;

  static _DropdownMenuRadioScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_DropdownMenuRadioScope>();
  }

  @override
  bool updateShouldNotify(_DropdownMenuRadioScope oldWidget) {
    return groupValue != oldWidget.groupValue;
  }
}

class _DropdownMenuSubScope extends InheritedWidget {
  const _DropdownMenuSubScope({
    required this.isOpen,
    required this.submenuId,
    required this.open,
    required this.close,
    required this.onTriggerTap,
    required this.onTriggerHoverChange,
    required this.triggerFocusNode,
    required super.child,
  });

  final bool isOpen;
  final Object submenuId;
  final VoidCallback open;
  final VoidCallback close;
  final VoidCallback onTriggerTap;
  final ValueChanged<bool> onTriggerHoverChange;
  final FocusNode triggerFocusNode;

  static _DropdownMenuSubScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_DropdownMenuSubScope>();
  }

  @override
  bool updateShouldNotify(_DropdownMenuSubScope oldWidget) {
    return isOpen != oldWidget.isOpen || submenuId != oldWidget.submenuId;
  }
}

Widget _unwrapDropdownPortal(Widget widget) {
  if (widget is ShadDropdownMenuPortal) {
    return widget.child;
  }
  return widget;
}

/// Displays an anchored menu of actions, toggles, radio groups, and nested
/// submenus triggered by a button or custom widget, matching the shadcn/ui
/// `DropdownMenu` component.
///
/// Built on [ShadPortal] with full keyboard navigation, Escape and outside-tap
/// dismissal, nested submenus sharing a single tap-region group, and RTL
/// mirroring.
class ShadDropdownMenu extends StatefulWidget {
  const ShadDropdownMenu({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.side = ShadSide.bottom,
    this.align = ShadAlign.start,
    this.sideOffset = 4.0,
    this.alignOffset = 0.0,
    this.dismissOnTapOutside = true,
    this.dismissOnEscape = true,
    this.matchTargetWidth = false,
    this.trigger,
    this.content,
    this.child,
    this.children,
    this.textDirection,
  });

  /// Controlled open state.
  final bool? open;

  /// Initial open state for uncontrolled mode (defaults to `false`).
  final bool defaultOpen;

  /// Called whenever the dropdown menu requests an open state change.
  final ValueChanged<bool>? onOpenChange;

  /// Preferred side of the trigger on which to show the menu.
  final ShadSide side;

  /// Cross-axis alignment relative to the trigger (defaults to
  /// [ShadAlign.start]).
  final ShadAlign align;

  /// Distance in logical pixels between trigger and menu (defaults to `4.0`).
  final double sideOffset;

  /// Cross-axis offset in logical pixels (defaults to `0.0`).
  final double alignOffset;

  /// Dismisses the menu when tapping outside the trigger and menu tree.
  final bool dismissOnTapOutside;

  /// Dismisses the menu when pressing Escape.
  final bool dismissOnEscape;

  /// Ensures menu width is at least as wide as its trigger.
  final bool matchTargetWidth;

  /// Trigger widget anchored to the dropdown menu.
  final Widget? trigger;

  /// Menu surface rendered inside the portal (typically
  /// [ShadDropdownMenuContent]).
  final Widget? content;

  /// Convenience alias for [trigger].
  final Widget? child;

  /// Optional shadcn-style children (`[ShadDropdownMenuTrigger,
  /// ShadDropdownMenuContent]`).
  final List<Widget>? children;

  /// Optional explicit reading direction override.
  final TextDirection? textDirection;

  static ShadDropdownMenuScope of(BuildContext context) =>
      ShadDropdownMenuScope.of(context);

  static ShadDropdownMenuScope? maybeOf(BuildContext context) =>
      ShadDropdownMenuScope.maybeOf(context);

  @override
  State<ShadDropdownMenu> createState() => _ShadDropdownMenuState();
}

class _ShadDropdownMenuState extends State<ShadDropdownMenu> {
  late bool _uncontrolledOpen;
  final Object _groupId = Object();
  bool _escapeRegistered = false;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.defaultOpen;
    _syncEscapeHandler();
  }

  @override
  void didUpdateWidget(ShadDropdownMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncEscapeHandler();
  }

  @override
  void dispose() {
    _unregisterEscapeHandler();
    super.dispose();
  }

  void _syncEscapeHandler() {
    if (_isOpen && widget.dismissOnEscape) {
      if (!_escapeRegistered) {
        HardwareKeyboard.instance.addHandler(_handleGlobalKeyEvent);
        _escapeRegistered = true;
      }
    } else {
      _unregisterEscapeHandler();
    }
  }

  void _unregisterEscapeHandler() {
    if (_escapeRegistered) {
      HardwareKeyboard.instance.removeHandler(_handleGlobalKeyEvent);
      _escapeRegistered = false;
    }
  }

  bool _handleGlobalKeyEvent(KeyEvent event) {
    if (!_isOpen || !widget.dismissOnEscape) return false;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _setOpen(false);
      return true;
    }
    return false;
  }

  void _setOpen(bool next) {
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
      _syncEscapeHandler();
    }
    widget.onOpenChange?.call(next);
  }

  void _handleOpen() => _setOpen(true);
  void _handleClose() => _setOpen(false);
  void _handleToggle() => _setOpen(!_isOpen);

  Widget _resolveTrigger() {
    final raw = widget.trigger ?? widget.child;
    if (raw != null) {
      return raw is ShadDropdownMenuTrigger
          ? raw
          : ShadDropdownMenuTrigger(child: raw);
    }
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadDropdownMenuTrigger) return item;
      }
      for (final item in widget.children!) {
        final unwrapped = _unwrapDropdownPortal(item);
        if (unwrapped is! ShadDropdownMenuContent) {
          return ShadDropdownMenuTrigger(child: item);
        }
      }
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return _unwrapDropdownPortal(widget.content!);
    if (widget.children != null) {
      for (final item in widget.children!) {
        final unwrapped = _unwrapDropdownPortal(item);
        if (unwrapped is ShadDropdownMenuContent) return unwrapped;
      }
      if (widget.children!.length > 1) {
        return _unwrapDropdownPortal(widget.children![1]);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    final contentConfig = contentWidget is ShadDropdownMenuContent
        ? contentWidget
        : null;

    final effectiveSide = contentConfig?.side ?? widget.side;
    final effectiveAlign = contentConfig?.align ?? widget.align;
    final effectiveSideOffset = contentConfig?.sideOffset ?? widget.sideOffset;
    final effectiveAlignOffset =
        contentConfig?.alignOffset ?? widget.alignOffset;
    final effectiveDir = contentConfig?.textDirection ?? widget.textDirection;

    Widget portal = ShadPortal(
      open: _isOpen && contentWidget != null,
      side: effectiveSide,
      align: effectiveAlign,
      sideOffset: effectiveSideOffset,
      alignOffset: effectiveAlignOffset,
      dismissOnTapOutside: widget.dismissOnTapOutside,
      dismissOnEscape: false,
      groupId: _groupId,
      matchTargetWidth: widget.matchTargetWidth,
      onDismiss: _handleClose,
      overlayBuilder: (overlayContext) {
        Widget overlay = ShadDropdownMenuScope(
          isOpen: _isOpen,
          open: _handleOpen,
          close: _handleClose,
          toggle: _handleToggle,
          groupId: _groupId,
          child: _DropdownMenuListHost(
            child: contentWidget ?? const SizedBox.shrink(),
          ),
        );
        if (effectiveDir != null) {
          overlay = Directionality(textDirection: effectiveDir, child: overlay);
        }
        return overlay;
      },
      child: triggerWidget,
    );

    if (widget.textDirection != null) {
      portal = Directionality(
        textDirection: widget.textDirection!,
        child: portal,
      );
    }

    return ShadDropdownMenuScope(
      isOpen: _isOpen,
      open: _handleOpen,
      close: _handleClose,
      toggle: _handleToggle,
      groupId: _groupId,
      child: portal,
    );
  }
}

/// Trigger element that toggles an enclosing [ShadDropdownMenu], matching
/// shadcn/ui `DropdownMenuTrigger`.
class ShadDropdownMenuTrigger extends StatelessWidget {
  const ShadDropdownMenuTrigger({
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
  final Widget Function(BuildContext context, VoidCallback toggle)? builder;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scope = ShadDropdownMenuScope.maybeOf(context);

    void handleToggle() {
      if (!enabled) return;
      onTap?.call();
      scope?.toggle();
    }

    Widget trigger;
    if (builder != null) {
      trigger = builder!(context, handleToggle);
    } else {
      final target = child!;
      if (target is ShadButton) {
        final buttonEnabled = enabled && !target.disabled && !target.loading;
        trigger = ShadButton(
          key: target.key,
          variant: target.variant,
          size: target.size,
          leading: target.leading,
          trailing: target.trailing,
          disabled: !buttonEnabled,
          loading: target.loading,
          loadingIndicator: target.loadingIndicator,
          rounded: target.rounded,
          borderRadius: target.borderRadius,
          backgroundColor: target.backgroundColor,
          foregroundColor: target.foregroundColor,
          borderColor: target.borderColor,
          padding: target.padding,
          width: target.width,
          height: target.height,
          fullWidth: target.fullWidth,
          focusNode: target.focusNode,
          autofocus: target.autofocus,
          cursor: target.cursor,
          semanticLabel: target.semanticLabel,
          onLongPress: target.onLongPress,
          onPressed: buttonEnabled
              ? () {
                  target.onPressed?.call();
                  handleToggle();
                }
              : null,
          child: target.child,
        );
      } else {
        trigger = ShadInteractive(
          enabled: enabled,
          onTap: handleToggle,
          semanticButton: true,
          builder: (context, _) => target,
        );
      }
    }

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (!enabled || event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.arrowDown &&
            scope != null &&
            !scope.isOpen) {
          scope.open();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: trigger,
    );
  }
}

/// Semantic portal wrapper matching shadcn/ui `DropdownMenuPortal`.
///
/// Rendering into the root overlay is handled automatically by
/// [ShadDropdownMenu] and [ShadDropdownMenuSub] via [ShadPortal].
class ShadDropdownMenuPortal extends StatelessWidget {
  const ShadDropdownMenuPortal({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Floating menu surface rendered by [ShadDropdownMenu], matching shadcn/ui
/// `DropdownMenuContent`.
class ShadDropdownMenuContent extends StatelessWidget {
  const ShadDropdownMenuContent({
    super.key,
    this.child,
    this.children,
    this.side,
    this.align,
    this.sideOffset,
    this.alignOffset,
    this.width,
    this.minWidth = 160.0,
    this.maxWidth = 280.0,
    this.maxHeight,
    this.padding = const EdgeInsets.all(4.0),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.textDirection,
    this.semanticLabel = 'Menu',
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final ShadSide? side;
  final ShadAlign? align;
  final double? sideOffset;
  final double? alignOffset;
  final double? width;
  final double minWidth;
  final double maxWidth;
  final double? maxHeight;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;
  final TextDirection? textDirection;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return _buildDropdownMenuSurface(
      context,
      child: child,
      children: children,
      width: width,
      minWidth: minWidth,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      padding: padding,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      borderRadius: borderRadius,
      shadows: shadows,
      textDirection: textDirection,
      semanticLabel: semanticLabel,
    );
  }
}

Widget _buildDropdownMenuSurface(
  BuildContext context, {
  required Widget? child,
  required List<Widget>? children,
  required double? width,
  required double minWidth,
  required double maxWidth,
  required double? maxHeight,
  required EdgeInsetsGeometry padding,
  required Color? backgroundColor,
  required Color? borderColor,
  required BorderRadiusGeometry? borderRadius,
  required List<BoxShadow>? shadows,
  required TextDirection? textDirection,
  required String? semanticLabel,
}) {
  final theme = ShadTheme.of(context);
  final colors = theme.colors;
  final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;

  Widget body =
      child ??
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children!,
      );

  // Always scrollable so the menu stays usable when the viewport (small
  // phones, landscape, on-screen keyboard) is shorter than its content.
  body = SingleChildScrollView(child: body);
  if (maxHeight != null) {
    body = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: body,
    );
  }

  final BoxConstraints constraints = width != null
      ? BoxConstraints.tightFor(width: width)
      : BoxConstraints(minWidth: minWidth, maxWidth: maxWidth);

  Widget surface = DecoratedBox(
    decoration: BoxDecoration(
      color: backgroundColor ?? colors.popover,
      borderRadius: effectiveRadius,
      border: Border.all(color: borderColor ?? colors.border, width: 1.0),
      boxShadow: shadows ?? theme.shadows.md,
    ),
    child: ClipRRect(
      borderRadius: effectiveRadius,
      child: DefaultTextStyle.merge(
        style: theme.typography.resolve(
          theme.typography.body,
          color: colors.popoverForeground,
        ),
        child: Padding(
          padding: padding,
          child: width != null ? body : IntrinsicWidth(child: body),
        ),
      ),
    ),
  );

  surface = ConstrainedBox(constraints: constraints, child: surface);

  if (textDirection != null) {
    surface = Directionality(textDirection: textDirection, child: surface);
  }

  return Semantics(container: true, label: semanticLabel, child: surface);
}

/// Groups related menu items together, matching shadcn/ui `DropdownMenuGroup`.
class ShadDropdownMenuGroup extends StatelessWidget {
  const ShadDropdownMenuGroup({
    super.key,
    this.child,
    this.children,
    this.semanticLabel,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content =
        child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children!,
        );

    return Semantics(container: true, label: semanticLabel, child: content);
  }
}

/// Non-interactive section label inside [ShadDropdownMenuContent], matching
/// shadcn/ui `DropdownMenuLabel`.
class ShadDropdownMenuLabel extends StatelessWidget {
  const ShadDropdownMenuLabel({
    super.key,
    required this.child,
    this.inset = false,
    this.style,
  });

  final Widget child;
  final bool inset;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolvedStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w500,
            height: 1.33,
          ),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: inset ? 32.0 : 8.0,
        end: 8.0,
        top: 6.0,
        bottom: 6.0,
      ),
      child: DefaultTextStyle.merge(style: resolvedStyle, child: child),
    );
  }
}

/// Selectable action item inside [ShadDropdownMenuContent], matching shadcn/ui
/// `DropdownMenuItem`.
class ShadDropdownMenuItem extends StatefulWidget {
  const ShadDropdownMenuItem({
    super.key,
    this.child,
    this.children,
    this.inset = false,
    this.variant = ShadDropdownMenuItemVariant.defaultVariant,
    this.disabled = false,
    this.onSelect,
    this.closeOnSelect = true,
    this.leading,
    this.trailing,
    this.shortcut,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final bool inset;
  final ShadDropdownMenuItemVariant variant;
  final bool disabled;
  final VoidCallback? onSelect;
  final bool closeOnSelect;
  final Widget? leading;
  final Widget? trailing;
  final Widget? shortcut;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;

  @override
  State<ShadDropdownMenuItem> createState() => _ShadDropdownMenuItemState();
}

class _ShadDropdownMenuItemState extends State<ShadDropdownMenuItem> {
  FocusNode? _internalFocusNode;
  _DropdownMenuListScope? _listScope;
  late _DropdownMenuFocusEntry _entry;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _entry = _DropdownMenuFocusEntry(
      focusNode: _effectiveFocusNode,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = _DropdownMenuListScope.maybeOf(context);
    if (nextScope != _listScope) {
      _listScope?.unregisterEntry(_entry);
      _listScope = nextScope;
      _entry
        ..focusNode = _effectiveFocusNode
        ..isDisabled = widget.disabled;
      _listScope?.registerEntry(_entry);
    }
  }

  @override
  void didUpdateWidget(ShadDropdownMenuItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }
    _entry
      ..focusNode = _effectiveFocusNode
      ..isDisabled = widget.disabled;
  }

  @override
  void dispose() {
    _listScope?.unregisterEntry(_entry);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleSelect() {
    if (widget.disabled) return;
    widget.onSelect?.call();
    if (widget.closeOnSelect) {
      ShadDropdownMenuScope.maybeOf(context)?.close();
    }
  }

  KeyEventResult _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _listScope?.stepFocus(_entry, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _listScope?.stepFocus(_entry, -1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _listScope?.focusEdge(first: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _listScope?.focusEdge(first: false);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _buildContentRow(ShadThemeData theme, Color fgColor, Color iconColor) {
    final List<Widget> inlineChildren = [];
    Widget? extractedShortcut = widget.shortcut;

    if (widget.leading != null) {
      inlineChildren.add(widget.leading!);
    }
    if (widget.child != null) {
      inlineChildren.add(widget.child!);
    } else if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadDropdownMenuShortcut && extractedShortcut == null) {
          extractedShortcut = item;
        } else {
          inlineChildren.add(item);
        }
      }
    }

    final Widget mainContent = inlineChildren.length == 1
        ? inlineChildren.first
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 8.0,
            children: inlineChildren,
          );

    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: IconTheme(
            data: IconThemeData(size: 16.0, color: iconColor),
            child: DefaultTextStyle.merge(
              style: theme.typography.resolve(
                theme.typography.body,
                color: fgColor,
              ),
              child: mainContent,
            ),
          ),
        ),
        if (widget.trailing != null) ...[
          const SizedBox(width: 8.0),
          IconTheme(
            data: IconThemeData(size: 16.0, color: iconColor),
            child: widget.trailing!,
          ),
        ],
        if (extractedShortcut != null) ...[
          const SizedBox(width: 16.0),
          extractedShortcut is ShadDropdownMenuShortcut
              ? extractedShortcut
              : ShadDropdownMenuShortcut(child: extractedShortcut),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final isDestructive =
        widget.variant == ShadDropdownMenuItemVariant.destructive;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _handleKeyEvent(event),
      child: ShadInteractive(
        enabled: !widget.disabled,
        onTap: _handleSelect,
        onHoverChange: (hovered) {
          if (hovered) {
            _listScope?.notifyItemHover(null);
          }
        },
        focusNode: _effectiveFocusNode,
        autofocus: widget.autofocus,
        cursor: widget.disabled
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        semanticLabel: widget.semanticLabel,
        semanticButton: true,
        builder: (context, state) {
          final highlighted =
              !widget.disabled &&
              (state.hovered || state.focused || state.pressed);
          final Color bgColor;
          final Color fgColor;
          final Color iconColor;

          if (isDestructive) {
            bgColor = highlighted
                ? colors.destructive.withValues(alpha: isDark ? 0.2 : 0.1)
                : const Color(0x00000000);
            fgColor = colors.destructive;
            iconColor = colors.destructive;
          } else {
            bgColor = highlighted ? colors.accent : const Color(0x00000000);
            fgColor = highlighted
                ? colors.accentForeground
                : colors.popoverForeground;
            iconColor = highlighted
                ? colors.accentForeground
                : colors.mutedForeground;
          }

          Widget row = Container(
            padding: EdgeInsetsDirectional.only(
              start: widget.inset ? 32.0 : 8.0,
              end: 8.0,
              top: 6.0,
              bottom: 6.0,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: theme.radii.borderRadiusXs,
            ),
            child: _buildContentRow(theme, fgColor, iconColor),
          );

          if (widget.disabled) {
            row = Opacity(opacity: 0.5, child: row);
          }

          return row;
        },
      ),
    );
  }
}

/// Toggleable checkbox menu item inside [ShadDropdownMenuContent], matching
/// shadcn/ui `DropdownMenuCheckboxItem`.
class ShadDropdownMenuCheckboxItem extends StatefulWidget {
  const ShadDropdownMenuCheckboxItem({
    super.key,
    required this.child,
    this.checked,
    this.defaultChecked = false,
    this.onChanged,
    this.disabled = false,
    this.closeOnSelect = false,
    this.leading,
    this.shortcut,
    this.focusNode,
    this.semanticLabel,
  });

  final Widget child;
  final bool? checked;
  final bool defaultChecked;
  final ValueChanged<bool>? onChanged;
  final bool disabled;
  final bool closeOnSelect;
  final Widget? leading;
  final Widget? shortcut;
  final FocusNode? focusNode;
  final String? semanticLabel;

  @override
  State<ShadDropdownMenuCheckboxItem> createState() =>
      _ShadDropdownMenuCheckboxItemState();
}

class _ShadDropdownMenuCheckboxItemState
    extends State<ShadDropdownMenuCheckboxItem> {
  late bool _internalChecked;
  FocusNode? _internalFocusNode;
  _DropdownMenuListScope? _listScope;
  late _DropdownMenuFocusEntry _entry;

  bool get _isChecked => widget.checked ?? _internalChecked;
  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    _internalChecked = widget.defaultChecked;
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _entry = _DropdownMenuFocusEntry(
      focusNode: _effectiveFocusNode,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = _DropdownMenuListScope.maybeOf(context);
    if (nextScope != _listScope) {
      _listScope?.unregisterEntry(_entry);
      _listScope = nextScope;
      _entry
        ..focusNode = _effectiveFocusNode
        ..isDisabled = widget.disabled;
      _listScope?.registerEntry(_entry);
    }
  }

  @override
  void didUpdateWidget(ShadDropdownMenuCheckboxItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }
    _entry
      ..focusNode = _effectiveFocusNode
      ..isDisabled = widget.disabled;
  }

  @override
  void dispose() {
    _listScope?.unregisterEntry(_entry);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleToggle() {
    if (widget.disabled) return;
    final next = !_isChecked;
    if (widget.checked == null) {
      setState(() => _internalChecked = next);
    }
    widget.onChanged?.call(next);
    if (widget.closeOnSelect) {
      ShadDropdownMenuScope.maybeOf(context)?.close();
    }
  }

  KeyEventResult _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _listScope?.stepFocus(_entry, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _listScope?.stepFocus(_entry, -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final checked = _isChecked;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _handleKeyEvent(event),
      child: ShadInteractive(
        enabled: !widget.disabled,
        onTap: _handleToggle,
        onHoverChange: (hovered) {
          if (hovered) _listScope?.notifyItemHover(null);
        },
        focusNode: _effectiveFocusNode,
        cursor: widget.disabled
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        semanticLabel: widget.semanticLabel,
        semanticChecked: checked,
        builder: (context, state) {
          final highlighted =
              !widget.disabled &&
              (state.hovered || state.focused || state.pressed);
          final bgColor = highlighted ? colors.accent : const Color(0x00000000);
          final fgColor = highlighted
              ? colors.accentForeground
              : colors.popoverForeground;

          Widget row = Container(
            padding: const EdgeInsetsDirectional.only(
              start: 8.0,
              end: 8.0,
              top: 6.0,
              bottom: 6.0,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: theme.radii.borderRadiusXs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 16.0,
                  height: 16.0,
                  child: checked
                      ? Center(
                          child: ShadIcon(
                            ShadIconData.check,
                            size: 14.0,
                            color: fgColor,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 8.0),
                if (widget.leading != null) ...[
                  IconTheme(
                    data: IconThemeData(size: 16.0, color: fgColor),
                    child: widget.leading!,
                  ),
                  const SizedBox(width: 8.0),
                ],
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: theme.typography.resolve(
                      theme.typography.body,
                      color: fgColor,
                    ),
                    child: widget.child,
                  ),
                ),
                if (widget.shortcut != null) ...[
                  const SizedBox(width: 16.0),
                  widget.shortcut is ShadDropdownMenuShortcut
                      ? widget.shortcut!
                      : ShadDropdownMenuShortcut(child: widget.shortcut!),
                ],
              ],
            ),
          );

          if (widget.disabled) {
            row = Opacity(opacity: 0.5, child: row);
          }
          return row;
        },
      ),
    );
  }
}

/// Exclusive single-selection radio group inside [ShadDropdownMenuContent],
/// matching shadcn/ui `DropdownMenuRadioGroup`.
class ShadDropdownMenuRadioGroup<T> extends StatefulWidget {
  const ShadDropdownMenuRadioGroup({
    super.key,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.onValueChange,
    this.child,
    this.children,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final T? value;
  final T? defaultValue;
  final ValueChanged<T>? onChanged;
  final ValueChanged<T>? onValueChange;
  final Widget? child;
  final List<Widget>? children;

  @override
  State<ShadDropdownMenuRadioGroup<T>> createState() =>
      _ShadDropdownMenuRadioGroupState<T>();
}

class _ShadDropdownMenuRadioGroupState<T>
    extends State<ShadDropdownMenuRadioGroup<T>> {
  T? _internalValue;

  bool get _isControlled => widget.value != null;
  T? get _effectiveValue => _isControlled ? widget.value : _internalValue;

  @override
  void initState() {
    super.initState();
    _internalValue = widget.defaultValue;
  }

  @override
  void didUpdateWidget(ShadDropdownMenuRadioGroup<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && widget.value != oldWidget.value) {
      _internalValue = widget.value;
    }
  }

  void _handleSelect(Object? raw) {
    if (raw is! T) return;
    if (raw == _effectiveValue) return;
    if (!_isControlled) {
      setState(() => _internalValue = raw);
    }
    widget.onChanged?.call(raw);
    widget.onValueChange?.call(raw);
  }

  @override
  Widget build(BuildContext context) {
    final content =
        widget.child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.children!,
        );

    return _DropdownMenuRadioScope(
      groupValue: _effectiveValue,
      onSelect: _handleSelect,
      child: content,
    );
  }
}

/// Individual radio option inside [ShadDropdownMenuRadioGroup], matching
/// shadcn/ui `DropdownMenuRadioItem`.
class ShadDropdownMenuRadioItem<T> extends StatefulWidget {
  const ShadDropdownMenuRadioItem({
    super.key,
    required this.value,
    required this.child,
    this.disabled = false,
    this.closeOnSelect = false,
    this.leading,
    this.shortcut,
    this.focusNode,
    this.semanticLabel,
  });

  final T value;
  final Widget child;
  final bool disabled;
  final bool closeOnSelect;
  final Widget? leading;
  final Widget? shortcut;
  final FocusNode? focusNode;
  final String? semanticLabel;

  @override
  State<ShadDropdownMenuRadioItem<T>> createState() =>
      _ShadDropdownMenuRadioItemState<T>();
}

class _ShadDropdownMenuRadioItemState<T>
    extends State<ShadDropdownMenuRadioItem<T>> {
  FocusNode? _internalFocusNode;
  _DropdownMenuListScope? _listScope;
  late _DropdownMenuFocusEntry _entry;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _entry = _DropdownMenuFocusEntry(
      focusNode: _effectiveFocusNode,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = _DropdownMenuListScope.maybeOf(context);
    if (nextScope != _listScope) {
      _listScope?.unregisterEntry(_entry);
      _listScope = nextScope;
      _entry
        ..focusNode = _effectiveFocusNode
        ..isDisabled = widget.disabled;
      _listScope?.registerEntry(_entry);
    }
  }

  @override
  void didUpdateWidget(ShadDropdownMenuRadioItem<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }
    _entry
      ..focusNode = _effectiveFocusNode
      ..isDisabled = widget.disabled;
  }

  @override
  void dispose() {
    _listScope?.unregisterEntry(_entry);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleSelect() {
    if (widget.disabled) return;
    _DropdownMenuRadioScope.maybeOf(context)?.onSelect(widget.value);
    if (widget.closeOnSelect) {
      ShadDropdownMenuScope.maybeOf(context)?.close();
    }
  }

  KeyEventResult _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _listScope?.stepFocus(_entry, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _listScope?.stepFocus(_entry, -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final radioScope = _DropdownMenuRadioScope.maybeOf(context);
    final isSelected =
        radioScope != null && radioScope.groupValue == widget.value;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      enabled: !widget.disabled,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) => _handleKeyEvent(event),
        child: ShadInteractive(
          enabled: !widget.disabled,
          onTap: _handleSelect,
          onHoverChange: (hovered) {
            if (hovered) _listScope?.notifyItemHover(null);
          },
          focusNode: _effectiveFocusNode,
          cursor: widget.disabled
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          semanticLabel: widget.semanticLabel,
          builder: (context, state) {
            final highlighted =
                !widget.disabled &&
                (state.hovered || state.focused || state.pressed);
            final bgColor = highlighted
                ? colors.accent
                : const Color(0x00000000);
            final fgColor = highlighted
                ? colors.accentForeground
                : colors.popoverForeground;

            Widget row = Container(
              padding: const EdgeInsetsDirectional.only(
                start: 8.0,
                end: 8.0,
                top: 6.0,
                bottom: 6.0,
              ),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: theme.radii.borderRadiusXs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16.0,
                    height: 16.0,
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 7.0,
                              height: 7.0,
                              decoration: BoxDecoration(
                                color: fgColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 8.0),
                  if (widget.leading != null) ...[
                    IconTheme(
                      data: IconThemeData(size: 16.0, color: fgColor),
                      child: widget.leading!,
                    ),
                    const SizedBox(width: 8.0),
                  ],
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: theme.typography.resolve(
                        theme.typography.body,
                        color: fgColor,
                      ),
                      child: widget.child,
                    ),
                  ),
                  if (widget.shortcut != null) ...[
                    const SizedBox(width: 16.0),
                    widget.shortcut is ShadDropdownMenuShortcut
                        ? widget.shortcut!
                        : ShadDropdownMenuShortcut(child: widget.shortcut!),
                  ],
                ],
              ),
            );

            if (widget.disabled) {
              row = Opacity(opacity: 0.5, child: row);
            }
            return row;
          },
        ),
      ),
    );
  }
}

/// Horizontal divider inside [ShadDropdownMenuContent], matching shadcn/ui
/// `DropdownMenuSeparator`.
class ShadDropdownMenuSeparator extends StatelessWidget {
  const ShadDropdownMenuSeparator({
    super.key,
    this.color,
    this.margin = const EdgeInsets.symmetric(vertical: 4.0),
  });

  final Color? color;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return ShadSeparator.horizontal(color: color, margin: margin);
  }
}

/// Keyboard shortcut hint rendered at the trailing edge of a menu item,
/// matching shadcn/ui `DropdownMenuShortcut`.
class ShadDropdownMenuShortcut extends StatelessWidget {
  const ShadDropdownMenuShortcut({super.key, this.text, this.child, this.style})
    : assert(
        (text != null) != (child != null),
        'Provide either text or child, but not both.',
      );

  final String? text;
  final Widget? child;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolvedStyle = theme.typography
        .resolve(
          const TextStyle(fontSize: 12.0, letterSpacing: 1.2, height: 1.33),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: resolvedStyle,
      child: child ?? Text(text!),
    );
  }
}

/// Nested submenu container inside [ShadDropdownMenuContent], matching
/// shadcn/ui `DropdownMenuSub`.
class ShadDropdownMenuSub extends StatefulWidget {
  const ShadDropdownMenuSub({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.side,
    this.align = ShadAlign.start,
    this.sideOffset = 2.0,
    this.alignOffset = -4.0,
    this.trigger,
    this.content,
    this.children,
  });

  final bool? open;
  final bool defaultOpen;
  final ValueChanged<bool>? onOpenChange;
  final ShadSide? side;
  final ShadAlign align;
  final double sideOffset;
  final double alignOffset;
  final Widget? trigger;
  final Widget? content;
  final List<Widget>? children;

  @override
  State<ShadDropdownMenuSub> createState() => _ShadDropdownMenuSubState();
}

class _ShadDropdownMenuSubState extends State<ShadDropdownMenuSub> {
  late bool _uncontrolledOpen;
  final Object _submenuId = Object();
  final FocusNode _triggerFocusNode = FocusNode();
  bool _triggerHovered = false;
  bool _contentHovered = false;
  Timer? _closeTimer;
  _DropdownMenuListScope? _parentListScope;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.defaultOpen;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _parentListScope = _DropdownMenuListScope.maybeOf(context);
  }

  @override
  void dispose() {
    _cancelCloseTimer();
    _parentListScope?.unregisterOpenSubmenu(_submenuId);
    _triggerFocusNode.dispose();
    super.dispose();
  }

  void _cancelCloseTimer() {
    _closeTimer?.cancel();
    _closeTimer = null;
  }

  void _setOpen(bool next) {
    _cancelCloseTimer();
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
    }
    if (next) {
      _parentListScope?.registerOpenSubmenu(_submenuId, _closeImmediate);
    } else {
      _parentListScope?.unregisterOpenSubmenu(_submenuId);
    }
    widget.onOpenChange?.call(next);
  }

  void _closeImmediate() {
    _cancelCloseTimer();
    _setOpen(false);
  }

  void _closeAndReturnFocus() {
    _closeImmediate();
    if (mounted) {
      _triggerFocusNode.requestFocus();
    }
  }

  void _scheduleCloseIfUnhovered() {
    _cancelCloseTimer();
    _closeTimer = Timer(const Duration(milliseconds: 120), () {
      if (mounted && !_triggerHovered && !_contentHovered) {
        _setOpen(false);
      }
    });
  }

  void _handleTriggerTap() {
    if (!_isOpen) {
      _setOpen(true);
    } else if (!_triggerHovered) {
      _setOpen(false);
    }
  }

  void _handleTriggerHoverChange(bool hovered) {
    _triggerHovered = hovered;
    if (hovered) {
      _cancelCloseTimer();
      _setOpen(true);
    } else if (!_contentHovered) {
      _scheduleCloseIfUnhovered();
    }
  }

  Widget _resolveTrigger() {
    if (widget.trigger != null) return widget.trigger!;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadDropdownMenuSubTrigger) return item;
      }
      if (widget.children!.isNotEmpty) return widget.children!.first;
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return _unwrapDropdownPortal(widget.content!);
    if (widget.children != null) {
      for (final item in widget.children!) {
        final unwrapped = _unwrapDropdownPortal(item);
        if (unwrapped is ShadDropdownMenuSubContent) return unwrapped;
      }
      if (widget.children!.length > 1) {
        return _unwrapDropdownPortal(widget.children![1]);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final rootScope = ShadDropdownMenuScope.maybeOf(context);
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    final contentConfig = contentWidget is ShadDropdownMenuSubContent
        ? contentWidget
        : null;

    final effectiveSide =
        widget.side ??
        contentConfig?.side ??
        (isRtl ? ShadSide.left : ShadSide.right);
    final effectiveAlign = contentConfig?.align ?? widget.align;
    final effectiveSideOffset = contentConfig?.sideOffset ?? widget.sideOffset;
    final effectiveAlignOffset =
        contentConfig?.alignOffset ?? widget.alignOffset;

    return _DropdownMenuSubScope(
      isOpen: _isOpen,
      submenuId: _submenuId,
      open: () => _setOpen(true),
      close: _closeImmediate,
      onTriggerTap: _handleTriggerTap,
      onTriggerHoverChange: _handleTriggerHoverChange,
      triggerFocusNode: _triggerFocusNode,
      child: ShadPortal(
        open: _isOpen && contentWidget != null,
        side: effectiveSide,
        align: effectiveAlign,
        sideOffset: effectiveSideOffset,
        alignOffset: effectiveAlignOffset,
        dismissOnTapOutside: false,
        dismissOnEscape: false,
        groupId: rootScope?.groupId,
        overlayBuilder: (overlayContext) {
          Widget overlay = MouseRegion(
            onEnter: (_) {
              _contentHovered = true;
              _cancelCloseTimer();
            },
            onExit: (_) {
              _contentHovered = false;
              if (!_triggerHovered) {
                _scheduleCloseIfUnhovered();
              }
            },
            child: _DropdownMenuListHost(
              onCloseSubmenu: _closeAndReturnFocus,
              child: contentWidget ?? const SizedBox.shrink(),
            ),
          );

          if (rootScope != null) {
            overlay = ShadDropdownMenuScope(
              isOpen: rootScope.isOpen,
              open: rootScope.open,
              close: rootScope.close,
              toggle: rootScope.toggle,
              groupId: rootScope.groupId,
              child: TapRegion(groupId: rootScope.groupId, child: overlay),
            );
          }

          return overlay;
        },
        child: triggerWidget,
      ),
    );
  }
}

/// Trigger row that opens a [ShadDropdownMenuSub] on hover, tap, or arrow key,
/// matching shadcn/ui `DropdownMenuSubTrigger`.
class ShadDropdownMenuSubTrigger extends StatefulWidget {
  const ShadDropdownMenuSubTrigger({
    super.key,
    required this.child,
    this.inset = false,
    this.disabled = false,
    this.leading,
    this.focusNode,
    this.semanticLabel,
  });

  final Widget child;
  final bool inset;
  final bool disabled;
  final Widget? leading;
  final FocusNode? focusNode;
  final String? semanticLabel;

  @override
  State<ShadDropdownMenuSubTrigger> createState() =>
      _ShadDropdownMenuSubTriggerState();
}

class _ShadDropdownMenuSubTriggerState
    extends State<ShadDropdownMenuSubTrigger> {
  FocusNode? _fallbackFocusNode;
  _DropdownMenuListScope? _listScope;
  _DropdownMenuSubScope? _subScope;
  late _DropdownMenuFocusEntry _entry;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? _subScope?.triggerFocusNode ?? _fallbackFocusNode!;

  @override
  void initState() {
    super.initState();
    _fallbackFocusNode = FocusNode();
    _entry = _DropdownMenuFocusEntry(
      focusNode: _fallbackFocusNode!,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _subScope = _DropdownMenuSubScope.maybeOf(context);
    final nextScope = _DropdownMenuListScope.maybeOf(context);
    if (nextScope != _listScope) {
      _listScope?.unregisterEntry(_entry);
      _listScope = nextScope;
      _entry
        ..focusNode = _effectiveFocusNode
        ..isDisabled = widget.disabled;
      _listScope?.registerEntry(_entry);
    } else {
      _entry.focusNode = _effectiveFocusNode;
    }
  }

  @override
  void didUpdateWidget(ShadDropdownMenuSubTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    _entry
      ..focusNode = _effectiveFocusNode
      ..isDisabled = widget.disabled;
  }

  @override
  void dispose() {
    _listScope?.unregisterEntry(_entry);
    _fallbackFocusNode?.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(BuildContext context, KeyEvent event) {
    if (event is! KeyDownEvent || widget.disabled) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;

    if (key == LogicalKeyboardKey.arrowDown) {
      _listScope?.stepFocus(_entry, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _listScope?.stepFocus(_entry, -1);
      return KeyEventResult.handled;
    }
    if ((!isRtl && key == LogicalKeyboardKey.arrowRight) ||
        (isRtl && key == LogicalKeyboardKey.arrowLeft)) {
      _subScope?.open();
      return KeyEventResult.handled;
    }
    if ((_subScope?.isOpen ?? false) &&
        ((!isRtl && key == LogicalKeyboardKey.arrowLeft) ||
            (isRtl && key == LogicalKeyboardKey.arrowRight))) {
      _subScope?.close();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final subScope = _DropdownMenuSubScope.maybeOf(context);
    final isSubOpen = subScope?.isOpen ?? false;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _handleKeyEvent(context, event),
      child: ShadInteractive(
        enabled: !widget.disabled,
        onTap: () => subScope?.onTriggerTap(),
        onHoverChange: (hovered) {
          if (widget.disabled) return;
          if (hovered) {
            _listScope?.notifyItemHover(subScope?.submenuId);
          }
          subScope?.onTriggerHoverChange(hovered);
        },
        focusNode: _effectiveFocusNode,
        cursor: widget.disabled
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        semanticLabel: widget.semanticLabel,
        semanticButton: true,
        builder: (context, state) {
          final highlighted =
              !widget.disabled && (state.hovered || state.focused || isSubOpen);
          final bgColor = highlighted ? colors.accent : const Color(0x00000000);
          final fgColor = highlighted
              ? colors.accentForeground
              : colors.popoverForeground;

          Widget row = Container(
            padding: EdgeInsetsDirectional.only(
              start: widget.inset ? 32.0 : 8.0,
              end: 8.0,
              top: 6.0,
              bottom: 6.0,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: theme.radii.borderRadiusXs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (widget.leading != null) ...[
                  IconTheme(
                    data: IconThemeData(size: 16.0, color: fgColor),
                    child: widget.leading!,
                  ),
                  const SizedBox(width: 8.0),
                ],
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: theme.typography.resolve(
                      theme.typography.body,
                      color: fgColor,
                    ),
                    child: widget.child,
                  ),
                ),
                const SizedBox(width: 12.0),
                ShadIcon(
                  isRtl ? ShadIconData.chevronLeft : ShadIconData.chevronRight,
                  size: 14.0,
                  color: colors.mutedForeground,
                ),
              ],
            ),
          );

          if (widget.disabled) {
            row = Opacity(opacity: 0.5, child: row);
          }
          return row;
        },
      ),
    );
  }
}

/// Floating submenu surface rendered by [ShadDropdownMenuSub], matching
/// shadcn/ui `DropdownMenuSubContent`.
class ShadDropdownMenuSubContent extends StatelessWidget {
  const ShadDropdownMenuSubContent({
    super.key,
    this.child,
    this.children,
    this.side,
    this.align,
    this.sideOffset,
    this.alignOffset,
    this.width,
    this.minWidth = 144.0,
    this.maxWidth = 280.0,
    this.maxHeight,
    this.padding = const EdgeInsets.all(4.0),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.textDirection,
    this.semanticLabel = 'Submenu',
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  final Widget? child;
  final List<Widget>? children;
  final ShadSide? side;
  final ShadAlign? align;
  final double? sideOffset;
  final double? alignOffset;
  final double? width;
  final double minWidth;
  final double maxWidth;
  final double? maxHeight;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;
  final TextDirection? textDirection;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return _buildDropdownMenuSurface(
      context,
      child: child,
      children: children,
      width: width,
      minWidth: minWidth,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      padding: padding,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      borderRadius: borderRadius,
      shadows: shadows,
      textDirection: textDirection,
      semanticLabel: semanticLabel,
    );
  }
}
