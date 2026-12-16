import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/popover.dart';

import '../test_helpers.dart';

void main() {
  group('ShadPopover', () {
    testWidgets(
      'toggles via trigger, stays open on inside tap, dismisses on outside tap and Escape',
      (tester) async {
        final changes = <bool>[];

        await pumpShadApp(
          tester,
          Stack(
            children: [
              const Positioned(
                top: 20,
                left: 20,
                child: Text('Outside Target'),
              ),
              Center(
                child: ShadPopover(
                  onOpenChange: changes.add,
                  trigger: const ShadPopoverTrigger(
                    child: ShadButton(
                      variant: ShadButtonVariant.outline,
                      child: Text('Open Popover'),
                    ),
                  ),
                  content: const ShadPopoverContent(
                    width: 240,
                    children: [
                      ShadPopoverHeader(
                        title: ShadPopoverTitle(child: Text('Dimensions')),
                        description: ShadPopoverDescription(
                          child: Text('Set the dimensions for the layer.'),
                        ),
                      ),
                      Text('Width: 100%'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );

        expect(find.text('Dimensions'), findsNothing);

        // Open via trigger tap.
        await tester.tap(find.text('Open Popover'));
        await tester.pump();
        expect(find.text('Dimensions'), findsOneWidget);
        expect(find.text('Set the dimensions for the layer.'), findsOneWidget);
        expect(changes, [true]);

        // Tapping inside popover content keeps it open.
        await tester.tap(find.text('Width: 100%'));
        await tester.pump();
        expect(find.text('Dimensions'), findsOneWidget);

        // Tapping outside dismisses popover.
        await tester.tap(find.text('Outside Target'));
        await tester.pump();
        expect(find.text('Dimensions'), findsNothing);
        expect(changes, [true, false]);

        // Open again and dismiss via Escape.
        await tester.tap(find.text('Open Popover'));
        await tester.pump();
        expect(find.text('Dimensions'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(find.text('Dimensions'), findsNothing);

        // Open and toggle closed via trigger tap.
        await tester.tap(find.text('Open Popover'));
        await tester.pump();
        expect(find.text('Dimensions'), findsOneWidget);
        await tester.tap(find.text('Open Popover'));
        await tester.pump();
        expect(find.text('Dimensions'), findsNothing);
      },
    );

    testWidgets('supports controlled mode, defaultOpen, and children API', (
      tester,
    ) async {
      var isOpen = true;
      late StateSetter update;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Center(
              child: ShadPopover(
                open: isOpen,
                onOpenChange: (v) => setState(() => isOpen = v),
                children: const [
                  ShadPopoverTrigger(child: ShadButton(child: Text('Trigger'))),
                  ShadPopoverContent(child: Text('Controlled Content')),
                ],
              ),
            );
          },
        ),
      );

      expect(find.text('Controlled Content'), findsOneWidget);
      update(() => isOpen = false);
      await tester.pump();
      expect(find.text('Controlled Content'), findsNothing);
    });

    testWidgets('positions content on top, bottom, left, and right sides', (
      tester,
    ) async {
      Future<void> verifySide(ShadSide side) async {
        await pumpShadApp(
          tester,
          Center(
            child: ShadPopover(
              defaultOpen: true,
              sideOffset: 8,
              trigger: const ShadButton(
                key: ValueKey('anchor'),
                child: Text('Anchor'),
              ),
              content: ShadPopoverContent(
                key: const ValueKey('popup'),
                side: side,
                width: 120,
                child: const Text('Popup'),
              ),
            ),
          ),
        );

        final anchorRect = tester.getRect(find.byKey(const ValueKey('anchor')));
        final popupRect = tester.getRect(find.byKey(const ValueKey('popup')));

        switch (side) {
          case ShadSide.top:
            expect(popupRect.bottom, closeTo(anchorRect.top - 8, 1.0));
          case ShadSide.bottom:
            expect(popupRect.top, closeTo(anchorRect.bottom + 8, 1.0));
          case ShadSide.left:
            expect(popupRect.right, closeTo(anchorRect.left - 8, 1.0));
          case ShadSide.right:
            expect(popupRect.left, closeTo(anchorRect.right + 8, 1.0));
        }
      }

      for (final side in ShadSide.values) {
        await verifySide(side);
      }
    });

    testWidgets('mirrors ShadAlign.start alignment in RTL', (tester) async {
      Future<(Rect, Rect)> measure(TextDirection dir) async {
        await pumpShadApp(
          tester,
          const Center(
            child: ShadPopover(
              defaultOpen: true,
              side: ShadSide.bottom,
              align: ShadAlign.start,
              content: ShadPopoverContent(
                key: ValueKey('rtl-popup'),
                width: 200,
                child: Text('Aligned content'),
              ),
              child: ShadButton(
                key: ValueKey('rtl-anchor'),
                child: Text('Anchor'),
              ),
            ),
          ),
          textDirection: dir,
        );
        return (
          tester.getRect(find.byKey(const ValueKey('rtl-anchor'))),
          tester.getRect(find.byKey(const ValueKey('rtl-popup'))),
        );
      }

      final (anchorLtr, popupLtr) = await measure(TextDirection.ltr);
      expect(popupLtr.left, closeTo(anchorLtr.left, 1.0));

      final (anchorRtl, popupRtl) = await measure(TextDirection.rtl);
      expect(popupRtl.right, closeTo(anchorRtl.right, 1.0));
    });
  });
}
