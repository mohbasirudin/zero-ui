import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../../shadcn/utils/shad_portal.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import 'avatars.dart';
import 'checkbox.dart';
import 'radio_buttons.dart';
import 'select.dart';
import 'toggle.dart';

/// How selectable menu items show their state.
enum UuiMenuSelectionIndicator { checkmark, checkbox, radio, toggle, none }

/// An entry of a [UuiMenu]: [UuiMenuItem], [UuiMenuSeparator], or
/// [UuiMenuHeader].
sealed class UuiMenuEntry {
  const UuiMenuEntry();
}

/// A thin divider between menu sections.
class UuiMenuSeparator extends UuiMenuEntry {
  const UuiMenuSeparator();
}

/// A small brand-colored section heading.
class UuiMenuHeader extends UuiMenuEntry {
  const UuiMenuHeader(this.text);

  final String text;
}

/// An actionable menu item, optionally with a [submenu].
class UuiMenuItem extends UuiMenuEntry {
  const UuiMenuItem({
    required this.label,
    this.onSelected,
    this.icon,
    this.avatar,
    this.addon,
    this.isDisabled = false,
    this.isSelected,
    this.submenu,
    this.submenuWidth = 200,
  });

  final String label;
  final VoidCallback? onSelected;

  /// Leading icon (16px).
  final Widget? icon;
  final ImageProvider? avatar;

  /// Trailing text such as a keyboard shortcut (`⌘K`).
  final String? addon;
  final bool isDisabled;

  /// Selection state for selectable menus; `null` for plain actions.
  final bool? isSelected;

  /// Nested entries shown to the right on hover or arrow-right.
  final List<UuiMenuEntry>? submenu;
  final double submenuWidth;
}

/// The menu panel of a dropdown or context menu (`Dropdown.Popover` +
/// `Dropdown.Menu`).
class UuiMenu extends StatefulWidget {
  const UuiMenu({
    super.key,
    required this.entries,
    this.width = 248,
    this.indicator = UuiMenuSelectionIndicator.checkmark,
    this.onClose,
    this.autofocus = true,
  });

  final List<UuiMenuEntry> entries;
  final double width;
  final UuiMenuSelectionIndicator indicator;

  /// Called after an item is selected, to close the menu.
  final VoidCallback? onClose;
  final bool autofocus;

  @override
  State<UuiMenu> createState() => _UuiMenuState();
}

class _UuiMenuState extends State<UuiMenu> {
  int? _openSubmenu;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final t = UuiTheme.of(context).typography;
    var firstFocusable = true;
    final children = <Widget>[];
    for (var i = 0; i < widget.entries.length; i++) {
      final e = widget.entries[i];
      switch (e) {
        case UuiMenuSeparator():
          children.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SizedBox(
                height: 1,
                child: ColoredBox(color: c.borderSecondary),
              ),
            ),
          );
        case UuiMenuHeader(:final text):
          children.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
              child: Text(
                text,
                style: t.xs.semibold.withColor(c.textBrandSecondary),
              ),
            ),
          );
        case UuiMenuItem():
          final autofocus = widget.autofocus && firstFocusable && !e.isDisabled;
          if (!e.isDisabled) firstFocusable = false;
          children.add(
            _MenuItemTile(
              item: e,
              indicator: widget.indicator,
              autofocus: autofocus,
              submenuOpen: _openSubmenu == i,
              onSubmenu: (open) =>
                  setState(() => _openSubmenu = open ? i : null),
              onClose: widget.onClose,
            ),
          );
      }
    }
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
      },
      child: Actions(
        actions: {
          NextFocusIntent: NextFocusAction(),
          PreviousFocusIntent: PreviousFocusAction(),
        },
        child: FocusTraversalGroup(
          child: UuiPopoverSurface(
            width: widget.width,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  const _MenuItemTile({
    required this.item,
    required this.indicator,
    required this.autofocus,
    required this.submenuOpen,
    required this.onSubmenu,
    required this.onClose,
  });

  final UuiMenuItem item;
  final UuiMenuSelectionIndicator indicator;
  final bool autofocus;
  final bool submenuOpen;
  final ValueChanged<bool> onSubmenu;
  final VoidCallback? onClose;

  bool get _hasSubmenu => item.submenu != null && item.submenu!.isNotEmpty;

  Widget? _indicator(bool selected, {required EdgeInsets padding}) {
    if (item.isSelected == null) return null;
    final Widget? w = switch (indicator) {
      UuiMenuSelectionIndicator.checkmark => Builder(
        builder: (context) => Visibility.maintain(
          visible: selected,
          child: UuiIcon(
            UuiIcons.check,
            size: 16,
            strokeWidth: 2.25,
            color: UuiTheme.of(context).colors.fgBrandPrimary,
          ),
        ),
      ),
      UuiMenuSelectionIndicator.checkbox => UuiCheckboxBase(
        isSelected: selected && !_hasSubmenu,
        isIndeterminate: selected && _hasSubmenu,
      ),
      UuiMenuSelectionIndicator.radio => UuiRadioButtonBase(
        isSelected: selected,
      ),
      UuiMenuSelectionIndicator.toggle => UuiToggleBase(
        slim: true,
        isSelected: selected,
      ),
      UuiMenuSelectionIndicator.none => null,
    };
    return w == null ? null : Padding(padding: padding, child: w);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final selected = item.isSelected ?? false;
    final hasLeading = item.icon != null || item.avatar != null;

    void activate() {
      if (_hasSubmenu) {
        onSubmenu(true);
        return;
      }
      item.onSelected?.call();
      if (item.isSelected == null) onClose?.call();
    }

    Widget tile = ShadInteractive(
      enabled: !item.isDisabled,
      autofocus: autofocus,
      onTap: activate,
      semanticButton: true,
      semanticSelected: item.isSelected,
      semanticLabel: item.label,
      onHoverChange: (h) {
        if (h && _hasSubmenu) onSubmenu(true);
      },
      cursor: item.isDisabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      builder: (context, state) {
        final active = state.hovered || state.focused || submenuOpen;
        final r = BorderRadius.circular(6);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          child: Opacity(
            opacity: item.isDisabled ? 0.5 : 1,
            child: Container(
              padding: EdgeInsets.fromLTRB(10, 8, _hasSubmenu ? 6 : 10, 8),
              decoration: BoxDecoration(
                color: active && !item.isDisabled ? c.bgPrimaryHover : null,
                borderRadius: r,
              ),
              foregroundDecoration: uuiFocusVisible(state.focused)
                  ? BoxDecoration(
                      borderRadius: r,
                      border: Border.all(color: c.focusRing, width: 2),
                    )
                  : null,
              child: Row(
                children: [
                  if (!hasLeading)
                    ?_indicator(
                      selected,
                      padding: const EdgeInsets.only(right: 8),
                    ),
                  if (item.avatar != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: SizedBox.square(
                        dimension: 20,
                        child: FittedBox(
                          child: UuiAvatar(
                            image: item.avatar,
                            size: UuiAvatarSize.xs,
                          ),
                        ),
                      ),
                    )
                  else if (item.icon != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: IconTheme.merge(
                        data: IconThemeData(size: 16, color: c.fgQuaternary),
                        child: item.icon!,
                      ),
                    ),
                  Expanded(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.sm.semibold.withColor(
                        active ? c.textSecondaryHover : c.textSecondary,
                      ),
                    ),
                  ),
                  if (item.addon != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, right: 4),
                      child: Text(
                        item.addon!,
                        style: theme.typography.xs.medium.withColor(
                          c.textQuaternary,
                        ),
                      ),
                    ),
                  if (hasLeading)
                    ?_indicator(
                      selected,
                      padding: const EdgeInsets.only(left: 4),
                    ),
                  if (_hasSubmenu)
                    UuiIcon(
                      UuiIcons.chevronRight,
                      size: 16,
                      strokeWidth: 2.25,
                      color: c.fgQuaternary,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (_hasSubmenu) {
      tile = Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.arrowRight) {
            onSubmenu(true);
            return KeyEventResult.handled;
          }
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.arrowLeft &&
              submenuOpen) {
            onSubmenu(false);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: ShadPortal(
          open: submenuOpen,
          side: ShadSide.right,
          align: ShadAlign.start,
          sideOffset: -6,
          alignOffset: -5,
          onDismiss: () => onSubmenu(false),
          dismissOnTapOutside: false,
          overlayBuilder: (context) => UuiTheme(
            data: theme,
            child: UuiMenu(
              entries: item.submenu!,
              width: item.submenuWidth,
              indicator: indicator,
              onClose: onClose,
            ),
          ),
          child: tile,
        ),
      );
    }
    return tile;
  }
}

/// Signature for building a dropdown trigger; call `toggle` to open or
/// close the menu.
typedef UuiDropdownTriggerBuilder = Widget Function(
  BuildContext context,
  VoidCallback toggle,
  bool open,
);

/// Untitled UI `Dropdown`: a trigger that opens a [UuiMenu].
///
/// ```dart
/// UuiDropdown(
///   entries: const [
///     UuiMenuItem(label: 'View profile', icon: UuiIcon(UuiIcons.user01), addon: '⌘K->P'),
///     UuiMenuSeparator(),
///     UuiMenuItem(label: 'Log out', icon: UuiIcon(UuiIcons.logOut01)),
///   ],
///   triggerBuilder: (context, toggle, open) => UuiDropdownDotsButton(onPressed: toggle),
/// )
/// ```
class UuiDropdown extends StatefulWidget {
  const UuiDropdown({
    super.key,
    required this.entries,
    required this.triggerBuilder,
    this.width = 248,
    this.indicator = UuiMenuSelectionIndicator.checkmark,
    this.side = ShadSide.bottom,
    this.align = ShadAlign.end,
    this.offset = 4,
    this.closeOnSelect = true,
  });

  final List<UuiMenuEntry> entries;
  final UuiDropdownTriggerBuilder triggerBuilder;
  final double width;
  final UuiMenuSelectionIndicator indicator;
  final ShadSide side;
  final ShadAlign align;
  final double offset;
  final bool closeOnSelect;

  @override
  State<UuiDropdown> createState() => _UuiDropdownState();
}

class _UuiDropdownState extends State<UuiDropdown> {
  bool _open = false;

  void _set(bool v) {
    if (_open != v) setState(() => _open = v);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    return ShadPortal(
      open: _open,
      side: widget.side,
      align: widget.align,
      sideOffset: widget.offset,
      onDismiss: () => _set(false),
      overlayBuilder: (context) => UuiTheme(
        data: theme,
        child: UuiMenu(
          entries: widget.entries,
          width: widget.width,
          indicator: widget.indicator,
          onClose: widget.closeOnSelect ? () => _set(false) : null,
        ),
      ),
      child: widget.triggerBuilder(context, () => _set(!_open), _open),
    );
  }
}

/// The vertical "more" (⋮) icon button commonly used as a dropdown trigger.
class UuiDropdownDotsButton extends StatelessWidget {
  const UuiDropdownDotsButton({
    super.key,
    this.onPressed,
    this.label = 'Open menu',
  });

  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      semanticButton: true,
      semanticLabel: label,
      builder: (context, state) => UuiFocusOutline(
        visible: uuiFocusVisible(state.focused) || state.pressed,
        borderRadius: BorderRadius.circular(6),
        color: c.focusRing,
        child: UuiIcon(
          UuiIcons.dotsVertical,
          size: 20,
          color: state.hovered || state.pressed
              ? c.fgQuaternaryHover
              : c.fgQuaternary,
        ),
      ),
    );
  }
}

/// Untitled UI context menu: opens a [UuiMenu] at the pointer on
/// right-click (or long-press on touch devices), or below the area when
/// activated from the keyboard (Shift+F10 / context-menu key).
class UuiContextMenu extends StatefulWidget {
  const UuiContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.width = 216,
    this.indicator = UuiMenuSelectionIndicator.checkmark,
    this.enabled = true,
  });

  final List<UuiMenuEntry> entries;
  final Widget child;
  final double width;
  final UuiMenuSelectionIndicator indicator;
  final bool enabled;

  @override
  State<UuiContextMenu> createState() => _UuiContextMenuState();
}

class _UuiContextMenuState extends State<UuiContextMenu> {
  final OverlayPortalController _controller = OverlayPortalController();
  final Object _group = Object();
  Offset? _position;

  void _openAt(Offset global) {
    setState(() => _position = global);
    _controller.show();
  }

  void _close() {
    if (!_controller.isShowing) return;
    _controller.hide();
    setState(() => _position = null);
  }

  void _openFromKeyboard() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    _openAt(box.localToGlobal(Offset(0, box.size.height)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    return OverlayPortal(
      controller: _controller,
      overlayChildBuilder: (context) {
        final pos = _position ?? Offset.zero;
        return Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: _PointLayout(pos, MediaQuery.paddingOf(context)),
            child: TapRegion(
              groupId: _group,
              onTapOutside: (_) => _close(),
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): _close,
                },
                child: UuiTheme(
                  data: theme,
                  child: UuiMenu(
                    entries: widget.entries,
                    width: widget.width,
                    indicator: widget.indicator,
                    onClose: _close,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: TapRegion(
        groupId: _group,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.f10, shift: true):
                _openFromKeyboard,
            const SingleActivator(LogicalKeyboardKey.contextMenu):
                _openFromKeyboard,
          },
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onSecondaryTapUp: widget.enabled
                ? (d) => _openAt(d.globalPosition)
                : null,
            onLongPressStart: widget.enabled
                ? (d) => _openAt(d.globalPosition)
                : null,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Positions the context menu at a point, keeping it inside the screen.
class _PointLayout extends SingleChildLayoutDelegate {
  _PointLayout(this.point, this.padding);

  final Offset point;
  final EdgeInsets padding;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest)
          .deflate(const EdgeInsets.all(8));

  @override
  Offset getPositionForChild(Size size, Size child) {
    var x = point.dx;
    var y = point.dy;
    if (x + child.width > size.width - 8 - padding.right) {
      x = math.max(8 + padding.left, point.dx - child.width);
    }
    if (y + child.height > size.height - 8 - padding.bottom) {
      y = math.max(8 + padding.top, point.dy - child.height);
    }
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_PointLayout old) =>
      old.point != point || old.padding != padding;
}
