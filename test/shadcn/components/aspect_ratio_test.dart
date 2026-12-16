import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/aspect_ratio.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadAspectRatio', () {
    testWidgets('enforces 16/9, 1/1, and 9/16 aspect ratios accurately', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShadAspectRatio(
                key: ValueKey('wide'),
                ratio: 16 / 9,
                width: 320,
                child: ColoredBox(color: Color(0xFFCCCCCC)),
              ),
              ShadAspectRatio(
                key: ValueKey('square'),
                ratio: 1 / 1,
                width: 120,
                child: ColoredBox(color: Color(0xFFCCCCCC)),
              ),
              ShadAspectRatio(
                key: ValueKey('portrait'),
                ratio: 9 / 16,
                width: 90,
                child: ColoredBox(color: Color(0xFFCCCCCC)),
              ),
            ],
          ),
        ),
      );

      final wideSize = tester.getSize(find.byKey(const ValueKey('wide')));
      expect(wideSize.width, closeTo(320.0, 0.01));
      expect(wideSize.height, closeTo(180.0, 0.01));

      final squareSize = tester.getSize(find.byKey(const ValueKey('square')));
      expect(squareSize.width, closeTo(120.0, 0.01));
      expect(squareSize.height, closeTo(120.0, 0.01));

      final portraitSize = tester.getSize(
        find.byKey(const ValueKey('portrait')),
      );
      expect(portraitSize.width, closeTo(90.0, 0.01));
      expect(portraitSize.height, closeTo(160.0, 0.01));
    });

    testWidgets(
      'applies backgroundColor, borderRadius clipping, and maxWidth',
      (tester) async {
        const radius = BorderRadius.all(Radius.circular(10));
        const bg = Color(0xFFF5F5F5);

        await pumpShadApp(
          tester,
          const Center(
            child: ShadAspectRatio(
              ratio: 16 / 9,
              maxWidth: 200,
              backgroundColor: bg,
              borderRadius: radius,
              semanticLabel: 'Hero photo',
              child: Text('Photo'),
            ),
          ),
        );

        expect(find.text('Photo'), findsOneWidget);
        expect(find.byType(ClipRRect), findsOneWidget);

        final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
        expect(clip.borderRadius, radius);

        final decorated = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(ShadAspectRatio),
            matching: find.byType(DecoratedBox),
          ),
        );
        final boxDeco = decorated.decoration as BoxDecoration;
        expect(boxDeco.color, bg);
        expect(boxDeco.borderRadius, radius);

        final size = tester.getSize(find.byType(ShadAspectRatio));
        expect(size.width, lessThanOrEqualTo(200.0));
        expect(size.width / size.height, closeTo(16 / 9, 0.01));

        final semantics = tester.getSemantics(find.byType(ShadAspectRatio));
        expect(semantics.label, contains('Hero photo'));
      },
    );

    testWidgets('supports custom decoration, Clip.none, RTL, and dark theme', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: ShadAspectRatio(
            ratio: 4 / 3,
            width: 160,
            clipBehavior: Clip.none,
            decoration: BoxDecoration(
              color: Color(0xFF262626),
              borderRadius: BorderRadiusDirectional.only(
                topStart: Radius.circular(12),
                bottomEnd: Radius.circular(12),
              ),
            ),
            child: Text('منظر طبيعي جميل'),
          ),
        ),
        theme: const ShadThemeData.dark(),
        textDirection: TextDirection.rtl,
      );

      expect(find.text('منظر طبيعي جميل'), findsOneWidget);
      expect(find.byType(ClipRRect), findsNothing);
      final size = tester.getSize(find.byType(ShadAspectRatio));
      expect(size.width, closeTo(160.0, 0.01));
      expect(size.height, closeTo(120.0, 0.01));
    });

    test('asserts ratio > 0', () {
      expect(
        () => ShadAspectRatio(ratio: 0, child: const SizedBox()),
        throwsAssertionError,
      );
      expect(
        () => ShadAspectRatio(ratio: -1.5, child: const SizedBox()),
        throwsAssertionError,
      );
    });
  });
}
