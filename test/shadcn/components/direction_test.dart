import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/direction.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadDirectionProvider & ShadDirection', () {
    testWidgets('provides LTR and RTL via ShadDirection.of and maybeOf', (
      tester,
    ) async {
      TextDirection? resolvedDir;
      TextDirection? maybeDir;
      bool? isRtl;
      TextDirection? flutterDir;

      await pumpShadApp(
        tester,
        ShadDirectionProvider(
          dir: TextDirection.rtl,
          child: Builder(
            builder: (context) {
              resolvedDir = ShadDirection.of(context);
              maybeDir = ShadDirection.maybeOf(context);
              isRtl = ShadDirection.isRtl(context);
              flutterDir = Directionality.of(context);
              return const Text('مرحبا');
            },
          ),
        ),
      );

      expect(resolvedDir, TextDirection.rtl);
      expect(maybeDir, TextDirection.rtl);
      expect(isRtl, isTrue);
      expect(flutterDir, TextDirection.rtl);
    });

    testWidgets(
      'maybeOf returns null outside provider; of falls back cleanly',
      (tester) async {
        TextDirection? maybeOutside;
        TextDirection? ofWithAmbientRtl;
        TextDirection? ofBare;

        await pumpShadApp(
          tester,
          Builder(
            builder: (context) {
              maybeOutside = ShadDirection.maybeOf(context);
              ofWithAmbientRtl = ShadDirection.of(context);
              return const SizedBox();
            },
          ),
          textDirection: TextDirection.rtl,
        );

        expect(maybeOutside, isNull);
        expect(ofWithAmbientRtl, TextDirection.rtl);

        await tester.pumpWidget(
          Builder(
            builder: (context) {
              maybeOutside = ShadDirection.maybeOf(context);
              ofBare = ShadDirection.of(context);
              return const SizedBox();
            },
          ),
        );

        expect(maybeOutside, isNull);
        expect(ofBare, TextDirection.ltr);
      },
    );

    testWidgets('supports nested providers and mirrors Row layout in RTL', (
      tester,
    ) async {
      TextDirection? outerDir;
      TextDirection? innerDir;

      await pumpShadApp(
        tester,
        ShadDirectionProvider(
          dir: TextDirection.rtl,
          child: Column(
            children: [
              Builder(
                builder: (context) {
                  outerDir = ShadDirection.of(context);
                  return const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(key: ValueKey('first'), width: 40, height: 20),
                      SizedBox(key: ValueKey('second'), width: 40, height: 20),
                    ],
                  );
                },
              ),
              ShadDirectionProvider(
                dir: TextDirection.ltr,
                child: Builder(
                  builder: (context) {
                    innerDir = ShadDirection.of(context);
                    return const Text('LTR child');
                  },
                ),
              ),
            ],
          ),
        ),
        theme: const ShadThemeData.dark(),
      );

      expect(outerDir, TextDirection.rtl);
      expect(innerDir, TextDirection.ltr);

      final firstLeft = tester.getTopLeft(find.byKey(const ValueKey('first')));
      final secondLeft = tester.getTopLeft(
        find.byKey(const ValueKey('second')),
      );
      // In RTL, the first item is laid out to the right of the second item.
      expect(firstLeft.dx, greaterThan(secondLeft.dx));
    });

    testWidgets('notifies descendants when dir changes dynamically', (
      tester,
    ) async {
      var dir = TextDirection.ltr;
      TextDirection? observed;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return ShadDirectionProvider(
              dir: dir,
              child: Builder(
                builder: (innerContext) {
                  observed = ShadDirection.of(innerContext);
                  return GestureDetector(
                    onTap: () => setState(() => dir = TextDirection.rtl),
                    child: const Text('Switch'),
                  );
                },
              ),
            );
          },
        ),
      );

      expect(observed, TextDirection.ltr);

      await tester.tap(find.text('Switch'));
      await tester.pump();
      expect(observed, TextDirection.rtl);
    });
  });
}
