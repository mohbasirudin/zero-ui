import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/progress.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadProgress', () {
    testWidgets(
      'renders determinate progress, clamps bounds, and updates smoothly',
      (tester) async {
        double value = 25;

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: SizedBox(
                  width: 200,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      ShadProgress(
                        key: const ValueKey('main'),
                        value: value,
                        semanticLabel: 'Upload',
                      ),
                      const ShadProgress(
                        key: ValueKey('clampedLow'),
                        value: -20,
                      ),
                      const ShadProgress(
                        key: ValueKey('clampedHigh'),
                        value: 250,
                        max: 200,
                      ),
                      GestureDetector(
                        key: const ValueKey('bump'),
                        onTap: () => setState(() => value = 75),
                        child: const Text('Bump'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );

        AnimatedFractionallySizedBox indicatorOf(String key) {
          return tester.widget<AnimatedFractionallySizedBox>(
            find.descendant(
              of: find.byKey(ValueKey(key)),
              matching: find.byType(AnimatedFractionallySizedBox),
            ),
          );
        }

        expect(indicatorOf('main').widthFactor, closeTo(0.25, 0.001));
        expect(indicatorOf('clampedLow').widthFactor, 0.0);
        expect(indicatorOf('clampedHigh').widthFactor, 1.0);

        final semantics = tester.getSemantics(
          find.byKey(const ValueKey('main')),
        );
        expect(semantics.value, '25%');

        await tester.tap(find.byKey(const ValueKey('bump')));
        await tester.pumpAndSettle();
        expect(indicatorOf('main').widthFactor, closeTo(0.75, 0.001));
      },
    );

    testWidgets(
      'renders indeterminate animation when value is null or indeterminate is true',
      (tester) async {
        await pumpShadApp(
          tester,
          const Center(
            child: SizedBox(
              width: 200,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  ShadProgress(key: ValueKey('nullVal')),
                  ShadProgress(
                    key: ValueKey('explicitIndeterminate'),
                    value: 50,
                    indeterminate: true,
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byType(FractionallySizedBox), findsNWidgets(2));
      },
    );

    testWidgets(
      'supports ShadProgressLabel, ShadProgressValue, shorthand props, and custom builder',
      (tester) async {
        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  const ShadProgress(
                    key: ValueKey('composed'),
                    value: 56,
                    children: [
                      ShadProgressLabel(text: 'Upload progress'),
                      ShadProgressValue(),
                    ],
                  ),
                  ShadProgress(
                    key: const ValueKey('custom'),
                    value: 40,
                    max: 200,
                    label: const ShadProgressLabel(text: 'Files'),
                    valueLabel: ShadProgressValue(
                      builder: (context, value, max) =>
                          Text('${value?.round()}/${max.round()}'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Upload progress'), findsOneWidget);
        expect(find.text('56%'), findsOneWidget);
        expect(find.text('Files'), findsOneWidget);
        expect(find.text('40/200'), findsOneWidget);
      },
    );

    testWidgets('supports custom styling, dark theme, and RTL directionality', (
      tester,
    ) async {
      const dark = ShadThemeData.dark();

      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 240,
            child: ShadProgress(
              value: 50,
              height: 12.0,
              backgroundColor: Color(0xFF222222),
              indicatorColor: Color(0xFF00AAFF),
              children: [
                ShadProgressLabel(key: ValueKey('label'), text: 'تقدم الرفع'),
                ShadProgressValue(key: ValueKey('val')),
              ],
            ),
          ),
        ),
        theme: dark,
        textDirection: TextDirection.rtl,
      );

      // In RTL, label is on the right and percentage is on the left.
      expect(
        tester.getCenter(find.byKey(const ValueKey('label'))).dx,
        greaterThan(tester.getCenter(find.byKey(const ValueKey('val'))).dx),
      );

      // Indicator fills from right edge in RTL.
      final trackRect = tester.getRect(find.byType(ClipRRect));
      final indicatorRect = tester.getRect(find.byType(DecoratedBox));
      expect(trackRect.height, 12.0);
      expect(indicatorRect.right, closeTo(trackRect.right, 0.01));
      expect(indicatorRect.width, closeTo(120.0, 0.5));
    });
  });
}
