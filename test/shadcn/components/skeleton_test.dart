import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/skeleton.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadSkeleton', () {
    testWidgets(
      'renders rectangle, circle shape, custom color, and pulse animation',
      (tester) async {
        const light = ShadThemeData.light();

        await pumpShadApp(
          tester,
          const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                ShadSkeleton(
                  key: Key('avatar'),
                  width: 48,
                  height: 48,
                  shape: BoxShape.circle,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    ShadSkeleton(key: Key('line1'), width: 200, height: 16),
                    ShadSkeleton(
                      key: Key('line2'),
                      width: 150,
                      height: 16,
                      color: Color(0xFF123456),
                      semanticLabel: 'Loading name',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        expect(
          tester.getSize(find.byKey(const Key('avatar'))),
          const Size(48, 48),
        );
        expect(
          tester.getSize(find.byKey(const Key('line1'))),
          const Size(200, 16),
        );

        final avatarBox = tester.widget<Container>(
          find.descendant(
            of: find.byKey(const Key('avatar')),
            matching: find.byType(Container),
          ),
        );
        final avatarDeco = avatarBox.decoration! as BoxDecoration;
        expect(avatarDeco.shape, BoxShape.circle);
        expect(avatarDeco.borderRadius, isNull);
        expect(avatarDeco.color, light.colors.accent);

        final line2Box = tester.widget<Container>(
          find.descendant(
            of: find.byKey(const Key('line2')),
            matching: find.byType(Container),
          ),
        );
        expect(
          (line2Box.decoration! as BoxDecoration).color,
          const Color(0xFF123456),
        );

        final sem = tester.getSemantics(find.byKey(const Key('line2')));
        expect(sem.label, 'Loading name');

        // Pulse animation runs and lowers opacity mid-cycle.
        final fadeBefore = tester.widget<FadeTransition>(
          find.descendant(
            of: find.byKey(const Key('line1')),
            matching: find.byType(FadeTransition),
          ),
        );
        final startOpacity = fadeBefore.opacity.value;

        await tester.pump(const Duration(milliseconds: 500));
        final midOpacity = fadeBefore.opacity.value;
        expect(midOpacity, lessThan(startOpacity));
        expect(midOpacity, greaterThanOrEqualTo(0.5));
      },
    );

    testWidgets(
      'stops animation when animate is false or toggled dynamically',
      (tester) async {
        var animate = true;

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShadSkeleton(
                    key: const Key('toggle-skeleton'),
                    width: 100,
                    height: 20,
                    animate: animate,
                  ),
                  GestureDetector(
                    onTap: () => setState(() => animate = !animate),
                    child: const Text('Toggle'),
                  ),
                ],
              );
            },
          ),
        );

        expect(find.byType(FadeTransition), findsOneWidget);

        await tester.tap(find.text('Toggle'));
        await tester.pumpAndSettle();
        expect(find.byType(FadeTransition), findsNothing);
      },
    );

    testWidgets('respects MediaQuery disableAnimations (reduced motion)', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Center(child: ShadSkeleton(width: 120, height: 16)),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(FadeTransition), findsNothing);
    });

    testWidgets('respects RTL layout and dark theme colors', (tester) async {
      const dark = ShadThemeData.dark();

      await pumpShadApp(
        tester,
        const Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              ShadSkeleton(
                key: Key('rtl-avatar'),
                width: 40,
                height: 40,
                shape: BoxShape.circle,
                animate: false,
              ),
              ShadSkeleton(
                key: Key('rtl-bar'),
                width: 120,
                height: 16,
                animate: false,
              ),
            ],
          ),
        ),
        theme: dark,
        textDirection: TextDirection.rtl,
      );

      await tester.pumpAndSettle();

      // In RTL, avatar sits to the right of the bar.
      expect(
        tester.getTopLeft(find.byKey(const Key('rtl-avatar'))).dx,
        greaterThan(tester.getTopLeft(find.byKey(const Key('rtl-bar'))).dx),
      );

      final barBox = tester.widget<Container>(
        find.descendant(
          of: find.byKey(const Key('rtl-bar')),
          matching: find.byType(Container),
        ),
      );
      expect((barBox.decoration! as BoxDecoration).color, dark.colors.accent);
    });
  });
}
