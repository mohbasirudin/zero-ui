import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_portal.dart';

/// Resolved visual tokens for a [ShadNavigationMenuTrigger] or top-level
/// [ShadNavigationMenuLink], equivalent to shadcn/ui's
/// `navigationMenuTriggerStyle()`.
@immutable
class ShadNavigationMenuTriggerStyle {
  const ShadNavigationMenuTriggerStyle({
    required this.decoration,
    required this.textStyle,
    required this.foregroundColor,
    required this.padding,
    required this.height,
    required this.borderRadius,
    this.gap = 6.0,
  });

  final BoxDecoration decoration;
  final TextStyle textStyle;
  final Color foregroundColor;
  final EdgeInsetsGeometry padding;
  final double height;
  final BorderRadiusGeometry borderRadius;
  final double gap;
}

/// Computes the visual style for a [ShadNavigationMenuTrigger] or top-level
/// [ShadNavigationMenuLink], matching shadcn/ui `navigationMenuTriggerStyle()`.
ShadNavigationMenuTriggerStyle shadNavigationMenuTriggerStyle(
  ShadThemeData theme, {
  bool hovered = false,
  bool focused = false,
  bool open = false,
  bool active = false,
  bool disabled = false,
  Color? backgroundColor,
  Color? foregroundColor,
  BorderRadiusGeometry? borderRadius,
  EdgeInsetsGeometry? padding,
  double height = 36.0,
}) {
  final c = theme.colors;
  final interactive = !disabled;
  final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;

  final Color bg;
  if (backgroundColor != null) {
    bg = backgroundColor;
  } else if (interactive && (open || hovered)) {
    bg = c.accent;
  } else if (interactive && active) {
    bg = c.accent.withValues(alpha: 0.5);
  } else {
    bg = c.background;
  }

  final fg = foregroundColor ??
      (interactive && (open || hovered || active)
          ? c.accentForeground
          : c.foreground);

  final shadows = shadFocusRingShadows(
    theme,
    focused: interactive && focused,
  );

  return ShadNavigationMenuTriggerStyle(
    decoration: BoxDecoration(
      color: bg,
      borderRadius: effectiveRadius,
      boxShadow: shadows,
    ),
    textStyle: theme.typography.resolve(
      const TextStyle(
        fontSize: 14.0,
        fontWeight: FontWeight.w500,
        height: 1.2,
      ),
      color: fg,
    ),
    foregroundColor: fg,
    padding: padding ??
        const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    height: height,
    borderRadius: effectiveRadius,
  );
}

class _ShadNavigationMenuScope extends InheritedWidget {
  const _ShadNavigationMenuScope({
    required this.activeValue,
    required this.viewport,
    required this.align,
    required this.openOnHover,
    required this.tapRegionGroupId,
    required this.onSelectValue,
    required this.onToggleValue,
    required this.onHoverTriggerEnter,
    required this.onHoverExit,
    required this.onHoverContentEnter,
    required this.onClose,
    required this.registerTriggerFocusNode,
    required this.unregisterTriggerFocusNode,
    required this.onMoveTriggerFocus,
    required super.child,
  });

  final String? activeValue;
  final bool viewport;
  final ShadAlign align;
  final bool openOnHover;
  final Object tapRegionGroupId;
  final ValueChanged<String?> onSelectValue;
  final ValueChanged<String> onToggleValue;
  final ValueChanged<String> onHoverTriggerEnter;
  final VoidCallback onHoverExit;
  final VoidCallback onHoverContentEnter;
  final VoidCallback onClose;
  final void Function(String value, FocusNode node) registerTriggerFocusNode;
  final void Function(String value, FocusNode node) unregisterTriggerFocusNode;
  final void Function(String currentValue, int delta) onMoveTriggerFocus;

  static _ShadNavigationMenuScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadNavigationMenuScope>();
  }

  @override
  bool updateShouldNotify(_ShadNavigationMenuScope oldWidget) {
    return activeValue != oldWidget.activeValue ||
        viewport != oldWidget.viewport ||
        align != oldWidget.align ||
        openOnHover != oldWidget.openOnHover;
  }
}

class _ShadNavigationMenuItemScope extends InheritedWidget {
  const _ShadNavigationMenuItemScope({
    required this.value,
    required this.isOpen,
    required this.inContent,
    required super.child,
  });

  final String value;
  final bool isOpen;
  final bool inContent;

  static _ShadNavigationMenuItemScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadNavigationMenuItemScope>();
  }

  @override
  bool updateShouldNotify(_ShadNavigationMenuItemScope oldWidget) {
    return value != oldWidget.value ||
        isOpen != oldWidget.isOpen ||
        inContent != oldWidget.inContent;
  }
}

class _ShadNavigationMenuAutoIndex extends InheritedWidget {
  const _ShadNavigationMenuAutoIndex({
    required this.index,
    required super.child,
  });

  final int index;

  static int? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadNavigationMenuAutoIndex>()
        ?.index;
  }

  @override
  bool updateShouldNotify(_ShadNavigationMenuAutoIndex oldWidget) =>
      index != oldWidget.index;
}

void _extractNavigationContents(
  Widget? widget,
  Map<String, ShadNavigationMenuContent> out,
  List<int> counter,
) {
  if (widget == null) return;
  if (widget is ShadNavigationMenuItem) {
    final index = counter[0]++;
    final itemValue = widget.value ?? 'nav_item_$index';
    final content = widget.resolvedContent;
    if (content != null) {
      out[itemValue] = content;
    }
    return;
  }
  if (widget is ShadNavigationMenuList) {
    for (final child in widget.children) {
      _extractNavigationContents(child, out, counter);
    }
    return;
  }
  if (widget is SingleChildRenderObjectWidget) {
    _extractNavigationContents(widget.child, out, counter);
  } else if (widget is MultiChildRenderObjectWidget) {
    for (final child in widget.children) {
      _extractNavigationContents(child, out, counter);
    }
  } else if (widget is ProxyWidget) {
    _extractNavigationContents(widget.child, out, counter);
  }
}

/// A collection of links and dropdown panels for navigating websites, matching
/// the shadcn/ui `NavigationMenu` component.
///
/// Supports controlled ([value] + [onValueChange]) and uncontrolled
/// ([defaultValue]) open panel state, shared [viewport] popover vs per-item
/// anchored [ShadPortal] popovers, tap and hover opening, Escape / outside-tap
/// dismissal, horizontal arrow-key trigger focus traversal, and full RTL
/// mirroring.
class ShadNavigationMenu extends StatefulWidget {
  const ShadNavigationMenu({
    super.key,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.viewport = true,
    this.align = ShadAlign.start,
    this.sideOffset = 6.0,
    this.openOnHover = true,
    this.hoverDelay = const Duration(milliseconds: 100),
    this.closeDelay = const Duration(milliseconds: 150),
    this.textDirection,
    this.semanticLabel,
    this.child,
    this.children,
  }) : assert(
          child != null || children != null,
          'Either child or children must be provided.',
        );

  /// Controlled active item value (`null` when closed).
  final String? value;

  /// Initial active item value in uncontrolled mode.
  final String? defaultValue;

  /// Called when the active item changes or the menu closes (`null`).
  final ValueChanged<String?>? onValueChange;

  /// When `true` (default), renders active [ShadNavigationMenuContent] inside a
  /// single shared viewport popover anchored to the menu bar. When `false`,
  /// each item opens its own [ShadPortal] anchored to its trigger.
  final bool viewport;

  /// Horizontal alignment of the dropdown panel relative to the menu/trigger.
  final ShadAlign align;

  /// Vertical gap between the menu bar and the opened popover panel.
  final double sideOffset;

  /// Whether hovering a [ShadNavigationMenuTrigger] opens its panel.
  final bool openOnHover;

  /// Delay before hover opens the first panel (switching between open panels is
  /// immediate).
  final Duration hoverDelay;

  /// Grace delay before pointer exit closes the open panel, allowing pointer
  /// travel from trigger to panel content.
  final Duration closeDelay;

  /// Optional text direction override (`ltr` / `rtl`).
  final TextDirection? textDirection;

  /// Accessible label for the navigation landmark.
  final String? semanticLabel;

  /// Primary child (typically [ShadNavigationMenuList]).
  final Widget? child;

  /// Optional list of children (rendered in a [Row]).
  final List<Widget>? children;

  @override
  State<ShadNavigationMenu> createState() => _ShadNavigationMenuState();
}

class _ShadNavigationMenuState extends State<ShadNavigationMenu> {
  final Object _tapRegionGroupId = Object();
  final List<MapEntry<String, FocusNode>> _triggerNodes = [];
  String? _uncontrolledValue;
  Timer? _openTimer;
  Timer? _closeTimer;

  String? get _activeValue => widget.value ?? _uncontrolledValue;

  @override
  void initState() {
    super.initState();
    _uncontrolledValue = widget.defaultValue;
  }

  @override
  void dispose() {
    _openTimer?.cancel();
    _closeTimer?.cancel();
    super.dispose();
  }

  void _cancelTimers() {
    _openTimer?.cancel();
    _openTimer = null;
    _closeTimer?.cancel();
    _closeTimer = null;
  }

  void _setValue(String? next) {
    if (_activeValue == next) return;
    if (widget.value == null) {
      setState(() => _uncontrolledValue = next);
    }
    widget.onValueChange?.call(next);
  }

  void _handleToggleValue(String value) {
    _cancelTimers();
    _setValue(_activeValue == value ? null : value);
  }

  void _handleClose() {
    _cancelTimers();
    _setValue(null);
  }

  void _handleHoverTriggerEnter(String value) {
    if (!widget.openOnHover) return;
    _closeTimer?.cancel();
    _closeTimer = null;
    _openTimer?.cancel();

    // Instant switch if a panel is already open or hoverDelay is zero.
    if (_activeValue != null || widget.hoverDelay == Duration.zero) {
      _setValue(value);
      return;
    }

    _openTimer = Timer(widget.hoverDelay, () {
      if (mounted) {
        _setValue(value);
      }
    });
  }

  void _handleHoverContentEnter() {
    _closeTimer?.cancel();
    _closeTimer = null;
  }

  void _handleHoverExit() {
    if (!widget.openOnHover) return;
    _openTimer?.cancel();
    _openTimer = null;
    _closeTimer?.cancel();
    if (widget.closeDelay == Duration.zero) {
      _setValue(null);
      return;
    }
    _closeTimer = Timer(widget.closeDelay, () {
      if (mounted) {
        _setValue(null);
      }
    });
  }

  void _registerTriggerFocusNode(String value, FocusNode node) {
    _triggerNodes.removeWhere((e) => e.key == value || identical(e.value, node));
    _triggerNodes.add(MapEntry(value, node));
  }

  void _unregisterTriggerFocusNode(String value, FocusNode node) {
    _triggerNodes.removeWhere((e) => e.key == value && identical(e.value, node));
  }

  void _handleMoveTriggerFocus(String currentValue, int delta) {
    if (_triggerNodes.isEmpty) return;
    final idx = _triggerNodes.indexWhere((e) => e.key == currentValue);
    if (idx < 0) return;
    final nextIdx = (idx + delta) % _triggerNodes.length;
    final wrapped = nextIdx < 0 ? nextIdx + _triggerNodes.length : nextIdx;
    _triggerNodes[wrapped].value.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final activeVal = _activeValue;
    final contentMap = <String, ShadNavigationMenuContent>{};
    final counter = <int>[0];
    if (widget.child != null) {
      _extractNavigationContents(widget.child, contentMap, counter);
    }
    if (widget.children != null) {
      for (final c in widget.children!) {
        _extractNavigationContents(c, contentMap, counter);
      }
    }

    final activeContent =
        (widget.viewport && activeVal != null) ? contentMap[activeVal] : null;

    Widget body = widget.child ??
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: widget.children!,
          ),
        );

    final scope = _ShadNavigationMenuScope(
      activeValue: activeVal,
      viewport: widget.viewport,
      align: widget.align,
      openOnHover: widget.openOnHover,
      tapRegionGroupId: _tapRegionGroupId,
      onSelectValue: (v) {
        _cancelTimers();
        _setValue(v);
      },
      onToggleValue: _handleToggleValue,
      onHoverTriggerEnter: _handleHoverTriggerEnter,
      onHoverExit: _handleHoverExit,
      onHoverContentEnter: _handleHoverContentEnter,
      onClose: _handleClose,
      registerTriggerFocusNode: _registerTriggerFocusNode,
      unregisterTriggerFocusNode: _unregisterTriggerFocusNode,
      onMoveTriggerFocus: _handleMoveTriggerFocus,
      child: widget.viewport
          ? ShadPortal(
              open: activeContent != null,
              side: ShadSide.bottom,
              align: widget.align,
              sideOffset: widget.sideOffset,
              groupId: _tapRegionGroupId,
              onDismiss: _handleClose,
              overlayBuilder: (overlayContext) {
                return MouseRegion(
                  onEnter: (_) => _handleHoverContentEnter(),
                  onExit: (_) => _handleHoverExit(),
                  child: _ShadNavigationMenuScope(
                    activeValue: activeVal,
                    viewport: widget.viewport,
                    align: widget.align,
                    openOnHover: widget.openOnHover,
                    tapRegionGroupId: _tapRegionGroupId,
                    onSelectValue: (v) {
                      _cancelTimers();
                      _setValue(v);
                    },
                    onToggleValue: _handleToggleValue,
                    onHoverTriggerEnter: _handleHoverTriggerEnter,
                    onHoverExit: _handleHoverExit,
                    onHoverContentEnter: _handleHoverContentEnter,
                    onClose: _handleClose,
                    registerTriggerFocusNode: _registerTriggerFocusNode,
                    unregisterTriggerFocusNode: _unregisterTriggerFocusNode,
                    onMoveTriggerFocus: _handleMoveTriggerFocus,
                    child: _ShadNavigationMenuItemScope(
                      value: activeVal ?? '',
                      isOpen: true,
                      inContent: true,
                      child: activeContent!._buildSurface(overlayContext),
                    ),
                  ),
                );
              },
              child: body,
            )
          : body,
    );

    Widget result = Semantics(
      container: true,
      label: widget.semanticLabel ?? 'Main navigation',
      child: scope,
    );

    if (widget.textDirection != null) {
      result = Directionality(
        textDirection: widget.textDirection!,
        child: result,
      );
    }

    return result;
  }
}

/// Horizontal list of [ShadNavigationMenuItem]s, matching shadcn/ui
/// `NavigationMenuList`.
class ShadNavigationMenuList extends StatelessWidget {
  const ShadNavigationMenuList({
    super.key,
    required this.children,
    this.gap = 4.0,
    this.mainAxisAlignment = MainAxisAlignment.center,
  });

  final List<Widget> children;
  final double gap;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final spaced = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) spaced.add(SizedBox(width: gap));
      spaced.add(
        _ShadNavigationMenuAutoIndex(
          index: i,
          child: children[i],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: spaced,
      ),
    );
  }
}

/// Single top-level item inside a [ShadNavigationMenuList], pairing a
/// [ShadNavigationMenuTrigger] with a [ShadNavigationMenuContent] or hosting a
/// standalone [ShadNavigationMenuLink].
class ShadNavigationMenuItem extends StatelessWidget {
  const ShadNavigationMenuItem({
    super.key,
    this.value,
    this.trigger,
    this.content,
    this.child,
    this.children,
  }) : assert(
          child != null || children != null || trigger != null,
          'Either child, children, or trigger must be provided.',
        );

  /// Unique identifier for this menu item. Auto-assigned by index when omitted.
  final String? value;

  /// Explicit trigger slot (alternative to passing inside [children]).
  final Widget? trigger;

  /// Explicit dropdown content slot (alternative to passing inside [children]).
  final ShadNavigationMenuContent? content;

  /// Single child (e.g., standalone [ShadNavigationMenuLink]).
  final Widget? child;

  /// Composable children (`[ShadNavigationMenuTrigger(...), ShadNavigationMenuContent(...)]`).
  final List<Widget>? children;

  /// Resolves any [ShadNavigationMenuContent] declared on this item.
  ShadNavigationMenuContent? get resolvedContent {
    if (content != null) return content;
    if (children != null) {
      for (final c in children!) {
        if (c is ShadNavigationMenuContent) return c;
      }
    }
    return null;
  }

  Widget _resolveInlineChild() {
    if (trigger != null) return trigger!;
    if (child != null) return child!;
    final nonContent = <Widget>[
      for (final c in children ?? const <Widget>[])
        if (c is! ShadNavigationMenuContent) c,
    ];
    if (nonContent.isEmpty) return const SizedBox.shrink();
    if (nonContent.length == 1) return nonContent.first;
    return Row(mainAxisSize: MainAxisSize.min, children: nonContent);
  }

  @override
  Widget build(BuildContext context) {
    final menuScope = _ShadNavigationMenuScope.maybeOf(context);
    final autoIndex = _ShadNavigationMenuAutoIndex.maybeOf(context) ?? 0;
    final effectiveValue = value ?? 'nav_item_$autoIndex';
    final isOpen = menuScope?.activeValue == effectiveValue;
    final inlineWidget = _resolveInlineChild();
    final dropdownContent = resolvedContent;

    Widget result = _ShadNavigationMenuItemScope(
      value: effectiveValue,
      isOpen: isOpen,
      inContent: false,
      child: inlineWidget,
    );

    if (menuScope != null && !menuScope.viewport && dropdownContent != null) {
      result = ShadPortal(
        open: isOpen,
        side: ShadSide.bottom,
        align: menuScope.align,
        sideOffset: 6.0,
        groupId: menuScope.tapRegionGroupId,
        onDismiss: menuScope.onClose,
        overlayBuilder: (overlayContext) {
          return MouseRegion(
            onEnter: (_) => menuScope.onHoverContentEnter(),
            onExit: (_) => menuScope.onHoverExit(),
            child: _ShadNavigationMenuScope(
              activeValue: menuScope.activeValue,
              viewport: menuScope.viewport,
              align: menuScope.align,
              openOnHover: menuScope.openOnHover,
              tapRegionGroupId: menuScope.tapRegionGroupId,
              onSelectValue: menuScope.onSelectValue,
              onToggleValue: menuScope.onToggleValue,
              onHoverTriggerEnter: menuScope.onHoverTriggerEnter,
              onHoverExit: menuScope.onHoverExit,
              onHoverContentEnter: menuScope.onHoverContentEnter,
              onClose: menuScope.onClose,
              registerTriggerFocusNode: menuScope.registerTriggerFocusNode,
              unregisterTriggerFocusNode: menuScope.unregisterTriggerFocusNode,
              onMoveTriggerFocus: menuScope.onMoveTriggerFocus,
              child: _ShadNavigationMenuItemScope(
                value: effectiveValue,
                isOpen: true,
                inContent: true,
                child: dropdownContent._buildSurface(overlayContext),
              ),
            ),
          );
        },
        child: result,
      );
    }

    return result;
  }
}

/// Interactive button with rotating chevron that opens the associated
/// [ShadNavigationMenuContent] on tap, hover, or keyboard activation.
class ShadNavigationMenuTrigger extends StatefulWidget {
  const ShadNavigationMenuTrigger({
    super.key,
    required this.child,
    this.showChevron = true,
    this.disabled = false,
    this.focusNode,
    this.style,
    this.padding,
    this.semanticLabel,
  });

  final Widget child;
  final bool showChevron;
  final bool disabled;
  final FocusNode? focusNode;
  final ShadNavigationMenuTriggerStyle? style;
  final EdgeInsetsGeometry? padding;
  final String? semanticLabel;

  @override
  State<ShadNavigationMenuTrigger> createState() =>
      _ShadNavigationMenuTriggerState();
}

class _ShadNavigationMenuTriggerState extends State<ShadNavigationMenuTrigger> {
  FocusNode? _internalFocusNode;
  _ShadNavigationMenuScope? _registeredMenu;
  String? _registeredValue;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncFocusRegistration();
  }

  @override
  void didUpdateWidget(ShadNavigationMenuTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      _unregisterFocus();
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
      _syncFocusRegistration();
    }
  }

  void _syncFocusRegistration() {
    final menu = _ShadNavigationMenuScope.maybeOf(context);
    final item = _ShadNavigationMenuItemScope.maybeOf(context);
    if (menu != _registeredMenu || item?.value != _registeredValue) {
      _unregisterFocus();
      _registeredMenu = menu;
      _registeredValue = item?.value;
      if (menu != null && item != null) {
        menu.registerTriggerFocusNode(item.value, _effectiveFocusNode);
      }
    }
  }

  void _unregisterFocus() {
    if (_registeredMenu != null && _registeredValue != null) {
      _registeredMenu!
          .unregisterTriggerFocusNode(_registeredValue!, _effectiveFocusNode);
    }
    _registeredMenu = null;
    _registeredValue = null;
  }

  @override
  void dispose() {
    _unregisterFocus();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final menu = _ShadNavigationMenuScope.maybeOf(context);
    final item = _ShadNavigationMenuItemScope.maybeOf(context);
    final isOpen = item?.isOpen ?? false;
    final itemValue = item?.value ?? '';
    final isRtl =
        (Directionality.maybeOf(context) ?? TextDirection.ltr) ==
            TextDirection.rtl;

    return Focus(
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (widget.disabled || event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }
        final key = event.logicalKey;
        if (key == LogicalKeyboardKey.arrowDown) {
          menu?.onSelectValue(itemValue);
          return KeyEventResult.handled;
        }
        if (key == LogicalKeyboardKey.arrowRight) {
          menu?.onMoveTriggerFocus(itemValue, isRtl ? -1 : 1);
          return KeyEventResult.handled;
        }
        if (key == LogicalKeyboardKey.arrowLeft) {
          menu?.onMoveTriggerFocus(itemValue, isRtl ? 1 : -1);
          return KeyEventResult.handled;
        }
        if (key == LogicalKeyboardKey.escape && isOpen) {
          menu?.onClose();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: ShadInteractive(
        enabled: !widget.disabled,
        focusNode: _effectiveFocusNode,
        semanticButton: true,
        semanticSelected: isOpen,
        semanticLabel: widget.semanticLabel,
        onTap: () {
          if (!widget.disabled) {
            menu?.onToggleValue(itemValue);
          }
        },
        onHoverChange: (hovered) {
          if (widget.disabled) return;
          if (hovered) {
            menu?.onHoverTriggerEnter(itemValue);
          } else {
            menu?.onHoverExit();
          }
        },
        builder: (context, state) {
          final resolved = widget.style ??
              shadNavigationMenuTriggerStyle(
                theme,
                hovered: state.hovered,
                focused: state.focused,
                open: isOpen,
                disabled: state.disabled,
                padding: widget.padding,
              );

          Widget box = AnimatedContainer(
            duration: theme.animationDuration,
            height: resolved.height,
            padding: resolved.padding,
            decoration: resolved.decoration,
            alignment: Alignment.center,
            child: DefaultTextStyle.merge(
              style: resolved.textStyle,
              child: IconTheme(
                data: IconThemeData(
                  size: 14.0,
                  color: resolved.foregroundColor,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    widget.child,
                    if (widget.showChevron) ...[
                      SizedBox(width: resolved.gap),
                      AnimatedRotation(
                        turns: isOpen ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: ShadIcon(
                          ShadIconData.chevronDown,
                          size: 12.0,
                          color: resolved.foregroundColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );

          if (widget.disabled) {
            box = Opacity(opacity: 0.5, child: box);
          }

          return box;
        },
      ),
    );
  }
}

/// Popover content panel displayed when its parent [ShadNavigationMenuItem] is
/// open, matching shadcn/ui `NavigationMenuContent`.
class ShadNavigationMenuContent extends StatelessWidget {
  const ShadNavigationMenuContent({
    super.key,
    this.child,
    this.children,
    this.padding = const EdgeInsets.all(8.0),
    this.width,
    this.maxWidth = 600.0,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.shadows,
    this.textDirection,
  }) : assert(
          child != null || children != null,
          'Either child or children must be provided.',
        );

  final Widget? child;
  final List<Widget>? children;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double maxWidth;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? shadows;
  final TextDirection? textDirection;

  Widget _buildSurface(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final effectiveRadius = borderRadius ?? theme.radii.borderRadiusMd;

    Widget inner = child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children!,
        );

    Widget surface = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: width ?? 0.0,
        maxWidth: width ?? maxWidth,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor ?? colors.popover,
          borderRadius: effectiveRadius,
          border: Border.all(
            color: borderColor ?? colors.border,
            width: 1.0,
          ),
          boxShadow: shadows ?? theme.shadows.md,
        ),
        child: ClipRRect(
          borderRadius: effectiveRadius,
          child: Padding(
            padding: padding,
            child: DefaultTextStyle.merge(
              style: theme.typography.resolve(
                theme.typography.body,
                color: colors.popoverForeground,
              ),
              child: inner,
            ),
          ),
        ),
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

  @override
  Widget build(BuildContext context) {
    // When rendered directly outside ShadNavigationMenuItem (e.g. standalone),
    // render the surface; inside ShadNavigationMenuItem it is rendered via
    // ShadPortal only when active.
    final itemScope = _ShadNavigationMenuItemScope.maybeOf(context);
    if (itemScope != null && !itemScope.inContent) {
      return const SizedBox.shrink();
    }
    return _buildSurface(context);
  }
}

/// Clickable navigation link used either inside [ShadNavigationMenuContent] or
/// directly inside [ShadNavigationMenuItem] (optionally styled with
/// [shadNavigationMenuTriggerStyle]).
class ShadNavigationMenuLink extends StatelessWidget {
  const ShadNavigationMenuLink({
    super.key,
    required this.child,
    this.active = false,
    this.onTap,
    this.closeOnTap = true,
    this.disabled = false,
    this.style,
    this.padding,
    this.borderRadius,
    this.focusNode,
    this.semanticLabel,
  });

  /// Label or content of the navigation link.
  final Widget child;

  /// Highlights the link as representing the current page/route when `true`.
  final bool active;

  /// Callback invoked when the link is tapped or activated via keyboard.
  final VoidCallback? onTap;

  /// Automatically closes the enclosing [ShadNavigationMenu] panel on tap.
  final bool closeOnTap;

  /// Disables interaction when `true`.
  final bool disabled;

  /// Optional trigger style (for example from [shadNavigationMenuTriggerStyle])
  /// for top-level standalone links.
  final ShadNavigationMenuTriggerStyle? style;

  /// Inner padding override.
  final EdgeInsetsGeometry? padding;

  /// Corner radius override.
  final BorderRadiusGeometry? borderRadius;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Accessible semantic label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final menu = _ShadNavigationMenuScope.maybeOf(context);
    final itemScope = _ShadNavigationMenuItemScope.maybeOf(context);
    final inContent = itemScope?.inContent ?? false;

    return ShadInteractive(
      enabled: !disabled,
      focusNode: focusNode,
      semanticButton: true,
      semanticSelected: active,
      semanticLabel: semanticLabel,
      onTap: () {
        if (disabled) return;
        onTap?.call();
        if (closeOnTap && inContent) {
          menu?.onClose();
        }
      },
      builder: (context, state) {
        if (style != null) {
          final hoverBg = state.hovered
              ? colors.accent
              : (active
                  ? colors.accent.withValues(alpha: 0.5)
                  : style!.decoration.color);
          final hoverFg = (state.hovered || active)
              ? colors.accentForeground
              : style!.foregroundColor;
          Widget box = AnimatedContainer(
            duration: theme.animationDuration,
            height: style!.height,
            padding: padding ?? style!.padding,
            decoration: style!.decoration.copyWith(
              color: hoverBg,
              borderRadius: borderRadius ?? style!.borderRadius,
              boxShadow: shadFocusRingShadows(
                theme,
                focused: state.focused,
              ),
            ),
            alignment: Alignment.center,
            child: DefaultTextStyle.merge(
              style: style!.textStyle.copyWith(color: hoverFg),
              child: IconTheme(
                data: IconThemeData(size: 16.0, color: hoverFg),
                child: child,
              ),
            ),
          );
          if (disabled) box = Opacity(opacity: 0.5, child: box);
          return box;
        }

        final effectiveRadius = borderRadius ?? theme.radii.borderRadiusSm;
        final effectivePadding = padding ??
            (inContent
                ? const EdgeInsets.all(8.0)
                : const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0));

        final Color bg;
        if (!disabled && (state.hovered || state.focused)) {
          bg = colors.accent;
        } else if (active) {
          bg = colors.accent.withValues(alpha: 0.5);
        } else {
          bg = const Color(0x00000000);
        }

        final fg = (!disabled && (state.hovered || state.focused || active))
            ? colors.accentForeground
            : colors.foreground;

        Widget box = AnimatedContainer(
          duration: theme.animationDuration,
          padding: effectivePadding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: effectiveRadius,
            boxShadow: shadFocusRingShadows(
              theme,
              focused: state.focused && !disabled,
            ),
          ),
          child: DefaultTextStyle.merge(
            style: theme.typography.resolve(
              theme.typography.body,
              color: fg,
            ),
            child: IconTheme(
              data: IconThemeData(size: 16.0, color: colors.mutedForeground),
              child: child,
            ),
          ),
        );

        if (disabled) {
          box = Opacity(opacity: 0.5, child: box);
        }
        return box;
      },
    );
  }
}

/// Optional visual indicator shown when any [ShadNavigationMenu] panel is open,
/// matching shadcn/ui `NavigationMenuIndicator`.
class ShadNavigationMenuIndicator extends StatelessWidget {
  const ShadNavigationMenuIndicator({
    super.key,
    this.size = 8.0,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final menu = _ShadNavigationMenuScope.maybeOf(context);
    if (menu?.activeValue == null) {
      return const SizedBox.shrink();
    }
    final theme = ShadTheme.of(context);
    return Transform.rotate(
      angle: 0.7853981633974483, // 45 degrees
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color ?? theme.colors.border,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(2.0)),
        ),
      ),
    );
  }
}
