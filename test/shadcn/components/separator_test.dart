import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/separator.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadSeparator', () {
    testWidgets('renders horizontal separator filling bounded width', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 240,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [Text('Header'), ShadSeparator(), Text('Body')],
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(ShadSeparator));
      expect(size.width, closeTo(240.0, 0.01));
      expect(size.height, closeTo(1.0, 0.01));
    });

    testWidgets('renders vertical separator inside fixed-height Row', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            height: 20,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Blog'),
                ShadSeparator(orientation: ShadSeparatorOrientation.vertical),
                Text('Docs'),
                ShadSeparator.vertical(),
                Text('Source'),
              ],
            ),
          ),
        ),
      );

      final separators = find.byType(ShadSeparator);
      expect(separators, findsNWidgets(2));

      final size = tester.getSize(separators.first);
      expect(size.width, closeTo(1.0, 0.01));
      expect(size.height, closeTo(20.0, 0.01));
    });

    testWidgets(
      'works safely inside IntrinsicHeight, IntrinsicWidth, and unbounded axes',
      (tester) async {
        await pumpShadApp(
          tester,
          const Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 60, height: 36, child: Text('Settings')),
                    ShadSeparator.vertical(),
                    SizedBox(width: 60, height: 36, child: Text('Account')),
                  ],
                ),
              ),
              IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 150, height: 20),
                    ShadSeparator.horizontal(),
                  ],
                ),
              ),
              // Unbounded vertical height inside Column -> Row
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('A'),
                  ShadSeparator.vertical(key: ValueKey('unbounded-v')),
                  Text('B'),
                ],
              ),
            ],
          ),
        );

        expect(
          tester.getSize(find.byType(ShadSeparator).at(0)),
          const Size(1.0, 36.0),
        );
        expect(
          tester.getSize(find.byType(ShadSeparator).at(1)),
          const Size(150.0, 1.0),
        );
        expect(
          tester.getSize(find.byKey(const ValueKey('unbounded-v'))),
          const Size(1.0, 16.0),
        );
      },
    );

    testWidgets('supports thickness, length, color, margin, and dark theme', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: ShadSeparator(
            thickness: 3.0,
            length: 100.0,
            color: Color(0xFFFF0000),
            margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
          ),
        ),
        theme: const ShadThemeData.dark(),
        textDirection: TextDirection.rtl,
      );

      final size = tester.getSize(find.byType(ShadSeparator));
      expect(size.width, closeTo(108.0, 0.01));
      expect(size.height, closeTo(19.0, 0.01));
    });

    testWidgets('respects decorative flag for semantics', (tester) async {
      final handle = tester.ensureSemantics();

      await pumpShadApp(
        tester,
        const Column(
          children: [
            ShadSeparator(key: ValueKey('decorative'), decorative: true),
            ShadSeparator(
              key: ValueKey('semantic'),
              decorative: false,
              semanticLabel: 'Section divider',
            ),
          ],
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('decorative')),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );

      final semantics = tester.getSemantics(
        find.byKey(const ValueKey('semantic')),
      );
      expect(semantics.label, 'Section divider');

      handle.dispose();
    });

    test('asserts thickness > 0', () {
      expect(() => ShadSeparator(thickness: 0), throwsAssertionError);
      expect(() => ShadSeparator.vertical(thickness: -1), throwsAssertionError);
    });
  });
}
