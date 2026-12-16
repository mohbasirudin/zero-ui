import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/resizable.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadResizablePanelGroup', () {
    testWidgets(
      'renders horizontal panels with defaultSize and resizes via drag',
      (tester) async {
        List<double>? latestLayout;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 414, // 400px panels + 14px handle (withHandle: true)
              height: 200,
              child: ShadResizablePanelGroup(
                direction: ShadResizableDirection.horizontal,
                onLayout: (sizes) => latestLayout = sizes,
                children: const [
                  ShadResizablePanel(
                    defaultSize: 50,
                    minSize: 20,
                    maxSize: 80,
                    child: Center(child: Text('Left Panel')),
                  ),
                  ShadResizableHandle(withHandle: true),
                  ShadResizablePanel(
                    defaultSize: 50,
                    minSize: 20,
                    maxSize: 80,
                    child: Center(child: Text('Right Panel')),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Left Panel'), findsOneWidget);
        expect(find.text('Right Panel'), findsOneWidget);
        expect(find.byType(ShadIcon), findsOneWidget);

        final initialLeftWidth = tester
            .getSize(find.byType(ShadResizablePanel).first)
            .width;
        final initialRightWidth = tester
            .getSize(find.byType(ShadResizablePanel).last)
            .width;
        expect(initialLeftWidth, closeTo(200.0, 1.0));
        expect(initialRightWidth, closeTo(200.0, 1.0));

        // Drag handle right by +80px (+20%).
        await tester.drag(
          find.byType(ShadResizableHandle),
          const Offset(80, 0),
        );
        await tester.pump();

        expect(latestLayout, isNotNull);
        expect(latestLayout![0], closeTo(70.0, 1.5));
        expect(latestLayout![1], closeTo(30.0, 1.5));

        final resizedLeftWidth = tester
            .getSize(find.byType(ShadResizablePanel).first)
            .width;
        expect(resizedLeftWidth, closeTo(280.0, 4.0));

        // Drag further past maxSize (80%) -> clamps at 80/20.
        await tester.drag(
          find.byType(ShadResizableHandle),
          const Offset(200, 0),
        );
        await tester.pump();
        expect(latestLayout![0], closeTo(80.0, 0.5));
        expect(latestLayout![1], closeTo(20.0, 0.5));
      },
    );

    testWidgets('renders vertical panels and resizes vertically', (
      tester,
    ) async {
      List<double>? latestLayout;

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            height: 208, // 200px panels + 8px handle
            child: ShadResizablePanelGroup(
              direction: ShadResizableDirection.vertical,
              onLayout: (sizes) => latestLayout = sizes,
              children: const [
                ShadResizablePanel(
                  defaultSize: 25,
                  child: Center(child: Text('Header')),
                ),
                ShadResizableHandle(),
                ShadResizablePanel(
                  defaultSize: 75,
                  child: Center(child: Text('Content')),
                ),
              ],
            ),
          ),
        ),
      );

      final initialTopHeight = tester
          .getSize(find.byType(ShadResizablePanel).first)
          .height;
      expect(initialTopHeight, closeTo(50.0, 1.0));

      // Drag handle down by +50px (+25%).
      await tester.drag(find.byType(ShadResizableHandle), const Offset(0, 50));
      await tester.pump();

      expect(latestLayout, isNotNull);
      expect(latestLayout![0], closeTo(50.0, 1.5));
      expect(latestLayout![1], closeTo(50.0, 1.5));
    });

    testWidgets('supports keyboard arrow resizing and Home/End shortcuts', (
      tester,
    ) async {
      List<double>? latestLayout;
      final handleFocus = FocusNode();
      addTearDown(handleFocus.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 408,
            height: 200,
            child: ShadResizablePanelGroup(
              direction: ShadResizableDirection.horizontal,
              keyboardResizeStep: 10.0,
              onLayout: (sizes) => latestLayout = sizes,
              children: [
                const ShadResizablePanel(
                  defaultSize: 50,
                  minSize: 10,
                  maxSize: 90,
                  child: Center(child: Text('One')),
                ),
                ShadResizableHandle(focusNode: handleFocus),
                const ShadResizablePanel(
                  defaultSize: 50,
                  minSize: 10,
                  maxSize: 90,
                  child: Center(child: Text('Two')),
                ),
              ],
            ),
          ),
        ),
      );

      handleFocus.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(latestLayout![0], closeTo(60.0, 0.1));
      expect(latestLayout![1], closeTo(40.0, 0.1));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(latestLayout![0], closeTo(50.0, 0.1));

      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(latestLayout![0], closeTo(10.0, 0.1));
      expect(latestLayout![1], closeTo(90.0, 0.1));

      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(latestLayout![0], closeTo(90.0, 0.1));
      expect(latestLayout![1], closeTo(10.0, 0.1));
    });

    testWidgets('supports collapsible panel onCollapse and onExpand', (
      tester,
    ) async {
      var collapsedCount = 0;
      var expandedCount = 0;
      final controller = ShadResizableController();
      addTearDown(controller.dispose);
      final handleFocus = FocusNode();
      addTearDown(handleFocus.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 408,
            height: 200,
            child: ShadResizablePanelGroup(
              controller: controller,
              children: [
                ShadResizablePanel(
                  defaultSize: 30,
                  minSize: 20,
                  collapsible: true,
                  collapsedSize: 0,
                  onCollapse: () => collapsedCount++,
                  onExpand: () => expandedCount++,
                  child: const Center(child: Text('Sidebar')),
                ),
                ShadResizableHandle(focusNode: handleFocus),
                const ShadResizablePanel(
                  defaultSize: 70,
                  child: Center(child: Text('Main')),
                ),
              ],
            ),
          ),
        ),
      );

      // Collapse via keyboard Enter toggle on focused handle.
      handleFocus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(collapsedCount, 1);
      expect(controller.sizes[0], closeTo(0.0, 0.1));
      expect(controller.sizes[1], closeTo(100.0, 0.1));

      // Expand back via keyboard Enter toggle.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(expandedCount, 1);
      expect(controller.sizes[0], greaterThanOrEqualTo(20.0));
    });

    testWidgets('disabled handle ignores drag and keyboard input', (
      tester,
    ) async {
      var layoutCalls = 0;

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 408,
            height: 200,
            child: ShadResizablePanelGroup(
              onLayout: (_) => layoutCalls++,
              children: const [
                ShadResizablePanel(defaultSize: 50, child: Text('A')),
                ShadResizableHandle(disabled: true),
                ShadResizablePanel(defaultSize: 50, child: Text('B')),
              ],
            ),
          ),
        ),
      );

      await tester.drag(find.byType(ShadResizableHandle), const Offset(80, 0));
      await tester.pump();
      expect(layoutCalls, 0);
    });

    testWidgets('nested horizontal and vertical groups resize cleanly', (
      tester,
    ) async {
      List<double>? outerLayout;
      List<double>? innerLayout;

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 414,
            height: 214,
            child: ShadResizablePanelGroup(
              direction: ShadResizableDirection.horizontal,
              onLayout: (s) => outerLayout = s,
              children: [
                const ShadResizablePanel(
                  defaultSize: 50,
                  child: Center(child: Text('One')),
                ),
                const ShadResizableHandle(
                  key: Key('outer-handle'),
                  withHandle: true,
                ),
                ShadResizablePanel(
                  defaultSize: 50,
                  child: ShadResizablePanelGroup(
                    direction: ShadResizableDirection.vertical,
                    onLayout: (s) => innerLayout = s,
                    children: const [
                      ShadResizablePanel(
                        defaultSize: 25,
                        child: Center(child: Text('Two')),
                      ),
                      ShadResizableHandle(
                        key: Key('inner-handle'),
                        withHandle: true,
                      ),
                      ShadResizablePanel(
                        defaultSize: 75,
                        child: Center(child: Text('Three')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('One'), findsOneWidget);
      expect(find.text('Two'), findsOneWidget);
      expect(find.text('Three'), findsOneWidget);

      await tester.drag(
        find.byKey(const Key('outer-handle')),
        const Offset(40, 0),
      );
      await tester.pump();
      expect(outerLayout, isNotNull);
      expect(outerLayout![0], greaterThan(55.0));

      await tester.drag(
        find.byKey(const Key('inner-handle')),
        const Offset(0, 50),
      );
      await tester.pump();
      expect(innerLayout, isNotNull);
      expect(innerLayout![0], greaterThan(45.0));
    });

    testWidgets('mirrors drag direction in RTL horizontal layout', (
      tester,
    ) async {
      List<double>? latestLayout;

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 408,
            height: 200,
            child: ShadResizablePanelGroup(
              direction: ShadResizableDirection.horizontal,
              onLayout: (s) => latestLayout = s,
              children: const [
                ShadResizablePanel(
                  defaultSize: 50,
                  child: Center(child: Text('واحد')),
                ),
                ShadResizableHandle(),
                ShadResizablePanel(
                  defaultSize: 50,
                  child: Center(child: Text('اثنان')),
                ),
              ],
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      // In RTL, dragging left (-dx) widens Panel 0 (which sits on the right).
      await tester.drag(find.byType(ShadResizableHandle), const Offset(-80, 0));
      await tester.pump();

      expect(latestLayout, isNotNull);
      expect(latestLayout![0], closeTo(70.0, 1.5));
      expect(latestLayout![1], closeTo(30.0, 1.5));
    });
  });
}
