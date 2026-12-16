import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/alert_dialog.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadAlertDialog', () {
    testWidgets(
      'opens via trigger, refuses barrier & Escape dismissal, closes on Cancel/Action',
      (tester) async {
        final states = <bool>[];
        var actionPressed = false;
        var cancelPressed = false;

        await pumpShadApp(
          tester,
          Center(
            child: ShadAlertDialog(
              onOpenChange: states.add,
              trigger: const ShadAlertDialogTrigger(
                child: ShadButton(
                  variant: ShadButtonVariant.outline,
                  child: Text('Show Dialog'),
                ),
              ),
              content: ShadAlertDialogContent(
                children: [
                  const ShadAlertDialogHeader(
                    children: [
                      ShadAlertDialogTitle(
                        child: Text('Are you absolutely sure?'),
                      ),
                      ShadAlertDialogDescription(
                        child: Text('This action cannot be undone.'),
                      ),
                    ],
                  ),
                  ShadAlertDialogFooter(
                    children: [
                      ShadAlertDialogCancel(
                        onPressed: () => cancelPressed = true,
                        child: const Text('Cancel'),
                      ),
                      ShadAlertDialogAction(
                        onPressed: () => actionPressed = true,
                        child: const Text('Continue'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Are you absolutely sure?'), findsNothing);

        await tester.tap(find.text('Show Dialog'));
        await tester.pumpAndSettle();
        expect(find.text('Are you absolutely sure?'), findsOneWidget);
        expect(states, [true]);

        // Tapping dimmed barrier at corner does NOT dismiss AlertDialog.
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.text('Are you absolutely sure?'), findsOneWidget);

        // Pressing Escape does NOT dismiss AlertDialog.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Are you absolutely sure?'), findsOneWidget);

        // Tapping Cancel dismisses and fires callback.
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text('Are you absolutely sure?'), findsNothing);
        expect(cancelPressed, isTrue);
        expect(states, [true, false]);

        // Re-open and tap Continue.
        await tester.tap(find.text('Show Dialog'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(find.text('Are you absolutely sure?'), findsNothing);
        expect(actionPressed, isTrue);
        expect(states, [true, false, true, false]);
      },
    );

    testWidgets('supports controlled open, defaultOpen, size=sm, and media', (
      tester,
    ) async {
      var controlledOpen = true;
      late StateSetter outerSetState;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            outerSetState = setState;
            return Center(
              child: ShadAlertDialog(
                open: controlledOpen,
                onOpenChange: (next) => setState(() => controlledOpen = next),
                trigger: const ShadButton(child: Text('Delete Chat')),
                content: ShadAlertDialogContent(
                  key: const ValueKey('sm-content'),
                  size: ShadAlertDialogSize.sm,
                  children: [
                    const ShadAlertDialogHeader(
                      children: [
                        ShadAlertDialogMedia(
                          destructive: true,
                          child: ShadIcon(ShadIconData.trash),
                        ),
                        ShadAlertDialogTitle(child: Text('Delete chat?')),
                        ShadAlertDialogDescription(
                          child: Text(
                            'This will permanently delete this chat.',
                          ),
                        ),
                      ],
                    ),
                    ShadAlertDialogFooter(
                      children: [
                        const ShadAlertDialogCancel(
                          variant: ShadButtonVariant.outline,
                          size: ShadButtonSize.sm,
                          child: Text('Keep'),
                        ),
                        ShadAlertDialogAction(
                          variant: ShadButtonVariant.destructive,
                          size: ShadButtonSize.sm,
                          onPressed: () {},
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );

      // Visible on first frame when controlled open=true.
      expect(find.text('Delete chat?'), findsOneWidget);
      expect(find.byType(ShadAlertDialogMedia), findsOneWidget);

      final smSize = tester.getSize(find.byKey(const ValueKey('sm-content')));
      expect(smSize.width, lessThanOrEqualTo(320.0));

      // Programmatically close via parent state.
      outerSetState(() => controlledOpen = false);
      await tester.pumpAndSettle();
      expect(find.text('Delete chat?'), findsNothing);
    });

    testWidgets(
      'showShadAlertDialog returns typed result and blocks barrier/Escape',
      (tester) async {
        bool? dialogResult;

        await pumpShadApp(
          tester,
          Builder(
            builder: (context) {
              return Center(
                child: ShadButton(
                  onPressed: () async {
                    dialogResult = await showShadAlertDialog<bool>(
                      context: context,
                      builder: (context) => const ShadAlertDialogContent(
                        children: [
                          ShadAlertDialogHeader(
                            media: ShadAlertDialogMedia(
                              child: ShadIcon(ShadIconData.info),
                            ),
                            title: ShadAlertDialogTitle(
                              child: Text('Share project?'),
                            ),
                            description: ShadAlertDialogDescription(
                              child: Text('Anyone with the link can view.'),
                            ),
                          ),
                          ShadAlertDialogFooter(
                            children: [
                              ShadAlertDialogCancel(child: Text('Cancel')),
                              ShadAlertDialogAction(child: Text('Share')),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('Open Imperative'),
                ),
              );
            },
          ),
        );

        await tester.tap(find.text('Open Imperative'));
        await tester.pumpAndSettle();
        expect(find.text('Share project?'), findsOneWidget);

        // Barrier tap does not close.
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.text('Share project?'), findsOneWidget);

        // Escape key does not close.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Share project?'), findsOneWidget);

        // Tap Share returns true.
        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();
        expect(find.text('Share project?'), findsNothing);
        expect(dialogResult, isTrue);
      },
    );

    testWidgets('mirrors media and header layout in RTL', (tester) async {
      await pumpShadApp(
        tester,
        const ShadAlertDialog(
          defaultOpen: true,
          content: ShadAlertDialogContent(
            children: [
              ShadAlertDialogHeader(
                media: ShadAlertDialogMedia(
                  key: ValueKey('rtl-media'),
                  child: ShadIcon(ShadIconData.info),
                ),
                title: ShadAlertDialogTitle(
                  key: ValueKey('rtl-title'),
                  child: Text('هل أنت متأكد؟'),
                ),
                description: ShadAlertDialogDescription(
                  child: Text('لا يمكن التراجع عن هذا الإجراء.'),
                ),
              ),
              ShadAlertDialogFooter(
                children: [
                  ShadAlertDialogCancel(child: Text('إلغاء')),
                  ShadAlertDialogAction(child: Text('متابعة')),
                ],
              ),
            ],
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      final mediaRect = tester.getRect(find.byKey(const ValueKey('rtl-media')));
      final titleRect = tester.getRect(find.byKey(const ValueKey('rtl-title')));
      expect(mediaRect.left, greaterThan(titleRect.left));
    });
  });
}
