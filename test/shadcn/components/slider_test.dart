import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/slider.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadSlider', () {
    testWidgets(
      'renders single-thumb slider in light & dark themes and handles tap & drag',
      (tester) async {
        for (final theme in const [
          ShadThemeData.light(),
          ShadThemeData.dark(),
        ]) {
          List<double>? latest;
          List<double>? ended;

          await pumpShadApp(
            tester,
            Center(
              child: SizedBox(
                width: 216, // usableLength = 216 - 16 = 200
                child: ShadSlider(
                  defaultValues: const [25],
                  min: 0,
                  max: 100,
                  step: 1,
                  onChanged: (v) => latest = v,
                  onChangeEnd: (v) => ended = v,
                ),
              ),
            ),
            theme: theme,
          );

          final rect = tester.getRect(find.byType(ShadSlider));
          // Tap at 75% along usable track: left + 8 + 0.75 * 200 = left + 158
          await tester.tapAt(Offset(rect.left + 158, rect.center.dy));
          await tester.pump();

          expect(latest, [75.0]);
          expect(ended, [75.0]);

          // Drag left from 75% to 50% (delta -50px on 200px usable track -> 50)
          await tester.dragFrom(
            Offset(rect.left + 158, rect.center.dy),
            const Offset(-50, 0),
          );
          await tester.pump();

          expect(latest, [50.0]);
          expect(ended, [50.0]);
        }
      },
    );

    testWidgets(
      'supports 2-thumb range and arbitrary multi-thumb sliders with neighbor clamping',
      (tester) async {
        List<double> current = [25, 50];

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 216,
              child: ShadSlider(
                key: const ValueKey('range'),
                defaultValues: const [25, 50],
                min: 0,
                max: 100,
                step: 5,
                onChanged: (v) => current = v,
              ),
            ),
          ),
        );

        final rect = tester.getRect(find.byKey(const ValueKey('range')));
        // Drag first thumb (at 25 -> left + 8 + 50 = left + 58) far right past second thumb (50)
        await tester.dragFrom(
          Offset(rect.left + 58, rect.center.dy),
          const Offset(100, 0),
        );
        await tester.pump();
        // First thumb should clamp at neighbor's value (50) rather than crossing
        expect(current[0], 50.0);
        expect(current[1], 50.0);

        // Arbitrary 3-thumb slider
        List<double> multi = [10, 20, 70];
        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 216,
              child: ShadSlider(
                key: const ValueKey('multi'),
                defaultValues: const [10, 20, 70],
                min: 0,
                max: 100,
                step: 10,
                onChanged: (v) => multi = v,
              ),
            ),
          ),
        );

        // Should mount 3 thumb Focus nodes inside the slider
        final multiRect = tester.getRect(find.byKey(const ValueKey('multi')));
        // Tap at 90% -> moves nearest (3rd) thumb from 70 to 90
        await tester.tapAt(
          Offset(multiRect.left + 8 + 180, multiRect.center.dy),
        );
        await tester.pump();
        expect(multi, [10.0, 20.0, 90.0]);
      },
    );

    testWidgets(
      'supports controlled fractional step values without float drift',
      (tester) async {
        List<double> values = [0.3, 0.7];
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: SizedBox(
                  width: 216,
                  child: ShadSlider(
                    values: values,
                    min: 0,
                    max: 1,
                    step: 0.1,
                    focusNode: focusNode,
                    onChanged: (next) => setState(() => values = next),
                  ),
                ),
              );
            },
          ),
        );

        focusNode.requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(values, [0.4, 0.7]);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump();
        expect(values, [0.3, 0.7]);
      },
    );

    testWidgets('supports vertical orientation drag and tap', (tester) async {
      List<double> values = [50];

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            height: 216, // usable = 200
            child: ShadSlider(
              orientation: ShadSliderOrientation.vertical,
              defaultValues: const [50],
              min: 0,
              max: 100,
              step: 1,
              onChanged: (v) => values = v,
            ),
          ),
        ),
      );

      final rect = tester.getRect(find.byType(ShadSlider));
      // Tap near top (top + 8 + 0.25 * 200 -> fraction 0.75 -> 75)
      await tester.tapAt(Offset(rect.center.dx, rect.top + 58));
      await tester.pump();
      expect(values, [75.0]);

      // Drag down by 50px -> drops from 75 to 50
      await tester.dragFrom(
        Offset(rect.center.dx, rect.top + 58),
        const Offset(0, 50),
      );
      await tester.pump();
      expect(values, [50.0]);
    });

    testWidgets(
      'supports full keyboard navigation (arrows, PageUp/Down, Home/End)',
      (tester) async {
        List<double> values = [50];
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 216,
              child: ShadSlider(
                defaultValues: const [50],
                min: 0,
                max: 100,
                step: 5,
                focusNode: focusNode,
                onChanged: (v) => values = v,
              ),
            ),
          ),
        );

        focusNode.requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(values, [55.0]);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        expect(values, [60.0]);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(values, [55.0]);

        await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
        await tester.pump();
        expect(values, [100.0]); // +50 clamped to 100

        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pump();
        expect(values, [50.0]);

        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pump();
        expect(values, [0.0]);

        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        expect(values, [100.0]);
      },
    );

    testWidgets('mirrors horizontal interaction and keyboard arrows in RTL', (
      tester,
    ) async {
      List<double> values = [25];
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 216,
            child: ShadSlider(
              defaultValues: const [25],
              min: 0,
              max: 100,
              step: 5,
              focusNode: focusNode,
              onChanged: (v) => values = v,
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      final rect = tester.getRect(find.byType(ShadSlider));
      // In RTL, left end is max (100) and right end is min (0).
      // Tap 25% from left -> fraction = 1 - 0.25 = 0.75 -> 75.
      await tester.tapAt(Offset(rect.left + 8 + 50, rect.center.dy));
      await tester.pump();
      expect(values, [75.0]);

      // In RTL, ArrowLeft increases value and ArrowRight decreases value.
      focusNode.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(values, [80.0]);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(values, [75.0]);
    });

    testWidgets(
      'disabled slider renders at 50% opacity and ignores interaction',
      (tester) async {
        var changed = false;
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 216,
              child: ShadSlider(
                defaultValues: const [50],
                disabled: true,
                focusNode: focusNode,
                onChanged: (_) => changed = true,
              ),
            ),
          ),
        );

        expect(find.byType(Opacity), findsOneWidget);
        final rect = tester.getRect(find.byType(ShadSlider));
        await tester.tapAt(Offset(rect.left + 160, rect.center.dy));
        await tester.drag(find.byType(ShadSlider), const Offset(50, 0));
        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();

        expect(changed, isFalse);
        expect(focusNode.hasFocus, isFalse);
      },
    );
  });
}
