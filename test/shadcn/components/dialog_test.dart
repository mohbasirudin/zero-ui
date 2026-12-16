import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/dialog.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadDialog', () {
    testWidgets(
      'opens via trigger, dismisses via close button, ShadDialogClose, barrier, and Escape',
      (tester) async {
        final history = <bool>[];

        await pumpShadApp(
          tester,
          Center(
            child: ShadDialog(
              onOpenChange: history.add,
              trigger: const ShadDialogTrigger(
                child: ShadButton(
                  variant: ShadButtonVariant.outline,
                  child: Text('Open Dialog'),
                ),
              ),
              content: ShadDialogContent(
                maxWidth: 420,
                children: [
                  const ShadDialogHeader(
                    title: ShadDialogTitle(child: Text('Edit profile')),
                    description: ShadDialogDescription(
                      child: Text('Make changes to your profile here.'),
                    ),
                  ),
                  const Text('Profile fields'),
                  ShadDialogFooter(
                    children: [
                      const ShadDialogClose(
                        child: ShadButton(
                          variant: ShadButtonVariant.outline,
                          child: Text('Cancel'),
                        ),
                      ),
                      ShadButton(
                        onPressed: () {},
                        child: const Text('Save changes'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        // 1. Open and dismiss via ShadDialogClose.
        await tester.tap(find.text('Open Dialog'));
        await tester.pumpAndSettle();
        expect(find.text('Edit profile'), findsOneWidget);
        expect(
          find.byType(ShadIcon),
          findsOneWidget,
        ); // Built-in X close button

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text('Edit profile'), findsNothing);

        // 2. Open and dismiss via built-in X close button.
        await tester.tap(find.text('Open Dialog'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ShadIcon));
        await tester.pumpAndSettle();
        expect(find.text('Edit profile'), findsNothing);

        // 3. Open and dismiss via backdrop barrier tap.
        await tester.tap(find.text('Open Dialog'));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.text('Edit profile'), findsNothing);

        // 4. Open and dismiss via Escape key.
        await tester.tap(find.text('Open Dialog'));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Edit profile'), findsNothing);

        expect(history, [true, false, true, false, true, false, true, false]);
      },
    );

    testWidgets(
      'respects showCloseButton=false, footer showCloseButton=true, and scrollable content',
      (tester) async {
        await pumpShadApp(
          tester,
          ShadDialog(
            defaultOpen: true,
            content: ShadDialogContent(
              showCloseButton: false,
              scrollable: true,
              maxHeight: 260,
              children: [
                const ShadDialogHeader(
                  title: ShadDialogTitle(child: Text('Terms')),
                  description: ShadDialogDescription(
                    child: Text('Sticky header and footer.'),
                  ),
                ),
                ...List.generate(
                  15,
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('Paragraph item $i'),
                  ),
                ),
                const ShadDialogFooter(
                  showCloseButton: true,
                  closeButtonLabel: 'Done',
                ),
              ],
            ),
          ),
        );

        expect(find.text('Terms'), findsOneWidget);
        expect(find.byType(ShadIcon), findsNothing);
        expect(find.byType(SingleChildScrollView), findsOneWidget);
        expect(find.text('Done'), findsOneWidget);

        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(find.text('Terms'), findsNothing);
      },
    );

    testWidgets(
      'supports controlled open state and imperative showShadDialog',
      (tester) async {
        var controlledOpen = false;
        String? imperativeResult;

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShadDialog(
                    open: controlledOpen,
                    onOpenChange: (next) =>
                        setState(() => controlledOpen = next),
                    trigger: const ShadButton(child: Text('Controlled Open')),
                    content: const ShadDialogContent(
                      children: [
                        ShadDialogHeader(
                          title: ShadDialogTitle(
                            child: Text('Controlled Title'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ShadButton(
                    onPressed: () async {
                      imperativeResult = await showShadDialog<String>(
                        context: context,
                        builder: (context) => const ShadDialogContent(
                          children: [
                            ShadDialogHeader(
                              title: ShadDialogTitle(child: Text('Imperative')),
                            ),
                            ShadDialogFooter(
                              children: [
                                ShadDialogClose(
                                  result: 'confirmed',
                                  child: ShadButton(child: Text('Confirm')),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Launch Imperative'),
                  ),
                ],
              );
            },
          ),
        );

        // Controlled open + Escape close
        await tester.tap(find.text('Controlled Open'));
        await tester.pumpAndSettle();
        expect(find.text('Controlled Title'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Controlled Title'), findsNothing);

        // Imperative result
        await tester.tap(find.text('Launch Imperative'));
        await tester.pumpAndSettle();
        expect(find.text('Imperative'), findsOneWidget);
        await tester.tap(find.text('Confirm'));
        await tester.pumpAndSettle();
        expect(imperativeResult, 'confirmed');

        // Imperative Escape dismissal
        imperativeResult = 'unchanged';
        await tester.tap(find.text('Launch Imperative'));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Imperative'), findsNothing);
        expect(imperativeResult, isNull);
      },
    );

    testWidgets('positions close button at top-left in RTL', (tester) async {
      await pumpShadApp(
        tester,
        const ShadDialog(
          defaultOpen: true,
          content: ShadDialogContent(
            key: ValueKey('rtl-dialog'),
            children: [
              ShadDialogHeader(
                title: ShadDialogTitle(child: Text('تعديل الملف الشخصي')),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      final dialogRect = tester.getRect(
        find.byKey(const ValueKey('rtl-dialog')),
      );
      final closeRect = tester.getRect(find.byType(ShadIcon));
      // Close button sits near the left edge of the dialog in RTL.
      expect(closeRect.center.dx, lessThan(dialogRect.center.dx));
    });
  });
}
