import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/toggle.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadToggle', () {
    testWidgets('renders all variants and sizes in light and dark themes', (
      tester,
    ) async {
      for (final theme in const [ShadThemeData.light(), ShadThemeData.dark()]) {
        await pumpShadApp(
          tester,
          const Wrap(
            spacing: 8,
            children: [
              ShadToggle(
                key: ValueKey('sm'),
                variant: ShadToggleVariant.outline,
                size: ShadToggleSize.sm,
                child: Text('Small'),
              ),
              ShadToggle(
                key: ValueKey('default'),
                variant: ShadToggleVariant.defaultVariant,
                size: ShadToggleSize.defaultSize,
                child: Text('Default'),
              ),
              ShadToggle(
                key: ValueKey('lg'),
                variant: ShadToggleVariant.outline,
                size: ShadToggleSize.lg,
                child: Text('Large'),
              ),
            ],
          ),
          theme: theme,
        );

        expect(tester.getSize(find.byKey(const ValueKey('sm'))).height, 32.0);
        expect(
          tester.getSize(find.byKey(const ValueKey('default'))).height,
          36.0,
        );
        expect(tester.getSize(find.byKey(const ValueKey('lg'))).height, 40.0);
      }
    });

    testWidgets('toggles uncontrolled state on tap and keyboard Enter/Space', (
      tester,
    ) async {
      final changes = <bool>[];
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: ShadToggle(
            focusNode: focusNode,
            defaultPressed: false,
            semanticLabel: 'Toggle bookmark',
            onPressedChange: changes.add,
            child: const Text('Bookmark'),
          ),
        ),
      );

      expect(find.bySemanticsLabel(RegExp('Toggle bookmark')), findsOneWidget);

      await tester.tap(find.text('Bookmark'));
      await tester.pumpAndSettle();
      expect(changes, [true]);

      // Verify pressed background is accent color
      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(
        (container.decoration! as BoxDecoration).color,
        const ShadThemeData.light().colors.accent,
      );

      focusNode.requestFocus();
      await tester.pumpAndSettle();
      final focusedShadows =
          (tester
                      .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                      .decoration!
                  as BoxDecoration)
              .boxShadow;
      expect(focusedShadows?.any((s) => s.spreadRadius == 3.0), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(changes, [true, false]);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(changes, [true, false, true]);
    });

    testWidgets('respects controlled pressed prop', (tester) async {
      var pressed = true;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: ShadToggle(
                pressed: pressed,
                variant: ShadToggleVariant.outline,
                onPressedChange: (v) => setState(() => pressed = v),
                child: const Text('Italic'),
              ),
            );
          },
        ),
      );

      expect(pressed, isTrue);
      await tester.tap(find.text('Italic'));
      await tester.pumpAndSettle();
      expect(pressed, isFalse);

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(
        (container.decoration! as BoxDecoration).color,
        const Color(0x00000000),
      );
    });

    testWidgets('respects disabled state', (tester) async {
      var tapped = false;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: ShadToggle(
            disabled: true,
            focusNode: focusNode,
            onPressedChange: (_) => tapped = true,
            child: const Text('Disabled'),
          ),
        ),
      );

      expect(find.byType(Opacity), findsOneWidget);
      await tester.tap(find.text('Disabled'));
      await tester.pump();
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(tapped, isFalse);
      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('renders leading/trailing slots and mirrors in RTL', (
      tester,
    ) async {
      Future<void> pump(TextDirection dir) async {
        await pumpShadApp(
          tester,
          const Center(
            child: ShadToggle(
              variant: ShadToggleVariant.outline,
              leading: ShadIcon(ShadIconData.check, key: ValueKey('leading')),
              trailing: ShadIcon(ShadIconData.plus, key: ValueKey('trailing')),
              child: Text('إشارة مرجعية'),
            ),
          ),
          textDirection: dir,
        );
      }

      await pump(TextDirection.ltr);
      expect(
        tester.getCenter(find.byKey(const ValueKey('leading'))).dx,
        lessThan(tester.getCenter(find.byKey(const ValueKey('trailing'))).dx),
      );

      await pump(TextDirection.rtl);
      expect(
        tester.getCenter(find.byKey(const ValueKey('leading'))).dx,
        greaterThan(
          tester.getCenter(find.byKey(const ValueKey('trailing'))).dx,
        ),
      );
    });
  });
}
