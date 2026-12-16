import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/input_group.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadInputGroup', () {
    testWidgets(
      'visually orders inlineStart before input and inlineEnd after input regardless of child order',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 320,
              child: ShadInputGroup(
                children: [
                  ShadInputGroupInput(
                    key: const ValueKey('ig-input'),
                    controller: controller,
                    placeholder: 'Search...',
                  ),
                  const ShadInputGroupAddon(
                    key: ValueKey('ig-start'),
                    align: ShadInputGroupAddonAlign.inlineStart,
                    child: ShadIcon(ShadIconData.search),
                  ),
                  const ShadInputGroupAddon(
                    key: ValueKey('ig-end'),
                    align: ShadInputGroupAddonAlign.inlineEnd,
                    child: ShadInputGroupText(text: '12 results'),
                  ),
                ],
              ),
            ),
          ),
        );

        final startRect = tester.getRect(
          find.byKey(const ValueKey('ig-start')),
        );
        final inputRect = tester.getRect(
          find.byKey(const ValueKey('ig-input')),
        );
        final endRect = tester.getRect(find.byKey(const ValueKey('ig-end')));

        expect(startRect.right, lessThanOrEqualTo(inputRect.left + 1.0));
        expect(inputRect.right, lessThanOrEqualTo(endRect.left + 1.0));
        expect(find.text('Search...'), findsOneWidget);
        expect(find.text('12 results'), findsOneWidget);
      },
    );

    testWidgets(
      'renders unified focus ring when inner input focuses and invalid ring when invalid',
      (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  ShadInputGroup(
                    key: const ValueKey('focus-group'),
                    children: [
                      ShadInputGroupInput(
                        focusNode: focusNode,
                        placeholder: 'Username',
                      ),
                      const ShadInputGroupAddon(
                        key: ValueKey('focus-addon'),
                        child: ShadInputGroupText(text: '@'),
                      ),
                    ],
                  ),
                  const ShadInputGroup(
                    key: ValueKey('invalid-group'),
                    invalid: true,
                    children: [
                      ShadInputGroupInput(placeholder: 'Invalid field'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          theme: theme,
        );

        BoxDecoration readGroupDecoration(Key groupKey) {
          final container = tester.widget<AnimatedContainer>(
            find
                .descendant(
                  of: find.byKey(groupKey),
                  matching: find.byType(AnimatedContainer),
                )
                .first,
          );
          return container.decoration! as BoxDecoration;
        }

        // Unfocused resting border color is input.
        expect(
          (readGroupDecoration(const ValueKey('focus-group')).border! as Border)
              .top
              .color,
          theme.colors.input,
        );

        // Tapping the addon focuses the inner input and activates ring border.
        await tester.tap(find.byKey(const ValueKey('focus-addon')));
        await tester.pump();
        expect(focusNode.hasFocus, isTrue);

        final focusedDec = readGroupDecoration(const ValueKey('focus-group'));
        expect((focusedDec.border! as Border).top.color, theme.colors.ring);
        expect(focusedDec.boxShadow?.any((s) => s.spreadRadius == 3.0), isTrue);

        // Invalid group displays destructive border and destructive ring.
        final invalidDec = readGroupDecoration(const ValueKey('invalid-group'));
        expect(
          (invalidDec.border! as Border).top.color,
          theme.colors.destructive,
        );
        expect(invalidDec.boxShadow?.any((s) => s.spreadRadius == 3.0), isTrue);
      },
    );

    testWidgets(
      'supports blockStart, blockEnd, ShadInputGroupTextarea, and all button sizes',
      (tester) async {
        var copyCount = 0;
        var postCount = 0;
        String? typed;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 360,
              child: ShadInputGroup(
                children: [
                  ShadInputGroupTextarea(
                    key: const ValueKey('ig-textarea'),
                    placeholder: 'Write code...',
                    onChanged: (v) => typed = v,
                  ),
                  ShadInputGroupAddon(
                    key: const ValueKey('ig-block-end'),
                    align: ShadInputGroupAddonAlign.blockEnd,
                    showBorder: true,
                    children: [
                      const ShadInputGroupText(text: '0/280'),
                      const Spacer(),
                      ShadInputGroupButton(
                        size: ShadInputGroupButtonSize.sm,
                        variant: ShadButtonVariant.defaultVariant,
                        onPressed: () => postCount++,
                        child: const Text('Post'),
                      ),
                    ],
                  ),
                  ShadInputGroupAddon(
                    key: const ValueKey('ig-block-start'),
                    align: ShadInputGroupAddonAlign.blockStart,
                    showBorder: true,
                    children: [
                      const ShadInputGroupText(
                        leading: ShadIcon(ShadIconData.code),
                        text: 'script.js',
                      ),
                      const Spacer(),
                      ShadInputGroupButton(
                        size: ShadInputGroupButtonSize.iconXs,
                        semanticLabel: 'Copy',
                        onPressed: () => copyCount++,
                        child: const ShadIcon(ShadIconData.copy),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        final topRect = tester.getRect(
          find.byKey(const ValueKey('ig-block-start')),
        );
        final textareaRect = tester.getRect(
          find.byKey(const ValueKey('ig-textarea')),
        );
        final bottomRect = tester.getRect(
          find.byKey(const ValueKey('ig-block-end')),
        );

        expect(topRect.bottom, lessThanOrEqualTo(textareaRect.top + 1.0));
        expect(textareaRect.bottom, lessThanOrEqualTo(bottomRect.top + 1.0));

        await tester.tap(find.byIconData(ShadIconData.copy));
        await tester.pump();
        expect(copyCount, 1);

        await tester.tap(find.text('Post'));
        await tester.pump();
        expect(postCount, 1);

        await tester.enterText(find.byType(EditableText), 'Hello group');
        await tester.pump();
        expect(typed, 'Hello group');
      },
    );

    testWidgets('renders disabled state and mirrors inline addons in RTL', (
      tester,
    ) async {
      var buttonTapped = 0;

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                ShadInputGroup(
                  disabled: true,
                  children: [
                    const ShadInputGroupInput(placeholder: 'Disabled'),
                    ShadInputGroupAddon(
                      align: ShadInputGroupAddonAlign.inlineEnd,
                      child: ShadInputGroupButton(
                        size: ShadInputGroupButtonSize.iconSm,
                        onPressed: () => buttonTapped++,
                        child: const ShadIcon(ShadIconData.search),
                      ),
                    ),
                  ],
                ),
                const ShadInputGroup(
                  children: [
                    ShadInputGroupInput(
                      key: ValueKey('rtl-ig-input'),
                      placeholder: 'بحث...',
                    ),
                    ShadInputGroupAddon(
                      key: ValueKey('rtl-ig-start'),
                      align: ShadInputGroupAddonAlign.inlineStart,
                      child: ShadIcon(ShadIconData.search),
                    ),
                    ShadInputGroupAddon(
                      key: ValueKey('rtl-ig-end'),
                      align: ShadInputGroupAddonAlign.inlineEnd,
                      child: ShadInputGroupText(text: '١٢'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      await tester.tap(find.byType(ShadInputGroupButton), warnIfMissed: false);
      await tester.pump();
      expect(buttonTapped, 0);

      // In RTL, inlineStart sits to the RIGHT of input, inlineEnd to the LEFT.
      final startRect = tester.getRect(
        find.byKey(const ValueKey('rtl-ig-start')),
      );
      final inputRect = tester.getRect(
        find.byKey(const ValueKey('rtl-ig-input')),
      );
      final endRect = tester.getRect(find.byKey(const ValueKey('rtl-ig-end')));
      expect(startRect.left, greaterThanOrEqualTo(inputRect.right - 1.0));
      expect(endRect.right, lessThanOrEqualTo(inputRect.left + 1.0));
    });
  });
}

extension on CommonFinders {
  Finder byIconData(ShadIconData icon) {
    return find.byWidgetPredicate((w) => w is ShadIcon && w.icon == icon);
  }
}
