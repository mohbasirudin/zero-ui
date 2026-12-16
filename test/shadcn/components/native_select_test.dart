import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/native_select.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadNativeSelect', () {
    testWidgets('renders sizes in light & dark themes and selects via tap', (
      tester,
    ) async {
      for (final theme in const [ShadThemeData.light(), ShadThemeData.dark()]) {
        String? selected;

        await pumpShadApp(
          tester,
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShadNativeSelect<String>(
                  key: ValueKey('default-${theme.brightness.name}'),
                  placeholder: 'Select status',
                  onChanged: (v) => selected = v,
                  options: const [
                    ShadNativeSelectOption(value: 'todo', label: 'Todo'),
                    ShadNativeSelectOption(
                      value: 'in-progress',
                      label: 'In Progress',
                    ),
                    ShadNativeSelectOption(value: 'done', label: 'Done'),
                  ],
                ),
                const SizedBox(height: 12),
                ShadNativeSelect<String>(
                  key: ValueKey('sm-${theme.brightness.name}'),
                  size: ShadNativeSelectSize.sm,
                  defaultValue: 'apple',
                  options: const [
                    ShadNativeSelectOption(value: 'apple', label: 'Apple'),
                    ShadNativeSelectOption(value: 'banana', label: 'Banana'),
                  ],
                ),
              ],
            ),
          ),
          theme: theme,
        );

        expect(
          tester
              .getSize(find.byKey(ValueKey('default-${theme.brightness.name}')))
              .height,
          36.0,
        );
        expect(
          tester
              .getSize(find.byKey(ValueKey('sm-${theme.brightness.name}')))
              .height,
          32.0,
        );
        expect(find.text('Select status'), findsOneWidget);
        expect(find.text('Apple'), findsOneWidget);
        expect(find.text('In Progress'), findsNothing);

        // Open popup
        await tester.tap(
          find.byKey(ValueKey('default-${theme.brightness.name}')),
        );
        await tester.pumpAndSettle();

        expect(find.text('In Progress'), findsOneWidget);
        expect(find.text('Done'), findsOneWidget);

        // Select option
        await tester.tap(find.text('In Progress'));
        await tester.pumpAndSettle();

        expect(selected, 'in-progress');
        expect(find.text('In Progress'), findsOneWidget);
        expect(find.text('Done'), findsNothing); // popup closed
      }
    });

    testWidgets(
      'supports OptGroups, children alias, and disabled options/groups',
      (tester) async {
        String? chosen;

        await pumpShadApp(
          tester,
          Center(
            child: ShadNativeSelect<String>(
              placeholder: 'Select department',
              onChanged: (v) => chosen = v,
              children: const [
                ShadNativeSelectOption(value: 'general', label: 'General'),
                ShadNativeSelectOptGroup(
                  label: 'Engineering',
                  options: [
                    ShadNativeSelectOption(
                      value: 'frontend',
                      label: 'Frontend',
                    ),
                    ShadNativeSelectOption(
                      value: 'backend',
                      label: 'Backend',
                      disabled: true,
                    ),
                  ],
                ),
                ShadNativeSelectOptGroup(
                  label: 'Archived',
                  disabled: true,
                  options: [
                    ShadNativeSelectOption(value: 'legacy', label: 'Legacy'),
                  ],
                ),
              ],
            ),
          ),
        );

        await tester.tap(find.text('Select department'));
        await tester.pumpAndSettle();

        expect(find.text('Engineering'), findsOneWidget);
        expect(find.text('Archived'), findsOneWidget);
        expect(find.text('Frontend'), findsOneWidget);
        expect(find.text('Backend'), findsOneWidget);
        expect(find.text('Legacy'), findsOneWidget);

        // Tapping disabled option does not select or close
        await tester.tap(find.text('Backend'));
        await tester.pumpAndSettle();
        expect(chosen, isNull);
        expect(find.text('Frontend'), findsOneWidget);

        // Tapping option in disabled optgroup does nothing
        await tester.tap(find.text('Legacy'));
        await tester.pumpAndSettle();
        expect(chosen, isNull);

        // Tapping enabled option selects it
        await tester.tap(find.text('Frontend'));
        await tester.pumpAndSettle();
        expect(chosen, 'frontend');
      },
    );

    testWidgets(
      'supports controlled value and keyboard open/navigate/select/escape',
      (tester) async {
        String? value = 'apple';
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: ShadNativeSelect<String>(
                  value: value,
                  focusNode: focusNode,
                  onChanged: (v) => setState(() => value = v),
                  options: const [
                    ShadNativeSelectOption(value: 'apple', label: 'Apple'),
                    ShadNativeSelectOption(
                      value: 'disabled',
                      label: 'Disabled Fruit',
                      disabled: true,
                    ),
                    ShadNativeSelectOption(value: 'banana', label: 'Banana'),
                    ShadNativeSelectOption(value: 'cherry', label: 'Cherry'),
                  ],
                ),
              );
            },
          ),
        );

        focusNode.requestFocus();
        await tester.pump();

        // Open menu with Enter
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('Cherry'), findsOneWidget);

        // Escape closes without changing value
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Cherry'), findsNothing);
        expect(value, 'apple');

        // Re-open with ArrowDown, move down skipping 'disabled' -> 'banana', select with Enter
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(find.text('Banana'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(value, 'banana');

        // Re-open and press End -> selects 'cherry'
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(value, 'cherry');
      },
    );

    testWidgets('dismisses popup on outside tap', (tester) async {
      await pumpShadApp(
        tester,
        const Stack(
          children: [
            Positioned(left: 20, top: 20, child: Text('Outside Area')),
            Center(
              child: ShadNativeSelect<String>(
                placeholder: 'Pick one',
                options: [
                  ShadNativeSelectOption(value: 'one', label: 'One'),
                  ShadNativeSelectOption(value: 'two', label: 'Two'),
                ],
              ),
            ),
          ],
        ),
      );

      await tester.tap(find.text('Pick one'));
      await tester.pumpAndSettle();
      expect(find.text('One'), findsOneWidget);

      await tester.tap(find.text('Outside Area'));
      await tester.pumpAndSettle();
      expect(find.text('One'), findsNothing);
    });

    testWidgets('supports disabled and invalid states', (tester) async {
      const theme = ShadThemeData.light();
      var changed = false;

      await pumpShadApp(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShadNativeSelect<String>(
              key: const ValueKey('disabled'),
              disabled: true,
              placeholder: 'Disabled',
              onChanged: (_) => changed = true,
              options: const [ShadNativeSelectOption(value: 'a', label: 'A')],
            ),
            const SizedBox(height: 12),
            const ShadNativeSelect<String>(
              key: ValueKey('invalid'),
              invalid: true,
              placeholder: 'Error state',
              options: [ShadNativeSelectOption(value: 'a', label: 'A')],
            ),
          ],
        ),
        theme: theme,
      );

      await tester.tap(find.byKey(const ValueKey('disabled')));
      await tester.pumpAndSettle();
      expect(find.text('A'), findsNothing);
      expect(changed, isFalse);

      final invalidBox = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byKey(const ValueKey('invalid')),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final deco = invalidBox.decoration! as BoxDecoration;
      expect((deco.border! as Border).top.color, theme.colors.destructive);
      expect(
        deco.boxShadow?.any(
          (s) =>
              s.spreadRadius == 3.0 &&
              s.color == theme.colors.destructive.withValues(alpha: 0.25),
        ),
        isTrue,
      );
    });

    testWidgets('mirrors label and chevron icon in RTL', (tester) async {
      await pumpShadApp(
        tester,
        const Center(
          child: ShadNativeSelect<String>(
            width: 220,
            placeholder: 'اختر الحالة',
            options: [
              ShadNativeSelectOption(value: 'todo', label: 'مهام'),
              ShadNativeSelectOption(value: 'done', label: 'منجز'),
            ],
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      final labelDx = tester.getCenter(find.text('اختر الحالة')).dx;
      final chevronDx = tester.getCenter(find.byType(ShadIcon)).dx;
      expect(labelDx, greaterThan(chevronDx));
    });
  });
}
