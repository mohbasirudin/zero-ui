import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/scroll_area.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_scroll_fade.dart';

import '../test_helpers.dart';

void main() {
  group('ShadScrollArea & ShadScrollBar', () {
    testWidgets(
      'scrolls vertically with border, padding, thumbVisibility, and external controller',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        const light = ShadThemeData.light();

        await pumpShadApp(
          tester,
          Center(
            child: ShadScrollArea(
              key: const Key('vertical-area'),
              controller: controller,
              width: 220,
              height: 200,
              bordered: true,
              thumbVisibility: true,
              padding: const EdgeInsets.all(12),
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < 30; i++)
                    SizedBox(height: 32, child: Text('Tag v1.0.$i')),
                ],
              ),
            ),
          ),
        );

        expect(
          tester.getSize(find.byKey(const Key('vertical-area'))),
          const Size(220, 200),
        );
        expect(find.byType(ShadScrollBar), findsOneWidget);
        expect(find.byType(ShadScrollFade), findsNothing);
        expect(controller.offset, 0.0);

        // Drag upward to scroll down.
        await tester.drag(
          find.byKey(const Key('vertical-area')),
          const Offset(0, -150),
        );
        await tester.pumpAndSettle();
        expect(controller.offset, greaterThan(0.0));

        // Verify border decoration uses theme border color.
        final container = tester.widget<Container>(
          find.descendant(
            of: find.byKey(const Key('vertical-area')),
            matching: find.byType(Container),
          ),
        );
        final deco = container.decoration! as BoxDecoration;
        expect(deco.border, Border.all(color: light.colors.border));
      },
    );

    testWidgets('scrolls horizontally with horizontal ShadScrollBar and fade', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: ShadScrollArea(
            key: const Key('horizontal-area'),
            controller: controller,
            scrollDirection: Axis.horizontal,
            width: 240,
            height: 120,
            bordered: true,
            fade: true,
            thumbVisibility: true,
            borderRadius: BorderRadius.circular(12),
            child: Row(
              spacing: 12,
              children: [
                for (var i = 0; i < 12; i++)
                  SizedBox(width: 80, height: 80, child: Text('Artwork $i')),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(ShadScrollFade), findsOneWidget);
      final scrollBar = tester.widget<ShadScrollBar>(
        find.byType(ShadScrollBar),
      );
      expect(scrollBar.orientation, ShadScrollBarOrientation.horizontal);

      await tester.drag(
        find.byKey(const Key('horizontal-area')),
        const Offset(-180, 0),
      );
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0.0));
    });

    testWidgets(
      'supports controller swapping and internal controller lifecycle',
      (tester) async {
        final external = ScrollController();
        addTearDown(external.dispose);
        ScrollController? activeController;

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShadScrollArea(
                    controller: activeController,
                    width: 200,
                    height: 150,
                    child: Column(
                      children: [
                        for (var i = 0; i < 20; i++)
                          SizedBox(height: 30, child: Text('Item $i')),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() {
                      activeController = activeController == null
                          ? external
                          : null;
                    }),
                    child: const Text('Swap Controller'),
                  ),
                ],
              );
            },
          ),
        );

        await tester.tap(find.text('Swap Controller'));
        await tester.pump();
        expect(external.hasClients, isTrue);

        external.jumpTo(60);
        await tester.pump();
        expect(external.offset, 60.0);

        // Swap back to internal controller cleanly.
        await tester.tap(find.text('Swap Controller'));
        await tester.pump();
        expect(external.hasClients, isFalse);
      },
    );

    testWidgets(
      'standalone ShadScrollBar supports vertical & horizontal orientations',
      (tester) async {
        final vController = ScrollController();
        final hController = ScrollController();
        addTearDown(vController.dispose);
        addTearDown(hController.dispose);

        await pumpShadApp(
          tester,
          Column(
            children: [
              SizedBox(
                width: 200,
                height: 120,
                child: ShadScrollBar(
                  controller: vController,
                  orientation: ShadScrollBarOrientation.vertical,
                  thumbVisibility: true,
                  thickness: 8.0,
                  radius: const Radius.circular(4.0),
                  child: ListView.builder(
                    controller: vController,
                    itemCount: 20,
                    itemBuilder: (_, i) =>
                        SizedBox(height: 30, child: Text('V $i')),
                  ),
                ),
              ),
              SizedBox(
                width: 200,
                height: 80,
                child: ShadScrollBar(
                  controller: hController,
                  orientation: ShadScrollBarOrientation.horizontal,
                  thumbVisibility: true,
                  thickness: 6.0,
                  child: ListView.builder(
                    controller: hController,
                    scrollDirection: Axis.horizontal,
                    itemCount: 20,
                    itemBuilder: (_, i) =>
                        SizedBox(width: 60, child: Text('H $i')),
                  ),
                ),
              ),
            ],
          ),
        );

        await tester.drag(find.text('V 0'), const Offset(0, -100));
        await tester.pumpAndSettle();
        expect(vController.offset, greaterThan(0.0));

        await tester.drag(find.text('H 0'), const Offset(-100, 0));
        await tester.pumpAndSettle();
        expect(hController.offset, greaterThan(0.0));
      },
    );

    testWidgets('works cleanly in RTL and dark theme', (tester) async {
      const dark = ShadThemeData.dark();
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: ShadScrollArea(
            key: const Key('rtl-area'),
            controller: controller,
            width: 200,
            height: 160,
            bordered: true,
            fade: true,
            thumbVisibility: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 20; i++)
                  SizedBox(height: 28, child: Text('علامة $i')),
              ],
            ),
          ),
        ),
        theme: dark,
        textDirection: TextDirection.rtl,
      );

      await tester.drag(
        find.byKey(const Key('rtl-area')),
        const Offset(0, -120),
      );
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0.0));

      final rawBar = tester.widget<RawScrollbar>(find.byType(RawScrollbar));
      expect(rawBar.thumbColor, dark.colors.border);
    });
  });
}
