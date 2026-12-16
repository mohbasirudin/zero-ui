import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/sheet.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadSheet', () {
    testWidgets(
      'opens via trigger, closes via X button, ShadSheetClose, barrier, and Escape',
      (tester) async {
        final states = <bool>[];

        await pumpShadApp(
          tester,
          Center(
            child: ShadSheet(
              onOpenChange: states.add,
              trigger: const ShadSheetTrigger(
                child: ShadButton(
                  variant: ShadButtonVariant.outline,
                  child: Text('Open Sheet'),
                ),
              ),
              content: ShadSheetContent(
                children: [
                  const ShadSheetHeader(
                    title: ShadSheetTitle(child: Text('Edit profile')),
                    description: ShadSheetDescription(
                      child: Text('Make changes to your profile here.'),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Form body'),
                  ),
                  ShadSheetFooter(
                    children: [
                      ShadButton(
                        onPressed: () {},
                        child: const Text('Save changes'),
                      ),
                      const ShadSheetClose(
                        child: ShadButton(
                          variant: ShadButtonVariant.outline,
                          child: Text('Close'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Edit profile'), findsNothing);

        // 1. Open and close via ShadSheetClose.
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();
        expect(find.text('Edit profile'), findsOneWidget);
        expect(find.byType(ShadIcon), findsOneWidget);

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(find.text('Edit profile'), findsNothing);

        // 2. Open and close via built-in X close button.
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ShadIcon));
        await tester.pumpAndSettle();
        expect(find.text('Edit profile'), findsNothing);

        // 3. Open and close via backdrop barrier tap (left side away from right sheet).
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(10, 300));
        await tester.pumpAndSettle();
        expect(find.text('Edit profile'), findsNothing);

        // 4. Open and close via Escape.
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Edit profile'), findsNothing);

        expect(states, [true, false, true, false, true, false, true, false]);
      },
    );

    testWidgets(
      'anchors correctly to all 4 sides and honors showCloseButton=false',
      (tester) async {
        for (final side in ShadSheetSide.values) {
          await pumpShadApp(
            tester,
            ShadSheet(
              defaultOpen: true,
              content: ShadSheetContent(
                key: const ValueKey('sheet-surface'),
                side: side,
                showCloseButton: side == ShadSheetSide.right,
                children: const [
                  ShadSheetHeader(
                    title: ShadSheetTitle(child: Text('Side Sheet')),
                  ),
                ],
              ),
            ),
          );

          final rect = tester.getRect(
            find.byKey(const ValueKey('sheet-surface')),
          );
          switch (side) {
            case ShadSheetSide.right:
              expect(rect.right, closeTo(800.0, 1.0));
              expect(find.byType(ShadIcon), findsOneWidget);
            case ShadSheetSide.left:
              expect(rect.left, closeTo(0.0, 1.0));
              expect(find.byType(ShadIcon), findsNothing);
            case ShadSheetSide.top:
              expect(rect.top, closeTo(0.0, 1.0));
              expect(find.byType(ShadIcon), findsNothing);
            case ShadSheetSide.bottom:
              expect(rect.bottom, closeTo(600.0, 1.0));
              expect(find.byType(ShadIcon), findsNothing);
          }
        }
      },
    );

    testWidgets('supports controlled mode and imperative showShadSheet', (
      tester,
    ) async {
      var controlledOpen = true;
      late StateSetter update;
      String? result;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShadSheet(
                  open: controlledOpen,
                  onOpenChange: (v) => setState(() => controlledOpen = v),
                  content: const ShadSheetContent(
                    children: [
                      ShadSheetHeader(
                        title: ShadSheetTitle(child: Text('Controlled Sheet')),
                      ),
                    ],
                  ),
                ),
                ShadButton(
                  onPressed: () async {
                    result = await showShadSheet<String>(
                      context: context,
                      side: ShadSheetSide.left,
                      builder: (context) => const ShadSheetContent(
                        key: ValueKey('imp-sheet'),
                        children: [
                          ShadSheetHeader(
                            title: ShadSheetTitle(
                              child: Text('Imperative Sheet'),
                            ),
                          ),
                          ShadSheetFooter(
                            children: [
                              ShadSheetClose(
                                result: 'saved',
                                child: ShadButton(child: Text('Save')),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('Show Imperative'),
                ),
              ],
            );
          },
        ),
      );

      expect(find.text('Controlled Sheet'), findsOneWidget);
      update(() => controlledOpen = false);
      await tester.pumpAndSettle();
      expect(find.text('Controlled Sheet'), findsNothing);

      // Launch imperative left sheet.
      await tester.tap(find.text('Show Imperative'));
      await tester.pumpAndSettle();
      expect(find.text('Imperative Sheet'), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const ValueKey('imp-sheet'))).left,
        closeTo(0.0, 1.0),
      );

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(result, 'saved');
    });

    testWidgets('positions close button at top-left and aligns header in RTL', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const ShadSheet(
          defaultOpen: true,
          side: ShadSheetSide.left,
          content: ShadSheetContent(
            key: ValueKey('rtl-sheet'),
            children: [
              ShadSheetHeader(
                title: ShadSheetTitle(child: Text('تعديل الملف الشخصي')),
                description: ShadSheetDescription(
                  child: Text('قم بإجراء تغييرات على ملفك الشخصي هنا.'),
                ),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      final sheetRect = tester.getRect(find.byKey(const ValueKey('rtl-sheet')));
      final closeRect = tester.getRect(find.byType(ShadIcon));
      expect(sheetRect.left, closeTo(0.0, 1.0));
      // Close button sits at top-end (left side in RTL).
      expect(closeRect.center.dx, lessThan(sheetRect.center.dx));
    });
  });
}
