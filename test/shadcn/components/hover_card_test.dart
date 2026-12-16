import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/hover_card.dart';

import '../test_helpers.dart';

void main() {
  group('ShadHoverCard', () {
    testWidgets(
      'opens after openDelay, stays open while hovering popup content, and closes after closeDelay',
      (tester) async {
        final changes = <bool>[];

        await pumpShadApp(
          tester,
          Center(
            child: ShadHoverCard(
              onOpenChange: changes.add,
              children: [
                ShadHoverCardTrigger(
                  child: ShadButton(
                    key: const ValueKey('hc-trigger'),
                    variant: ShadButtonVariant.link,
                    onPressed: () {},
                    child: const Text('@nextjs'),
                  ),
                ),
                const ShadHoverCardContent(
                  key: ValueKey('hc-content'),
                  children: [
                    Text('The React Framework'),
                    Text('Joined December 2021'),
                  ],
                ),
              ],
            ),
          ),
        );

        expect(find.text('The React Framework'), findsNothing);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        // Hover trigger -> waits default 300ms openDelay.
        await mouse.moveTo(
          tester.getCenter(find.byKey(const ValueKey('hc-trigger'))),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('The React Framework'), findsNothing);

        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('The React Framework'), findsOneWidget);
        expect(changes, [true]);

        // Move pointer from trigger onto popup content within closeDelay -> stays open!
        await mouse.moveTo(
          tester.getCenter(find.byKey(const ValueKey('hc-content'))),
        );
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('The React Framework'), findsOneWidget);
        expect(changes, [true]);

        // Move pointer away -> stays open during closeDelay (200ms), then closes.
        await mouse.moveTo(const Offset(5, 5));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('The React Framework'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('The React Framework'), findsNothing);
        expect(changes, [true, false]);
      },
    );

    testWidgets(
      'supports trigger delay overrides, Escape dismissal, outside tap, and controlled mode',
      (tester) async {
        var controlledOpen = true;
        late StateSetter update;

        await pumpShadApp(
          tester,
          Stack(
            children: [
              const Positioned(top: 12, left: 12, child: Text('Outside')),
              Center(
                child: ShadHoverCard(
                  trigger: const ShadHoverCardTrigger(
                    openDelay: Duration(milliseconds: 50),
                    closeDelay: Duration(milliseconds: 50),
                    child: ShadButton(
                      key: ValueKey('fast-trigger'),
                      child: Text('Fast Hover'),
                    ),
                  ),
                  content: const ShadHoverCardContent(
                    child: Text('Quick Preview'),
                  ),
                ),
              ),
            ],
          ),
        );

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        await mouse.moveTo(
          tester.getCenter(find.byKey(const ValueKey('fast-trigger'))),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Quick Preview'), findsOneWidget);

        // Escape dismisses immediately.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(find.text('Quick Preview'), findsNothing);

        // Move off and back on, then dismiss via outside tap.
        await mouse.moveTo(const Offset(2, 2));
        await tester.pump();
        await mouse.moveTo(
          tester.getCenter(find.byKey(const ValueKey('fast-trigger'))),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Quick Preview'), findsOneWidget);

        await tester.tap(find.text('Outside'));
        await tester.pump();
        expect(find.text('Quick Preview'), findsNothing);

        // Controlled mode.
        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return Center(
                child: ShadHoverCard(
                  open: controlledOpen,
                  onOpenChange: (v) => setState(() => controlledOpen = v),
                  content: const ShadHoverCardContent(
                    child: Text('Controlled Card'),
                  ),
                  child: const Text('Anchor'),
                ),
              );
            },
          ),
        );

        expect(find.text('Controlled Card'), findsOneWidget);
        update(() => controlledOpen = false);
        await tester.pump();
        expect(find.text('Controlled Card'), findsNothing);
      },
    );

    testWidgets('positions on all 4 sides and mirrors ShadAlign.start in RTL', (
      tester,
    ) async {
      for (final side in ShadSide.values) {
        await pumpShadApp(
          tester,
          Center(
            child: ShadHoverCard(
              defaultOpen: true,
              sideOffset: 8,
              trigger: const ShadButton(
                key: ValueKey('side-anchor'),
                child: Text('Anchor'),
              ),
              content: ShadHoverCardContent(
                key: const ValueKey('side-card'),
                side: side,
                width: 160,
                child: const Text('Side Content'),
              ),
            ),
          ),
        );

        final anchorRect = tester.getRect(
          find.byKey(const ValueKey('side-anchor')),
        );
        final cardRect = tester.getRect(
          find.byKey(const ValueKey('side-card')),
        );

        switch (side) {
          case ShadSide.top:
            expect(cardRect.bottom, closeTo(anchorRect.top - 8, 1.0));
          case ShadSide.bottom:
            expect(cardRect.top, closeTo(anchorRect.bottom + 8, 1.0));
          case ShadSide.left:
            expect(cardRect.right, closeTo(anchorRect.left - 8, 1.0));
          case ShadSide.right:
            expect(cardRect.left, closeTo(anchorRect.right + 8, 1.0));
        }
      }

      // RTL start alignment aligns popup right edge to anchor right edge.
      await pumpShadApp(
        tester,
        const Center(
          child: ShadHoverCard(
            defaultOpen: true,
            side: ShadSide.bottom,
            align: ShadAlign.start,
            trigger: ShadButton(
              key: ValueKey('rtl-hc-anchor'),
              child: Text('سماعات'),
            ),
            content: ShadHoverCardContent(
              key: ValueKey('rtl-hc-card'),
              width: 220,
              child: Text('سماعات لاسلكية'),
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      final anchorRtl = tester.getRect(
        find.byKey(const ValueKey('rtl-hc-anchor')),
      );
      final cardRtl = tester.getRect(find.byKey(const ValueKey('rtl-hc-card')));
      expect(cardRtl.right, closeTo(anchorRtl.right, 1.0));
    });
  });
}
