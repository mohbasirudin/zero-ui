import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/untitled/components/carousel.dart';
import 'package:zero_ui/untitled/components/charts.dart';
import 'package:zero_ui/untitled/components/date_picker.dart';
import 'package:zero_ui/untitled/components/file_upload.dart';
import 'package:zero_ui/untitled/components/header_navigation.dart';
import 'package:zero_ui/untitled/components/nav_base.dart';
import 'package:zero_ui/untitled/components/sidebar_navigation.dart';
import 'package:zero_ui/untitled/components/pagination.dart';
import 'package:zero_ui/untitled/components/qr_code.dart';
import 'package:zero_ui/untitled/components/table.dart';
import 'package:zero_ui/untitled/components/tabs.dart';
import 'package:zero_ui/untitled/foundations/uui_icon.dart';
import 'package:zero_ui/untitled/theme/uui_theme.dart';

Widget _wrap(Widget child, {bool dark = false, double width = 1200}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: Size(width, 1600)),
        child: UuiTheme(
          data: dark ? UuiThemeData.dark() : UuiThemeData.light(),
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  double width, {
  bool dark = false,
}) async {
  tester.view.physicalSize = Size(width, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_wrap(child, dark: dark, width: width));
  await tester.pump(const Duration(milliseconds: 400));
}

class _Person {
  const _Person(this.id, this.name, this.role);
  final int id;
  final String name;
  final String role;
}

const _navItems = [
  UuiNavItem(id: '/', label: 'Home', icon: UuiIcon(UuiIcons.homeLine)),
  UuiNavItem(
    id: '/dashboard',
    label: 'Dashboard',
    icon: UuiIcon(UuiIcons.barChartSquare02),
    badge: 10,
    items: [
      UuiNavItem(id: '/dashboard/overview', label: 'Overview'),
      UuiNavItem(id: '/dashboard/reports', label: 'Reports'),
    ],
  ),
  UuiNavItem.divider(),
  UuiNavItem(
    id: '/projects',
    label: 'Projects',
    icon: UuiIcon(UuiIcons.layersThree01),
  ),
  UuiNavItem(
    id: '/docs',
    label: 'Docs',
    icon: UuiIcon(UuiIcons.bookOpen01),
    isExternal: true,
  ),
];

const _account = UuiNavAccount(
  id: 'olivia',
  name: 'Olivia Rhye',
  email: 'olivia@untitledui.com',
);

Widget _accountCard() => UuiNavAccountCard(
  account: _account,
  menu: UuiNavAccountMenu(
    accounts: const [_account],
    selectedAccountId: 'olivia',
    onAccountSelected: (_) {},
    onViewProfile: () {},
    onSignOut: () {},
    onAddAccount: () {},
  ),
);

Widget _sidebars() => SizedBox(
  height: 900,
  child: SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UuiSidebarNavigation.simple(
          logo: const Text('Logo'),
          items: _navItems,
          activeId: '/dashboard/overview',
          footerItems: const [
            UuiNavItem(
              id: '/settings',
              label: 'Settings',
              icon: UuiIcon(UuiIcons.settings01),
            ),
          ],
          featureCard: const Text('Feature'),
          account: _accountCard(),
        ),
        UuiSidebarNavigation.sectionDividers(
          items: _navItems,
          activeId: '/',
          account: _accountCard(),
        ),
        UuiSidebarNavigation.sectionSubheadings(
          sections: const [
            UuiNavSection(
              label: 'General',
              items: [UuiNavItem(id: '/', label: 'Home')],
            ),
            UuiNavSection(
              label: 'Projects',
              items: [UuiNavItem(id: '/p', label: 'All')],
            ),
          ],
          activeId: '/',
          onSearchPressed: () {},
        ),
        UuiSidebarNavigation.dualTier(items: _navItems, activeId: '/projects'),
        UuiSidebarNavigation.slim(
          items: _navItems.where((i) => !i.isDivider).toList(),
          activeId: '/',
          account: const UuiNavAccountAvatarButton(account: _account),
        ),
      ],
    ),
  ),
);

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const _a = <double>[
  600.0,
  620,
  630,
  650,
  600,
  700,
  680,
  720,
  760,
  800,
  780,
  820,
];
const _b = <double>[
  300.0,
  320,
  340,
  360,
  380,
  350,
  400,
  420,
  410,
  450,
  470,
  500,
];
const _pie = [
  UuiChartDatum(name: 'Series 1', value: 200),
  UuiChartDatum(name: 'Series 2', value: 350),
  UuiChartDatum(name: 'Series 3', value: 100),
  UuiChartDatum(name: 'Series 4', value: 250),
];

const _people = [
  _Person(1, 'Olivia Rhye', 'Product Designer'),
  _Person(2, 'Phoenix Baker', 'Product Manager'),
  _Person(3, 'Lana Steiner', 'Frontend Developer'),
];

void main() {
  test('pagination items collapse with ellipses', () {
    String show(int page, int total) =>
        uuiPaginationItems(page: page, total: total).join(' ');
    expect(show(1, 5), '[1] 2 3 4 5');
    expect(show(1, 10), '[1] 2 3 4 5 … 10');
    expect(show(5, 10), '1 … 4 [5] 6 … 10');
    expect(show(10, 10), '1 … 6 7 8 9 [10]');
  });

  test('QR matrix sizes follow the version', () {
    final m = UuiQrMatrix.encode('https://untitledui.com');
    expect(m.size, m.version * 4 + 17);
    // Finder pattern corners are dark.
    expect(m.isDark(0, 0), isTrue);
    expect(m.isDark(m.size - 1, 0), isTrue);
    expect(m.isDark(0, m.size - 1), isTrue);
  });

  Map<String, Widget> cases() => {
    'tabs': Column(
      spacing: 16,
      children: [
        for (final type in UuiTabsType.values)
          for (final size in UuiTabsSize.values)
            UuiTabs(
              type: type,
              size: size,
              orientation: type == UuiTabsType.line
                  ? Axis.vertical
                  : Axis.horizontal,
              items: const [
                UuiTabItem(
                  id: 'a',
                  label: 'My details',
                  icon: UuiIcon(UuiIcons.user01),
                ),
                UuiTabItem(id: 'b', label: 'Team', badge: '4'),
                UuiTabItem(id: 'c', label: 'Billing', isDisabled: true),
              ],
              panelBuilder: (_, id) => Text('Panel $id'),
            ),
        UuiTabList(
          type: UuiTabsType.underline,
          fullWidth: true,
          items: const [
            UuiTabItem(id: 1, label: 'One'),
            UuiTabItem(id: 2, label: 'Two'),
          ],
          selectedId: 1,
          onChanged: (_) {},
        ),
      ],
    ),
    'pagination': Column(
      spacing: 16,
      children: [
        for (final style in UuiPaginationStyle.values)
          UuiPagination(page: 5, total: 10, style: style, onPageChange: (_) {}),
        for (final align in UuiPaginationAlign.values) ...[
          UuiPaginationCardMinimal(
            page: 1,
            total: 10,
            align: align,
            onPageChange: (_) {},
            onPageSizeChange: (_) {},
          ),
          UuiPaginationButtonGroup(
            page: 3,
            total: 10,
            align: align,
            onPageChange: (_) {},
          ),
        ],
        for (final align in UuiPaginationAdvancedAlign.values)
          UuiPaginationCardAdvanced(
            page: 2,
            total: 10,
            align: align,
            onPageChange: (_) {},
          ),
        for (final size in UuiPaginationIndicatorSize.values) ...[
          UuiPaginationDot(page: 1, total: 3, size: size, onPageChange: (_) {}),
          UuiPaginationDot(
            page: 2,
            total: 3,
            size: size,
            framed: true,
            isBrand: true,
            onPageChange: (_) {},
          ),
          UuiPaginationLine(
            page: 1,
            total: 3,
            size: size,
            onPageChange: (_) {},
          ),
          UuiPaginationLine(
            page: 3,
            total: 3,
            size: size,
            framed: true,
            onPageChange: (_) {},
          ),
        ],
      ],
    ),
    'table': Column(
      spacing: 16,
      children: [
        for (final size in UuiTableSize.values)
          UuiTableCard(
            title: 'Team members',
            badge: '3 users',
            description: 'Manage your team members.',
            size: size,
            footer: UuiPagination(
              page: 1,
              total: 3,
              style: UuiPaginationStyle.cardDefault,
              onPageChange: (_) {},
            ),
            child: UuiTable<_Person>(
              rows: _people,
              rowKey: (p) => p.id,
              selectionMode: UuiTableSelectionMode.multiple,
              selectedKeys: const {2},
              onSelectionChange: (_) {},
              sort: const UuiTableSort('name', UuiSortDirection.ascending),
              onSortChange: (_) {},
              columns: [
                UuiTableColumn(
                  id: 'name',
                  label: 'Name',
                  allowsSorting: true,
                  flex: 2,
                  cellBuilder: (_, p) => Text(p.name),
                ),
                UuiTableColumn(
                  id: 'role',
                  label: 'Role',
                  tooltip: 'Job title',
                  cellBuilder: (_, p) => Text(p.role),
                ),
                UuiTableColumn(
                  id: 'actions',
                  width: 72,
                  cellBuilder: (_, _) => const UuiTableRowActionsDropdown(),
                ),
              ],
            ),
          ),
      ],
    ),
    'calendar': Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              UuiCalendar(
                value: DateTime(2025, 1, 10),
                onChanged: (_) {},
                highlightedDates: [DateTime(2025, 1, 20)],
              ),
              UuiRangeCalendar(
                value: UuiDateRange(
                  DateTime(2025, 1, 10),
                  DateTime(2025, 2, 3),
                ),
                onChanged: (_) {},
                presets: uuiDefaultDateRangePresets().take(3).toList(),
              ),
              UuiDatePicker(value: null, onChanged: (_) {}),
              UuiDateRangePicker(value: null, onChanged: (_) {}),
            ],
          ),
        ),
      ],
    ),
    'carousel': UuiCarousel(
      children: [
        for (final color in const [
          Color(0xFF7F56D9),
          Color(0xFF155EEF),
          Color(0xFF079455),
        ])
          ColoredBox(color: color),
      ],
    ),
    'file upload': UuiFileUpload(
      dropZone: UuiFileUploadDropZone(onUploadPressed: () {}, isInvalid: true),
      files: [
        for (final style in UuiFileListItemStyle.values) ...[
          UuiFileListItem(
            name: 'Tech design requirements.pdf',
            size: 200 * 1024,
            progress: 40,
            style: style,
            onDelete: () {},
          ),
          UuiFileListItem(
            name: 'Dashboard prototype.mp4',
            size: 16 * 1024 * 1024,
            progress: 100,
            style: style,
          ),
          UuiFileListItem(
            name: 'Prototype recording.fig',
            size: 4 * 1024 * 1024,
            progress: 80,
            failed: true,
            style: style,
            onRetry: () {},
          ),
        ],
        Wrap(
          children: [
            for (final t in [
              'pdf',
              'docx',
              'xlsx',
              'png',
              'zip',
              'mp3',
              'image/jpeg',
              null,
            ])
              for (final v in UuiFileIconVariant.values)
                UuiFileTypeIcon(type: t, variant: v),
          ],
        ),
      ],
    ),
    'sidebars': _sidebars(),
    'header nav': Column(
      children: [
        for (final type in UuiHeaderSecondaryType.values)
          for (final centered in [false, true])
            UuiHeaderNavigation(
              logo: const Text('Logo'),
              items: _navItems.where((i) => !i.isDivider).toList(),
              activeId: '/dashboard/reports',
              secondaryType: type,
              centered: centered,
              actions: [
                UuiNavButton(
                  icon: const UuiIcon(UuiIcons.bell01),
                  label: 'Notifications',
                  count: 2,
                  onPressed: () {},
                ),
                const UuiNavAccountAvatarButton(account: _account),
              ],
              mobileDrawerFooter: _accountCard(),
            ),
      ],
    ),
    'charts': Column(
      spacing: 16,
      children: [
        UuiLineChart(
          labels: _months,
          xAxisLabel: 'Month',
          yAxisLabel: 'Active users',
          series: [
            UuiChartSeries(name: 'Series 1', values: _a, fillArea: true),
            UuiChartSeries(name: 'Series 2', values: _b),
          ],
        ),
        for (final layout in UuiBarChartLayout.values)
          UuiBarChart(
            labels: _months,
            layout: layout,
            series: [
              UuiChartSeries(name: 'Series 1', values: _a),
              UuiChartSeries(name: 'Series 2', values: _b),
            ],
          ),
        Wrap(
          children: [
            for (final size in UuiPieChartSize.values)
              UuiPieChart(size: size, data: _pie),
            for (final size in UuiActivityGaugeSize.values)
              UuiActivityGauge(
                size: size,
                title: '1,000',
                subtitle: 'Active users',
                data: _pie.take(3).toList(),
              ),
          ],
        ),
        UuiRadarChart(
          axes: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          series: [
            UuiChartSeries(name: 'Series 1', values: _a.take(7).toList()),
            UuiChartSeries(name: 'Series 2', values: _b.take(7).toList()),
          ],
        ),
      ],
    ),
    'qr': Wrap(
      spacing: 16,
      children: [
        for (final size in UuiQrCodeSize.values) ...[
          UuiQrCode(value: 'https://untitledui.com', size: size),
          UuiQrCode(
            value: 'https://untitledui.com',
            size: size,
            scanning: true,
          ),
        ],
      ],
    ),
  };

  for (final width in [375.0, 820.0, 1280.0]) {
    for (final dark in [false, true]) {
      for (final entry in cases().entries) {
        testWidgets('${entry.key} @${width.toInt()} '
            '${dark ? 'dark' : 'light'}', (tester) async {
          await _pump(tester, entry.value, width, dark: dark);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('dual-tier sidebar reveals children on tap', (tester) async {
    UuiNavItem? navigated;
    await _pump(
      tester,
      SizedBox(
        height: 800,
        child: Row(
          children: [
            UuiSidebarNavigation.dualTier(
              items: _navItems,
              onNavigate: (i) => navigated = i,
            ),
          ],
        ),
      ),
      1280,
    );
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await tester.pump();
    expect(navigated?.id, '/dashboard/reports');
  });

  testWidgets('mobile drawer opens and navigates', (tester) async {
    UuiNavItem? navigated;
    await _pump(
      tester,
      SizedBox(
        height: 800,
        child: UuiSidebarLayout(
          mobileLogo: const Text('Logo'),
          sidebar: UuiSidebarNavigation.simple(
            items: _navItems,
            onNavigate: (i) => navigated = i,
            account: _accountCard(),
          ),
          body: const Text('Body'),
        ),
      ),
      375,
    );
    await tester.tap(
      find.byWidgetPredicate((w) => w is UuiIcon && w.icon == UuiIcons.menu02),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();
    expect(navigated?.id, '/dashboard/overview');
    expect(find.text('Overview'), findsNothing);
  });

  testWidgets('carousel advances with arrows', (tester) async {
    var index = 0;
    await _pump(
      tester,
      UuiCarousel(
        onIndexChanged: (i) => index = i,
        children: const [Text('A'), Text('B'), Text('C')],
      ),
      800,
    );
    await tester.tap(find.bySemanticsLabel('Next slide'));
    await tester.pumpAndSettle();
    expect(index, 1);
  });

  testWidgets('line chart shows a tooltip on hover', (tester) async {
    await _pump(
      tester,
      UuiLineChart(
        labels: _months,
        series: [UuiChartSeries(name: 'Users', values: _a)],
      ),
      800,
    );
    final box = tester.getRect(find.byType(UuiLineChart));
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: box.center);
    await gesture.moveTo(box.center + const Offset(1, 0));
    await tester.pump();
    expect(find.textContaining('Users: '), findsOneWidget);
    await gesture.removePointer();
  });

  test('file helpers', () {
    expect(uuiReadableFileSize(0), '0 KB');
    expect(uuiReadableFileSize(1536), '1 KB');
    expect(uuiReadableFileSize(5 * 1024 * 1024), '5 MB');
    expect(uuiIsFileTypeAccepted(fileName: 'a.PNG', accept: '.png'), isTrue);
    expect(
      uuiIsFileTypeAccepted(
        fileName: 'a',
        mimeType: 'image/jpeg',
        accept: 'image/*',
      ),
      isTrue,
    );
    expect(
      uuiIsFileTypeAccepted(
        fileName: 'a.pdf',
        mimeType: 'application/pdf',
        accept: 'image/*,.png',
      ),
      isFalse,
    );
  });

  testWidgets('tabs switch panels on tap and arrow keys', (tester) async {
    await _pump(
      tester,
      UuiTabs(
        items: const [
          UuiTabItem(id: 'a', label: 'Alpha'),
          UuiTabItem(id: 'b', label: 'Beta'),
        ],
        panelBuilder: (_, id) => Text('Panel $id'),
      ),
      800,
    );
    expect(find.text('Panel a'), findsOneWidget);
    await tester.tap(find.text('Beta'));
    await tester.pump();
    expect(find.text('Panel b'), findsOneWidget);
  });

  testWidgets('pagination navigates', (tester) async {
    var page = 5;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => UuiPagination(
          page: page,
          total: 10,
          onPageChange: (p) => setState(() => page = p),
        ),
      ),
      1200,
    );
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(page, 6);
    await tester.tap(find.text('10'));
    await tester.pump();
    expect(page, 10);
  });

  testWidgets('table selects rows and sorts', (tester) async {
    Set<Object> selected = {};
    UuiTableSort? sort;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => UuiTable<_Person>(
          rows: _people,
          rowKey: (p) => p.id,
          selectionMode: UuiTableSelectionMode.multiple,
          selectedKeys: selected,
          onSelectionChange: (s) => setState(() => selected = s),
          sort: sort,
          onSortChange: (s) => setState(() => sort = s),
          columns: [
            UuiTableColumn(
              id: 'name',
              label: 'Name',
              allowsSorting: true,
              cellBuilder: (_, p) => Text(p.name),
            ),
          ],
        ),
      ),
      1200,
    );
    await tester.tap(find.text('Phoenix Baker'));
    await tester.pump();
    expect(selected, {2});
    await tester.tap(find.text('Name'));
    await tester.pump();
    expect(sort, const UuiTableSort('name', UuiSortDirection.ascending));
    await tester.tap(find.text('Name'));
    await tester.pump();
    expect(sort?.direction, UuiSortDirection.descending);
  });

  testWidgets('range calendar selects start then end', (tester) async {
    UuiDateRange? range;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => UuiRangeCalendar(
          value:
              range ?? UuiDateRange(DateTime(2025, 3, 1), DateTime(2025, 3, 1)),
          visibleMonths: 1,
          onChanged: (r) => setState(() => range = r),
        ),
      ),
      1200,
    );
    await tester.tap(find.text('12'));
    await tester.pump();
    expect(range, isNull);
    await tester.tap(find.text('5'));
    await tester.pump();
    expect(range, UuiDateRange(DateTime(2025, 3, 5), DateTime(2025, 3, 12)));
  });

  for (final width in [375.0, 1280.0]) {
    testWidgets('date pickers open and apply @${width.toInt()}', (
      tester,
    ) async {
      DateTime? date;
      UuiDateRange? range;
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UuiDatePicker(
                value: date,
                onChanged: (d) => setState(() => date = d),
              ),
              const SizedBox(height: 600),
              UuiDateRangePicker(
                value: range,
                onChanged: (r) => setState(() => range = r),
              ),
            ],
          ),
        ),
        width,
      );
      await tester.tap(find.text('Select date'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Today'));
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      final now = DateTime.now();
      expect(date, DateTime(now.year, now.month, now.day));

      await tester.tap(find.text('Select dates'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Last week').first);
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(range, isNotNull);
    });
  }
}
