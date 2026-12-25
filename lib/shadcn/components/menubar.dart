import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_portal.dart';
import '../utils/shad_responsive_layout.dart';
import 'separator.dart';

export '../utils/shad_portal.dart' show ShadAlign, ShadSide;

/// Visual style variants for [ShadMenubarItem].
enum ShadMenubarItemVariant { defaultVariant, destructive }

class _MenubarMenuEntry {
  _MenubarMenuEntry({required this.id, required this.triggerFocusNode});

  final Object id;
  FocusNode triggerFocusNode;
}

/// Controller scope exposed via [ShadMenubar.of] / [ShadMenubar.maybeOf].
class ShadMenubarScope extends InheritedWidget {
  const ShadMenubarScope({
    super.key,
    required this.activeMenuId,
    required this.groupId,
    required this.openMenu,
    required this.toggleMenu,
    required this.closeAll,
    required this.onTriggerHover,
    required this.switchMenuByDelta,
    required super.child,
  });

  final Object? activeMenuId;
  final Object groupId;
  final ValueChanged<Object> openMenu;
  final ValueChanged<Object> toggleMenu;
  final VoidCallback closeAll;
  final ValueChanged<Object> onTriggerHover;
  final void Function(Object? fromMenuId, int delta, {required bool openTarget})
  switchMenuByDelta;

  bool get hasOpenMenu => activeMenuId != null;

  static ShadMenubarScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShadMenubarScope>();
  }

  static ShadMenubarScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'No ShadMenubarScope found in context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShadMenubarScope oldWidget) {
    return activeMenuId != oldWidget.activeMenuId ||
        groupId != oldWidget.groupId;
  }
}

class _MenubarControllerScope extends InheritedWidget {
  const _MenubarControllerScope({
    required this.controller,
    required super.child,
  });

  final _ShadMenubarState controller;

  static _ShadMenubarState? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_MenubarControllerScope>()
        ?.controller;
  }

  @override
  bool updateShouldNotify(_MenubarControllerScope oldWidget) {
    return controller != oldWidget.controller;
  }
}

class _MenubarMenuScope extends InheritedWidget {
  const _MenubarMenuScope({
    required this.menuId,
    required this.isOpen,
    required this.triggerFocusNode,
    required super.child,
  });

  final Object menuId;
  final bool isOpen;
  final FocusNode triggerFocusNode;

  static _MenubarMenuScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_MenubarMenuScope>();
  }

  @override
  bool updateShouldNotify(_MenubarMenuScope oldWidget) {
    return isOpen != oldWidget.isOpen || menuId != oldWidget.menuId;
  }
}

class _MenubarFocusEntry {
  _MenubarFocusEntry({required this.focusNode, required this.isDisabled});

  FocusNode focusNode;
  bool isDisabled;
}

class _MenubarListScope extends InheritedWidget {
  const _MenubarListScope({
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

  final void Function(_MenubarFocusEntry entry) registerEntry;
  final void Function(_MenubarFocusEntry entry) unregisterEntry;
  final void Function(_MenubarFocusEntry? current, int delta) stepFocus;
  final void Function({required bool first}) focusEdge;
  final void Function(Object? activeSubmenuId) notifyItemHover;
  final void Function(Object id, VoidCallback close) registerOpenSubmenu;
  final void Function(Object id) unregisterOpenSubmenu;
  final VoidCallback? onCloseSubmenu;

  static _MenubarListScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_MenubarListScope>();
  }

  @override
  bool updateShouldNotify(_MenubarListScope oldWidget) {
    return onCloseSubmenu != oldWidget.onCloseSubmenu;
  }
}

class _MenubarListHost extends StatefulWidget {
  const _MenubarListHost({
    required this.child,
    required this.menuId,
    this.onCloseSubmenu,
  });

  final Widget child;
  final Object menuId;
  final VoidCallback? onCloseSubmenu;

  @override
  State<_MenubarListHost> createState() => _MenubarListHostState();
}

class _MenubarListHostState extends State<_MenubarListHost> {
  final List<_MenubarFocusEntry> _entries = [];
  final FocusNode _containerFocusNode = FocusNode();
  Object? _activeSubmenuId;
  VoidCallback? _activeSubmenuClose;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_containerFocusNode.hasFocus) {
        _containerFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _containerFocusNode.dispose();
    super.dispose();
  }

  void _registerEntry(_MenubarFocusEntry entry) {
    if (!_entries.contains(entry)) {
      _entries.add(entry);
    }
  }

  void _unregisterEntry(_MenubarFocusEntry entry) {
    _entries.remove(entry);
  }

  void _stepFocus(_MenubarFocusEntry? current, int delta) {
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
    final menubarScope = ShadMenubarScope.maybeOf(context);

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
    if (key == LogicalKeyboardKey.escape) {
      menubarScope?.closeAll();
      return KeyEventResult.handled;
    }

    final isBackwardKey =
        (!isRtl && key == LogicalKeyboardKey.arrowLeft) ||
        (isRtl && key == LogicalKeyboardKey.arrowRight);
    final isForwardKey =
        (!isRtl && key == LogicalKeyboardKey.arrowRight) ||
        (isRtl && key == LogicalKeyboardKey.arrowLeft);

    if (widget.onCloseSubmenu != null && isBackwardKey) {
      widget.onCloseSubmenu!();
      return KeyEventResult.handled;
    }
    if (isForwardKey && menubarScope != null) {
      menubarScope.switchMenuByDelta(widget.menuId, 1, openTarget: true);
      return KeyEventResult.handled;
    }
    if (isBackwardKey && menubarScope != null) {
      menubarScope.switchMenuByDelta(widget.menuId, -1, openTarget: true);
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
      child: _MenubarListScope(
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

class _MenubarRadioScope extends InheritedWidget {
  const _MenubarRadioScope({
    required this.groupValue,
    required this.onSelect,
    required super.child,
  });

  final Object? groupValue;
  final ValueChanged<Object?> onSelect;

  static _MenubarRadioScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_MenubarRadioScope>();
  }

  @override
  bool updateShouldNotify(_MenubarRadioScope oldWidget) {
    return groupValue != oldWidget.groupValue;
  }
}

class _MenubarSubScope extends InheritedWidget {
  const _MenubarSubScope({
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

  static _MenubarSubScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_MenubarSubScope>();
  }

  @override
  bool updateShouldNotify(_MenubarSubScope oldWidget) {
    return isOpen != oldWidget.isOpen || submenuId != oldWidget.submenuId;
  }
}

/// A visually persistent desktop-style horizontal menu bar containing sibling
/// [ShadMenubarMenu] entries, matching the shadcn/ui `Menubar` component.
///
/// Opening any menu enables seamless hover-switching across sibling
/// [ShadMenubarTrigger]s and Left/Right arrow-key switching (RTL-aware),
/// along with checkboxes, radio groups, nested submenus, and Escape/outside-tap
/// dismissal.
class ShadMenubar extends StatefulWidget {
  const ShadMenubar({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(4.0),
    this.gap = 4.0,
    this.height = 36.0,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.loop = true,
    this.textDirection,
    this.semanticLabel = 'Menubar',
  });

  /// Sibling [ShadMenubarMenu] items rendered horizontally.
  final List<Widget> children;

  final EdgeInsetsGeometry padding;
  final double gap;
  final double height;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;

  /// Wraps around from last menu to first (and vice versa) when navigating
  /// with Left/Right arrow keys.
  final bool loop;

  /// Optional explicit reading direction override.
  final TextDirection? textDirection;

  final String? semanticLabel;

  static ShadMenubarScope of(BuildContext context) =>
      ShadMenubarScope.of(context);

  static ShadMenubarScope? maybeOf(BuildContext context) =>
      ShadMenubarScope.maybeOf(context);

  @override
  State<ShadMenubar> createState() => _ShadMenubarState();
}

class _ShadMenubarState extends State<ShadMenubar> {
  final Object _groupId = Object();
  final List<_MenubarMenuEntry> _menus = [];
  Object? _activeMenuId;
  bool _escapeRegistered = false;

  @override
  void dispose() {
    _unregisterEscapeHandler();
    super.dispose();
  }

  void _syncEscapeHandler() {
    if (_activeMenuId != null) {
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
    if (_activeMenuId == null) return false;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _closeAll();
      return true;
    }
    return false;
  }

  void _registerMenu(_MenubarMenuEntry entry) {
    if (!_menus.contains(entry)) {
      _menus.add(entry);
    }
  }

  void _unregisterMenu(_MenubarMenuEntry entry) {
    _menus.remove(entry);
    if (_activeMenuId == entry.id) {
      _activeMenuId = null;
      _unregisterEscapeHandler();
    }
  }

  void _openMenu(Object id) {
    if (_activeMenuId == id) return;
    setState(() => _activeMenuId = id);
    _syncEscapeHandler();
  }

  void _closeAll() {
    if (_activeMenuId == null) return;
    setState(() => _activeMenuId = null);
    _syncEscapeHandler();
  }

  void _toggleMenu(Object id) {
    if (_activeMenuId == id) {
      _closeAll();
    } else {
      _openMenu(id);
    }
  }

  void _onTriggerHover(Object id) {
    if (_activeMenuId != null && _activeMenuId != id) {
      _openMenu(id);
    }
  }

  void _switchMenuByDelta(
    Object? fromMenuId,
    int delta, {
    required bool openTarget,
  }) {
    if (_menus.isEmpty) return;
    final currentId = fromMenuId ?? _activeMenuId;
    var idx = _menus.indexWhere((m) => m.id == currentId);
    if (idx < 0) idx = 0;

    int nextIdx = idx + delta;
    if (widget.loop) {
      nextIdx %= _menus.length;
      if (nextIdx < 0) nextIdx += _menus.length;
    } else {
      nextIdx = nextIdx.clamp(0, _menus.length - 1);
    }

    final target = _menus[nextIdx];
    if (openTarget) {
      _openMenu(target.id);
    } else {
      target.triggerFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final effectiveRadius = borderRadiusOrDefault(theme);

    Widget bar = TapRegion(
      groupId: _groupId,
      child: Container(
        height: widget.height,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? colors.background,
          borderRadius: effectiveRadius,
          border: Border.all(
            color: widget.borderColor ?? colors.border,
            width: 1.0,
          ),
          boxShadow: widget.shadows ?? theme.shadows.xs,
        ),
        // Scrolls sideways instead of overflowing on narrow screens.
        child: ShadOverflowScroll(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: widget.gap,
            children: widget.children,
          ),
        ),
      ),
    );

    if (widget.textDirection != null) {
      bar = Directionality(textDirection: widget.textDirection!, child: bar);
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: _MenubarControllerScope(
        controller: this,
        child: ShadMenubarScope(
          activeMenuId: _activeMenuId,
          groupId: _groupId,
          openMenu: _openMenu,
          toggleMenu: _toggleMenu,
          closeAll: _closeAll,
          onTriggerHover: _onTriggerHover,
          switchMenuByDelta: _switchMenuByDelta,
          child: bar,
        ),
      ),
    );
  }

  BorderRadiusGeometry borderRadiusOrDefault(ShadThemeData theme) {
    return widget.borderRadius ?? theme.radii.borderRadiusMd;
  }
}

/// Top-level menu entry inside a [ShadMenubar], matching shadcn/ui
/// `MenubarMenu`.
class ShadMenubarMenu extends StatefulWidget {
  const ShadMenubarMenu({
    super.key,
    this.value,
    this.trigger,
    this.content,
    this.children,
    this.side = ShadSide.bottom,
    this.align = ShadAlign.start,
    this.sideOffset = 8.0,
    this.alignOffset = -4.0,
  });

  final Object? value;
  final Widget? trigger;
  final Widget? content;
  final List<Widget>? children;
  final ShadSide side;
  final ShadAlign align;
  final double sideOffset;
  final double alignOffset;

  @override
  State<ShadMenubarMenu> createState() => _ShadMenubarMenuState();
}

class _ShadMenubarMenuState extends State<ShadMenubarMenu> {
  late final Object _menuId = widget.value ?? Object();
  final FocusNode _triggerFocusNode = FocusNode();
  late final _MenubarMenuEntry _entry = _MenubarMenuEntry(
    id: _menuId,
    triggerFocusNode: _triggerFocusNode,
  );
  _ShadMenubarState? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextController = _MenubarControllerScope.maybeOf(context);
    if (nextController != _controller) {
      _controller?._unregisterMenu(_entry);
      _controller = nextController;
      _controller?._registerMenu(_entry);
    }
  }

  @override
  void dispose() {
    _controller?._unregisterMenu(_entry);
    _triggerFocusNode.dispose();
    super.dispose();
  }

  Widget _resolveTrigger() {
    if (widget.trigger != null) {
      return widget.trigger is ShadMenubarTrigger
          ? widget.trigger!
          : ShadMenubarTrigger(child: widget.trigger!);
    }
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadMenubarTrigger) return item;
      }
      for (final item in widget.children!) {
        if (item is! ShadMenubarContent) {
          return ShadMenubarTrigger(child: item);
        }
      }
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadMenubarContent) return item;
      }
      if (widget.children!.length > 1) {
        return widget.children![1];
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final menubarScope = ShadMenubarScope.maybeOf(context);
    final isOpen = menubarScope?.activeMenuId == _menuId;
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    final contentConfig = contentWidget is ShadMenubarContent
        ? contentWidget
        : null;

    final effectiveSide = contentConfig?.side ?? widget.side;
    final effectiveAlign = contentConfig?.align ?? widget.align;
    final effectiveSideOffset = contentConfig?.sideOffset ?? widget.sideOffset;
    final effectiveAlignOffset =
        contentConfig?.alignOffset ?? widget.alignOffset;
    final effectiveDir = contentConfig?.textDirection;

    return _MenubarMenuScope(
      menuId: _menuId,
      isOpen: isOpen,
      triggerFocusNode: _triggerFocusNode,
      child: ShadPortal(
        open: isOpen && contentWidget != null,
        side: effectiveSide,
        align: effectiveAlign,
        sideOffset: effectiveSideOffset,
        alignOffset: effectiveAlignOffset,
        dismissOnTapOutside: true,
        dismissOnEscape: false,
        groupId: menubarScope?.groupId,
        onDismiss: menubarScope?.closeAll,
        overlayBuilder: (overlayContext) {
          Widget overlay = _MenubarListHost(
            menuId: _menuId,
            child: contentWidget ?? const SizedBox.shrink(),
          );
          if (menubarScope != null) {
            overlay = ShadMenubarScope(
              activeMenuId: menubarScope.activeMenuId,
              groupId: menubarScope.groupId,
              openMenu: menubarScope.openMenu,
              toggleMenu: menubarScope.toggleMenu,
              closeAll: menubarScope.closeAll,
              onTriggerHover: menubarScope.onTriggerHover,
              switchMenuByDelta: menubarScope.switchMenuByDelta,
              child: _MenubarMenuScope(
                menuId: _menuId,
                isOpen: isOpen,
                triggerFocusNode: _triggerFocusNode,
                child: overlay,
              ),
            );
          }
          if (effectiveDir != null) {
            overlay = Directionality(
              textDirection: effectiveDir,
              child: overlay,
            );
          }
          return overlay;
        },
        child: triggerWidget,
      ),
    );
  }
}

/// Top-level menu button inside a [ShadMenubarMenu], matching shadcn/ui
/// `MenubarTrigger`.
class ShadMenubarTrigger extends StatelessWidget {
  const ShadMenubarTrigger({
    super.key,
    required this.child,
    this.disabled = false,
    this.focusNode,
    this.padding = const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
    this.semanticLabel,
  });

  final Widget child;
  final bool disabled;
  final FocusNode? focusNode;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final menubarScope = ShadMenubarScope.maybeOf(context);
    final menuScope = _MenubarMenuScope.maybeOf(context);
    final isOpen = menuScope?.isOpen ?? false;
    final effectiveFocusNode = focusNode ?? menuScope?.triggerFocusNode;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (disabled ||
            event is! KeyDownEvent ||
            menubarScope == null ||
            menuScope == null) {
          return KeyEventResult.ignored;
        }
        final key = event.logicalKey;
        if (key == LogicalKeyboardKey.arrowDown) {
          menubarScope.openMenu(menuScope.menuId);
          return KeyEventResult.handled;
        }
        if ((!isRtl && key == LogicalKeyboardKey.arrowRight) ||
            (isRtl && key == LogicalKeyboardKey.arrowLeft)) {
          menubarScope.switchMenuByDelta(
            menuScope.menuId,
            1,
            openTarget: menubarScope.hasOpenMenu,
          );
          return KeyEventResult.handled;
        }
        if ((!isRtl && key == LogicalKeyboardKey.arrowLeft) ||
            (isRtl && key == LogicalKeyboardKey.arrowRight)) {
          menubarScope.switchMenuByDelta(
            menuScope.menuId,
            -1,
            openTarget: menubarScope.hasOpenMenu,
          );
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: ShadInteractive(
        enabled: !disabled,
        onTap: () {
          if (menuScope != null) {
            menubarScope?.toggleMenu(menuScope.menuId);
          }
        },
        onHoverChange: (hovered) {
          if (hovered && !disabled && menuScope != null) {
            menubarScope?.onTriggerHover(menuScope.menuId);
          }
        },
        focusNode: effectiveFocusNode,
        cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
        semanticLabel: semanticLabel,
        semanticButton: true,
        semanticSelected: isOpen,
        builder: (context, state) {
          final highlighted =
              !disabled && (isOpen || state.hovered || state.focused);
          final bgColor = highlighted ? colors.accent : const Color(0x00000000);
          final fgColor = highlighted
              ? colors.accentForeground
              : colors.foreground;

          Widget box = Container(
            padding: padding,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: theme.radii.borderRadiusXs,
            ),
            child: DefaultTextStyle.merge(
              style: theme.typography.resolve(
                const TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w500,
                  height: 1.25,
                ),
                color: fgColor,
              ),
              child: child,
            ),
          );

          if (disabled) {
            box = Opacity(opacity: 0.5, child: box);
          }
          return box;
        },
      ),
    );
  }
}

/// Floating menu surface rendered by [ShadMenubarMenu], matching shadcn/ui
/// `MenubarContent`.
class ShadMenubarContent extends StatelessWidget {
  const ShadMenubarContent({
    super.key,
    this.child,
    this.children,
    this.side,
    this.align,
    this.sideOffset,
    this.alignOffset,
    this.width,
    this.minWidth = 192.0,
    this.maxWidth = 280.0,
    this.maxHeight,
    this.padding = const EdgeInsets.all(4.0),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.textDirection,
    this.semanticLabel = 'Menubar menu',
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
    return _buildMenubarSurface(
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

Widget _buildMenubarSurface(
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

/// Groups related items inside [ShadMenubarContent], matching shadcn/ui
/// `MenubarGroup`.
class ShadMenubarGroup extends StatelessWidget {
  const ShadMenubarGroup({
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

/// Non-interactive section label inside [ShadMenubarContent], matching
/// shadcn/ui `MenubarLabel`.
class ShadMenubarLabel extends StatelessWidget {
  const ShadMenubarLabel({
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

/// Selectable action item inside [ShadMenubarContent], matching shadcn/ui
/// `MenubarItem`.
class ShadMenubarItem extends StatefulWidget {
  const ShadMenubarItem({
    super.key,
    this.child,
    this.children,
    this.inset = false,
    this.variant = ShadMenubarItemVariant.defaultVariant,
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
  final ShadMenubarItemVariant variant;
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
  State<ShadMenubarItem> createState() => _ShadMenubarItemState();
}

class _ShadMenubarItemState extends State<ShadMenubarItem> {
  FocusNode? _internalFocusNode;
  _MenubarListScope? _listScope;
  late _MenubarFocusEntry _entry;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _entry = _MenubarFocusEntry(
      focusNode: _effectiveFocusNode,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = _MenubarListScope.maybeOf(context);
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
  void didUpdateWidget(ShadMenubarItem oldWidget) {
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
      ShadMenubarScope.maybeOf(context)?.closeAll();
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
        if (item is ShadMenubarShortcut && extractedShortcut == null) {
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
          extractedShortcut is ShadMenubarShortcut
              ? extractedShortcut
              : ShadMenubarShortcut(child: extractedShortcut),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final isDestructive = widget.variant == ShadMenubarItemVariant.destructive;

    return Focus(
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

/// Toggleable checkbox item inside [ShadMenubarContent], matching shadcn/ui
/// `MenubarCheckboxItem`.
class ShadMenubarCheckboxItem extends StatefulWidget {
  const ShadMenubarCheckboxItem({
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
  State<ShadMenubarCheckboxItem> createState() =>
      _ShadMenubarCheckboxItemState();
}

class _ShadMenubarCheckboxItemState extends State<ShadMenubarCheckboxItem> {
  late bool _internalChecked;
  FocusNode? _internalFocusNode;
  _MenubarListScope? _listScope;
  late _MenubarFocusEntry _entry;

  bool get _isChecked => widget.checked ?? _internalChecked;
  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    _internalChecked = widget.defaultChecked;
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _entry = _MenubarFocusEntry(
      focusNode: _effectiveFocusNode,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = _MenubarListScope.maybeOf(context);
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
  void didUpdateWidget(ShadMenubarCheckboxItem oldWidget) {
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
      ShadMenubarScope.maybeOf(context)?.closeAll();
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
                  widget.shortcut is ShadMenubarShortcut
                      ? widget.shortcut!
                      : ShadMenubarShortcut(child: widget.shortcut!),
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

/// Exclusive single-selection radio group inside [ShadMenubarContent],
/// matching shadcn/ui `MenubarRadioGroup`.
class ShadMenubarRadioGroup<T> extends StatefulWidget {
  const ShadMenubarRadioGroup({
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
  State<ShadMenubarRadioGroup<T>> createState() =>
      _ShadMenubarRadioGroupState<T>();
}

class _ShadMenubarRadioGroupState<T> extends State<ShadMenubarRadioGroup<T>> {
  T? _internalValue;

  bool get _isControlled => widget.value != null;
  T? get _effectiveValue => _isControlled ? widget.value : _internalValue;

  @override
  void initState() {
    super.initState();
    _internalValue = widget.defaultValue;
  }

  @override
  void didUpdateWidget(ShadMenubarRadioGroup<T> oldWidget) {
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

    return _MenubarRadioScope(
      groupValue: _effectiveValue,
      onSelect: _handleSelect,
      child: content,
    );
  }
}

/// Individual radio option inside [ShadMenubarRadioGroup], matching shadcn/ui
/// `MenubarRadioItem`.
class ShadMenubarRadioItem<T> extends StatefulWidget {
  const ShadMenubarRadioItem({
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
  State<ShadMenubarRadioItem<T>> createState() =>
      _ShadMenubarRadioItemState<T>();
}

class _ShadMenubarRadioItemState<T> extends State<ShadMenubarRadioItem<T>> {
  FocusNode? _internalFocusNode;
  _MenubarListScope? _listScope;
  late _MenubarFocusEntry _entry;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _entry = _MenubarFocusEntry(
      focusNode: _effectiveFocusNode,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextScope = _MenubarListScope.maybeOf(context);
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
  void didUpdateWidget(ShadMenubarRadioItem<T> oldWidget) {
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
    _MenubarRadioScope.maybeOf(context)?.onSelect(widget.value);
    if (widget.closeOnSelect) {
      ShadMenubarScope.maybeOf(context)?.closeAll();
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
    final radioScope = _MenubarRadioScope.maybeOf(context);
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
                    widget.shortcut is ShadMenubarShortcut
                        ? widget.shortcut!
                        : ShadMenubarShortcut(child: widget.shortcut!),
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

/// Horizontal divider inside [ShadMenubarContent], matching shadcn/ui
/// `MenubarSeparator`.
class ShadMenubarSeparator extends StatelessWidget {
  const ShadMenubarSeparator({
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

/// Keyboard shortcut hint rendered at the trailing edge of a menubar item,
/// matching shadcn/ui `MenubarShortcut`.
class ShadMenubarShortcut extends StatelessWidget {
  const ShadMenubarShortcut({super.key, this.text, this.child, this.style})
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

/// Nested submenu container inside [ShadMenubarContent], matching shadcn/ui
/// `MenubarSub`.
class ShadMenubarSub extends StatefulWidget {
  const ShadMenubarSub({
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
  State<ShadMenubarSub> createState() => _ShadMenubarSubState();
}

class _ShadMenubarSubState extends State<ShadMenubarSub> {
  late bool _uncontrolledOpen;
  final Object _submenuId = Object();
  final FocusNode _triggerFocusNode = FocusNode();
  bool _triggerHovered = false;
  bool _contentHovered = false;
  Timer? _closeTimer;
  _MenubarListScope? _parentListScope;

  bool get _isOpen => widget.open ?? _uncontrolledOpen;

  @override
  void initState() {
    super.initState();
    _uncontrolledOpen = widget.defaultOpen;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _parentListScope = _MenubarListScope.maybeOf(context);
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
        if (item is ShadMenubarSubTrigger) return item;
      }
      if (widget.children!.isNotEmpty) return widget.children!.first;
    }
    return const SizedBox.shrink();
  }

  Widget? _resolveContent() {
    if (widget.content != null) return widget.content;
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadMenubarSubContent) return item;
      }
      if (widget.children!.length > 1) {
        return widget.children![1];
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final menubarScope = ShadMenubarScope.maybeOf(context);
    final menuScope = _MenubarMenuScope.maybeOf(context);
    final triggerWidget = _resolveTrigger();
    final contentWidget = _resolveContent();
    final contentConfig = contentWidget is ShadMenubarSubContent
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

    return _MenubarSubScope(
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
        groupId: menubarScope?.groupId,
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
            child: _MenubarListHost(
              menuId: menuScope?.menuId ?? _submenuId,
              onCloseSubmenu: _closeAndReturnFocus,
              child: contentWidget ?? const SizedBox.shrink(),
            ),
          );

          if (menubarScope != null) {
            overlay = ShadMenubarScope(
              activeMenuId: menubarScope.activeMenuId,
              groupId: menubarScope.groupId,
              openMenu: menubarScope.openMenu,
              toggleMenu: menubarScope.toggleMenu,
              closeAll: menubarScope.closeAll,
              onTriggerHover: menubarScope.onTriggerHover,
              switchMenuByDelta: menubarScope.switchMenuByDelta,
              child: TapRegion(
                groupId: menubarScope.groupId,
                child: menuScope != null
                    ? _MenubarMenuScope(
                        menuId: menuScope.menuId,
                        isOpen: menuScope.isOpen,
                        triggerFocusNode: menuScope.triggerFocusNode,
                        child: overlay,
                      )
                    : overlay,
              ),
            );
          }

          return overlay;
        },
        child: triggerWidget,
      ),
    );
  }
}

/// Trigger row that opens a [ShadMenubarSub] on hover, tap, or arrow key,
/// matching shadcn/ui `MenubarSubTrigger`.
class ShadMenubarSubTrigger extends StatefulWidget {
  const ShadMenubarSubTrigger({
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
  State<ShadMenubarSubTrigger> createState() => _ShadMenubarSubTriggerState();
}

class _ShadMenubarSubTriggerState extends State<ShadMenubarSubTrigger> {
  FocusNode? _fallbackFocusNode;
  _MenubarListScope? _listScope;
  _MenubarSubScope? _subScope;
  late _MenubarFocusEntry _entry;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? _subScope?.triggerFocusNode ?? _fallbackFocusNode!;

  @override
  void initState() {
    super.initState();
    _fallbackFocusNode = FocusNode();
    _entry = _MenubarFocusEntry(
      focusNode: _fallbackFocusNode!,
      isDisabled: widget.disabled,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _subScope = _MenubarSubScope.maybeOf(context);
    final nextScope = _MenubarListScope.maybeOf(context);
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
  void didUpdateWidget(ShadMenubarSubTrigger oldWidget) {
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
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final subScope = _MenubarSubScope.maybeOf(context);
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

/// Floating submenu surface rendered by [ShadMenubarSub], matching shadcn/ui
/// `MenubarSubContent`.
class ShadMenubarSubContent extends StatelessWidget {
  const ShadMenubarSubContent({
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
    return _buildMenubarSurface(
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
