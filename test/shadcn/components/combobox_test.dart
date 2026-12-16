import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/combobox.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

class _Country {
  const _Country(this.code, this.label, this.continent);

  final String code;
  final String label;
  final String continent;
}

void main() {
  group('ShadCombobox', () {
    testWidgets(
      'single mode filters, shows empty state, selects item, clears, and supports autoHighlight + keyboard navigation',
      (tester) async {
        const frameworks = [
          'Next.js',
          'SvelteKit',
          'Nuxt.js',
          'Remix',
          'Astro',
        ];
        final selectedEvents = <String?>[];

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 260,
              child: ShadCombobox<String>(
                items: frameworks,
                autoHighlight: true,
                clearable: true,
                onChanged: selectedEvents.add,
                children: [
                  const ShadComboboxInput(
                    placeholder: 'Select a framework',
                    showClear: true,
                  ),
                  ShadComboboxContent(
                    children: [
                      const ShadComboboxEmpty(text: 'No items found.'),
                      ShadComboboxList<String>(
                        itemBuilder: (context, item) =>
                            ShadComboboxItem<String>(
                              value: item,
                              child: Text(item),
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Select a framework'), findsOneWidget);
        expect(find.text('Next.js'), findsNothing);

        // Typing filters items and auto-highlights first match ('SvelteKit').
        await tester.enterText(find.byType(EditableText), 'svel');
        await tester.pump();
        expect(find.text('SvelteKit'), findsOneWidget);
        expect(find.text('Astro'), findsNothing);
        expect(find.text('No items found.'), findsNothing);

        // Press Enter to select auto-highlighted 'SvelteKit'.
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(selectedEvents, ['SvelteKit']);
        expect(find.text('Astro'), findsNothing); // popup closed

        // Clear selection using clear button.
        await tester.tap(find.bySemanticsLabel('Clear selection'));
        await tester.pump();
        expect(selectedEvents.last, isNull);
        expect(find.text('Select a framework'), findsOneWidget);

        // Non-matching query displays ShadComboboxEmpty.
        await tester.enterText(find.byType(EditableText), 'zzzzz');
        await tester.pump();
        expect(find.text('No items found.'), findsOneWidget);

        // Escape closes popup.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(find.text('No items found.'), findsNothing);

        // ArrowDown opens popup, ArrowDown moves highlight, Enter selects 2nd item.
        await tester.enterText(find.byType(EditableText), '');
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(find.text('Next.js'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(selectedEvents.last, 'SvelteKit');
      },
    );

    testWidgets(
      'multiple mode renders chips, toggles items, removes chip on X tap, and removes last chip on Backspace',
      (tester) async {
        const frameworks = [
          'Next.js',
          'SvelteKit',
          'Nuxt.js',
          'Remix',
          'Astro',
        ];
        List<String> latest = const ['Next.js'];

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 300,
              child: ShadCombobox<String>(
                items: frameworks,
                multiple: true,
                autoHighlight: true,
                defaultValues: const ['Next.js'],
                onValuesChanged: (v) => latest = v,
                children: [
                  ShadComboboxChips(
                    children: [
                      ShadComboboxValue<String>(
                        multiBuilder: (context, values) => Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (final v in values)
                              ShadComboboxChip<String>(
                                value: v,
                                child: Text(v),
                              ),
                          ],
                        ),
                      ),
                      const ShadComboboxChipsInput(
                        placeholder: 'Add framework',
                      ),
                    ],
                  ),
                  ShadComboboxContent(
                    children: [
                      const ShadComboboxEmpty(text: 'No items found.'),
                      ShadComboboxList<String>(
                        itemBuilder: (context, item) =>
                            ShadComboboxItem<String>(
                              value: item,
                              child: Text(item),
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.byType(ShadComboboxChip<String>), findsOneWidget);
        expect(find.text('Next.js'), findsOneWidget);

        // Focus input / tap chips area to open popup and select 'Remix'.
        await tester.tap(find.byType(ShadComboboxChips));
        await tester.pump();
        await tester.tap(find.text('Remix'));
        await tester.pump();
        expect(latest, ['Next.js', 'Remix']);
        // Popup stays open in multiple mode.
        expect(find.text('Astro'), findsOneWidget);

        // Select 'Astro' too.
        await tester.tap(find.text('Astro'));
        await tester.pump();
        expect(latest, ['Next.js', 'Remix', 'Astro']);

        // Backspace on empty input removes the last chip ('Astro').
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pump();
        expect(latest, ['Next.js', 'Remix']);

        // Clicking the remove button on the first chip removes 'Next.js'.
        await tester.tap(find.bySemanticsLabel('Remove').first);
        await tester.pump();
        expect(latest, ['Remix']);
      },
    );

    testWidgets(
      'supports groups, collection, labels, separators, popup trigger mode, and custom objects',
      (tester) async {
        const americas = ['(GMT-5) New York', '(GMT-8) Los Angeles'];
        const europe = ['(GMT+0) London', '(GMT+1) Paris'];
        String? pickedTz;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 260,
              child: ShadCombobox<String>(
                onChanged: (v) => pickedTz = v,
                children: [
                  const ShadComboboxInput(
                    placeholder: 'Select a timezone',
                    leading: ShadIcon(ShadIconData.globe, size: 16),
                  ),
                  ShadComboboxContent(
                    children: [
                      const ShadComboboxEmpty(text: 'No timezones found.'),
                      ShadComboboxList<String>(
                        children: [
                          ShadComboboxGroup<String>(
                            items: americas,
                            children: [
                              const ShadComboboxLabel(text: 'Americas'),
                              ShadComboboxCollection<String>(
                                itemBuilder: (context, item) =>
                                    ShadComboboxItem<String>(
                                      value: item,
                                      child: Text(item),
                                    ),
                              ),
                              const ShadComboboxSeparator(),
                            ],
                          ),
                          ShadComboboxGroup<String>(
                            items: europe,
                            children: [
                              const ShadComboboxLabel(text: 'Europe'),
                              ShadComboboxCollection<String>(
                                itemBuilder: (context, item) =>
                                    ShadComboboxItem<String>(
                                      value: item,
                                      child: Text(item),
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        // Filter to "Paris" -> hides "Americas" group & keeps "Europe".
        await tester.enterText(find.byType(EditableText), 'Paris');
        await tester.pump();
        expect(find.text('Europe'), findsOneWidget);
        expect(find.text('(GMT+1) Paris'), findsOneWidget);
        expect(find.text('Americas'), findsNothing);

        await tester.tap(find.text('(GMT+1) Paris'));
        await tester.pump();
        expect(pickedTz, '(GMT+1) Paris');

        // Popup trigger mode with custom objects (_Country).
        const countries = [
          _Country('jp', 'Japan', 'Asia'),
          _Country('de', 'Germany', 'Europe'),
        ];
        _Country? selectedCountry;

        await pumpShadApp(
          tester,
          Center(
            child: ShadCombobox<_Country>(
              items: countries,
              itemToString: (c) => c.label,
              onChanged: (c) => selectedCountry = c,
              children: [
                const ShadComboboxTrigger(
                  child: ShadButton(
                    variant: ShadButtonVariant.outline,
                    width: 220,
                    child: ShadComboboxValue<_Country>(
                      placeholder: 'Select country',
                    ),
                  ),
                ),
                ShadComboboxContent(
                  children: [
                    const ShadComboboxInput(
                      showTrigger: false,
                      placeholder: 'Search countries...',
                    ),
                    const ShadComboboxEmpty(text: 'No countries found.'),
                    ShadComboboxList<_Country>(
                      itemBuilder: (context, country) =>
                          ShadComboboxItem<_Country>(
                            value: country,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(country.label),
                                Text(
                                  country.continent,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        expect(find.text('Select country'), findsOneWidget);
        await tester.tap(find.text('Select country'));
        await tester.pump();
        expect(find.text('Search countries...'), findsOneWidget);
        expect(find.text('Japan'), findsOneWidget);
        expect(find.text('Asia'), findsOneWidget);

        await tester.tap(find.text('Germany'));
        await tester.pump();
        expect(selectedCountry?.code, 'de');
        expect(find.text('Germany'), findsOneWidget);
      },
    );

    testWidgets('supports disabled, invalid, and RTL alignment mirroring', (
      tester,
    ) async {
      const theme = ShadThemeData.light();

      await pumpShadApp(
        tester,
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              SizedBox(
                width: 220,
                child: ShadCombobox<String>(
                  key: const ValueKey('disabled-cb'),
                  disabled: true,
                  items: const ['Alpha'],
                  children: [
                    const ShadComboboxInput(placeholder: 'Disabled combobox'),
                    ShadComboboxContent(
                      children: [
                        ShadComboboxList<String>(
                          itemBuilder: (c, i) => ShadComboboxItem<String>(
                            value: i,
                            child: Text(i),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 220,
                child: ShadCombobox<String>(
                  key: const ValueKey('invalid-cb'),
                  invalid: true,
                  items: const ['Alpha'],
                  children: [
                    const ShadComboboxInput(placeholder: 'Invalid combobox'),
                    ShadComboboxContent(
                      children: [
                        ShadComboboxList<String>(
                          itemBuilder: (c, i) => ShadComboboxItem<String>(
                            value: i,
                            child: Text(i),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        theme: theme,
      );

      // Disabled combobox does not open.
      await tester.tap(find.text('Disabled combobox'), warnIfMissed: false);
      await tester.pump();
      expect(find.text('Alpha'), findsNothing);

      // Invalid combobox has destructive border.
      final invalidBox = tester.widget<AnimatedContainer>(
        find
            .descendant(
              of: find.byKey(const ValueKey('invalid-cb')),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      expect(
        ((invalidBox.decoration! as BoxDecoration).border! as Border).top.color,
        theme.colors.destructive,
      );

      // RTL mirrors popup start alignment to right edge.
      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 220,
            child: ShadCombobox<String>(
              defaultOpen: true,
              items: const ['التكنولوجيا', 'التصميم'],
              children: [
                const ShadComboboxInput(
                  key: ValueKey('rtl-cb-input'),
                  placeholder: 'أضف فئات',
                ),
                ShadComboboxContent(
                  key: const ValueKey('rtl-cb-content'),
                  width: 260,
                  children: [
                    ShadComboboxList<String>(
                      itemBuilder: (c, i) =>
                          ShadComboboxItem<String>(value: i, child: Text(i)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      final inputRect = tester.getRect(
        find.byKey(const ValueKey('rtl-cb-input')),
      );
      final contentRect = tester.getRect(
        find.byKey(const ValueKey('rtl-cb-content')),
      );
      expect(contentRect.right, closeTo(inputRect.right, 1.5));
    });
  });
}
