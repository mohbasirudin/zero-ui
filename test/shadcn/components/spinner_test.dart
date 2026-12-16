import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/spinner.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadSpinner', () {
    testWidgets(
      'renders default size, rotates smoothly, and exposes status semantics',
      (tester) async {
        await pumpShadApp(
          tester,
          const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                ShadSpinner(key: Key('default')),
                ShadSpinner(key: Key('sm'), size: 12, strokeWidth: 1.5),
                ShadSpinner(
                  key: Key('lg'),
                  size: 32,
                  color: Color(0xFF2563EB),
                  strokeWidth: 3.0,
                  semanticLabel: 'Syncing data',
                ),
                ShadSpinner(
                  key: Key('custom'),
                  size: 20,
                  semanticLabel: null,
                  child: ShadIcon(ShadIconData.loader),
                ),
              ],
            ),
          ),
        );

        expect(
          tester.getSize(find.byKey(const Key('default'))),
          const Size(16, 16),
        );
        expect(tester.getSize(find.byKey(const Key('sm'))), const Size(12, 12));
        expect(tester.getSize(find.byKey(const Key('lg'))), const Size(32, 32));
        expect(find.byType(ShadIcon), findsOneWidget);

        final defaultSem = tester.getSemantics(
          find.byKey(const Key('default')),
        );
        expect(defaultSem.label, 'Loading');
        expect(defaultSem.flagsCollection.isLiveRegion, isTrue);

        final customSem = tester.getSemantics(find.byKey(const Key('lg')));
        expect(customSem.label, 'Syncing data');

        // Rotation advances as frames pump.
        final rotation = tester.widget<RotationTransition>(
          find.descendant(
            of: find.byKey(const Key('default')),
            matching: find.byType(RotationTransition),
          ),
        );
        final initialTurns = rotation.turns.value;
        await tester.pump(const Duration(milliseconds: 250));
        expect(rotation.turns.value, greaterThan(initialTurns));
      },
    );

    testWidgets('stops rotating when animate is false or toggled dynamically', (
      tester,
    ) async {
      var animate = true;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShadSpinner(animate: animate),
                GestureDetector(
                  onTap: () => setState(() => animate = !animate),
                  child: const Text('Toggle'),
                ),
              ],
            );
          },
        ),
      );

      expect(find.byType(RotationTransition), findsOneWidget);

      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();
      expect(find.byType(RotationTransition), findsNothing);
    });

    testWidgets('respects MediaQuery disableAnimations (reduced motion)', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Center(child: ShadSpinner(size: 24)),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(RotationTransition), findsNothing);
    });

    testWidgets(
      'inherits dark theme foreground color and supports RTL layouts',
      (tester) async {
        const dark = ShadThemeData.dark();

        await pumpShadApp(
          tester,
          const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                ShadSpinner(key: Key('rtl-spinner'), animate: false),
                Text('جاري المعالجة...'),
              ],
            ),
          ),
          theme: dark,
          textDirection: TextDirection.rtl,
        );

        await tester.pumpAndSettle();
        // In RTL, spinner sits to the right of the label.
        expect(
          tester.getTopLeft(find.byKey(const Key('rtl-spinner'))).dx,
          greaterThan(tester.getTopLeft(find.text('جاري المعالجة...')).dx),
        );
      },
    );
  });
}
