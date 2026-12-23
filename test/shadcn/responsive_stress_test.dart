import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/zero_ui.dart';

import 'test_helpers.dart';

/// Phone-width stress cases: long labels and many items must wrap, scroll,
/// or shrink instead of throwing RenderFlex overflow errors.
const long =
    'A very long label that will not fit on a small phone screen at all';

Map<String, Widget Function()> cases() => {
  'tabs': () => ShadTabs(
    defaultValue: 't0',
    children: [
      ShadTabsList(
        children: [
          for (var i = 0; i < 7; i++)
            ShadTabsTrigger(value: 't$i', child: Text('Tab number $i')),
        ],
      ),
    ],
  ),
  'breadcrumb': () => ShadBreadcrumb(
    children: [
      ShadBreadcrumbList(
        children: [
          for (var i = 0; i < 6; i++) ...[
            ShadBreadcrumbItem(
              child: ShadBreadcrumbLink(
                onTap: () {},
                child: Text('Section $i'),
              ),
            ),
            if (i < 5) const ShadBreadcrumbSeparator(),
          ],
        ],
      ),
    ],
  ),
  'menubar': () => ShadMenubar(
    children: [
      for (var i = 0; i < 7; i++)
        ShadMenubarMenu(
          trigger: ShadMenubarTrigger(child: Text('Menu $i')),
          content: const ShadMenubarContent(children: [Text('x')]),
        ),
    ],
  ),
  'bubble': () =>
      const ShadBubble(content: ShadBubbleContent(text: '$long $long')),
  'message': () => const ShadMessage(
    content: ShadMessageContent(child: Text('$long $long')),
  ),
  'item': () => ShadItem(
    children: [
      const ShadItemContent(
        children: [
          ShadItemTitle(text: long),
          ShadItemDescription(text: long),
        ],
      ),
      ShadItemActions(
        children: [
          ShadButton(onPressed: () {}, child: const Text('Action one')),
          ShadButton(onPressed: () {}, child: const Text('Action two')),
        ],
      ),
    ],
  ),
  'alert': () => ShadAlert(
    icon: const ShadIcon(ShadIconData.info),
    title: const ShadAlertTitle(child: Text(long)),
    description: const ShadAlertDescription(child: Text(long)),
    action: ShadButton(onPressed: () {}, child: const Text('Undo action')),
  ),
  'card': () => ShadCard(
    header: ShadCardHeader(
      title: const ShadCardTitle(child: Text(long)),
      description: const ShadCardDescription(child: Text(long)),
      action: ShadCardAction(
        child: ShadButton(onPressed: () {}, child: const Text('Action')),
      ),
    ),
    footer: ShadCardFooter(
      children: [
        ShadButton(onPressed: () {}, child: const Text('Cancel changes')),
        ShadButton(onPressed: () {}, child: const Text('Save all changes')),
        ShadButton(onPressed: () {}, child: const Text('Publish')),
      ],
    ),
  ),
  'kbd': () => const ShadKbdGroup(
    children: [
      ShadKbd(child: Text('Ctrl')),
      ShadKbd(child: Text('Shift')),
      ShadKbd(child: Text('Alt')),
      ShadKbd(child: Text('Delete')),
      ShadKbd(child: Text('Escape')),
      ShadKbd(child: Text('Backspace')),
    ],
  ),
  'otp8': () => ShadInputOTP(
    maxLength: 8,
    children: [
      ShadInputOTPGroup(
        children: [for (var i = 0; i < 4; i++) ShadInputOTPSlot(index: i)],
      ),
      const ShadInputOTPSeparator(),
      ShadInputOTPGroup(
        children: [for (var i = 4; i < 8; i++) ShadInputOTPSlot(index: i)],
      ),
    ],
  ),
  'datatable': () => ShadDataTable<Map<String, Object>>(
    data: const [
      {
        'a': 'alpha@example.com',
        'b': 'Pending',
        'c': 316.0,
        'd': 'Long column value',
        'e': 'More',
      },
    ],
    selectable: true,
    filterable: true,
    showColumnVisibility: true,
    showPagination: true,
    columns: [
      for (final k in ['a', 'b', 'c', 'd', 'e'])
        ShadDataColumn<Map<String, Object>>(
          id: k,
          header: 'Column $k header',
          sortable: true,
          accessor: (r) => r[k],
        ),
    ],
  ),
  'chart': () => ShadChartContainer(
    height: 200,
    config: {
      for (var i = 0; i < 6; i++)
        's$i': ShadChartSeriesConfig(
          label: 'Series number $i',
          color: const Color(0xFF2563EB),
        ),
    },
    child: ShadBarChart(
      data: [
        for (final m in [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
        ])
          ShadChartDataPoint(
            label: m,
            values: {for (var i = 0; i < 6; i++) 's$i': 100.0 + i},
          ),
      ],
      showLegend: true,
      showGrid: true,
    ),
  ),
  'buttongroup-input': () => ShadButtonGroup(
    children: [
      ShadButton(onPressed: () {}, child: const Text('Left')),
      const Expanded(child: ShadInput(placeholder: 'Search')),
      ShadButton(onPressed: () {}, child: const Text('Go')),
    ],
  ),
  'select-long': () => const ShadSelect<String>(
    trigger: ShadSelectTrigger(
      child: ShadSelectValue<String>(placeholder: long),
    ),
    content: ShadSelectContent(children: []),
  ),
};

void main() {
  testWidgets('item wraps actions below content on phones', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await pumpShadApp(
      tester,
      SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: cases()['item']!(),
      ),
    );
    final title = tester.getRect(find.text(long).first);
    final action = tester.getRect(find.text('Action one'));
    expect(action.top, greaterThan(title.bottom));

    tester.view.physicalSize = const Size(1280, 700);
    await tester.pump();
    final wideTitle = tester.getRect(find.text(long).first);
    final wideAction = tester.getRect(find.text('Action one'));
    expect(wideAction.left, greaterThan(wideTitle.right));
  });

  for (final e in cases().entries) {
    for (final w in [320.0, 390.0]) {
      testWidgets('${e.key} fits a ${w.toInt()}px wide phone', (tester) async {
        tester.view.physicalSize = Size(w, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await pumpShadApp(
          tester,
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: e.value(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
      });
    }
  }
}
