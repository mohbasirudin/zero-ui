import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/select.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadSelect', () {
    testWidgets(
      'opens menu, selects item, shows check icon, ignores disabled item, and closes on outside tap',
      (tester) async {
        final selectedValues = <String>[];
        final openChanges = <bool>[];

        await pumpShadApp(
          tester,
          Stack(
            children: [
              const Positioned(top: 16, left: 16, child: Text('Outside Area')),
              Center(
                child: ShadSelect<String>(
                  onChanged: selectedValues.add,
                  onOpenChange: openChanges.add,
                  children: const [
                    ShadSelectTrigger(
                      width: 200,
                      child: ShadSelectValue<String>(
                        placeholder: 'Select a fruit',
                      ),
                    ),
                    ShadSelectContent(
                      children: [
                        ShadSelectGroup(
                          children: [
                            ShadSelectLabel(text: 'Fruits'),
                            ShadSelectItem<String>(
                              value: 'apple',
                              child: Text('Apple'),
                            ),
                            ShadSelectItem<String>(
                              value: 'banana',
                              child: Text('Banana'),
                            ),
                            ShadSelectItem<String>(
                              value: 'grapes',
                              disabled: true,
                              child: Text('Grapes'),
                            ),
                          ],
                        ),
                        ShadSelectSeparator(),
                        ShadSelectGroup(
                          children: [
                            ShadSelectLabel(text: 'Vegetables'),
                            ShadSelectItem<String>(
                              value: 'carrot',
                              label: 'Carrot',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

        expect(find.text('Select a fruit'), findsOneWidget);
        expect(find.text('Fruits'), findsNothing);

        // Tap trigger to open popup.
        await tester.tap(find.byType(ShadSelectTrigger));
        await tester.pump();
        expect(find.text('Fruits'), findsOneWidget);
        expect(find.text('Vegetables'), findsOneWidget);
        expect(openChanges, [true]);

        // Tapping disabled item does nothing and keeps menu open.
        await tester.tap(find.text('Grapes'));
        await tester.pump();
        expect(selectedValues, isEmpty);
        expect(find.text('Fruits'), findsOneWidget);

        // Selecting 'Banana' updates trigger display and closes popup.
        await tester.tap(find.text('Banana'));
        await tester.pump();
        expect(selectedValues, ['banana']);
        expect(openChanges, [true, false]);
        expect(find.text('Fruits'), findsNothing);
        expect(find.text('Banana'), findsOneWidget);

        // Re-open menu and verify check icon is rendered for selected item.
        await tester.tap(find.byType(ShadSelectTrigger));
        await tester.pump();
        expect(
          find.byWidgetPredicate(
            (w) => w is ShadIcon && w.icon == ShadIconData.check,
          ),
          findsOneWidget,
        );

        // Outside tap dismisses menu.
        await tester.tap(find.text('Outside Area'));
        await tester.pump();
        expect(find.text('Fruits'), findsNothing);
      },
    );

    testWidgets(
      'supports controlled mode, defaultValue label extraction, custom builder, and sm size',
      (tester) async {
        var controlledVal = 'dark';
        late StateSetter update;

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    ShadSelect<String>(
                      value: controlledVal,
                      onChanged: (v) => setState(() => controlledVal = v),
                      trigger: ShadSelectTrigger(
                        key: const ValueKey('sm-trigger'),
                        size: ShadSelectSize.sm,
                        width: 180,
                        child: ShadSelectValue<String>(
                          builder: (context, val) => Text('Theme: $val'),
                        ),
                      ),
                      content: const ShadSelectContent(
                        children: [
                          ShadSelectItem<String>(
                            value: 'light',
                            label: 'Light',
                          ),
                          ShadSelectItem<String>(value: 'dark', label: 'Dark'),
                        ],
                      ),
                    ),
                    const ShadSelect<String>(
                      defaultValue: 'est',
                      children: [
                        ShadSelectTrigger(
                          key: ValueKey('default-trigger'),
                          width: 220,
                          child: ShadSelectValue<String>(
                            placeholder: 'Timezone',
                          ),
                        ),
                        ShadSelectContent(
                          children: [
                            ShadSelectItem<String>(
                              value: 'est',
                              child: Text('Eastern Standard Time'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );

        // Custom builder renders controlled value.
        expect(find.text('Theme: dark'), findsOneWidget);
        // defaultValue resolves item label even before popup is opened.
        expect(find.text('Eastern Standard Time'), findsOneWidget);

        // Check sm vs defaultSize heights.
        expect(
          tester.getSize(find.byKey(const ValueKey('sm-trigger'))).height,
          32.0,
        );
        expect(
          tester.getSize(find.byKey(const ValueKey('default-trigger'))).height,
          36.0,
        );

        update(() => controlledVal = 'light');
        await tester.pump();
        expect(find.text('Theme: light'), findsOneWidget);
      },
    );

    testWidgets(
      'supports keyboard navigation, disabled & invalid states, and scrollable content',
      (tester) async {
        String? picked;
        final triggerFocus = FocusNode();
        addTearDown(triggerFocus.dispose);
        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                ShadSelect<String>(
                  onChanged: (v) => picked = v,
                  trigger: ShadSelectTrigger(
                    focusNode: triggerFocus,
                    width: 200,
                    child: const ShadSelectValue<String>(
                      placeholder: 'Pick one',
                    ),
                  ),
                  content: ShadSelectContent(
                    maxHeight: 120,
                    children: [
                      for (var i = 1; i <= 10; i++)
                        ShadSelectItem<String>(
                          value: 'item-$i',
                          disabled: i == 2,
                          label: 'Item $i',
                        ),
                    ],
                  ),
                ),
                const ShadSelect<String>(
                  key: ValueKey('disabled-select'),
                  disabled: true,
                  children: [
                    ShadSelectTrigger(
                      width: 180,
                      child: ShadSelectValue<String>(placeholder: 'Disabled'),
                    ),
                    ShadSelectContent(
                      children: [
                        ShadSelectItem<String>(value: 'a', label: 'A'),
                      ],
                    ),
                  ],
                ),
                const ShadSelect<String>(
                  key: ValueKey('invalid-select'),
                  invalid: true,
                  children: [
                    ShadSelectTrigger(
                      width: 180,
                      child: ShadSelectValue<String>(placeholder: 'Invalid'),
                    ),
                    ShadSelectContent(
                      children: [
                        ShadSelectItem<String>(value: 'a', label: 'A'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          theme: theme,
        );

        // Disabled select cannot open.
        await tester.tap(find.text('Disabled'));
        await tester.pump();
        expect(find.text('A'), findsNothing);

        // Invalid select shows destructive border.
        final invalidBox = tester.widget<AnimatedContainer>(
          find
              .descendant(
                of: find.byKey(const ValueKey('invalid-select')),
                matching: find.byType(AnimatedContainer),
              )
              .first,
        );
        expect(
          ((invalidBox.decoration! as BoxDecoration).border! as Border)
              .top
              .color,
          theme.colors.destructive,
        );

        // Open via Enter on focused trigger, ArrowDown skips disabled item-2 -> item-3, Enter selects!
        triggerFocus.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(find.text('Item 1'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(picked, 'item-3');
        expect(find.text('Item 1'), findsNothing);

        // Open again and close with Escape.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(find.text('Item 1'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(find.text('Item 1'), findsNothing);
      },
    );

    testWidgets('mirrors popup start alignment in RTL', (tester) async {
      await pumpShadApp(
        tester,
        const Center(
          child: ShadSelect<String>(
            defaultOpen: true,
            children: [
              ShadSelectTrigger(
                key: ValueKey('rtl-sel-trigger'),
                width: 160,
                child: ShadSelectValue<String>(placeholder: 'اختر فاكهة'),
              ),
              ShadSelectContent(
                key: ValueKey('rtl-sel-content'),
                minWidth: 220,
                children: [
                  ShadSelectItem<String>(value: 'apple', label: 'تفاح'),
                ],
              ),
            ],
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      final triggerRect = tester.getRect(
        find.byKey(const ValueKey('rtl-sel-trigger')),
      );
      final contentRect = tester.getRect(
        find.byKey(const ValueKey('rtl-sel-content')),
      );
      expect(contentRect.right, closeTo(triggerRect.right, 1.0));
    });
  });
}
