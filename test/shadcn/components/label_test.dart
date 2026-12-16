import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/label.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadLabel', () {
    testWidgets(
      'renders text and child variants with required indicator and custom style',
      (tester) async {
        const light = ShadThemeData.light();

        await pumpShadApp(
          tester,
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                ShadLabel(text: 'Email address', required: true),
                ShadLabel(
                  style: TextStyle(fontWeight: FontWeight.w700),
                  padding: EdgeInsets.all(4),
                  child: Text('Custom child label'),
                ),
              ],
            ),
          ),
        );

        expect(find.text('Email address'), findsOneWidget);
        expect(find.text('*'), findsOneWidget);
        expect(find.text('Custom child label'), findsOneWidget);

        final starText = tester.widget<Text>(find.text('*'));
        expect(starText.style?.color, light.colors.destructive);

        // In LTR, '*' is to the right of the label text.
        expect(
          tester.getTopLeft(find.text('*')).dx,
          greaterThan(tester.getTopLeft(find.text('Email address')).dx),
        );
      },
    );

    testWidgets(
      'handles onTap when enabled and blocks interaction when disabled',
      (tester) async {
        var enabledTaps = 0;
        var disabledTaps = 0;

        await pumpShadApp(
          tester,
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                ShadLabel(
                  key: const Key('enabled'),
                  text: 'Accept terms',
                  onTap: () => enabledTaps++,
                ),
                ShadLabel(
                  key: const Key('disabled'),
                  text: 'Disabled option',
                  disabled: true,
                  onTap: () => disabledTaps++,
                ),
              ],
            ),
          ),
        );

        await tester.tap(find.text('Accept terms'));
        await tester.pump();
        expect(enabledTaps, 1);

        await tester.tap(find.text('Disabled option'));
        await tester.pump();
        expect(disabledTaps, 0);

        // Enabled tappable label uses click cursor.
        final enabledMouse = tester.widget<MouseRegion>(
          find.descendant(
            of: find.byKey(const Key('enabled')),
            matching: find.byType(MouseRegion),
          ),
        );
        expect(enabledMouse.cursor, SystemMouseCursors.click);

        // Disabled label has 0.5 opacity, forbidden cursor, and disabled semantics.
        final disabledOpacity = tester.widget<Opacity>(
          find.descendant(
            of: find.byKey(const Key('disabled')),
            matching: find.byType(Opacity),
          ),
        );
        expect(disabledOpacity.opacity, 0.5);

        final disabledMouse = tester.widget<MouseRegion>(
          find.descendant(
            of: find.byKey(const Key('disabled')),
            matching: find.byType(MouseRegion),
          ),
        );
        expect(disabledMouse.cursor, SystemMouseCursors.forbidden);

        final enabledSemantics = tester.getSemantics(
          find.byKey(const Key('enabled')),
        );
        expect(enabledSemantics.flagsCollection.isEnabled, Tristate.isTrue);

        final disabledSemantics = tester.getSemantics(
          find.byKey(const Key('disabled')),
        );
        expect(disabledSemantics.flagsCollection.isEnabled, Tristate.isFalse);
      },
    );

    testWidgets(
      'places required indicator at inline-end in RTL and respects dark theme',
      (tester) async {
        const dark = ShadThemeData.dark();

        await pumpShadApp(
          tester,
          const Center(child: ShadLabel(text: 'قبول الشروط', required: true)),
          theme: dark,
          textDirection: TextDirection.rtl,
        );

        // In RTL, '*' appears to the left (inline end) of the label text.
        expect(
          tester.getTopLeft(find.text('*')).dx,
          lessThan(tester.getTopLeft(find.text('قبول الشروط')).dx),
        );

        final starText = tester.widget<Text>(find.text('*'));
        expect(starText.style?.color, dark.colors.destructive);
      },
    );
  });
}
