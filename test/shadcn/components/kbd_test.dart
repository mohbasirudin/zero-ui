import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/kbd.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadKbd & ShadKbdGroup', () {
    testWidgets('renders text, child icon, border, and custom semanticLabel', (
      tester,
    ) async {
      const light = ShadThemeData.light();

      await pumpShadApp(
        tester,
        const Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              ShadKbd(key: Key('text-kbd'), text: 'Ctrl'),
              ShadKbd(
                key: Key('icon-kbd'),
                bordered: true,
                semanticLabel: 'Search key',
                child: ShadIcon(ShadIconData.search),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Ctrl'), findsOneWidget);
      expect(find.byType(ShadIcon), findsOneWidget);

      final textSize = tester.getSize(find.byKey(const Key('text-kbd')));
      expect(textSize.width, greaterThanOrEqualTo(20.0));
      expect(textSize.height, greaterThanOrEqualTo(20.0));

      final textContainer = tester.widget<Container>(
        find.descendant(
          of: find.byKey(const Key('text-kbd')),
          matching: find.byType(Container),
        ),
      );
      final textDeco = textContainer.decoration! as BoxDecoration;
      expect(textDeco.color, light.colors.muted);
      expect(textDeco.border, isNull);

      final iconContainer = tester.widget<Container>(
        find.descendant(
          of: find.byKey(const Key('icon-kbd')),
          matching: find.byType(Container),
        ),
      );
      final iconDeco = iconContainer.decoration! as BoxDecoration;
      expect(iconDeco.border, isNotNull);

      // IconTheme inside ShadKbd provides size 12.
      final iconTheme = tester.widget<IconTheme>(
        find.descendant(
          of: find.byKey(const Key('icon-kbd')),
          matching: find.byType(IconTheme),
        ),
      );
      expect(iconTheme.data.size, 12.0);

      final sem = tester.getSemantics(find.byKey(const Key('icon-kbd')));
      expect(sem.label, 'Search key');
    });

    testWidgets(
      'ShadKbdGroup groups keys with inline and automatic separators',
      (tester) async {
        await pumpShadApp(
          tester,
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                ShadKbdGroup(
                  children: [
                    ShadKbd(text: '⌘'),
                    ShadKbd(text: '⇧'),
                    ShadKbd(text: 'K'),
                  ],
                ),
                ShadKbdGroup(
                  separator: Text('+'),
                  children: [
                    ShadKbd(text: 'Ctrl'),
                    ShadKbd(text: 'B'),
                  ],
                ),
              ],
            ),
          ),
        );

        expect(find.byType(ShadKbdGroup), findsNWidgets(2));
        expect(find.byType(ShadKbd), findsNWidgets(5));
        expect(find.text('+'), findsOneWidget);

        // In LTR, Ctrl is to the left of B.
        expect(
          tester.getTopLeft(find.text('Ctrl')).dx,
          lessThan(tester.getTopLeft(find.text('B')).dx),
        );
      },
    );

    testWidgets('respects RTL directionality and dark theme tokens', (
      tester,
    ) async {
      const dark = ShadThemeData.dark();

      await pumpShadApp(
        tester,
        const Center(
          child: ShadKbdGroup(
            children: [
              ShadKbd(text: 'Ctrl'),
              ShadKbd(text: 'P'),
            ],
          ),
        ),
        theme: dark,
        textDirection: TextDirection.rtl,
      );

      // In RTL, first child sits to the right of second child.
      expect(
        tester.getTopLeft(find.text('Ctrl')).dx,
        greaterThan(tester.getTopLeft(find.text('P')).dx),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(ShadKbd).first,
          matching: find.byType(Container),
        ),
      );
      final deco = container.decoration! as BoxDecoration;
      expect(deco.color, dark.colors.muted);
    });
  });
}
