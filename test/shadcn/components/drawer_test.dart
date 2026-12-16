import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/drawer.dart';

import '../test_helpers.dart';

void main() {
  group('ShadDrawer', () {
    testWidgets(
      'opens via trigger, dismisses via close button, barrier tap, and Escape',
      (tester) async {
        final changes = <bool>[];

        await pumpShadApp(
          tester,
          Center(
            child: ShadDrawer(
              onOpenChange: changes.add,
              trigger: const ShadDrawerTrigger(
                child: ShadButton(
                  variant: ShadButtonVariant.outline,
                  child: Text('Open Drawer'),
                ),
              ),
              content: const ShadDrawerContent(
                children: [
                  ShadDrawerHeader(
                    title: ShadDrawerTitle(child: Text('Pick a delivery time')),
                    description: ShadDrawerDescription(
                      child: Text('We will prepare your order soon.'),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Standard delivery'),
                  ),
                  ShadDrawerFooter(
                    children: [
                      ShadDrawerClose(
                        child: ShadButton(
                          variant: ShadButtonVariant.outline,
                          child: Text('Cancel'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Pick a delivery time'), findsNothing);

        // Open via trigger and close via ShadDrawerClose.
        await tester.tap(find.text('Open Drawer'));
        await tester.pumpAndSettle();
        expect(find.text('Pick a delivery time'), findsOneWidget);
        expect(find.byType(ShadDrawerHandle), findsOneWidget);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text('Pick a delivery time'), findsNothing);

        // Open and close via barrier tap.
        await tester.tap(find.text('Open Drawer'));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(find.text('Pick a delivery time'), findsNothing);

        // Open and close via Escape.
        await tester.tap(find.text('Open Drawer'));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Pick a delivery time'), findsNothing);

        expect(changes, [true, false, true, false, true, false]);
      },
    );

    testWidgets('supports all 4 directions and showHandle toggle', (
      tester,
    ) async {
      for (final dir in ShadDrawerDirection.values) {
        await pumpShadApp(
          tester,
          ShadDrawer(
            defaultOpen: true,
            direction: dir,
            showHandle: dir == ShadDrawerDirection.bottom,
            content: const ShadDrawerContent(
              key: ValueKey('drawer-surface'),
              children: [
                ShadDrawerHeader(
                  title: ShadDrawerTitle(child: Text('Directional Drawer')),
                ),
              ],
            ),
          ),
        );

        final rect = tester.getRect(
          find.byKey(const ValueKey('drawer-surface')),
        );
        switch (dir) {
          case ShadDrawerDirection.bottom:
            expect(rect.bottom, closeTo(600.0, 1.0));
            expect(find.byType(ShadDrawerHandle), findsOneWidget);
          case ShadDrawerDirection.top:
            expect(rect.top, closeTo(0.0, 1.0));
            expect(find.byType(ShadDrawerHandle), findsNothing);
          case ShadDrawerDirection.left:
            expect(rect.left, closeTo(0.0, 1.0));
          case ShadDrawerDirection.right:
            expect(rect.right, closeTo(800.0, 1.0));
        }
      }
    });

    testWidgets('supports drag-to-dismiss and rebounds on short drag', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const ShadDrawer(
          defaultOpen: true,
          direction: ShadDrawerDirection.bottom,
          content: ShadDrawerContent(
            key: ValueKey('drag-drawer'),
            height: 240,
            children: [
              ShadDrawerHeader(
                title: ShadDrawerTitle(child: Text('Draggable Drawer')),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Draggable Drawer'), findsOneWidget);

      // Small downward drag rebounds and keeps drawer open.
      await tester.drag(
        find.byKey(const ValueKey('drag-drawer')),
        const Offset(0, 20),
      );
      await tester.pumpAndSettle();
      expect(find.text('Draggable Drawer'), findsOneWidget);

      // Large downward drag dismisses drawer.
      await tester.drag(
        find.byKey(const ValueKey('drag-drawer')),
        const Offset(0, 160),
      );
      await tester.pumpAndSettle();
      expect(find.text('Draggable Drawer'), findsNothing);

      // Left drawer dismisses on leftward drag.
      await pumpShadApp(
        tester,
        const ShadDrawer(
          key: ValueKey('left-drawer-root'),
          defaultOpen: true,
          direction: ShadDrawerDirection.left,
          content: ShadDrawerContent(
            key: ValueKey('left-drag-drawer'),
            width: 240,
            children: [
              ShadDrawerHeader(
                title: ShadDrawerTitle(child: Text('Left Draggable')),
              ),
            ],
          ),
        ),
      );
      expect(find.text('Left Draggable'), findsOneWidget);
      await tester.drag(
        find.byKey(const ValueKey('left-drag-drawer')),
        const Offset(-160, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Left Draggable'), findsNothing);
    });

    testWidgets('supports vertical snapPoints and onSnapPointChange', (
      tester,
    ) async {
      final snapHistory = <double>[];

      await pumpShadApp(
        tester,
        ShadDrawer(
          defaultOpen: true,
          snapPoints: const [0.35, 0.8],
          onSnapPointChange: snapHistory.add,
          content: const ShadDrawerContent(
            key: ValueKey('snap-drawer'),
            children: [
              ShadDrawerHeader(
                title: ShadDrawerTitle(child: Text('Snap Drawer')),
              ),
            ],
          ),
        ),
      );

      // Starts at 0.35 of 600 = 210px.
      final initialHeight = tester
          .getSize(find.byKey(const ValueKey('snap-drawer')))
          .height;
      expect(initialHeight, closeTo(210.0, 2.0));

      // Drag upward to expand to 0.8 (480px).
      await tester.drag(
        find.byKey(const ValueKey('snap-drawer')),
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();
      expect(snapHistory, [0.8]);
      final expandedHeight = tester
          .getSize(find.byKey(const ValueKey('snap-drawer')))
          .height;
      expect(expandedHeight, closeTo(480.0, 2.0));

      // Drag downward to collapse back to 0.35.
      await tester.drag(
        find.byKey(const ValueKey('snap-drawer')),
        const Offset(0, 260),
      );
      await tester.pumpAndSettle();
      expect(snapHistory, [0.8, 0.35]);

      // Drag far downward below lowest snap point to dismiss.
      await tester.drag(
        find.byKey(const ValueKey('snap-drawer')),
        const Offset(0, 200),
      );
      await tester.pumpAndSettle();
      expect(find.text('Snap Drawer'), findsNothing);
    });

    testWidgets(
      'allows background interaction when modal=false and supports imperative showShadDrawer',
      (tester) async {
        var backgroundTapCount = 0;
        String? imperativeResult;

        await pumpShadApp(
          tester,
          Builder(
            builder: (context) {
              return Stack(
                children: [
                  Positioned(
                    top: 24,
                    left: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShadButton(
                          onPressed: () => backgroundTapCount++,
                          child: const Text('Background Action'),
                        ),
                        const SizedBox(height: 8),
                        ShadButton(
                          onPressed: () async {
                            imperativeResult = await showShadDrawer<String>(
                              context: context,
                              direction: ShadDrawerDirection.bottom,
                              snapPoints: const [0.4, 0.85],
                              builder: (context) => const ShadDrawerContent(
                                children: [
                                  ShadDrawerHeader(
                                    title: ShadDrawerTitle(
                                      child: Text('Imperative Drawer'),
                                    ),
                                  ),
                                  ShadDrawerFooter(
                                    children: [
                                      ShadDrawerClose(
                                        result: 'done',
                                        child: ShadButton(
                                          child: Text('Finish'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                          child: const Text('Launch Imperative Drawer'),
                        ),
                      ],
                    ),
                  ),
                  const ShadDrawer(
                    defaultOpen: true,
                    modal: false,
                    direction: ShadDrawerDirection.right,
                    content: ShadDrawerContent(
                      width: 240,
                      children: [
                        ShadDrawerHeader(
                          title: ShadDrawerTitle(child: Text('Non Modal')),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );

        expect(find.text('Non Modal'), findsOneWidget);
        await tester.tap(find.text('Background Action'));
        await tester.pump();
        expect(backgroundTapCount, 1);

        // Launch imperative drawer and return result via ShadDrawerClose.
        await tester.tap(find.text('Launch Imperative Drawer'));
        await tester.pumpAndSettle();
        expect(find.text('Imperative Drawer'), findsOneWidget);

        await tester.tap(find.text('Finish'));
        await tester.pumpAndSettle();
        expect(find.text('Imperative Drawer'), findsNothing);
        expect(imperativeResult, 'done');
      },
    );

    testWidgets('supports controlled open, nested drawers, and RTL', (
      tester,
    ) async {
      var open = true;
      late StateSetter update;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return ShadDrawer(
              open: open,
              onOpenChange: (v) => setState(() => open = v),
              content: ShadDrawerContent(
                children: [
                  const ShadDrawerHeader(
                    title: ShadDrawerTitle(child: Text('الدرج الرئيسي')),
                  ),
                  ShadDrawerFooter(
                    children: [
                      ShadDrawer(
                        trigger: const ShadDrawerTrigger(
                          child: ShadButton(
                            variant: ShadButtonVariant.outline,
                            child: Text('فتح درج متداخل'),
                          ),
                        ),
                        content: const ShadDrawerContent(
                          children: [
                            ShadDrawerHeader(
                              title: ShadDrawerTitle(
                                child: Text('الدرج المتداخل'),
                              ),
                            ),
                            ShadDrawerFooter(
                              children: [
                                ShadDrawerClose(
                                  child: ShadButton(child: Text('إغلاق')),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        textDirection: TextDirection.rtl,
      );

      expect(find.text('الدرج الرئيسي'), findsOneWidget);
      await tester.tap(find.text('فتح درج متداخل'));
      await tester.pumpAndSettle();
      expect(find.text('الدرج المتداخل'), findsOneWidget);

      await tester.tap(find.text('إغلاق'));
      await tester.pumpAndSettle();
      expect(find.text('الدرج المتداخل'), findsNothing);
      expect(find.text('الدرج الرئيسي'), findsOneWidget);

      update(() => open = false);
      await tester.pumpAndSettle();
      expect(find.text('الدرج الرئيسي'), findsNothing);
    });
  });
}
