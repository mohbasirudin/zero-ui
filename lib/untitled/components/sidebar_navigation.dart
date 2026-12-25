import 'package:flutter/widgets.dart';

import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import 'buttons.dart';
import 'inputs.dart';
import 'nav_base.dart';
import 'tooltip.dart';

enum _SidebarVariant {
  simple,
  sectionDividers,
  sectionSubheadings,
  dualTier,
  slim,
}

/// Untitled UI sidebar navigations.
///
/// * [UuiSidebarNavigation.simple]: logo, search, a collapsible nav list,
///   footer items, an optional feature card and an account card.
/// * [UuiSidebarNavigation.sectionDividers]: like simple, in a rounded card;
///   use [UuiNavItem.divider] entries to separate sections.
/// * [UuiSidebarNavigation.sectionSubheadings]: items grouped under
///   uppercase subheadings.
/// * [UuiSidebarNavigation.dualTier]: top-level items; hovering (or tapping
///   an item with children) reveals a second panel with its children.
/// * [UuiSidebarNavigation.slim]: a 68px icon rail with a hover flyout.
///
/// Sidebars fill their parent's height. Inside a [UuiMobileNavigationHeader]
/// drawer (see [UuiSidebarLayout]) every variant renders its mobile form:
/// full width with a collapsible nav list.
class UuiSidebarNavigation extends StatefulWidget {
  const UuiSidebarNavigation.simple({
    super.key,
    required List<UuiNavItem> this.items,
    this.logo,
    this.activeId,
    this.onNavigate,
    this.footerItems = const [],
    this.featureCard,
    this.account,
    this.showSearch = true,
    this.searchController,
    this.onSearchChanged,
    this.hideBorder = false,
  }) : _variant = _SidebarVariant.simple,
       sections = null,
       onSearchPressed = null,
       accountFooter = null,
       hideRightBorder = false;

  const UuiSidebarNavigation.sectionDividers({
    super.key,
    required List<UuiNavItem> this.items,
    this.logo,
    this.activeId,
    this.onNavigate,
    this.account,
    this.showSearch = true,
    this.searchController,
    this.onSearchChanged,
  }) : _variant = _SidebarVariant.sectionDividers,
       sections = null,
       footerItems = const [],
       featureCard = null,
       onSearchPressed = null,
       accountFooter = null,
       hideBorder = false,
       hideRightBorder = false;

  const UuiSidebarNavigation.sectionSubheadings({
    super.key,
    required List<UuiNavSection> this.sections,
    this.logo,
    this.activeId,
    this.onNavigate,
    this.account,
    this.onSearchPressed,
  }) : _variant = _SidebarVariant.sectionSubheadings,
       items = null,
       footerItems = const [],
       featureCard = null,
       showSearch = false,
       searchController = null,
       onSearchChanged = null,
       accountFooter = null,
       hideBorder = false,
       hideRightBorder = false;

  const UuiSidebarNavigation.dualTier({
    super.key,
    required List<UuiNavItem> this.items,
    this.logo,
    this.activeId,
    this.onNavigate,
    this.footerItems = const [],
    this.featureCard,
    this.account,
    this.showSearch = true,
    this.searchController,
    this.onSearchChanged,
    this.hideBorder = false,
  }) : _variant = _SidebarVariant.dualTier,
       sections = null,
       onSearchPressed = null,
       accountFooter = null,
       hideRightBorder = false;

  const UuiSidebarNavigation.slim({
    super.key,
    required List<UuiNavItem> this.items,
    this.logo,
    this.activeId,
    this.onNavigate,
    this.footerItems = const [],
    this.account,
    this.accountFooter,
    this.hideBorder = false,
    this.hideRightBorder = false,
  }) : _variant = _SidebarVariant.slim,
       sections = null,
       featureCard = null,
       showSearch = false,
       searchController = null,
       onSearchChanged = null,
       onSearchPressed = null;

  final _SidebarVariant _variant;

  /// Navigation items (all variants except section subheadings).
  final List<UuiNavItem>? items;

  /// Grouped items (section subheadings variant).
  final List<UuiNavSection>? sections;

  /// Brand logo; for [UuiSidebarNavigation.slim] a 24px logo mark.
  final Widget? logo;
  final Object? activeId;
  final ValueChanged<UuiNavItem>? onNavigate;
  final List<UuiNavItem> footerItems;

  /// A promotional card above the account card.
  final Widget? featureCard;

  /// Usually a [UuiNavAccountCard]; for the slim variant a
  /// [UuiNavAccountAvatarButton].
  final Widget? account;

  /// Slim variant: shown at the bottom of the flyout panel (e.g. the
  /// account name and email).
  final Widget? accountFooter;
  final bool showSearch;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;

  /// Section subheadings variant: the search icon button action.
  final VoidCallback? onSearchPressed;
  final bool hideBorder;
  final bool hideRightBorder;

  @override
  State<UuiSidebarNavigation> createState() => _UuiSidebarNavigationState();
}

class _UuiSidebarNavigationState extends State<UuiSidebarNavigation> {
  UuiNavItem? _current;
  bool _hovering = false;

  List<UuiNavItem> get _items => widget.items ?? const [];

  UuiNavItem? get _currentItem {
    if (_current != null) return _current;
    final all = [..._items, ...widget.footerItems];
    for (final i in all) {
      if (i.contains(widget.activeId)) return i;
    }
    final withChildren = _items.where((i) => i.items.isNotEmpty);
    return withChildren.isEmpty ? null : withChildren.first;
  }

  void _navigate(UuiNavItem item) {
    widget.onNavigate?.call(item);
    uuiCloseNavDrawer(context);
  }

  void _selectTopLevel(UuiNavItem item) {
    setState(() {
      _current = item;
      if (item.items.isNotEmpty) _hovering = true;
    });
    if (item.items.isEmpty) _navigate(item);
  }

  Widget _search(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 768;
    return UuiInput(
      size: wide ? UuiInputSize.sm : UuiInputSize.md,
      placeholder: 'Search',
      semanticLabel: 'Search',
      icon: const UuiIcon(UuiIcons.searchLg),
      shortcut: wide ? '⌘K' : null,
      controller: widget.searchController,
      onChanged: widget.onSearchChanged,
    );
  }

  Widget _footerList(List<UuiNavItem> items, {bool trackCurrent = false}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1),
              child: UuiNavItemTile(
                label: item.label,
                icon: item.icon,
                badge: item.badge,
                isExternal: item.isExternal,
                isDisabled: item.isDisabled,
                current: trackCurrent
                    ? identical(_currentItem, item)
                    : item.id != null && item.id == widget.activeId,
                onPressed: () =>
                    trackCurrent ? _selectTopLevel(item) : _navigate(item),
              ),
            ),
        ],
      );

  /// The standard sidebar body: header, scrollable nav, footer.
  Widget _panel({
    required BuildContext context,
    required Widget header,
    required Widget nav,
    required List<Widget> footer,
    required bool mobile,
    double footerGap = 12,
    EdgeInsets footerPadding = const EdgeInsets.all(16),
  }) {
    final desktop = !mobile && MediaQuery.sizeOf(context).width >= 1024;
    return _FillColumn(
      top: Padding(
        padding: EdgeInsets.only(top: desktop ? 20 : 16),
        child: header,
      ),
      middle: nav,
      bottom: footer.isEmpty
          ? null
          : Padding(
              padding: footerPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: footerGap,
                children: footer,
              ),
            ),
    );
  }

  Widget _standardHeader(BuildContext context, bool desktop) => Padding(
    padding: EdgeInsets.symmetric(horizontal: desktop ? 20 : 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 20,
      children: [
        ?widget.logo,
        if (widget.showSearch)
          SizedBox(width: double.infinity, child: _search(context)),
      ],
    ),
  );

  Widget _mobile(BuildContext context) {
    final sections = widget.sections;
    final items = sections == null
        ? _items
        : [
            for (final (i, s) in sections.indexed) ...[
              if (i > 0) const UuiNavItem.divider(),
              ...s.items,
            ],
          ];
    return _panel(
      context: context,
      mobile: true,
      header: _standardHeader(context, false),
      nav: UuiNavList(
        items: items,
        activeId: widget.activeId,
        onNavigate: _navigate,
      ),
      footer: [
        if (widget.footerItems.isNotEmpty) _footerList(widget.footerItems),
        ?widget.featureCard,
        if (widget._variant != _SidebarVariant.slim) ?widget.account,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    if (uuiIsInNavDrawer(context)) {
      return ColoredBox(color: c.bgPrimary, child: _mobile(context));
    }
    return switch (widget._variant) {
      _SidebarVariant.simple => _simple(context),
      _SidebarVariant.sectionDividers => _card(context, subheadings: false),
      _SidebarVariant.sectionSubheadings => _card(context, subheadings: true),
      _SidebarVariant.dualTier => _dualTier(context),
      _SidebarVariant.slim => _slim(context),
    };
  }

  Widget _simple(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final desktop = MediaQuery.sizeOf(context).width >= 1024;
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: c.bgPrimary,
        border: widget.hideBorder
            ? null
            : Border(right: BorderSide(color: c.borderSecondary)),
      ),
      child: _panel(
        context: context,
        mobile: false,
        header: _standardHeader(context, desktop),
        nav: UuiNavList(
          items: _items,
          activeId: widget.activeId,
          onNavigate: _navigate,
        ),
        footerPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: desktop ? 20 : 16,
        ),
        footer: [
          if (widget.footerItems.isNotEmpty) _footerList(widget.footerItems),
          ?widget.featureCard,
          ?widget.account,
        ],
      ),
    );
  }

  Widget _card(BuildContext context, {required bool subheadings}) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final desktop = MediaQuery.sizeOf(context).width >= 1024;
    final radius = BorderRadius.circular(12);

    final Widget header;
    final Widget nav;
    if (subheadings) {
      header = Padding(
        padding: const EdgeInsetsDirectional.only(start: 20, end: 16),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: widget.logo ?? const SizedBox.shrink(),
              ),
            ),
            UuiUtilityButton(
              icon: const UuiIcon(UuiIcons.searchLg),
              size: UuiUtilityButtonSize.xs,
              color: UuiUtilityButtonColor.tertiary,
              tooltip: 'Search',
              onPressed: widget.onSearchPressed,
            ),
          ],
        ),
      );
      nav = Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in widget.sections ?? const <UuiNavSection>[]) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text(
                  s.label.toUpperCase(),
                  style: theme.typography.xs.bold.copyWith(
                    color: c.textQuaternary,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: _footerList(s.items),
              ),
            ],
          ],
        ),
      );
    } else {
      header = _standardHeader(context, desktop);
      nav = UuiNavList(
        items: _items,
        activeId: widget.activeId,
        onNavigate: _navigate,
      );
    }

    final panel = Container(
      width: 276,
      decoration: BoxDecoration(
        color: c.bgPrimary,
        borderRadius: radius,
        boxShadow: UuiShadows.xs,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: c.borderSecondary),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: _panel(
          context: context,
          mobile: false,
          header: header,
          nav: nav,
          footerGap: desktop ? 24 : 20,
          footerPadding: EdgeInsets.symmetric(
            horizontal: desktop ? 16 : 8,
            vertical: 16,
          ),
          footer: [?widget.account],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, top: 4, bottom: 4),
      child: panel,
    );
  }

  Widget _secondaryPanel(
    BuildContext context, {
    required bool visible,
    String? title,
    Widget? footer,
    bool border = true,
  }) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final current = _currentItem;
    final children = current?.items ?? const <UuiNavItem>[];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      width: visible ? 256 + (border ? 1.5 : 0) : 0,
      decoration: BoxDecoration(
        color: c.bgPrimary,
        border: border && visible
            ? Border(right: BorderSide(color: c.borderSecondary, width: 1.5))
            : null,
      ),
      clipBehavior: Clip.hardEdge,
      child: OverflowBox(
        alignment: AlignmentDirectional.topStart,
        minWidth: 256,
        maxWidth: 256,
        child: _FillColumn(
          top: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: title == null
                ? const SizedBox.shrink()
                : Text(
                    title,
                    style: theme.typography.sm.semibold.copyWith(
                      color: c.textBrandSecondary,
                    ),
                  ),
          ),
          middle: Padding(
            padding: EdgeInsets.fromLTRB(16, title == null ? 0 : 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in children)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: UuiNavItemTile(
                      label: item.label,
                      icon: item.icon,
                      badge: item.badge,
                      isExternal: item.isExternal,
                      isDisabled: item.isDisabled,
                      current: item.id != null && item.id == widget.activeId,
                      onPressed: () => _navigate(item),
                    ),
                  ),
              ],
            ),
          ),
          bottom: footer == null
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: footer,
                ),
        ),
      ),
    );
  }

  Widget _dualTier(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final desktop = MediaQuery.sizeOf(context).width >= 1024;
    final current = _currentItem;
    final secondaryVisible = _hovering && (current?.items.isNotEmpty ?? false);
    final main = Container(
      width: 280,
      decoration: BoxDecoration(
        color: c.bgPrimary,
        border: Border(
          right: BorderSide(
            color: widget.hideBorder && !secondaryVisible
                ? const Color(0x00000000)
                : c.borderSecondary,
          ),
        ),
      ),
      child: _panel(
        context: context,
        mobile: false,
        header: _standardHeader(context, desktop),
        nav: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: _footerList(_items, trackCurrent: true),
        ),
        footerPadding: EdgeInsets.symmetric(
          horizontal: desktop ? 16 : 8,
          vertical: desktop ? 24 : 16,
        ),
        footer: [
          if (widget.footerItems.isNotEmpty)
            _footerList(widget.footerItems, trackCurrent: true),
          ?widget.featureCard,
          ?widget.account,
        ],
      ),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: _StretchRow(
        children: [
          main,
          _secondaryPanel(
            context,
            visible: secondaryVisible,
            border: !widget.hideBorder,
          ),
        ],
      ),
    );
  }

  Widget _slim(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final current = _currentItem;
    final secondaryVisible = _hovering && (current?.items.isNotEmpty ?? false);
    final radius = BorderRadius.circular(12);

    Widget button(UuiNavItem item) => UuiNavButton(
      icon: item.icon,
      label: item.label,
      current: identical(current, item),
      tooltipPlacement: UuiTooltipPlacement.right,
      onPressed: () => _selectTopLevel(item),
    );

    final rail = AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      width: 68,
      padding: const EdgeInsetsDirectional.only(start: 4, top: 4, bottom: 4),
      color: secondaryVisible ? c.bgPrimary : const Color(0x00000000),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(color: c.bgPrimary, borderRadius: radius),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: widget.hideBorder && !secondaryVisible
                ? const Color(0x00000000)
                : c.borderSecondary,
          ),
        ),
        child: _FillColumn(
          top: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Center(
              child: SizedBox.square(
                dimension: 24,
                child: widget.logo ?? const SizedBox.shrink(),
              ),
            ),
          ),
          middle: Padding(
            padding: const EdgeInsets.fromLTRB(14, 20, 14, 0),
            child: Column(
              spacing: 2,
              children: [for (final item in _items) button(item)],
            ),
          ),
          bottom: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                if (widget.footerItems.isNotEmpty)
                  Column(
                    spacing: 2,
                    children: [
                      for (final item in widget.footerItems) button(item),
                    ],
                  ),
                ?widget.account,
              ],
            ),
          ),
        ),
      ),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: _StretchRow(
        children: [
          rail,
          _secondaryPanel(
            context,
            visible: secondaryVisible,
            title: current?.label,
            footer: widget.accountFooter,
            border: !(widget.hideBorder || widget.hideRightBorder),
          ),
        ],
      ),
    );
  }
}

/// A row whose children fill the height when it is bounded.
class _StretchRow extends StatelessWidget {
  const _StretchRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: constraints.hasBoundedHeight
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      children: children,
    ),
  );
}

/// A column with a fixed [top], a scrollable [middle] and a [bottom] pinned
/// to the end. Falls back to a plain column when the height is unbounded.
class _FillColumn extends StatelessWidget {
  const _FillColumn({required this.top, required this.middle, this.bottom});

  final Widget top;
  final Widget middle;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedHeight) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [top, middle, ?bottom],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            top,
            Expanded(child: SingleChildScrollView(child: middle)),
            ?bottom,
          ],
        );
      },
    );
  }
}

/// Places a sidebar navigation beside [body] on wide screens (≥
/// [breakpoint]) and behind a [UuiMobileNavigationHeader] drawer on narrow
/// ones, like Untitled UI's `lg:` sidebar layouts.
class UuiSidebarLayout extends StatelessWidget {
  const UuiSidebarLayout({
    super.key,
    required this.sidebar,
    required this.body,
    this.mobileLogo,
    this.breakpoint = 1024,
  });

  final Widget sidebar;
  final Widget body;

  /// Logo shown in the mobile header.
  final Widget? mobileLogo;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= breakpoint) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              sidebar,
              Expanded(child: body),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UuiMobileNavigationHeader(logo: mobileLogo, drawer: sidebar),
            Expanded(child: body),
          ],
        );
      },
    );
  }
}
