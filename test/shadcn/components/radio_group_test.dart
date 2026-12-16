import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/radio_group.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadRadioGroup', () {
    testWidgets('supports uncontrolled selection and fires onChanged', (
      tester,
    ) async {
      final selected = <String>[];

      await pumpShadApp(
        tester,
        Center(
          child: ShadRadioGroup<String>(
            defaultValue: 'comfortable',
            semanticLabel: 'Density',
            onChanged: selected.add,
            children: const [
              ShadRadioGroupItem<String>(
                key: ValueKey('default'),
                value: 'default',
                label: 'Default',
              ),
              ShadRadioGroupItem<String>(
                key: ValueKey('comfortable'),
                value: 'comfortable',
                label: 'Comfortable',
              ),
              ShadRadioGroupItem<String>(
                key: ValueKey('compact'),
                value: 'compact',
                label: 'Compact',
              ),
            ],
          ),
        ),
      );

      final comfortableSemantics = tester.getSemantics(
        find.byKey(const ValueKey('comfortable')),
      );
      expect(
        comfortableSemantics.flagsCollection.isInMutuallyExclusiveGroup,
        isTrue,
      );
      expect(
        comfortableSemantics.flagsCollection.isChecked,
        CheckedState.isTrue,
      );

      // Tapping already-selected item does not re-fire onChanged.
      await tester.tap(find.text('Comfortable'));
      await tester.pumpAndSettle();
      expect(selected, isEmpty);

      // Tapping label selects 'compact'.
      await tester.tap(find.text('Compact'));
      await tester.pumpAndSettle();
      expect(selected, ['compact']);

      final compactSemantics = tester.getSemantics(
        find.byKey(const ValueKey('compact')),
      );
      expect(compactSemantics.flagsCollection.isChecked, CheckedState.isTrue);
    });

    testWidgets(
      'supports controlled selection, horizontal orientation, and custom child',
      (tester) async {
        var plan = 'monthly';

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: ShadRadioGroup<String>(
                  value: plan,
                  orientation: Axis.horizontal,
                  gap: 20,
                  onChanged: (v) => setState(() => plan = v),
                  children: const [
                    ShadRadioGroupItem<String>(
                      key: ValueKey('monthly'),
                      value: 'monthly',
                      label: 'Monthly',
                    ),
                    ShadRadioGroupItem<String>(
                      key: ValueKey('yearly'),
                      value: 'yearly',
                      child: Text('Yearly'),
                    ),
                  ],
                ),
              );
            },
          ),
        );

        // Horizontal layout places items side-by-side.
        expect(
          tester.getCenter(find.byKey(const ValueKey('monthly'))).dy,
          closeTo(
            tester.getCenter(find.byKey(const ValueKey('yearly'))).dy,
            0.5,
          ),
        );

        await tester.tap(find.text('Yearly'));
        await tester.pumpAndSettle();
        expect(plan, 'yearly');
      },
    );

    testWidgets(
      'navigates and selects via arrow keys, wrapping and skipping disabled items',
      (tester) async {
        final focusA = FocusNode();
        final focusC = FocusNode();
        addTearDown(focusA.dispose);
        addTearDown(focusC.dispose);
        final changes = <String>[];

        await pumpShadApp(
          tester,
          Center(
            child: ShadRadioGroup<String>(
              defaultValue: 'a',
              onChanged: changes.add,
              children: [
                ShadRadioGroupItem<String>(
                  value: 'a',
                  label: 'A',
                  focusNode: focusA,
                ),
                const ShadRadioGroupItem<String>(
                  value: 'b',
                  label: 'B',
                  disabled: true,
                ),
                ShadRadioGroupItem<String>(
                  value: 'c',
                  label: 'C',
                  focusNode: focusC,
                ),
              ],
            ),
          ),
        );

        focusA.requestFocus();
        await tester.pump();
        expect(focusA.hasFocus, isTrue);

        // ArrowDown skips disabled 'b' and selects 'c'.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(changes, ['c']);
        expect(focusC.hasFocus, isTrue);

        // ArrowDown wraps back to 'a'.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(changes, ['c', 'a']);
        expect(focusA.hasFocus, isTrue);
      },
    );

    testWidgets('respects group/item disabled, invalid, dark theme, and RTL', (
      tester,
    ) async {
      const dark = ShadThemeData.dark();
      var disabledChanges = 0;

      await pumpShadApp(
        tester,
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              ShadRadioGroup<String>(
                key: const ValueKey('disabledGroup'),
                defaultValue: 'x',
                disabled: true,
                onChanged: (_) => disabledChanges++,
                children: const [
                  ShadRadioGroupItem<String>(value: 'x', label: 'X'),
                  ShadRadioGroupItem<String>(value: 'y', label: 'Y'),
                ],
              ),
              const ShadRadioGroup<String>(
                key: ValueKey('invalidGroup'),
                defaultValue: 'email',
                invalid: true,
                children: [
                  ShadRadioGroupItem<String>(
                    key: ValueKey('invalidItem'),
                    value: 'email',
                    label: 'بريد إلكتروني',
                  ),
                ],
              ),
            ],
          ),
        ),
        theme: dark,
        textDirection: TextDirection.rtl,
      );

      await tester.tap(find.text('Y'));
      await tester.pump();
      expect(disabledChanges, 0);

      final disabledItemSemantics = tester.getSemantics(find.text('Y'));
      expect(disabledItemSemantics.flagsCollection.isEnabled, Tristate.isFalse);

      final invalidCircle = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byKey(const ValueKey('invalidItem')),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final deco = invalidCircle.decoration! as BoxDecoration;
      expect((deco.border! as Border).top.color, dark.colors.destructive);
      expect(deco.boxShadow!.any((s) => s.spreadRadius == 3.0), isTrue);

      // In RTL, radio circle is positioned to the right of its label text.
      final circleX = tester
          .getCenter(
            find.descendant(
              of: find.byKey(const ValueKey('invalidItem')),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .dx;
      final labelX = tester.getCenter(find.text('بريد إلكتروني')).dx;
      expect(circleX, greaterThan(labelX));
    });
  });
}
