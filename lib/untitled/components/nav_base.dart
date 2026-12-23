import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../../shadcn/utils/shad_portal.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_color_utils.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import 'avatars.dart';
import 'badges.dart';
import 'buttons.dart';
import 'radio_buttons.dart';
import 'tooltip.dart';

/// An entry of an Untitled UI navigation: a link, a collapsible group (when
/// [items] is non-empty) or a divider ([UuiNavItem.divider]).
@immutable
class UuiNavItem {
  const UuiNavItem({
    required this.id,
    required this.label,
    this.icon,
    this.badge,
    this.items = const [],
    this.isExternal = false,
    this.isDisabled = false,
  }) : isDivider = false;

  /// A horizontal rule between groups of items.
  const UuiNavItem.divider()
    : id = null,
      label = '',
      icon = null,
      badge = null,
      items = const [],
      isExternal = false,
      isDisabled = false,
      isDivider = true;

  /// Identifies the destination (often a route), compared with `activeId`.
  final Object? id;
  final String label;

  /// Leading icon, usually a `UuiIcon` (sized and colored by the item).
  final Widget? icon;

  /// A string / number (rendered as a gray pill badge) or any widget.
  final Object? badge;

  /// Child items; makes this item a collapsible group.
  final List<UuiNavItem> items;

  /// Shows an external-link icon after the label.
  final bool isExternal;
  final bool isDisabled;
  final bool isDivider;

  /// Whether this item or one of its children has [activeId].
  bool contains(Object? activeId) =>
      activeId != null &&
      (id == activeId || items.any((i) => i.contains(activeId)));
}

/// A labelled group of [UuiNavItem]s (sidebar with section subheadings).
@immutable
class UuiNavSection {
  const UuiNavSection({required this.label, required this.items});

  final String label;
  final List<UuiNavItem> items;
}

/// Kind of [UuiNavItemTile].
enum UuiNavItemType { link, collapsible, collapsibleChild }

Widget? _badgeWidget(Object? badge) => switch (badge) {
  null => null,
  final Widget w => w,
  _ => UuiBadge(
    size: UuiBadgeSize.sm,
    type: UuiBadgeType.pillColor,
    color: UuiColor.gray,
    child: Text('$badge'),
  ),
};

/// Untitled UI `NavItemBase`: a 36px navigation row with icon, label and
/// badge.
class UuiNavItemTile extends StatelessWidget {
  const UuiNavItemTile({
    super.key,
    required this.label,
    this.icon,
    this.badge,
    this.type = UuiNavItemType.link,
    this.current = false,
    this.open = false,
    this.isExternal = false,
    this.isDisabled = false,
    this.onPressed,
  });

  final String label;
  final Widget? icon;
  final Object? badge;
  final UuiNavItemType type;
  final bool current;

  /// Whether a collapsible item is expanded (flips the chevron).
  final bool open;
  final bool isExternal;
  final bool isDisabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final badgeWidget = _badgeWidget(badge);
    return ShadInteractive(
      enabled: !isDisabled && onPressed != null,
      onTap: onPressed,
      semanticButton: true,
      semanticSelected: current,
      semanticLabel: label,
      cursor: SystemMouseCursors.click,
      builder: (context, state) {
        final hovered = state.hovered;
        final bg = current
            ? (hovered ? c.bgSecondaryHover : c.bgSecondary)
            : (hovered ? c.bgPrimaryHover : c.bgPrimary);
        final active = current || hovered;
        final iconColor = active ? c.fgQuaternaryHover : c.fgQuaternary;
        final padding = type == UuiNavItemType.collapsibleChild
            ? const EdgeInsetsDirectional.fromSTEB(40, 8, 12, 8)
            : const EdgeInsets.all(8);
        Widget row = Row(
          children: [
            if (icon != null && type != UuiNavItemType.collapsibleChild)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: IconTheme.merge(
                  data: IconThemeData(size: 20, color: iconColor),
                  child: icon!,
                ),
              ),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.sm.semibold.copyWith(
                  color: active ? c.textSecondaryHover : c.textSecondary,
                ),
              ),
            ),
            if (isExternal)
              UuiIcon(
                UuiIcons.share04,
                size: 16,
                strokeWidth: 2.5,
                color: c.fgQuaternary,
              ),
            if (badgeWidget != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: badgeWidget,
              ),
            if (type == UuiNavItemType.collapsible)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: UuiIcon(
                    UuiIcons.chevronDown,
                    size: 16,
                    strokeWidth: 2.5,
                    color: c.fgQuaternary,
                  ),
                ),
              ),
          ],
        );
        return Opacity(
          opacity: isDisabled ? 0.5 : 1,
          child: UuiFocusOutline(
            visible: uuiFocusVisible(state.focused),
            borderRadius: BorderRadius.circular(6),
            color: c.focusRing,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              constraints: const BoxConstraints(maxHeight: 36, minHeight: 36),
              padding: padding,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: row,
            ),
          ),
        );
      },
    );
  }
}

/// Untitled UI `NavList`: links, dividers and collapsible groups. Groups
/// containing [activeId] start expanded.
class UuiNavList extends StatefulWidget {
  const UuiNavList({
    super.key,
    required this.items,
    this.activeId,
    this.onNavigate,
    this.padding = const EdgeInsets.fromLTRB(16, 20, 16, 0),
  });

  final List<UuiNavItem> items;
  final Object? activeId;
  final ValueChanged<UuiNavItem>? onNavigate;
  final EdgeInsetsGeometry padding;

  @override
  State<UuiNavList> createState() => _UuiNavListState();
}

class _UuiNavListState extends State<UuiNavList> {
  late final Set<int> _open = {
    for (var i = 0; i < widget.items.length; i++)
      if (widget.items[i].items.isNotEmpty &&
          widget.items[i].contains(widget.activeId))
        i,
  };

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final children = <Widget>[];
    for (var i = 0; i < widget.items.length; i++) {
      final item = widget.items[i];
      if (item.isDivider) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
            child: SizedBox(
              height: 1,
              child: ColoredBox(color: c.borderSecondary),
            ),
          ),
        );
        continue;
      }
      if (item.items.isEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: UuiNavItemTile(
              label: item.label,
              icon: item.icon,
              badge: item.badge,
              isExternal: item.isExternal,
              isDisabled: item.isDisabled,
              current: item.id != null && item.id == widget.activeId,
              onPressed: () => widget.onNavigate?.call(item),
            ),
          ),
        );
        continue;
      }
      final open = _open.contains(i);
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UuiNavItemTile(
                label: item.label,
                icon: item.icon,
                badge: item.badge,
                type: UuiNavItemType.collapsible,
                open: open,
                isDisabled: item.isDisabled,
                onPressed: () =>
                    setState(() => open ? _open.remove(i) : _open.add(i)),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 150),
                alignment: Alignment.topCenter,
                child: open
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final child in item.items)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 1,
                                ),
                                child: UuiNavItemTile(
                                  label: child.label,
                                  badge: child.badge,
                                  type: UuiNavItemType.collapsibleChild,
                                  isExternal: child.isExternal,
                                  isDisabled: child.isDisabled,
                                  current:
                                      child.id != null &&
                                      child.id == widget.activeId,
                                  onPressed: () =>
                                      widget.onNavigate?.call(child),
                                ),
                              ),
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: widget.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// Untitled UI `NavButton`: an icon-only (36px, with tooltip) or labelled
/// navigation button used in slim sidebars and header navigation.
class UuiNavButton extends StatelessWidget {
  const UuiNavButton({
    super.key,
    this.icon,
    this.label,
    this.showLabel = false,
    this.current = false,
    this.onPressed,
    this.tooltipPlacement = UuiTooltipPlacement.right,
    this.count,
  });

  final Widget? icon;
  final String? label;

  /// Render [label] as text; otherwise it is shown as a tooltip.
  final bool showLabel;
  final bool current;
  final VoidCallback? onPressed;
  final UuiTooltipPlacement tooltipPlacement;

  /// A small red count bubble (e.g. unread notifications).
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final iconOnly = !showLabel || label == null;
    Widget button = ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      semanticButton: true,
      semanticSelected: current,
      semanticLabel: label,
      cursor: SystemMouseCursors.click,
      builder: (context, state) {
        final hovered = state.hovered;
        final active = current || hovered;
        return UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: BorderRadius.circular(6),
          color: c.focusRing,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: iconOnly ? 36 : null,
            height: iconOnly ? 36 : null,
            padding: iconOnly
                ? null
                : const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            alignment: iconOnly ? Alignment.center : null,
            decoration: BoxDecoration(
              color: current
                  ? (hovered ? c.bgSecondaryHover : c.bgSecondary)
                  : (hovered ? c.bgPrimaryHover : c.bgPrimary),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                if (icon != null)
                  IconTheme.merge(
                    data: IconThemeData(
                      size: 20,
                      color: active ? c.fgQuaternaryHover : c.fgQuaternary,
                    ),
                    child: icon!,
                  ),
                if (!iconOnly)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      label!,
                      maxLines: 1,
                      style: theme.typography.sm.semibold.copyWith(
                        color: active ? c.textSecondaryHover : c.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (count != null) {
      button = Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          Positioned(
            top: -1,
            right: -1,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 14),
                height: 14,
                padding: const EdgeInsets.symmetric(horizontal: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.fgErrorPrimary,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFFFFF),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    if (iconOnly && label != null) {
      button = UuiTooltip(
        title: label!,
        placement: tooltipPlacement,
        child: button,
      );
    }
    return button;
  }
}

/// A user account shown by [UuiNavAccountCard] and [UuiNavAccountMenu].
@immutable
class UuiNavAccount {
  const UuiNavAccount({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    this.online = true,
  });

  final Object id;
  final String name;
  final String email;
  final ImageProvider? avatar;
  final bool online;
}

/// Untitled UI `NavAccountMenu`: profile actions, an account switcher and
/// sign out. Pass null callbacks to hide the corresponding items.
class UuiNavAccountMenu extends StatelessWidget {
  const UuiNavAccountMenu({
    super.key,
    this.accounts = const [],
    this.selectedAccountId,
    this.onAccountSelected,
    this.onViewProfile,
    this.onAccountSettings,
    this.onDocumentation,
    this.onAddAccount,
    this.onSignOut,
    this.onClose,
  });

  final List<UuiNavAccount> accounts;
  final Object? selectedAccountId;
  final ValueChanged<UuiNavAccount>? onAccountSelected;
  final VoidCallback? onViewProfile;
  final VoidCallback? onAccountSettings;
  final VoidCallback? onDocumentation;
  final VoidCallback? onAddAccount;
  final VoidCallback? onSignOut;

  /// Called after any item is chosen (used by popovers to close).
  final VoidCallback? onClose;

  VoidCallback? _then(VoidCallback? action) => action == null
      ? null
      : () {
          action();
          onClose?.call();
        };

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final radius = BorderRadius.circular(12);
    final actions = [
      if (onViewProfile != null)
        _AccountMenuItem(
          label: 'View profile',
          icon: UuiIcons.user01,
          shortcut: '⌘K->P',
          onPressed: _then(onViewProfile),
        ),
      if (onAccountSettings != null)
        _AccountMenuItem(
          label: 'Account settings',
          icon: UuiIcons.settings01,
          shortcut: '⌘S',
          onPressed: _then(onAccountSettings),
        ),
      if (onDocumentation != null)
        _AccountMenuItem(
          label: 'Documentation',
          icon: UuiIcons.bookOpen01,
          onPressed: _then(onDocumentation),
        ),
    ];
    final inner = Container(
      decoration: BoxDecoration(color: c.bgPrimary, borderRadius: radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: c.borderSecondary),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(spacing: 2, children: actions),
            ),
          if (accounts.isNotEmpty)
            DecoratedBox(
              decoration: BoxDecoration(
                border: actions.isEmpty
                    ? null
                    : Border(top: BorderSide(color: c.borderSecondary)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 2,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                      child: Text(
                        'Switch account',
                        style: theme.typography.xs.semibold.copyWith(
                          color: c.textTertiary,
                        ),
                      ),
                    ),
                    for (final a in accounts)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: _AccountOption(
                          account: a,
                          selected: a.id == selectedAccountId,
                          onPressed: onAccountSelected == null
                              ? null
                              : () {
                                  onAccountSelected!(a);
                                  onClose?.call();
                                },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (onAddAccount != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
              child: UuiButton(
                color: UuiButtonColor.secondary,
                size: UuiButtonSize.sm,
                iconLeading: const UuiIcon(UuiIcons.plus),
                onPressed: _then(onAddAccount),
                child: const Text('Add account'),
              ),
            ),
        ],
      ),
    );
    return Container(
      width: 264,
      decoration: BoxDecoration(
        color: c.bgSecondaryAlt,
        borderRadius: radius,
        boxShadow: UuiShadows.lg,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: c.borderSecondaryAlt),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          inner,
          if (onSignOut != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 6),
              child: _AccountMenuItem(
                label: 'Sign out',
                icon: UuiIcons.logOut01,
                shortcut: '⌥⇧Q',
                onPressed: _then(onSignOut),
              ),
            ),
        ],
      ),
    );
  }
}

class _AccountMenuItem extends StatelessWidget {
  const _AccountMenuItem({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.shortcut,
  });

  final String label;
  final UuiIcons icon;
  final String? shortcut;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    return ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      semanticButton: true,
      semanticLabel: label,
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: BorderRadius.circular(6),
          color: c.focusRing,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: state.hovered ? c.bgPrimaryHover : null,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Row(
                    spacing: 8,
                    children: [
                      UuiIcon(
                        icon,
                        size: 20,
                        color: state.hovered
                            ? c.fgQuaternaryHover
                            : c.fgQuaternary,
                      ),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.sm.semibold.copyWith(
                            color: state.hovered
                                ? c.textSecondaryHover
                                : c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (shortcut != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: c.borderSecondary),
                    ),
                    child: Text(
                      shortcut!,
                      style: theme.typography.xs.medium.copyWith(
                        color: c.textTertiary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountOption extends StatelessWidget {
  const _AccountOption({
    required this.account,
    required this.selected,
    required this.onPressed,
  });

  final UuiNavAccount account;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      semanticSelected: selected,
      semanticLabel: account.name,
      builder: (context, state) => UuiFocusOutline(
        visible: uuiFocusVisible(state.focused),
        borderRadius: BorderRadius.circular(6),
        color: c.focusRing,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: selected || state.hovered ? c.bgPrimaryHover : null,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _accountLabel(account, UuiAvatarSize.md)),
              UuiRadioButtonBase(isSelected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _accountLabel(UuiNavAccount a, UuiAvatarSize size) =>
    UuiAvatarLabelGroup(
      size: size,
      image: a.avatar,
      initials: uuiInitials(a.name),
      title: a.name,
      subtitle: a.email,
      status: a.online ? UuiAvatarStatus.online : UuiAvatarStatus.offline,
    );

/// Untitled UI `NavAccountCard`: the signed-in account with a switcher
/// button that opens [menu].
class UuiNavAccountCard extends StatefulWidget {
  const UuiNavAccountCard({super.key, required this.account, this.menu});

  final UuiNavAccount account;

  /// The popover menu; its `onClose` is wired automatically.
  final UuiNavAccountMenu? menu;

  @override
  State<UuiNavAccountCard> createState() => _UuiNavAccountCardState();
}

class _UuiNavAccountCardState extends State<UuiNavAccountCard> {
  bool _open = false;

  void _set(bool v) {
    if (_open != v) setState(() => _open = v);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final desktop = MediaQuery.sizeOf(context).width >= 1024;
    final radius = BorderRadius.circular(12);
    final menu = widget.menu;
    final card = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(borderRadius: radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: c.borderSecondary),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 28),
            child: _accountLabel(widget.account, UuiAvatarSize.md),
          ),
          if (menu != null)
            PositionedDirectional(
              top: -4,
              end: -4,
              child: ShadInteractive(
                onTap: () => _set(!_open),
                semanticButton: true,
                semanticLabel: 'Open account menu',
                builder: (context, state) {
                  final active = state.hovered || state.pressed || _open;
                  return UuiFocusOutline(
                    visible: uuiFocusVisible(state.focused),
                    borderRadius: BorderRadius.circular(6),
                    color: c.focusRing,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: active ? c.bgPrimaryHover : null,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: UuiIcon(
                        UuiIcons.chevronSelectorVertical,
                        size: 16,
                        strokeWidth: 2.25,
                        color: active ? c.fgQuaternaryHover : c.fgQuaternary,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
    if (menu == null) return card;
    return ShadPortal(
      open: _open,
      side: desktop ? ShadSide.right : ShadSide.top,
      align: ShadAlign.end,
      sideOffset: 8,
      onDismiss: () => _set(false),
      overlayBuilder: (context) =>
          UuiTheme(data: theme, child: _withClose(menu, () => _set(false))),
      child: card,
    );
  }
}

UuiNavAccountMenu _withClose(UuiNavAccountMenu m, VoidCallback close) =>
    UuiNavAccountMenu(
      accounts: m.accounts,
      selectedAccountId: m.selectedAccountId,
      onAccountSelected: m.onAccountSelected,
      onViewProfile: m.onViewProfile,
      onAccountSettings: m.onAccountSettings,
      onDocumentation: m.onDocumentation,
      onAddAccount: m.onAddAccount,
      onSignOut: m.onSignOut,
      onClose: () {
        m.onClose?.call();
        close();
      },
    );

/// The account avatar button of slim sidebars; opens [menu] to the right.
class UuiNavAccountAvatarButton extends StatefulWidget {
  const UuiNavAccountAvatarButton({
    super.key,
    required this.account,
    this.menu,
  });

  final UuiNavAccount account;
  final UuiNavAccountMenu? menu;

  @override
  State<UuiNavAccountAvatarButton> createState() =>
      _UuiNavAccountAvatarButtonState();
}

class _UuiNavAccountAvatarButtonState extends State<UuiNavAccountAvatarButton> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final a = widget.account;
    final button = ShadInteractive(
      enabled: widget.menu != null,
      onTap: () => setState(() => _open = !_open),
      semanticButton: true,
      semanticLabel: a.name,
      builder: (context, state) => UuiFocusOutline(
        visible: uuiFocusVisible(state.focused) || state.pressed || _open,
        borderRadius: BorderRadius.circular(20),
        color: c.focusRing,
        child: UuiAvatar(
          image: a.avatar,
          initials: uuiInitials(a.name),
          size: UuiAvatarSize.md,
          border: true,
          status: a.online ? UuiAvatarStatus.online : UuiAvatarStatus.offline,
        ),
      ),
    );
    final menu = widget.menu;
    if (menu == null) return button;
    return ShadPortal(
      open: _open,
      side: ShadSide.right,
      align: ShadAlign.end,
      sideOffset: 8,
      onDismiss: () => setState(() => _open = false),
      overlayBuilder: (context) => UuiTheme(
        data: theme,
        child: _withClose(menu, () => setState(() => _open = false)),
      ),
      child: button,
    );
  }
}

/// Untitled UI `MobileNavigationHeader`: a 56px top bar with [logo] and a
/// menu button that slides in [drawer] from the start edge over a blurred
/// overlay.
class UuiMobileNavigationHeader extends StatefulWidget {
  const UuiMobileNavigationHeader({
    super.key,
    required this.drawer,
    this.logo,
    this.drawerWidth = 296,
  });

  /// Drawer content, typically a sidebar navigation.
  final Widget drawer;
  final Widget? logo;
  final double drawerWidth;

  @override
  State<UuiMobileNavigationHeader> createState() =>
      _UuiMobileNavigationHeaderState();
}

class _UuiMobileNavigationHeaderState extends State<UuiMobileNavigationHeader>
    with SingleTickerProviderStateMixin {
  final OverlayPortalController _portal = OverlayPortalController();
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    reverseDuration: const Duration(milliseconds: 200),
  );

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _openDrawer() {
    _portal.show();
    _animation.forward();
  }

  Future<void> _closeDrawer() async {
    await _animation.reverse();
    if (mounted) _portal.hide();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) => UuiTheme(
        data: theme,
        child: _NavDrawerScope(
          close: _closeDrawer,
          child: _Drawer(
            animation: _animation,
            width: widget.drawerWidth,
            onClose: _closeDrawer,
            child: widget.drawer,
          ),
        ),
      ),
      child: Container(
        height: 56,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
        decoration: BoxDecoration(
          color: c.bgPrimary,
          border: Border(bottom: BorderSide(color: c.borderSecondary)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: widget.logo ?? const SizedBox.shrink(),
              ),
            ),
            ShadInteractive(
              onTap: _openDrawer,
              semanticButton: true,
              semanticLabel: 'Expand navigation menu',
              builder: (context, state) => UuiFocusOutline(
                visible: uuiFocusVisible(state.focused),
                borderRadius: BorderRadius.circular(8),
                color: c.focusRing,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: state.hovered ? c.bgPrimaryHover : c.bgPrimary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: UuiIcon(
                    UuiIcons.menu02,
                    size: 24,
                    color: state.hovered ? c.fgSecondaryHover : c.fgSecondary,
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

/// Lets drawer content know it is shown inside a mobile drawer, and close it.
class _NavDrawerScope extends InheritedWidget {
  const _NavDrawerScope({required this.close, required super.child});

  final VoidCallback close;

  @override
  bool updateShouldNotify(_NavDrawerScope old) => false;
}

/// Whether [context] is inside a [UuiMobileNavigationHeader] drawer.
bool uuiIsInNavDrawer(BuildContext context) =>
    context.getInheritedWidgetOfExactType<_NavDrawerScope>() != null;

/// Closes the enclosing [UuiMobileNavigationHeader] drawer, if any.
void uuiCloseNavDrawer(BuildContext context) =>
    context.getInheritedWidgetOfExactType<_NavDrawerScope>()?.close();

class _Drawer extends StatelessWidget {
  const _Drawer({
    required this.animation,
    required this.width,
    required this.onClose,
    required this.child,
  });

  final Animation<double> animation;
  final double width;
  final VoidCallback onClose;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeInOut);
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          onClose();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: FadeTransition(
        opacity: curved,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: ColoredBox(
                    color: c.bgOverlay.withValues(alpha: c.bgOverlay.a * 0.7),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: 10,
              end: 12,
              child: ShadInteractive(
                onTap: onClose,
                semanticButton: true,
                semanticLabel: 'Close navigation menu',
                builder: (context, state) => UuiFocusOutline(
                  visible: uuiFocusVisible(state.focused),
                  borderRadius: BorderRadius.circular(8),
                  color: c.focusRing,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: state.hovered ? const Color(0x1AFFFFFF) : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: UuiIcon(
                      UuiIcons.xClose,
                      size: 24,
                      color: c.fgWhite.withValues(
                        alpha: state.hovered ? 1 : 0.7,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              child: Builder(
                builder: (context) => SlideTransition(
                  position: Tween(
                    begin: const Offset(-1, 0),
                    end: Offset.zero,
                  ).animate(curved),
                  child: SizedBox(
                    width: width
                        .clamp(0, MediaQuery.sizeOf(context).width - 64)
                        .toDouble(),
                    child: ColoredBox(color: c.bgPrimary, child: child),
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
