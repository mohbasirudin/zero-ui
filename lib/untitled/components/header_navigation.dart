import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../utils/uui_decorations.dart';
import 'inputs.dart';
import 'nav_base.dart';
import 'tabs.dart';

/// Style of the second row of a [UuiHeaderNavigation].
enum UuiHeaderSecondaryType { buttons, tabs }

/// Untitled UI `HeaderNavigationBase`: a top bar with logo, navigation
/// buttons and actions, plus an optional second row showing the children of
/// the active item.
///
/// Below [breakpoint] it collapses into a [UuiMobileNavigationHeader] whose
/// drawer lists all [items] (with children as collapsible groups), followed
/// by [mobileDrawerFooter].
class UuiHeaderNavigation extends StatelessWidget {
  const UuiHeaderNavigation({
    super.key,
    required this.items,
    this.logo,
    this.activeId,
    this.onNavigate,
    this.onLogoPressed,
    this.subItems,
    this.secondaryType = UuiHeaderSecondaryType.buttons,
    this.centered = false,
    this.hideBorder = false,
    this.actions = const [],
    this.showSecondarySearch = true,
    this.searchController,
    this.onSearchChanged,
    this.mobileDrawerFooter,
    this.breakpoint = 1024,
    this.maxContentWidth = 1280,
  });

  final List<UuiNavItem> items;
  final Widget? logo;
  final Object? activeId;
  final ValueChanged<UuiNavItem>? onNavigate;
  final VoidCallback? onLogoPressed;

  /// Items of the second row; defaults to the children of the active item.
  final List<UuiNavItem>? subItems;
  final UuiHeaderSecondaryType secondaryType;

  /// Center the navigation between the logo and the actions.
  final bool centered;
  final bool hideBorder;

  /// Trailing widgets, e.g. [UuiNavButton]s and an account avatar.
  final List<Widget> actions;

  /// Show a search field at the end of the secondary button row.
  final bool showSecondarySearch;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;

  /// Content below the nav list in the mobile drawer (e.g. a
  /// [UuiNavAccountCard]).
  final Widget? mobileDrawerFooter;
  final double breakpoint;
  final double maxContentWidth;

  bool _isActive(UuiNavItem item) => item.id != null && item.id == activeId;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return UuiMobileNavigationHeader(
            logo: logo,
            drawer: _MobileDrawer(
              logo: logo,
              items: items,
              activeId: activeId,
              onNavigate: onNavigate,
              footer: mobileDrawerFooter,
              searchController: searchController,
              onSearchChanged: onSearchChanged,
            ),
          );
        }
        return _desktop(context, constraints.maxWidth);
      },
    );
  }

  Widget _desktop(BuildContext context, double width) {
    final c = UuiTheme.of(context).colors;
    UuiNavItem? activeParent;
    for (final item in items) {
      if (item.contains(activeId)) {
        activeParent = item;
        break;
      }
    }
    final secondary = subItems ?? activeParent?.items ?? const [];
    final showSecondary = secondary.isNotEmpty;
    final horizontal = width >= 768 ? 32.0 : 16.0;

    Widget constrained(Widget child) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth),
        child: child,
      ),
    );

    final logoWidget = logo == null
        ? const SizedBox.shrink()
        : ShadInteractive(
            enabled: onLogoPressed != null,
            onTap: onLogoPressed,
            semanticButton: true,
            semanticLabel: 'Go to homepage',
            builder: (context, state) => UuiFocusOutline(
              visible: uuiFocusVisible(state.focused),
              borderRadius: BorderRadius.circular(2),
              color: c.focusRing,
              child: logo!,
            ),
          );

    final nav = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        for (final item in items)
          UuiNavButton(
            label: item.label,
            showLabel: true,
            current: item.contains(activeId),
            onPressed: () => onNavigate?.call(item),
          ),
      ],
    );

    final actionRow = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: actions,
    );

    final primary = Container(
      height: 64,
      decoration: BoxDecoration(
        color: c.bgPrimary,
        border: !hideBorder || showSecondary
            ? Border(bottom: BorderSide(color: c.borderSecondary))
            : null,
      ),
      child: constrained(
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: horizontal,
            end: width >= 768 ? horizontal : 12,
          ),
          child: Row(
            spacing: centered ? 32 : 0,
            children: centered
                ? [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: logoWidget,
                      ),
                    ),
                    nav,
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: actionRow,
                      ),
                    ),
                  ]
                : [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 16),
                      child: logoWidget,
                    ),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: nav,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 16),
                      child: actionRow,
                    ),
                  ],
          ),
        ),
      ),
    );

    if (!showSecondary) return primary;

    final Widget secondaryRow;
    if (secondaryType == UuiHeaderSecondaryType.tabs) {
      final selected = secondary.where(_isActive).firstOrNull;
      secondaryRow = constrained(
        Padding(
          padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: UuiTabList(
              type: UuiTabsType.underline,
              size: UuiTabsSize.sm,
              showUnderlineTrack: false,
              items: [
                for (final (i, item) in secondary.indexed)
                  UuiTabItem(
                    id: item.id ?? i,
                    label: item.label,
                    badge: item.badge is String ? item.badge as String : null,
                    isDisabled: item.isDisabled,
                  ),
              ],
              selectedId: selected?.id,
              onChanged: (id) {
                final item = secondary.where((e) => e.id == id).firstOrNull;
                if (item != null) onNavigate?.call(item);
              },
            ),
          ),
        ),
      );
    } else {
      final subNav = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          for (final item in secondary)
            UuiNavButton(
              label: item.label,
              showLabel: true,
              current: _isActive(item),
              onPressed: () => onNavigate?.call(item),
            ),
        ],
      );
      secondaryRow = SizedBox(
        height: 64,
        child: constrained(
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            child: Row(
              mainAxisAlignment: centered
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.spaceBetween,
              spacing: 32,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: subNav,
                  ),
                ),
                if (!centered && showSecondarySearch)
                  SizedBox(
                    width: 280,
                    child: UuiInput(
                      size: UuiInputSize.sm,
                      placeholder: 'Search',
                      semanticLabel: 'Search',
                      icon: const UuiIcon(UuiIcons.searchLg),
                      shortcut: '⌘K',
                      controller: searchController,
                      onChanged: onSearchChanged,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        primary,
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.bgPrimary,
            border: hideBorder
                ? null
                : Border(bottom: BorderSide(color: c.borderSecondary)),
          ),
          child: secondaryRow,
        ),
      ],
    );
  }
}

class _MobileDrawer extends StatelessWidget {
  const _MobileDrawer({
    required this.logo,
    required this.items,
    required this.activeId,
    required this.onNavigate,
    required this.footer,
    required this.searchController,
    required this.onSearchChanged,
  });

  final Widget? logo;
  final List<UuiNavItem> items;
  final Object? activeId;
  final ValueChanged<UuiNavItem>? onNavigate;
  final Widget? footer;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 20,
            children: [
              ?logo,
              SizedBox(
                width: double.infinity,
                child: UuiInput(
                  placeholder: 'Search',
                  semanticLabel: 'Search',
                  icon: const UuiIcon(UuiIcons.searchLg),
                  controller: searchController,
                  onChanged: onSearchChanged,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: UuiNavList(
              items: items,
              activeId: activeId,
              onNavigate: (item) {
                onNavigate?.call(item);
                uuiCloseNavDrawer(context);
              },
            ),
          ),
        ),
        if (footer != null)
          Padding(padding: const EdgeInsets.all(16), child: footer),
      ],
    );
  }
}
