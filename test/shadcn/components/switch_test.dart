import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/switch.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadSwitch', () {
    testWidgets('renders sm and defaultSize in light and dark themes', (
      tester,
    ) async {
      for (final theme in const [ShadThemeData.light(), ShadThemeData.dark()]) {
        await pumpShadApp(
          tester,
          const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                ShadSwitch(key: ValueKey('sm'), size: ShadSwitchSize.sm),
                ShadSwitch(
                  key: ValueKey('default'),
                  size: ShadSwitchSize.defaultSize,
                  defaultChecked: true,
                ),
              ],
            ),
          ),
          theme: theme,
        );

        final smSize = tester.getSize(find.byKey(const ValueKey('sm')));
        final defaultSize = tester.getSize(
          find.byKey(const ValueKey('default')),
        );
        expect(smSize, const Size(28.0, 16.0));
        expect(defaultSize, const Size(36.0, 20.0));
      }
    });

    testWidgets(
      'toggles uncontrolled and controlled state and animates thumb',
      (tester) async {
        final changes = <bool>[];

        await pumpShadApp(
          tester,
          Center(
            child: ShadSwitch(
              key: const ValueKey('uncontrolled'),
              semanticLabel: 'Airplane Mode',
              onChanged: changes.add,
            ),
          ),
        );

        AnimatedAlign alignOf() => tester.widget<AnimatedAlign>(
          find.descendant(
            of: find.byKey(const ValueKey('uncontrolled')),
            matching: find.byType(AnimatedAlign),
          ),
        );

        expect(alignOf().alignment, AlignmentDirectional.centerStart);

        await tester.tap(find.byKey(const ValueKey('uncontrolled')));
        await tester.pumpAndSettle();
        expect(changes, [true]);
        expect(alignOf().alignment, AlignmentDirectional.centerEnd);

        final semantics = tester.getSemantics(
          find.byKey(const ValueKey('uncontrolled')),
        );
        expect(semantics.flagsCollection.isToggled, Tristate.isTrue);

        // Controlled switch.
        var controlled = true;
        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: ShadSwitch(
                  checked: controlled,
                  onChanged: (v) => setState(() => controlled = v),
                ),
              );
            },
          ),
        );

        await tester.tap(find.byType(ShadSwitch));
        await tester.pumpAndSettle();
        expect(controlled, isFalse);
      },
    );

    testWidgets('toggles with Space and Enter keys when focused', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final changes = <bool>[];

      await pumpShadApp(
        tester,
        Center(
          child: ShadSwitch(focusNode: focusNode, onChanged: changes.add),
        ),
      );

      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(changes, [true]);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
    });

    testWidgets('mirrors thumb travel direction in RTL', (tester) async {
      bool checked = false;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: ShadSwitch(
                checked: checked,
                onChanged: (v) => setState(() => checked = v),
              ),
            );
          },
        ),
        textDirection: TextDirection.rtl,
      );

      Finder thumbFinder() => find
          .descendant(
            of: find.byType(AnimatedAlign),
            matching: find.byType(AnimatedContainer),
          )
          .first;

      final uncheckedX = tester.getCenter(thumbFinder()).dx;

      await tester.tap(find.byType(ShadSwitch));
      await tester.pumpAndSettle();
      final checkedX = tester.getCenter(thumbFinder()).dx;

      // In RTL, checked slides from right (inline-start) to left (inline-end).
      expect(checkedX, lessThan(uncheckedX));
    });

    testWidgets('respects disabled and invalid states', (tester) async {
      const light = ShadThemeData.light();
      var toggled = 0;

      await pumpShadApp(
        tester,
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              ShadSwitch(
                key: const ValueKey('disabled'),
                disabled: true,
                onChanged: (_) => toggled++,
              ),
              const ShadSwitch(key: ValueKey('invalid'), invalid: true),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('disabled')));
      await tester.pump();
      expect(toggled, 0);

      final disabledSemantics = tester.getSemantics(
        find.byKey(const ValueKey('disabled')),
      );
      expect(disabledSemantics.flagsCollection.isEnabled, Tristate.isFalse);

      final invalidTrack = tester.widget<AnimatedContainer>(
        find
            .descendant(
              of: find.byKey(const ValueKey('invalid')),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      final deco = invalidTrack.decoration! as BoxDecoration;
      expect((deco.border! as Border).top.color, light.colors.destructive);
      expect(deco.boxShadow!.any((s) => s.spreadRadius == 3.0), isTrue);
    });
  });
}
