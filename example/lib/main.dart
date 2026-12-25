import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';

import 'pages/ai_chat_code_page.dart';
import 'pages/core_primitives_page.dart';
import 'pages/data_dates_charts_page.dart';
import 'pages/form_controls_page.dart';
import 'pages/navigation_menus_page.dart';
import 'pages/overlays_disclosure_page.dart';
import 'pages/untitled_pages.dart';
import 'widgets/showcase_section.dart';

void main() {
  runApp(const ZeroUiExampleApp());
}

class _GalleryCategory {
  const _GalleryCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.entries,
  });

  final String id;
  final String label;
  final ShadIconData icon;
  final List<ShowcaseEntry> entries;
}

/// The widget collections shipped by `zero_ui`.
enum GalleryLibrary {
  shadcn('shadcn/ui', 'Shadcn Gallery', 'shadcn', ShadIconData.code),
  untitled(
    'Untitled UI',
    'Untitled UI Gallery',
    'Untitled UI',
    ShadIconData.circleDot,
  );

  const GalleryLibrary(this.label, this.title, this.shortName, this.icon);

  final String label;
  final String title;
  final String shortName;
  final ShadIconData icon;
}

class ZeroUiExampleApp extends StatefulWidget {
  const ZeroUiExampleApp({super.key});

  @override
  State<ZeroUiExampleApp> createState() => _ZeroUiExampleAppState();
}

class _ZeroUiExampleAppState extends State<ZeroUiExampleApp> {
  bool _isDark = false;
  bool _isRtl = false;
  GalleryLibrary _library = GalleryLibrary.shadcn;
  String _selectedCategoryId = 'all';
  String _searchQuery = '';
  double? _previewMaxWidth;

  late final List<_GalleryCategory> _shadcnCategories = [
    _GalleryCategory(
      id: 'core',
      label: 'Core & Layout',
      icon: ShadIconData.slidersHorizontal,
      entries: buildCorePrimitivesEntries(),
    ),
    _GalleryCategory(
      id: 'forms',
      label: 'Forms & Inputs',
      icon: ShadIconData.checkCircle,
      entries: buildFormControlsEntries(),
    ),
    _GalleryCategory(
      id: 'overlays',
      label: 'Overlays & Disclosure',
      icon: ShadIconData.externalLink,
      entries: buildOverlaysDisclosureEntries(),
    ),
    _GalleryCategory(
      id: 'navigation',
      label: 'Navigation & Menus',
      icon: ShadIconData.panelLeft,
      entries: buildNavigationMenusEntries(),
    ),
    _GalleryCategory(
      id: 'data',
      label: 'Data, Dates & Charts',
      icon: ShadIconData.calendar,
      entries: buildDataDatesChartsEntries(),
    ),
    _GalleryCategory(
      id: 'ai',
      label: 'AI, Chat & Code',
      icon: ShadIconData.terminal,
      entries: buildAiChatCodeEntries(),
    ),
  ];

  late final List<_GalleryCategory> _untitledCategories = [
    _GalleryCategory(
      id: 'uui-actions',
      label: 'Buttons & Actions',
      icon: ShadIconData.circleDot,
      entries: buildUntitledActionsEntries(),
    ),
    _GalleryCategory(
      id: 'uui-forms',
      label: 'Forms & Inputs',
      icon: ShadIconData.checkCircle,
      entries: buildUntitledFormsEntries(),
    ),
    _GalleryCategory(
      id: 'uui-display',
      label: 'Display & Feedback',
      icon: ShadIconData.image,
      entries: buildUntitledDisplayEntries(),
    ),
    _GalleryCategory(
      id: 'uui-navigation',
      label: 'Navigation',
      icon: ShadIconData.panelLeft,
      entries: buildUntitledNavigationEntries(),
    ),
    _GalleryCategory(
      id: 'uui-data',
      label: 'Data & Charts',
      icon: ShadIconData.calendar,
      entries: buildUntitledDataEntries(),
    ),
  ];

  List<_GalleryCategory> _categoriesOf(GalleryLibrary library) =>
      switch (library) {
        GalleryLibrary.shadcn => _shadcnCategories,
        GalleryLibrary.untitled => _untitledCategories,
      };

  List<_GalleryCategory> get _categories => _categoriesOf(_library);

  int _countOf(GalleryLibrary library) =>
      _categoriesOf(library).fold(0, (sum, c) => sum + c.entries.length);

  void _closeMobileSidebar(BuildContext context) {
    final scope = ShadSidebar.maybeOf(context);
    if (scope != null && scope.isMobile) scope.setOpenMobile(false);
  }

  List<ShowcaseEntry> get _allEntries => [
    for (final cat in _categories) ...cat.entries,
  ];

  List<ShowcaseEntry> get _visibleEntries {
    final base = _selectedCategoryId == 'all'
        ? _allEntries
        : _categories
              .firstWhere(
                (c) => c.id == _selectedCategoryId,
                orElse: () => _categories.first,
              )
              .entries;

    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return base;
    return base
        .where(
          (e) =>
              e.title.toLowerCase().contains(q) ||
              e.id.toLowerCase().contains(q) ||
              e.description.toLowerCase().contains(q) ||
              e.category.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _isDark
        ? const ShadThemeData.dark()
        : const ShadThemeData.light();
    final dir = _isRtl ? TextDirection.rtl : TextDirection.ltr;

    return ShadTheme(
      data: theme,
      child: UuiTheme(
        data: _isDark ? UuiThemeData.dark() : UuiThemeData.light(),
        child: ShadDirectionProvider(
          dir: dir,
          child: WidgetsApp(
            color: theme.colors.primary,
            title: 'zero_ui Showcase',
            pageRouteBuilder:
                <T>(RouteSettings settings, WidgetBuilder builder) {
                  return PageRouteBuilder<T>(
                    settings: settings,
                    pageBuilder: (context, _, _) => builder(context),
                  );
                },
            builder: (context, child) {
              return Directionality(
                textDirection: dir,
                child: DefaultTextStyle(
                  style: theme.typography.resolve(
                    theme.typography.body,
                    color: theme.colors.foreground,
                  ),
                  child: ColoredBox(
                    color: theme.colors.background,
                    child: ShadToaster(
                      position: ShadToastPosition.bottomRight,
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              );
            },
            home: Builder(
              builder: (context) {
                final visible = _visibleEntries;
                final viewportWidth =
                    MediaQuery.maybeSizeOf(context)?.width ?? 1024.0;
                final totalCount = _allEntries.length;

                return ShadSidebarProvider(
                  defaultOpen: true,
                  children: [
                    ShadSidebar(
                      collapsible: ShadSidebarCollapsible.icon,
                      header: const ShadSidebarHeader(
                        child: Row(
                          spacing: 8,
                          children: [
                            ShadIcon(ShadIconData.code, size: 18),
                            Expanded(
                              child: Text(
                                'zero_ui',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                      content: ShadSidebarContent(
                        children: [
                          ShadSidebarGroup(
                            children: [
                              const ShadSidebarGroupLabel(text: 'Library'),
                              ShadSidebarMenu(
                                children: [
                                  for (final library in GalleryLibrary.values)
                                    ShadSidebarMenuItem(
                                      children: [
                                        ShadSidebarMenuButton(
                                          isActive: _library == library,
                                          tooltip: library.label,
                                          leading: ShadIcon(
                                            library.icon,
                                            size: 16,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _library = library;
                                              _selectedCategoryId = 'all';
                                            });
                                            _closeMobileSidebar(context);
                                          },
                                          child: Text(library.label),
                                        ),
                                        ShadSidebarMenuBadge(
                                          text: '${_countOf(library)}',
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const ShadSidebarSeparator(),
                          ShadSidebarGroup(
                            children: [
                              ShadSidebarGroupLabel(
                                text: '${_library.label} components',
                              ),
                              ShadSidebarMenu(
                                children: [
                                  ShadSidebarMenuItem(
                                    children: [
                                      ShadSidebarMenuButton(
                                        isActive: _selectedCategoryId == 'all',
                                        tooltip: 'All Components',
                                        leading: const ShadIcon(
                                          ShadIconData.globe,
                                          size: 16,
                                        ),
                                        onPressed: () {
                                          setState(
                                            () => _selectedCategoryId = 'all',
                                          );
                                          _closeMobileSidebar(context);
                                        },
                                        child: const Text('All Components'),
                                      ),
                                      ShadSidebarMenuBadge(text: '$totalCount'),
                                    ],
                                  ),
                                  for (final cat in _categories)
                                    ShadSidebarMenuItem(
                                      children: [
                                        ShadSidebarMenuButton(
                                          isActive:
                                              _selectedCategoryId == cat.id,
                                          tooltip: cat.label,
                                          leading: ShadIcon(cat.icon, size: 16),
                                          onPressed: () {
                                            setState(
                                              () =>
                                                  _selectedCategoryId = cat.id,
                                            );
                                            _closeMobileSidebar(context);
                                          },
                                          child: Text(cat.label),
                                        ),
                                        ShadSidebarMenuBadge(
                                          text: '${cat.entries.length}',
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      footer: ShadSidebarFooter(
                        child: ShadMuted(
                          '$totalCount ${_library.shortName} widgets',
                        ),
                      ),
                    ),
                    ShadSidebarInset(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _TopToolbar(
                            library: _library,
                            viewportWidth: viewportWidth,
                            visibleCount: visible.length,
                            totalCount: totalCount,
                            isDark: _isDark,
                            isRtl: _isRtl,
                            previewMaxWidth: _previewMaxWidth,
                            onSearchChanged: (q) =>
                                setState(() => _searchQuery = q),
                            onToggleDark: () =>
                                setState(() => _isDark = !_isDark),
                            onToggleRtl: () => setState(() => _isRtl = !_isRtl),
                            onPreviewWidthChanged: (w) =>
                                setState(() => _previewMaxWidth = w),
                          ),
                          const ShadSeparator(),
                          Expanded(
                            child: ShadScrollArea(
                              key: ValueKey(_library),
                              padding: const EdgeInsets.all(16),
                              child: visible.isEmpty
                                  ? ShadEmpty(
                                      bordered: true,
                                      children: [
                                        const ShadEmptyHeader(
                                          children: [
                                            ShadEmptyMedia(
                                              variant:
                                                  ShadEmptyMediaVariant.icon,
                                              child: ShadIcon(
                                                ShadIconData.search,
                                              ),
                                            ),
                                            ShadEmptyTitle(
                                              text: 'No matching widgets',
                                            ),
                                            ShadEmptyDescription(
                                              text: 'Try clearing or changing your search query.',
                                            ),
                                          ],
                                        ),
                                      ],
                                    )
                                  : Center(
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth:
                                              _previewMaxWidth ??
                                              double.infinity,
                                        ),
                                        child: LayoutBuilder(
                                          builder: (context, constraints) {
                                            final twoColumns =
                                                constraints.maxWidth >= 900;
                                            if (!twoColumns) {
                                              return Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                spacing: 16,
                                                children: [
                                                  for (final entry in visible)
                                                    ShowcaseSection(
                                                      key: ValueKey(entry.id),
                                                      entry: entry,
                                                    ),
                                                ],
                                              );
                                            }

                                            final cardWidth =
                                                (constraints.maxWidth - 16) / 2;
                                            return Wrap(
                                              spacing: 16,
                                              runSpacing: 16,
                                              children: [
                                                for (final entry in visible)
                                                  SizedBox(
                                                    width: cardWidth,
                                                    child: ShowcaseSection(
                                                      key: ValueKey(entry.id),
                                                      entry: entry,
                                                    ),
                                                  ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TopToolbar extends StatelessWidget {
  const _TopToolbar({
    required this.library,
    required this.viewportWidth,
    required this.visibleCount,
    required this.totalCount,
    required this.isDark,
    required this.isRtl,
    required this.previewMaxWidth,
    required this.onSearchChanged,
    required this.onToggleDark,
    required this.onToggleRtl,
    required this.onPreviewWidthChanged,
  });

  final GalleryLibrary library;
  final double viewportWidth;
  final int visibleCount;
  final int totalCount;
  final bool isDark;
  final bool isRtl;
  final double? previewMaxWidth;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onToggleDark;
  final VoidCallback onToggleRtl;
  final ValueChanged<double?> onPreviewWidthChanged;

  @override
  Widget build(BuildContext context) {
    final sizeLabel = viewportWidth < 768
        ? 'Mobile'
        : (viewportWidth < 1024 ? 'Tablet' : 'Desktop');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const ShadSidebarTrigger(),
              ShadLarge(library.title),
              ShadBadge(
                variant: ShadBadgeVariant.outline,
                child: Text('$visibleCount / $totalCount'),
              ),
              ShadBadge(
                variant: ShadBadgeVariant.secondary,
                child: Text('${viewportWidth.round()}px • $sizeLabel'),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: ShadInput(
                  placeholder: 'Search $totalCount widgets...',
                  leading: const ShadIcon(ShadIconData.search, size: 14),
                  onChanged: onSearchChanged,
                ),
              ),
              ShadButtonGroup(
                children: [
                  ShadButton(
                    size: ShadButtonSize.xs,
                    variant: previewMaxWidth == null
                        ? ShadButtonVariant.defaultVariant
                        : ShadButtonVariant.outline,
                    onPressed: () => onPreviewWidthChanged(null),
                    child: const Text('Full'),
                  ),
                  ShadButton(
                    size: ShadButtonSize.xs,
                    variant: previewMaxWidth == 390
                        ? ShadButtonVariant.defaultVariant
                        : ShadButtonVariant.outline,
                    onPressed: () => onPreviewWidthChanged(390),
                    child: const Text('390px'),
                  ),
                  ShadButton(
                    size: ShadButtonSize.xs,
                    variant: previewMaxWidth == 768
                        ? ShadButtonVariant.defaultVariant
                        : ShadButtonVariant.outline,
                    onPressed: () => onPreviewWidthChanged(768),
                    child: const Text('768px'),
                  ),
                ],
              ),
              ShadButton(
                variant: ShadButtonVariant.outline,
                size: ShadButtonSize.sm,
                onPressed: onToggleDark,
                child: Text(isDark ? 'Light' : 'Dark'),
              ),
              ShadButton(
                variant: ShadButtonVariant.outline,
                size: ShadButtonSize.sm,
                onPressed: onToggleRtl,
                child: Text(isRtl ? 'LTR' : 'RTL'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
