import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';

import '../widgets/showcase_section.dart';

List<ShowcaseEntry> buildNavigationMenusEntries() {
  return [
    ShowcaseEntry(
      id: 'breadcrumb',
      title: 'Breadcrumb',
      category: 'Navigation & Menus',
      description: 'Hierarchical path links with separators and ellipsis.',
      builder: (_) => ShadBreadcrumb(
        children: [
          ShadBreadcrumbList(
            children: [
              ShadBreadcrumbItem(
                child: ShadBreadcrumbLink(
                  onTap: () {},
                  child: const Text('Home'),
                ),
              ),
              const ShadBreadcrumbSeparator(),
              const ShadBreadcrumbItem(child: ShadBreadcrumbEllipsis()),
              const ShadBreadcrumbSeparator(),
              ShadBreadcrumbItem(
                child: ShadBreadcrumbLink(
                  onTap: () {},
                  child: const Text('Components'),
                ),
              ),
              const ShadBreadcrumbSeparator(),
              const ShadBreadcrumbItem(
                child: ShadBreadcrumbPage(child: Text('Breadcrumb')),
              ),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'command',
      title: 'Command',
      category: 'Navigation & Menus',
      description: 'Instant searchable command palette with groups and keyboard shortcuts.',
      builder: (_) => SizedBox(
        width: 340,
        child: ShadCommand(
          children: [
            const ShadCommandInput(placeholder: 'Type a command or search...'),
            ShadCommandList(
              maxHeight: 200,
              children: [
                const ShadCommandEmpty(),
                ShadCommandGroup(
                  heading: 'Suggestions',
                  children: [
                    ShadCommandItem(
                      value: 'calendar',
                      leading: const ShadIcon(ShadIconData.calendar, size: 14),
                      onSelect: (_) {},
                      child: const Text('Calendar'),
                    ),
                    ShadCommandItem(
                      value: 'search',
                      leading: const ShadIcon(ShadIconData.search, size: 14),
                      shortcut: const ShadCommandShortcut(text: '⌘K'),
                      onSelect: (_) {},
                      child: const Text('Search Docs'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'context-menu',
      title: 'Context Menu',
      category: 'Navigation & Menus',
      description: 'Right-click (or long-press) contextual menu with submenus and checkboxes.',
      builder: (_) => ShadContextMenu(
        trigger: ShadContextMenuTrigger(
          child: Container(
            width: 280,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF888888)),
            ),
            child: const Text('Right-click or long-press here'),
          ),
        ),
        content: ShadContextMenuContent(
          children: [
            ShadContextMenuItem(
              shortcut: const ShadContextMenuShortcut(text: '⌘['),
              onSelect: () {},
              child: const Text('Back'),
            ),
            ShadContextMenuItem(
              shortcut: const ShadContextMenuShortcut(text: '⌘R'),
              onSelect: () {},
              child: const Text('Reload'),
            ),
            const ShadContextMenuSeparator(),
            ShadContextMenuCheckboxItem(
              defaultChecked: true,
              onChanged: (_) {},
              child: const Text('Show Bookmarks'),
            ),
          ],
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'dropdown-menu',
      title: 'Dropdown Menu',
      category: 'Navigation & Menus',
      description: 'Menu triggered by a button supporting items, checkboxes, radios, and submenus.',
      builder: (_) => ShadDropdownMenu(
        trigger: const ShadDropdownMenuTrigger(
          child: ShadButton(
            variant: ShadButtonVariant.outline,
            child: Text('Open Menu'),
          ),
        ),
        content: ShadDropdownMenuContent(
          children: [
            const ShadDropdownMenuLabel(child: Text('My Account')),
            const ShadDropdownMenuSeparator(),
            ShadDropdownMenuItem(
              shortcut: const ShadDropdownMenuShortcut(text: '⇧⌘P'),
              onSelect: () {},
              child: const Text('Profile'),
            ),
            ShadDropdownMenuCheckboxItem(
              defaultChecked: true,
              onChanged: (_) {},
              child: const Text('Status Bar'),
            ),
            ShadDropdownMenuSub(
              trigger: const ShadDropdownMenuSubTrigger(
                child: Text('Invite users'),
              ),
              content: ShadDropdownMenuSubContent(
                children: [
                  ShadDropdownMenuItem(
                    onSelect: () {},
                    child: const Text('Email'),
                  ),
                  ShadDropdownMenuItem(
                    onSelect: () {},
                    child: const Text('Copy Link'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'item',
      title: 'Item',
      category: 'Navigation & Menus',
      description: 'Versatile list item with media, title, description, and trailing actions.',
      builder: (_) => ShadItemGroup(
        children: [
          ShadItem(
            variant: ShadItemVariant.outline,
            onTap: () {},
            children: [
              const ShadItemMedia(
                variant: ShadItemMediaVariant.icon,
                child: ShadIcon(ShadIconData.checkCircle),
              ),
              const ShadItemContent(
                children: [
                  ShadItemTitle(text: 'Your profile has been verified.'),
                  ShadItemDescription(
                    text: 'Click to view your security checklist.',
                  ),
                ],
              ),
              ShadItemActions(
                children: [
                  ShadButton(
                    variant: ShadButtonVariant.outline,
                    size: ShadButtonSize.xs,
                    onPressed: () {},
                    child: const Text('View'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'menubar',
      title: 'Menubar',
      category: 'Navigation & Menus',
      description:
          'Persistent desktop menu bar with hover-across menu switching.',
      builder: (_) => ShadMenubar(
        children: [
          ShadMenubarMenu(
            value: 'file',
            trigger: const ShadMenubarTrigger(child: Text('File')),
            content: ShadMenubarContent(
              children: [
                ShadMenubarItem(
                  shortcut: const ShadMenubarShortcut(text: '⌘N'),
                  onSelect: () {},
                  child: const Text('New Tab'),
                ),
                ShadMenubarItem(
                  onSelect: () {},
                  child: const Text('New Window'),
                ),
              ],
            ),
          ),
          ShadMenubarMenu(
            value: 'edit',
            trigger: const ShadMenubarTrigger(child: Text('Edit')),
            content: ShadMenubarContent(
              children: [
                ShadMenubarItem(
                  shortcut: const ShadMenubarShortcut(text: '⌘Z'),
                  onSelect: () {},
                  child: const Text('Undo'),
                ),
                ShadMenubarItem(
                  shortcut: const ShadMenubarShortcut(text: '⌘Y'),
                  onSelect: () {},
                  child: const Text('Redo'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'navigation-menu',
      title: 'Navigation Menu',
      category: 'Navigation & Menus',
      description:
          'Website navigation links and rich dropdown content viewports.',
      builder: (_) => ShadNavigationMenu(
        children: [
          ShadNavigationMenuList(
            children: [
              ShadNavigationMenuItem(
                value: 'getting-started',
                trigger: const ShadNavigationMenuTrigger(
                  child: Text('Getting Started'),
                ),
                content: ShadNavigationMenuContent(
                  width: 280,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      ShadNavigationMenuLink(
                        active: true,
                        onTap: () {},
                        child: const Text('Introduction — Pure Flutter shadcn'),
                      ),
                      ShadNavigationMenuLink(
                        onTap: () {},
                        child: const Text('Theming & Dark Mode'),
                      ),
                    ],
                  ),
                ),
              ),
              ShadNavigationMenuItem(
                value: 'docs',
                child: ShadNavigationMenuLink(
                  onTap: () {},
                  child: const Text('Documentation'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'pagination',
      title: 'Pagination',
      category: 'Navigation & Menus',
      description: 'Page navigation with previous/next controls, active page, and ellipsis.',
      builder: (_) => const _PaginationShowcase(),
    ),
    ShowcaseEntry(
      id: 'sidebar',
      title: 'Sidebar',
      category: 'Navigation & Menus',
      description: 'Powering the responsive shell around this app! Collapses on desktop or opens as a Sheet below 768px.',
      builder: (context) {
        final scope = ShadSidebar.maybeOf(context);
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (scope != null) const ShadSidebarTrigger(),
            ShadBadge(
              variant: ShadBadgeVariant.outline,
              child: Text(
                scope == null
                    ? 'Standalone'
                    : (scope.isMobile
                          ? 'Mobile Sheet Mode (<768px)'
                          : 'Desktop Mode (${scope.state.name})'),
              ),
            ),
            const ShadMuted(
              'Press Ctrl+B / Cmd+B or resize window to test responsive mode.',
            ),
          ],
        );
      },
    ),
  ];
}

class _PaginationShowcase extends StatefulWidget {
  const _PaginationShowcase();

  @override
  State<_PaginationShowcase> createState() => _PaginationShowcaseState();
}

class _PaginationShowcaseState extends State<_PaginationShowcase> {
  int _page = 2;

  @override
  Widget build(BuildContext context) {
    return ShadPagination(
      children: [
        ShadPaginationContent(
          wrap: true,
          children: [
            ShadPaginationItem(
              child: ShadPaginationPrevious(
                disabled: _page <= 1,
                onTap: () => setState(() => _page--),
              ),
            ),
            for (var p = 1; p <= 3; p++)
              ShadPaginationItem(
                child: ShadPaginationLink(
                  isActive: _page == p,
                  onTap: () => setState(() => _page = p),
                  child: Text('$p'),
                ),
              ),
            const ShadPaginationItem(child: ShadPaginationEllipsis()),
            ShadPaginationItem(
              child: ShadPaginationNext(
                disabled: _page >= 3,
                onTap: () => setState(() => _page++),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
