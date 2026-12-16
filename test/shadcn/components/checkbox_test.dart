import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/checkbox.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadCheckbox', () {
    testWidgets(
      'renders unchecked, checked, and indeterminate in light & dark',
      (tester) async {
        for (final theme in const [
          ShadThemeData.light(),
          ShadThemeData.dark(),
        ]) {
          await pumpShadApp(
            tester,
            const Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  ShadCheckbox(key: ValueKey('unchecked')),
                  ShadCheckbox(key: ValueKey('checked'), defaultChecked: true),
                  ShadCheckbox(
                    key: ValueKey('indeterminate'),
                    indeterminate: true,
                  ),
                ],
              ),
            ),
            theme: theme,
          );

          expect(
            find.descendant(
              of: find.byKey(const ValueKey('unchecked')),
              matching: find.byType(ShadIcon),
            ),
            findsNothing,
          );

          final checkIcon = tester.widget<ShadIcon>(
            find.descendant(
              of: find.byKey(const ValueKey('checked')),
              matching: find.byType(ShadIcon),
            ),
          );
          expect(checkIcon.icon, ShadIconData.check);

          final minusIcon = tester.widget<ShadIcon>(
            find.descendant(
              of: find.byKey(const ValueKey('indeterminate')),
              matching: find.byType(ShadIcon),
            ),
          );
          expect(minusIcon.icon, ShadIconData.minus);
        }
      },
    );

    testWidgets('toggles uncontrolled state on tap and fires onChanged', (
      tester,
    ) async {
      final changes = <bool?>[];

      await pumpShadApp(
        tester,
        Center(
          child: ShadCheckbox(
            semanticLabel: 'Accept terms',
            onChanged: changes.add,
          ),
        ),
      );

      expect(find.byType(ShadIcon), findsNothing);

      await tester.tap(find.byType(ShadCheckbox));
      await tester.pumpAndSettle();
      expect(changes, [true]);
      expect(find.byType(ShadIcon), findsOneWidget);

      await tester.tap(find.byType(ShadCheckbox));
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
      expect(find.byType(ShadIcon), findsNothing);
    });

    testWidgets('supports controlled state', (tester) async {
      bool? value = false;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: ShadCheckbox(
                checked: value,
                onChanged: (next) => setState(() => value = next),
              ),
            );
          },
        ),
      );

      expect(find.byType(ShadIcon), findsNothing);

      await tester.tap(find.byType(ShadCheckbox));
      await tester.pumpAndSettle();
      expect(value, isTrue);
      expect(find.byType(ShadIcon), findsOneWidget);

      await tester.tap(find.byType(ShadCheckbox));
      await tester.pumpAndSettle();
      expect(value, isFalse);
      expect(find.byType(ShadIcon), findsNothing);
    });

    testWidgets('supports tristate cycling false -> true -> null -> false', (
      tester,
    ) async {
      final seen = <bool?>[];

      await pumpShadApp(
        tester,
        Center(child: ShadCheckbox(tristate: true, onChanged: seen.add)),
      );

      await tester.tap(find.byType(ShadCheckbox));
      await tester.pumpAndSettle();
      expect(seen, [true]);
      expect(
        tester.widget<ShadIcon>(find.byType(ShadIcon)).icon,
        ShadIconData.check,
      );

      await tester.tap(find.byType(ShadCheckbox));
      await tester.pumpAndSettle();
      expect(seen, [true, null]);
      expect(
        tester.widget<ShadIcon>(find.byType(ShadIcon)).icon,
        ShadIconData.minus,
      );

      final mixedSemantics = tester.getSemantics(find.byType(ShadCheckbox));
      expect(mixedSemantics.flagsCollection.isChecked, CheckedState.mixed);

      await tester.tap(find.byType(ShadCheckbox));
      await tester.pumpAndSettle();
      expect(seen, [true, null, false]);
      expect(find.byType(ShadIcon), findsNothing);
    });

    testWidgets('toggles with Space and Enter keys when focused', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final changes = <bool?>[];

      await pumpShadApp(
        tester,
        Center(
          child: ShadCheckbox(focusNode: focusNode, onChanged: changes.add),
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

    testWidgets('respects disabled, invalid, and custom size', (tester) async {
      const light = ShadThemeData.light();
      var taps = 0;

      await pumpShadApp(
        tester,
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              ShadCheckbox(
                key: const ValueKey('disabled'),
                disabled: true,
                onChanged: (_) => taps++,
              ),
              const ShadCheckbox(
                key: ValueKey('invalid'),
                invalid: true,
                size: 24.0,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('disabled')));
      await tester.pump();
      expect(taps, 0);

      final disabledSemantics = tester.getSemantics(
        find.byKey(const ValueKey('disabled')),
      );
      expect(disabledSemantics.flagsCollection.isEnabled, Tristate.isFalse);

      expect(
        tester.getSize(find.byKey(const ValueKey('invalid'))),
        const Size(24.0, 24.0),
      );

      final invalidContainer = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byKey(const ValueKey('invalid')),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final deco = invalidContainer.decoration! as BoxDecoration;
      expect((deco.border! as Border).top.color, light.colors.destructive);
      expect(deco.boxShadow!.any((s) => s.spreadRadius == 3.0), isTrue);
    });
  });
}
