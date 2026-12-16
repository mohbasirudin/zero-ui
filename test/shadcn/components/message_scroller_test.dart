import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/message_scroller.dart';
import 'package:zero_ui/shadcn/utils/shad_scroll_fade.dart';

import '../test_helpers.dart';

Widget _buildRow(String id, String label, {double height = 100}) {
  return SizedBox(
    key: ValueKey('row-$id'),
    height: height,
    child: Align(alignment: Alignment.centerLeft, child: Text(label)),
  );
}

void main() {
  group('ShadMessageScroller', () {
    testWidgets(
      'opens at end by default, exposes of/maybeOf, and toggles jump button',
      (tester) async {
        final controller = ShadMessageScrollerController();
        addTearDown(controller.dispose);
        ShadMessageScrollerController? lookedUp;

        await pumpShadApp(
          tester,
          SizedBox(
            width: 360,
            height: 300,
            child: ShadMessageScrollerProvider(
              controller: controller,
              child: Builder(
                builder: (context) {
                  lookedUp = ShadMessageScroller.of(context);
                  return ShadMessageScroller(
                    children: [
                      ShadMessageScrollerViewport(
                        scrollFade: true,
                        child: ShadMessageScrollerContent(
                          gap: 8,
                          padding: const EdgeInsets.all(8),
                          children: List.generate(
                            10,
                            (i) => ShadMessageScrollerItem(
                              messageId: 'm$i',
                              scrollAnchor: i.isEven,
                              child: _buildRow('m$i', 'Message $i', height: 80),
                            ),
                          ),
                        ),
                      ),
                      const ShadMessageScrollerButton(animate: false),
                    ],
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(identical(lookedUp, controller), isTrue);
        expect(find.byType(ShadScrollFade), findsOneWidget);
        expect(controller.isScrollable, isTrue);
        expect(controller.isAtBottom, isTrue);
        expect(controller.canScrollEnd, isFalse);

        // Button is hidden when already at bottom
        expect(
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
          0.0,
        );

        // Scroll up to top
        await controller.scrollToStart(animate: false);
        await tester.pumpAndSettle();

        expect(controller.isAtBottom, isFalse);
        expect(controller.canScrollEnd, isTrue);
        expect(
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
          1.0,
        );

        // Tapping ShadMessageScrollerButton jumps back to bottom
        await tester.tap(find.byType(ShadMessageScrollerButton));
        await tester.pumpAndSettle();

        expect(controller.isAtBottom, isTrue);
        expect(
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
          0.0,
        );
      },
    );

    testWidgets(
      'autoScroll follows at live edge and pauses when scrolled away',
      (tester) async {
        final controller = ShadMessageScrollerController(autoScroll: true);
        addTearDown(controller.dispose);
        final items = List.generate(8, (i) => 'msg-$i');
        late StateSetter setHostState;

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              setHostState = setState;
              return SizedBox(
                width: 360,
                height: 280,
                child: ShadMessageScrollerProvider(
                  controller: controller,
                  child: ShadMessageScroller(
                    children: [
                      ShadMessageScrollerViewport(
                        child: ShadMessageScrollerContent(
                          gap: 8,
                          padding: const EdgeInsets.all(8),
                          children: items
                              .map(
                                (id) => ShadMessageScrollerItem(
                                  key: ValueKey(id),
                                  messageId: id,
                                  child: _buildRow(id, id, height: 80),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const ShadMessageScrollerButton(animate: false),
                    ],
                  ),
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(controller.isAtBottom, isTrue);
        expect(controller.isFollowing, isTrue);

        // Append a new message while at bottom -> autoScroll keeps us pinned to bottom
        setHostState(() => items.add('msg-8'));
        await tester.pumpAndSettle();
        expect(controller.isAtBottom, isTrue);
        expect(controller.hasNewMessages, isFalse);

        // User scrolls up away from bottom -> releases follow-output
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, 260),
        );
        await tester.pumpAndSettle();

        expect(controller.isAtBottom, isFalse);
        expect(controller.isFollowing, isFalse);
        final pausedOffset = controller.scrollController.offset;

        // Append another message while user is reading earlier messages
        setHostState(() => items.add('msg-9'));
        await tester.pumpAndSettle();

        expect(controller.scrollController.offset, closeTo(pausedOffset, 1.0));
        expect(controller.hasNewMessages, isTrue);

        // Scroll back to bottom clears hasNewMessages & re-engages following
        await controller.scrollToBottom(animate: false);
        await tester.pumpAndSettle();
        expect(controller.hasNewMessages, isFalse);
        expect(controller.isFollowing, isTrue);
      },
    );

    testWidgets(
      'scrollToItem jumps to target id and returns false for unknown id',
      (tester) async {
        final controller = ShadMessageScrollerController(
          defaultScrollPosition: ShadMessageScrollerPosition.start,
        );
        addTearDown(controller.dispose);

        await pumpShadApp(
          tester,
          SizedBox(
            width: 360,
            height: 260,
            child: ShadMessageScrollerProvider(
              controller: controller,
              child: ShadMessageScroller(
                viewport: ShadMessageScrollerViewport(
                  child: ShadMessageScrollerContent(
                    gap: 10,
                    padding: const EdgeInsets.all(10),
                    children: List.generate(
                      12,
                      (i) => ShadMessageScrollerItem(
                        messageId: 'item-$i',
                        scrollAnchor: i % 3 == 0,
                        child: _buildRow('item-$i', 'Item $i', height: 90),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(controller.isAtTop, isTrue);

        final found = await controller.scrollToItem('item-6', animate: false);
        await tester.pumpAndSettle();
        expect(found, isTrue);
        expect(controller.scrollController.offset, greaterThan(400));
        expect(controller.visibleMessageIds, contains('item-6'));

        final missing = await controller.scrollToItem(
          'does-not-exist',
          animate: false,
        );
        expect(missing, isFalse);
      },
    );

    testWidgets('anchorTurn positions turn near top with peek spacer', (
      tester,
    ) async {
      final controller = ShadMessageScrollerController(
        scrollPreviousItemPeek: 48.0,
      );
      addTearDown(controller.dispose);

      await pumpShadApp(
        tester,
        SizedBox(
          width: 360,
          height: 300,
          child: ShadMessageScrollerProvider(
            controller: controller,
            child: ShadMessageScroller(
              viewport: ShadMessageScrollerViewport(
                child: ShadMessageScrollerContent(
                  gap: 10,
                  padding: const EdgeInsets.all(10),
                  children: List.generate(
                    6,
                    (i) => ShadMessageScrollerItem(
                      messageId: 'turn-$i',
                      scrollAnchor: i == 5,
                      child: _buildRow('turn-$i', 'Turn $i', height: 90),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final anchored = await controller.anchorTurn('turn-5', animate: false);
      await tester.pumpAndSettle();

      expect(anchored, isTrue);
      expect(controller.spacerHeight, greaterThan(0));

      final viewportTop = tester
          .getTopLeft(find.byType(SingleChildScrollView))
          .dy;
      final turnTop = tester
          .getTopLeft(find.byKey(const ValueKey('row-turn-5')))
          .dy;
      // turn-5 sits approximately scrollPreviousItemPeek (48px) below viewport top
      expect(turnTop - viewportTop, closeTo(48.0, 2.0));
    });

    testWidgets(
      'preserveScrollOnPrepend keeps visible row stable when history prepends',
      (tester) async {
        final controller = ShadMessageScrollerController(
          defaultScrollPosition: ShadMessageScrollerPosition.start,
          preserveScrollOnPrepend: true,
        );
        addTearDown(controller.dispose);

        var items = ['m5', 'm6', 'm7', 'm8', 'm9', 'm10'];
        late StateSetter setHostState;

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              setHostState = setState;
              return SizedBox(
                width: 360,
                height: 260,
                child: ShadMessageScrollerProvider(
                  controller: controller,
                  child: ShadMessageScroller(
                    viewport: ShadMessageScrollerViewport(
                      child: ShadMessageScrollerContent(
                        gap: 10,
                        padding: const EdgeInsets.all(10),
                        children: items
                            .map(
                              (id) => ShadMessageScrollerItem(
                                key: ValueKey(id),
                                messageId: id,
                                child: _buildRow(id, 'Message $id', height: 90),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        final beforeY = tester
            .getTopLeft(find.byKey(const ValueKey('row-m5')))
            .dy;

        // Prepend 4 older messages above m5
        setHostState(() {
          items = ['m1', 'm2', 'm3', 'm4', ...items];
        });
        await tester.pumpAndSettle();

        final afterY = tester
            .getTopLeft(find.byKey(const ValueKey('row-m5')))
            .dy;
        expect(afterY, closeTo(beforeY, 2.0));
        expect(controller.scrollController.offset, greaterThan(300));
      },
    );

    testWidgets(
      'defaultScrollPosition.lastAnchor opens at last scrollAnchor turn',
      (tester) async {
        final controller = ShadMessageScrollerController(
          defaultScrollPosition: ShadMessageScrollerPosition.lastAnchor,
        );
        addTearDown(controller.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 360,
              height: 240,
              child: ShadMessageScrollerProvider(
                controller: controller,
                child: ShadMessageScroller(
                  viewport: ShadMessageScrollerViewport(
                    child: ShadMessageScrollerContent(
                      gap: 10,
                      padding: const EdgeInsets.all(10),
                      children: [
                        ShadMessageScrollerItem(
                          messageId: 'u1',
                          scrollAnchor: true,
                          child: _buildRow('u1', 'User 1', height: 90),
                        ),
                        ShadMessageScrollerItem(
                          messageId: 'a1',
                          child: _buildRow('a1', 'Assistant 1', height: 220),
                        ),
                        ShadMessageScrollerItem(
                          messageId: 'u2',
                          scrollAnchor: true,
                          child: _buildRow('u2', 'User 2', height: 90),
                        ),
                        ShadMessageScrollerItem(
                          messageId: 'a2',
                          child: _buildRow('a2', 'Assistant 2', height: 420),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Opened at u2 (the last anchor), not at the absolute bottom of a2
        expect(controller.isAtBottom, isFalse);
        final viewportTop = tester
            .getTopLeft(find.byType(SingleChildScrollView))
            .dy;
        final u2Top = tester
            .getTopLeft(find.byKey(const ValueKey('row-u2')))
            .dy;
        expect(u2Top - viewportTop, closeTo(0.0, 2.0));
      },
    );

    testWidgets(
      'defaultScrollPosition.lastAnchor falls back to end when last turn fits',
      (tester) async {
        final controller = ShadMessageScrollerController(
          defaultScrollPosition: ShadMessageScrollerPosition.lastAnchor,
        );
        addTearDown(controller.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 360,
              height: 320,
              child: ShadMessageScrollerProvider(
                controller: controller,
                child: ShadMessageScroller(
                  viewport: ShadMessageScrollerViewport(
                    child: ShadMessageScrollerContent(
                      gap: 10,
                      padding: const EdgeInsets.all(10),
                      children: [
                        ShadMessageScrollerItem(
                          messageId: 'u1',
                          scrollAnchor: true,
                          child: _buildRow('u1', 'User 1', height: 90),
                        ),
                        ShadMessageScrollerItem(
                          messageId: 'a1',
                          child: _buildRow('a1', 'Assistant 1', height: 300),
                        ),
                        ShadMessageScrollerItem(
                          messageId: 'u2',
                          scrollAnchor: true,
                          child: _buildRow('u2', 'User 2', height: 60),
                        ),
                        ShadMessageScrollerItem(
                          messageId: 'a2',
                          child: _buildRow('a2', 'Assistant 2', height: 80),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Last turn (u2 + a2 = 150px) fits in 320px viewport -> falls back to end
        expect(controller.isAtBottom, isTrue);
      },
    );

    testWidgets('maybeOf returns null outside provider', (tester) async {
      ShadMessageScrollerController? result;
      await pumpShadApp(
        tester,
        Builder(
          builder: (context) {
            result = ShadMessageScroller.maybeOf(context);
            return const SizedBox.shrink();
          },
        ),
      );
      expect(result, isNull);
    });
  });
}
