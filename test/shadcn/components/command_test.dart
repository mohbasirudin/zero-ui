import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/command.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadCommand', () {
    testWidgets('renders input, groups, items, shortcuts, and separators', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 360,
            child: ShadCommand(
              children: [
                ShadCommandInput(placeholder: 'Type a command or search...'),
                ShadCommandList(
                  children: [
                    ShadCommandEmpty(child: Text('No results found.')),
                    ShadCommandGroup(
                      heading: 'Suggestions',
                      children: [
                        ShadCommandItem(
                          leading: ShadIcon(ShadIconData.calendar),
                          child: Text('Calendar'),
                        ),
                        ShadCommandItem(child: Text('Search Emoji')),
                        ShadCommandItem(
                          disabled: true,
                          child: Text('Calculator'),
                        ),
                      ],
                    ),
                    ShadCommandSeparator(),
                    ShadCommandGroup(
                      heading: 'Settings',
                      children: [
                        ShadCommandItem(
                          shortcut: ShadCommandShortcut(text: '⌘P'),
                          child: Text('Profile'),
                        ),
                        ShadCommandItem(
                          shortcut: ShadCommandShortcut(child: Text('⌘B')),
                          child: Text('Billing'),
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

      expect(find.text('Type a command or search...'), findsOneWidget);
      expect(find.text('Suggestions'), findsOneWidget);
      expect(find.text('Calendar'), findsOneWidget);
      expect(find.text('Search Emoji'), findsOneWidget);
      expect(find.text('Calculator'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('⌘P'), findsOneWidget);
      expect(find.text('⌘B'), findsOneWidget);
      expect(find.byType(ShadCommandSeparator), findsOneWidget);
      expect(find.text('No results found.'), findsNothing);
    });

    testWidgets(
      'filters items via substring, fuzzy match, and keywords, auto-hiding empty groups and showing empty state',
      (tester) async {
        await pumpShadApp(
          tester,
          const Center(
            child: SizedBox(
              width: 360,
              child: ShadCommand(
                children: [
                  ShadCommandInput(placeholder: 'Search...'),
                  ShadCommandList(
                    children: [
                      ShadCommandEmpty(child: Text('Nothing matched.')),
                      ShadCommandGroup(
                        heading: 'Suggestions',
                        children: [
                          ShadCommandItem(
                            value: 'calendar',
                            keywords: ['schedule', 'date'],
                            child: Text('Calendar'),
                          ),
                          ShadCommandItem(
                            value: 'search-emoji',
                            child: Text('Search Emoji'),
                          ),
                        ],
                      ),
                      ShadCommandSeparator(),
                      ShadCommandGroup(
                        heading: 'Settings',
                        children: [
                          ShadCommandItem(
                            value: 'profile',
                            child: Text('Profile'),
                          ),
                          ShadCommandItem(
                            value: 'billing',
                            child: Text('Billing'),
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

        // Substring filter matching only Settings group.
        await tester.enterText(find.byType(EditableText), 'prof');
        await tester.pump();

        expect(find.text('Profile'), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Calendar'), findsNothing);
        expect(find.text('Suggestions'), findsNothing);
        expect(find.byType(ShadCommandSeparator), findsNothing);
        expect(find.text('Nothing matched.'), findsNothing);

        // Keyword match.
        await tester.enterText(find.byType(EditableText), 'schedule');
        await tester.pump();

        expect(find.text('Calendar'), findsOneWidget);
        expect(find.text('Suggestions'), findsOneWidget);
        expect(find.text('Settings'), findsNothing);

        // Fuzzy subsequence match ('clndr' -> 'calendar').
        await tester.enterText(find.byType(EditableText), 'clndr');
        await tester.pump();

        expect(find.text('Calendar'), findsOneWidget);
        expect(find.text('Billing'), findsNothing);

        // No match -> ShadCommandEmpty appears and all groups hide.
        await tester.enterText(find.byType(EditableText), 'zzzzzz');
        await tester.pump();

        expect(find.text('Nothing matched.'), findsOneWidget);
        expect(find.text('Suggestions'), findsNothing);
        expect(find.text('Settings'), findsNothing);
      },
    );

    testWidgets('supports custom filter callback and shouldFilter: false', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 360,
            child: ShadCommand(
              filter: (value, search, keywords) =>
                  value.startsWith(search) ? 1.0 : 0.0,
              children: const [
                ShadCommandInput(),
                ShadCommandList(
                  children: [
                    ShadCommandEmpty(),
                    ShadCommandItem(value: 'alpha', child: Text('Alpha')),
                    ShadCommandItem(value: 'beta', child: Text('Beta')),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      // 'lph' does not match startsWith custom filter.
      await tester.enterText(find.byType(EditableText), 'lph');
      await tester.pump();
      expect(find.text('Alpha'), findsNothing);
      expect(find.text('No results found.'), findsOneWidget);

      // 'al' matches startsWith.
      await tester.enterText(find.byType(EditableText), 'al');
      await tester.pump();
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsNothing);

      // With shouldFilter: false, all items remain visible regardless of query.
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 360,
            child: ShadCommand(
              shouldFilter: false,
              defaultSearch: 'nonexistent',
              children: [
                ShadCommandInput(),
                ShadCommandList(
                  children: [
                    ShadCommandItem(value: 'alpha', child: Text('Alpha')),
                    ShadCommandItem(value: 'beta', child: Text('Beta')),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
    });

    testWidgets(
      'navigates items with ArrowDown/ArrowUp/Home/End/Enter and skips disabled items',
      (tester) async {
        final selected = <String>[];
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 360,
              child: ShadCommand(
                loop: true,
                children: [
                  ShadCommandInput(focusNode: focusNode, autofocus: true),
                  ShadCommandList(
                    children: [
                      ShadCommandItem(
                        value: 'first',
                        onSelect: selected.add,
                        child: const Text('First'),
                      ),
                      ShadCommandItem(
                        value: 'disabled-item',
                        disabled: true,
                        onSelect: selected.add,
                        child: const Text('Disabled'),
                      ),
                      ShadCommandItem(
                        value: 'second',
                        onSelect: selected.add,
                        child: const Text('Second'),
                      ),
                      ShadCommandItem(
                        value: 'third',
                        onSelect: selected.add,
                        child: const Text('Third'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        // Tapping disabled item does nothing.
        await tester.tap(find.text('Disabled'));
        await tester.pump();
        expect(selected, isEmpty);

        // Press Enter selects first active item.
        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(selected, ['first']);

        // ArrowDown skips 'disabled-item' and moves to 'second'.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(selected, ['first', 'second']);

        // End jumps to 'third'.
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(selected, ['first', 'second', 'third']);

        // Loop wraps ArrowDown from 'third' back to 'first'.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(selected, ['first', 'second', 'third', 'first']);

        // ArrowUp wraps back to 'third'.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(selected, ['first', 'second', 'third', 'first', 'third']);
      },
    );

    testWidgets(
      'ShadCommandDialog opens via trigger and dismisses with Escape',
      (tester) async {
        String? picked;

        await pumpShadApp(
          tester,
          Center(
            child: ShadCommandDialog(
              trigger: ShadButton(
                variant: ShadButtonVariant.outline,
                onPressed: () {},
                child: const Text('Open Menu'),
              ),
              child: ShadCommand(
                children: [
                  const ShadCommandInput(placeholder: 'Run command...'),
                  ShadCommandList(
                    children: [
                      const ShadCommandEmpty(),
                      ShadCommandGroup(
                        heading: 'Quick Actions',
                        children: [
                          ShadCommandItem(
                            value: 'new-file',
                            onSelect: (v) => picked = v,
                            child: const Text('New File'),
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

        expect(find.text('New File'), findsNothing);

        await tester.tap(find.text('Open Menu'));
        await tester.pumpAndSettle();

        expect(find.text('New File'), findsOneWidget);
        await tester.tap(find.text('New File'));
        await tester.pump();
        expect(picked, 'new-file');

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('New File'), findsNothing);
      },
    );

    testWidgets('showShadCommandDialog presents command palette imperatively', (
      tester,
    ) async {
      String? result;

      await pumpShadApp(
        tester,
        Builder(
          builder: (context) => Center(
            child: ShadButton(
              onPressed: () async {
                result = await showShadCommandDialog<String>(
                  context: context,
                  builder: (dialogContext) => ShadCommand(
                    children: [
                      const ShadCommandInput(placeholder: 'Jump to...'),
                      ShadCommandList(
                        children: [
                          ShadCommandItem(
                            value: 'settings',
                            onSelect: (v) => Navigator.of(dialogContext).pop(v),
                            child: const Text('Open Settings'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Launch'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Launch'));
      await tester.pumpAndSettle();
      expect(find.text('Open Settings'), findsOneWidget);

      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();
      expect(result, 'settings');
      expect(find.text('Open Settings'), findsNothing);
    });

    testWidgets('supports RTL directionality and dark theme', (tester) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 360,
            child: ShadCommand(
              children: [
                ShadCommandInput(placeholder: 'اكتب أمرًا أو ابحث...'),
                ShadCommandList(
                  children: [
                    ShadCommandGroup(
                      heading: 'اقتراحات',
                      children: [
                        ShadCommandItem(
                          shortcut: ShadCommandShortcut(text: '⌘P'),
                          child: Text('الملف الشخصي'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        theme: const ShadThemeData.dark(),
        textDirection: TextDirection.rtl,
      );

      expect(find.text('اقتراحات'), findsOneWidget);
      expect(find.text('الملف الشخصي'), findsOneWidget);
      // In RTL, shortcut is to the left of the label.
      final labelRect = tester.getRect(find.text('الملف الشخصي'));
      final shortcutRect = tester.getRect(find.text('⌘P'));
      expect(shortcutRect.left, lessThan(labelRect.left));
    });
  });
}
