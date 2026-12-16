import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/tooltip.dart';

import '../test_helpers.dart';

void main() {
  group('ShadTooltip', () {
    testWidgets('opens after hover delay and closes on mouse exit', (
      tester,
    ) async {
      final changes = <bool>[];

      await pumpShadApp(
        tester,
        Center(
          child: ShadTooltip(
            onOpenChange: changes.add,
            trigger: ShadTooltipTrigger(
              child: ShadButton(
                key: const ValueKey('hover-btn'),
                variant: ShadButtonVariant.outline,
                onPressed: () {},
                child: const Text('Hover'),
              ),
            ),
            content: const ShadTooltipContent(child: Text('Add to library')),
          ),
        ),
      );

      expect(find.text('Add to library'), findsNothing);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      await gesture.moveTo(
        tester.getCenter(find.byKey(const ValueKey('hover-btn'))),
      );
      await tester.pump();
      // Not open yet before 300ms default delay.
      expect(find.text('Add to library'), findsNothing);

      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Add to library'), findsOneWidget);
      expect(find.byType(ShadTooltipArrow), findsOneWidget);
      expect(changes, [true]);

      // Move pointer away -> closes immediately.
      await gesture.moveTo(const Offset(5, 5));
      await tester.pump();
      expect(find.text('Add to library'), findsNothing);
      expect(changes, [true, false]);
    });

    testWidgets(
      'ShadTooltipProvider configures delayDuration and skipDelayDuration',
      (tester) async {
        await pumpShadApp(
          tester,
          ShadTooltipProvider(
            delayDuration: const Duration(milliseconds: 400),
            skipDelayDuration: const Duration(milliseconds: 500),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShadTooltip(
                    message: 'First tip',
                    child: ShadButton(
                      key: const ValueKey('btn-1'),
                      onPressed: () {},
                      child: const Text('One'),
                    ),
                  ),
                  const SizedBox(width: 24),
                  ShadTooltip(
                    message: 'Second tip',
                    child: ShadButton(
                      key: const ValueKey('btn-2'),
                      onPressed: () {},
                      child: const Text('Two'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);

        // Hover first button -> waits 400ms.
        await gesture.moveTo(
          tester.getCenter(find.byKey(const ValueKey('btn-1'))),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('First tip'), findsNothing);
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('First tip'), findsOneWidget);

        // Move immediately to second button -> skipDelayDuration opens it immediately!
        await gesture.moveTo(
          tester.getCenter(find.byKey(const ValueKey('btn-2'))),
        );
        await tester.pump();
        expect(find.text('First tip'), findsNothing);
        expect(find.text('Second tip'), findsOneWidget);

        // Move away and wait past skipDelayDuration so skip timer cleans up.
        await gesture.moveTo(const Offset(5, 5));
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text('Second tip'), findsNothing);
      },
    );

    testWidgets('opens on keyboard focus, dismisses on Escape and blur', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: ShadTooltip(
            message: 'Keyboard tip',
            child: ShadButton(
              focusNode: focusNode,
              onPressed: () {},
              child: const Text('Focusable'),
            ),
          ),
        ),
      );

      expect(find.text('Keyboard tip'), findsNothing);

      // Focusing button opens tooltip immediately without stealing focus.
      focusNode.requestFocus();
      await tester.pump();
      expect(find.text('Keyboard tip'), findsOneWidget);
      expect(focusNode.hasFocus, isTrue);

      // Pressing Escape dismisses tooltip while keeping focus intact.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.text('Keyboard tip'), findsNothing);
      expect(focusNode.hasFocus, isTrue);

      // Re-focus to open and unfocus to close.
      focusNode.unfocus();
      await tester.pump();
      focusNode.requestFocus();
      await tester.pump();
      expect(find.text('Keyboard tip'), findsOneWidget);

      focusNode.unfocus();
      await tester.pump();
      expect(find.text('Keyboard tip'), findsNothing);
    });

    testWidgets(
      'works on disabled button, controlled open, all 4 sides, arrow toggle, and RTL',
      (tester) async {
        // Disabled button still triggers hover tooltip.
        await pumpShadApp(
          tester,
          const Center(
            child: ShadTooltip(
              delayDuration: Duration.zero,
              children: [
                ShadTooltipTrigger(
                  child: ShadButton(
                    key: ValueKey('disabled-btn'),
                    disabled: true,
                    child: Text('Disabled'),
                  ),
                ),
                ShadTooltipContent(child: Text('Unavailable')),
              ],
            ),
          ),
        );

        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await gesture.moveTo(
          tester.getCenter(find.byKey(const ValueKey('disabled-btn'))),
        );
        await tester.pump();
        expect(find.text('Unavailable'), findsOneWidget);

        // Verify all 4 sides and showArrow=false.
        for (final side in ShadSide.values) {
          await pumpShadApp(
            tester,
            Center(
              child: ShadTooltip(
                open: true,
                sideOffset: 6,
                trigger: const ShadButton(
                  key: ValueKey('side-anchor'),
                  child: Text('Anchor'),
                ),
                content: ShadTooltipContent(
                  key: const ValueKey('side-tip'),
                  side: side,
                  showArrow: side == ShadSide.top,
                  child: const Text('Tip'),
                ),
              ),
            ),
          );

          final anchorRect = tester.getRect(
            find.byKey(const ValueKey('side-anchor')),
          );
          final tipRect = tester.getRect(
            find.byKey(const ValueKey('side-tip')),
          );

          switch (side) {
            case ShadSide.top:
              expect(tipRect.bottom, closeTo(anchorRect.top - 6, 1.0));
              expect(find.byType(ShadTooltipArrow), findsOneWidget);
            case ShadSide.bottom:
              expect(tipRect.top, closeTo(anchorRect.bottom + 6, 1.0));
              expect(find.byType(ShadTooltipArrow), findsNothing);
            case ShadSide.left:
              expect(tipRect.right, closeTo(anchorRect.left - 6, 1.0));
            case ShadSide.right:
              expect(tipRect.left, closeTo(anchorRect.right + 6, 1.0));
          }
        }

        // RTL ShadAlign.start mirrors to right edge.
        await pumpShadApp(
          tester,
          const Center(
            child: ShadTooltip(
              defaultOpen: true,
              side: ShadSide.top,
              align: ShadAlign.start,
              trigger: ShadButton(
                key: ValueKey('rtl-tip-anchor'),
                child: Text('مكتبة'),
              ),
              content: ShadTooltipContent(
                key: ValueKey('rtl-tip-content'),
                child: Text('إضافة إلى المكتبة'),
              ),
            ),
          ),
          textDirection: TextDirection.rtl,
        );

        final anchorRtl = tester.getRect(
          find.byKey(const ValueKey('rtl-tip-anchor')),
        );
        final tipRtl = tester.getRect(
          find.byKey(const ValueKey('rtl-tip-content')),
        );
        expect(tipRtl.right, closeTo(anchorRtl.right, 1.0));
      },
    );
  });
}
