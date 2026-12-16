import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/carousel.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadCarousel', () {
    testWidgets(
      'navigates next/prev slides and updates button disabled states',
      (tester) async {
        ShadCarouselController? api;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 360,
              height: 200,
              child: ShadCarousel(
                onApiCreated: (c) => api = c,
                children: [
                  ShadCarouselContent(
                    children: [
                      for (var i = 1; i <= 3; i++)
                        ShadCarouselItem(
                          child: Center(child: Text('Slide $i')),
                        ),
                    ],
                  ),
                  const ShadCarouselPrevious(),
                  const ShadCarouselNext(),
                ],
              ),
            ),
          ),
        );

        expect(api, isNotNull);
        expect(api!.itemCount, 3);
        expect(api!.selectedIndex, 0);
        expect(api!.canScrollPrev, isFalse);
        expect(api!.canScrollNext, isTrue);
        expect(find.text('Slide 1'), findsOneWidget);

        // Tap Next button -> moves to Slide 2.
        await tester.tap(find.byType(ShadCarouselNext));
        await tester.pumpAndSettle();

        expect(api!.selectedIndex, 1);
        expect(api!.canScrollPrev, isTrue);
        expect(api!.canScrollNext, isTrue);
        expect(find.text('Slide 2'), findsOneWidget);

        // Tap Next again -> moves to Slide 3 (edge).
        await tester.tap(find.byType(ShadCarouselNext));
        await tester.pumpAndSettle();

        expect(api!.selectedIndex, 2);
        expect(api!.canScrollNext, isFalse);
        expect(find.text('Slide 3'), findsOneWidget);

        // Tapping Next when disabled does nothing.
        await tester.tap(find.byType(ShadCarouselNext));
        await tester.pumpAndSettle();
        expect(api!.selectedIndex, 2);

        // Tap Previous -> back to Slide 2.
        await tester.tap(find.byType(ShadCarouselPrevious));
        await tester.pumpAndSettle();
        expect(api!.selectedIndex, 1);
      },
    );

    testWidgets('supports loop: true wrapping in both directions', (
      tester,
    ) async {
      final controller = ShadCarouselController();
      addTearDown(controller.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 360,
            height: 200,
            child: ShadCarousel(
              controller: controller,
              opts: const ShadCarouselOptions(loop: true),
              children: [
                ShadCarouselContent(
                  children: [
                    for (var i = 0; i < 4; i++)
                      ShadCarouselItem(child: Center(child: Text('Loop $i'))),
                  ],
                ),
                const ShadCarouselPrevious(),
                const ShadCarouselNext(),
              ],
            ),
          ),
        ),
      );

      expect(controller.selectedIndex, 0);
      expect(controller.canScrollPrev, isTrue);
      expect(controller.canScrollNext, isTrue);

      // Wrap backwards from 0 -> 3.
      await tester.tap(find.byType(ShadCarouselPrevious));
      await tester.pumpAndSettle();
      expect(controller.selectedIndex, 3);
      expect(find.text('Loop 3'), findsOneWidget);

      // Wrap forwards from 3 -> 0.
      await tester.tap(find.byType(ShadCarouselNext));
      await tester.pumpAndSettle();
      expect(controller.selectedIndex, 0);
      expect(find.text('Loop 0'), findsOneWidget);
    });

    testWidgets('supports vertical orientation, arrows, and keyboard Up/Down', (
      tester,
    ) async {
      final controller = ShadCarouselController();
      final focusNode = FocusNode();
      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 260,
            height: 360,
            child: ShadCarousel(
              orientation: ShadCarouselOrientation.vertical,
              controller: controller,
              focusNode: focusNode,
              opts: const ShadCarouselOptions(
                align: ShadCarouselAlign.start,
                viewportFraction: 0.5,
              ),
              children: [
                ShadCarouselContent(
                  height: 220,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      ShadCarouselItem(child: Center(child: Text('V$i'))),
                  ],
                ),
                const ShadCarouselPrevious(),
                const ShadCarouselNext(),
              ],
            ),
          ),
        ),
      );

      // Vertical orientation uses arrowUp and arrowDown icons.
      final icons = tester.widgetList<ShadIcon>(find.byType(ShadIcon)).toList();
      expect(
        icons.map((i) => i.icon),
        containsAll([ShadIconData.arrowUp, ShadIconData.arrowDown]),
      );

      // Keyboard ArrowDown advances, ArrowUp rewinds.
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(controller.selectedIndex, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(controller.selectedIndex, 0);
    });

    testWidgets(
      'supports controller scrollTo, slidesToScroll, initialPage, and ChangeNotifier',
      (tester) async {
        final controller = ShadCarouselController();
        final notifications = <int>[];
        controller.addListener(
          () => notifications.add(controller.selectedIndex),
        );
        addTearDown(controller.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 360,
              height: 200,
              child: ShadCarousel(
                controller: controller,
                opts: const ShadCarouselOptions(
                  initialPage: 1,
                  slidesToScroll: 2,
                ),
                children: [
                  ShadCarouselContent(
                    children: [
                      for (var i = 0; i < 6; i++)
                        ShadCarouselItem(child: Center(child: Text('Card $i'))),
                    ],
                  ),
                  const ShadCarouselPrevious(),
                  const ShadCarouselNext(),
                ],
              ),
            ),
          ),
        );

        expect(controller.selectedIndex, 1);
        expect(find.text('Card 1'), findsOneWidget);

        // slidesToScroll: 2 advances from 1 -> 3.
        controller.scrollNext();
        await tester.pumpAndSettle();
        expect(controller.selectedIndex, 3);
        expect(find.text('Card 3'), findsOneWidget);

        // scrollTo jumps/animates directly to index 5.
        controller.scrollTo(5);
        await tester.pumpAndSettle();
        expect(controller.selectedIndex, 5);
        expect(find.text('Card 5'), findsOneWidget);
        expect(notifications, containsAllInOrder([3, 5]));
      },
    );

    testWidgets('supports RTL keyboard mirroring and reversed arrow icons', (
      tester,
    ) async {
      final controller = ShadCarouselController();
      final focusNode = FocusNode();
      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 360,
            height: 200,
            child: ShadCarousel(
              controller: controller,
              focusNode: focusNode,
              opts: const ShadCarouselOptions(direction: TextDirection.rtl),
              children: [
                ShadCarouselContent(
                  children: [
                    for (var i = 1; i <= 4; i++)
                      ShadCarouselItem(child: Center(child: Text('RTL $i'))),
                  ],
                ),
                const ShadCarouselPrevious(),
                const ShadCarouselNext(),
              ],
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      // In RTL, Previous is on the right (arrowRight), Next is on the left (arrowLeft).
      final prevRect = tester.getRect(find.byType(ShadCarouselPrevious));
      final nextRect = tester.getRect(find.byType(ShadCarouselNext));
      expect(prevRect.left, greaterThan(nextRect.left));

      final prevIcon = tester.widget<ShadIcon>(
        find.descendant(
          of: find.byType(ShadCarouselPrevious),
          matching: find.byType(ShadIcon),
        ),
      );
      final nextIcon = tester.widget<ShadIcon>(
        find.descendant(
          of: find.byType(ShadCarouselNext),
          matching: find.byType(ShadIcon),
        ),
      );
      expect(prevIcon.icon, ShadIconData.arrowRight);
      expect(nextIcon.icon, ShadIconData.arrowLeft);

      // In RTL, ArrowLeft advances to next slide, ArrowRight goes to previous.
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(controller.selectedIndex, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(controller.selectedIndex, 0);
    });
  });
}
