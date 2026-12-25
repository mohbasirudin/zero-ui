import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/zero_ui.dart';

import 'test_helpers.dart';

/// Window sizes used to verify overlays on phones, landscape phones, and
/// desktop/web windows.
const _phone = Size(320, 568);
const _landscape = Size(640, 360);
const _desktop = Size(1280, 800);

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _expectInside(WidgetTester tester, Finder finder, Size size) {
  final rect = tester.getRect(finder);
  final screen = Offset.zero & size;
  expect(
    rect.left >= screen.left - 0.5 &&
        rect.top >= screen.top - 0.5 &&
        rect.right <= screen.right + 0.5 &&
        rect.bottom <= screen.bottom + 0.5,
    isTrue,
    reason: '$rect should be inside $screen',
  );
}

List<Widget> _lines(int count) => [
  for (var i = 0; i < count; i++) Text('Line $i of long content'),
];

void main() {
  group('ShadBreakpoints', () {
    test('resolves Tailwind size classes', () {
      expect(ShadScreenSize.fromWidth(320), ShadScreenSize.xs);
      expect(ShadScreenSize.fromWidth(640), ShadScreenSize.sm);
      expect(ShadScreenSize.fromWidth(800), ShadScreenSize.md);
      expect(ShadScreenSize.fromWidth(1100), ShadScreenSize.lg);
      expect(ShadScreenSize.fromWidth(1300), ShadScreenSize.xl);
      expect(ShadScreenSize.fromWidth(1600), ShadScreenSize.xxl);
      expect(shadResponsiveValueFor(ShadScreenSize.lg, xs: 1, md: 2, xl: 4), 2);
      expect(shadResponsiveValueFor(ShadScreenSize.xs, xs: 1, md: 2), 1);
    });

    testWidgets('ShadResponsiveBuilder uses parent constraints', (
      tester,
    ) async {
      await _setSize(tester, _desktop);
      ShadScreenSize? seen;
      await pumpShadApp(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 500,
            child: ShadResponsiveBuilder(
              builder: (context, size) {
                seen = size;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(seen, ShadScreenSize.xs);
    });
  });

  group('inline controls shrink-wrap like CSS inline-flex', () {
    testWidgets('button, toggle, and group text size to their content', (
      tester,
    ) async {
      await _setSize(tester, _desktop);
      for (final widget in <Widget>[
        ShadButton(onPressed: () {}, child: const Text('Go')),
        const ShadToggle(child: Text('B')),
        const ShadButtonGroupText(child: Text('t')),
      ]) {
        await pumpShadApp(
          tester,
          Center(
            child: KeyedSubtree(key: const ValueKey('w'), child: widget),
          ),
        );
        final size = tester.getSize(find.byKey(const ValueKey('w')));
        expect(size.width, lessThan(120), reason: '$widget');
        expect(size.height, lessThan(60), reason: '$widget');
      }
    });
  });

  for (final size in [_phone, _landscape]) {
    group('overlays at ${size.width.toInt()}x${size.height.toInt()}', () {
      testWidgets('popover near the bottom-right corner stays on screen', (
        tester,
      ) async {
        await _setSize(tester, size);
        await pumpShadApp(
          tester,
          Align(
            alignment: Alignment.bottomRight,
            child: ShadPopover(
              defaultOpen: true,
              trigger: const ShadButton(child: Text('Open')),
              content: ShadPopoverContent(
                key: const ValueKey('popup'),
                width: 288,
                children: _lines(20),
              ),
            ),
          ),
        );
        _expectInside(tester, find.byKey(const ValueKey('popup')), size);
      });

      testWidgets('dropdown menu with many items stays on screen', (
        tester,
      ) async {
        await _setSize(tester, size);
        await pumpShadApp(
          tester,
          Align(
            alignment: Alignment.bottomCenter,
            child: ShadDropdownMenu(
              defaultOpen: true,
              trigger: const ShadDropdownMenuTrigger(
                child: ShadButton(child: Text('Menu')),
              ),
              content: ShadDropdownMenuContent(
                key: const ValueKey('menu'),
                children: [
                  for (var i = 0; i < 30; i++)
                    ShadDropdownMenuItem(
                      onSelect: () {},
                      child: Text('Item $i'),
                    ),
                ],
              ),
            ),
          ),
        );
        _expectInside(tester, find.byKey(const ValueKey('menu')), size);
      });

      testWidgets('two-month range picker fits without overflow', (
        tester,
      ) async {
        await _setSize(tester, size);
        await pumpShadApp(
          tester,
          const Align(
            alignment: Alignment.topLeft,
            child: ShadDateRangePicker(defaultOpen: true, numberOfMonths: 2),
          ),
        );
        await tester.pump();
        expect(find.byType(ShadCalendar), findsOneWidget);
        // The popover surface stays on screen; the stacked months scroll
        // inside it when taller than the viewport.
        _expectInside(tester, find.byType(ShadPopoverContent), size);
      });

      testWidgets('dialog with long content scrolls instead of overflowing', (
        tester,
      ) async {
        await _setSize(tester, size);
        await pumpShadApp(
          tester,
          ShadDialog(
            defaultOpen: true,
            trigger: const ShadDialogTrigger(
              child: ShadButton(child: Text('Open')),
            ),
            content: ShadDialogContent(
              key: const ValueKey('dialog'),
              header: const ShadDialogHeader(
                title: ShadDialogTitle(child: Text('Title')),
              ),
              footer: ShadDialogFooter(
                children: [
                  ShadButton(onPressed: () {}, child: const Text('Save')),
                ],
              ),
              children: _lines(40),
            ),
          ),
        );
        await tester.pumpAndSettle();
        _expectInside(tester, find.byKey(const ValueKey('dialog')), size);
      });

      testWidgets('side sheet with long content scrolls', (tester) async {
        await _setSize(tester, size);
        await pumpShadApp(
          tester,
          ShadSheet(
            defaultOpen: true,
            trigger: const ShadSheetTrigger(
              child: ShadButton(child: Text('Open')),
            ),
            content: ShadSheetContent(
              key: const ValueKey('sheet'),
              header: const ShadSheetHeader(
                title: ShadSheetTitle(child: Text('Settings')),
              ),
              footer: ShadSheetFooter(
                children: [
                  ShadButton(onPressed: () {}, child: const Text('Save')),
                ],
              ),
              children: _lines(60),
            ),
          ),
        );
        await tester.pumpAndSettle();
        _expectInside(tester, find.byKey(const ValueKey('sheet')), size);
        _expectInside(tester, find.text('Save'), size);
      });

      testWidgets('bottom drawer with long content scrolls', (tester) async {
        await _setSize(tester, size);
        await pumpShadApp(
          tester,
          ShadDrawer(
            defaultOpen: true,
            trigger: const ShadDrawerTrigger(
              child: ShadButton(child: Text('Open')),
            ),
            content: ShadDrawerContent(
              key: const ValueKey('drawer'),
              header: const ShadDrawerHeader(
                title: ShadDrawerTitle(child: Text('Drawer')),
              ),
              children: _lines(60),
            ),
          ),
        );
        await tester.pumpAndSettle();
        _expectInside(tester, find.byKey(const ValueKey('drawer')), size);
      });

      testWidgets('pagination with many pages does not overflow', (
        tester,
      ) async {
        await _setSize(tester, size);
        await pumpShadApp(
          tester,
          Center(
            child: ShadPagination(
              children: [
                ShadPaginationPrevious(onTap: () {}),
                for (var i = 1; i <= 12; i++)
                  ShadPaginationLink(
                    isActive: i == 1,
                    onTap: () {},
                    child: Text('$i'),
                  ),
                ShadPaginationNext(onTap: () {}),
              ],
            ),
          ),
        );
        // Any RenderFlex overflow fails the test automatically.
        expect(find.text('12'), findsOneWidget);
      });
    });
  }

  testWidgets('alert dialog footer stacks below sm and is a row above', (
    tester,
  ) async {
    Future<(Rect, Rect)> measure(Size size) async {
      await _setSize(tester, size);
      await pumpShadApp(
        tester,
        ShadAlertDialog(
          defaultOpen: true,
          trigger: const ShadAlertDialogTrigger(
            child: ShadButton(child: Text('Open')),
          ),
          content: const ShadAlertDialogContent(
            header: ShadAlertDialogHeader(
              title: ShadAlertDialogTitle(child: Text('Delete?')),
            ),
            footer: ShadAlertDialogFooter(
              children: [
                ShadAlertDialogCancel(child: Text('Cancel')),
                ShadAlertDialogAction(child: Text('Continue')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (
        tester.getRect(find.text('Cancel')),
        tester.getRect(find.text('Continue')),
      );
    }

    final (cancelPhone, actionPhone) = await measure(_phone);
    // flex-col-reverse: primary action on top, cancel below.
    expect(actionPhone.top, lessThan(cancelPhone.top));

    final (cancelDesktop, actionDesktop) = await measure(_desktop);
    expect(cancelDesktop.top, closeTo(actionDesktop.top, 1.0));
    expect(cancelDesktop.left, lessThan(actionDesktop.left));
  });
}
