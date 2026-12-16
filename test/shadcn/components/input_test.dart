import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/input.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadInput', () {
    testWidgets('displays placeholder, enters text, and calls callbacks', (
      tester,
    ) async {
      String? changed;
      String? submitted;

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            child: ShadInput(
              placeholder: 'Enter username',
              semanticLabel: 'Username',
              onChanged: (v) => changed = v,
              onSubmitted: (v) => submitted = v,
            ),
          ),
        ),
      );

      expect(find.text('Enter username'), findsOneWidget);
      expect(tester.getSize(find.byType(ShadInput)), const Size(300.0, 36.0));

      await tester.enterText(find.byType(ShadInput), 'alice');
      await tester.pump();

      expect(changed, 'alice');
      // Placeholder disappears when text is non-empty.
      expect(find.text('Enter username'), findsNothing);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submitted, 'alice');
    });

    testWidgets(
      'supports external controller, initialValue, maxLength & formatters',
      (tester) async {
        final controller = TextEditingController(text: 'init');
        addTearDown(controller.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                SizedBox(
                  width: 240,
                  child: ShadInput(
                    key: const ValueKey('controlled'),
                    controller: controller,
                    placeholder: 'Controlled',
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: ShadInput(
                    key: const ValueKey('digits'),
                    initialValue: '12',
                    maxLength: 4,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
          ),
        );

        // Clearing controller programmatically restores placeholder.
        expect(find.text('Controlled'), findsNothing);
        controller.clear();
        await tester.pump();
        expect(find.text('Controlled'), findsOneWidget);

        // maxLength + digitsOnly filters non-digits and truncates to 4.
        await tester.enterText(
          find.byKey(const ValueKey('digits')),
          '9a8b7c6d5',
        );
        await tester.pump();
        final editable = tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(const ValueKey('digits')),
            matching: find.byType(EditableText),
          ),
        );
        expect(editable.controller.text, '9876');
      },
    );

    testWidgets('supports leading/trailing slots and mirrors in RTL', (
      tester,
    ) async {
      Future<void> pumpDir(TextDirection dir) async {
        await pumpShadApp(
          tester,
          const Center(
            child: SizedBox(
              width: 280,
              child: ShadInput(
                placeholder: 'Search...',
                leading: ShadIcon(ShadIconData.search, key: ValueKey('lead')),
                trailing: ShadIcon(ShadIconData.x, key: ValueKey('trail')),
              ),
            ),
          ),
          textDirection: dir,
        );
      }

      await pumpDir(TextDirection.ltr);
      expect(
        tester.getCenter(find.byKey(const ValueKey('lead'))).dx,
        lessThan(tester.getCenter(find.byKey(const ValueKey('trail'))).dx),
      );

      await pumpDir(TextDirection.rtl);
      expect(
        tester.getCenter(find.byKey(const ValueKey('lead'))).dx,
        greaterThan(tester.getCenter(find.byKey(const ValueKey('trail'))).dx),
      );
    });

    testWidgets(
      'handles focus ring, invalid border/ring, borderless, and dark theme',
      (tester) async {
        const dark = ShadThemeData.dark();
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 280,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  ShadInput(
                    key: const ValueKey('normal'),
                    focusNode: focusNode,
                    placeholder: 'API key',
                    obscureText: true,
                  ),
                  const ShadInput(
                    key: ValueKey('invalid'),
                    invalid: true,
                    placeholder: 'Error',
                  ),
                  const ShadInput(
                    key: ValueKey('borderless'),
                    borderless: true,
                    height: 44.0,
                    textAlign: TextAlign.center,
                    placeholder: 'Borderless',
                  ),
                ],
              ),
            ),
          ),
          theme: dark,
        );

        // Obscure text propagated to EditableText.
        final editable = tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(const ValueKey('normal')),
            matching: find.byType(EditableText),
          ),
        );
        expect(editable.obscureText, isTrue);

        // Focus adds 3px ring shadow.
        focusNode.requestFocus();
        await tester.pumpAndSettle();
        final focusedBox = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const ValueKey('normal')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final focusedDeco = focusedBox.decoration! as BoxDecoration;
        expect((focusedDeco.border! as Border).top.color, dark.colors.ring);
        expect(
          focusedDeco.boxShadow!.any((s) => s.spreadRadius == 3.0),
          isTrue,
        );

        // Invalid shows destructive border and destructive 3px ring.
        final invalidBox = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const ValueKey('invalid')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final invalidDeco = invalidBox.decoration! as BoxDecoration;
        expect(
          (invalidDeco.border! as Border).top.color,
          dark.colors.destructive,
        );
        expect(
          invalidDeco.boxShadow!.any((s) => s.spreadRadius == 3.0),
          isTrue,
        );

        // Borderless omits border and shadows, uses custom height.
        final borderlessBox = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const ValueKey('borderless')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final borderlessDeco = borderlessBox.decoration! as BoxDecoration;
        expect(borderlessDeco.border, isNull);
        expect(borderlessDeco.boxShadow, isNull);
        expect(
          tester.getSize(find.byKey(const ValueKey('borderless'))).height,
          44.0,
        );
      },
    );

    testWidgets('respects disabled and readOnly states', (tester) async {
      var changed = 0;

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 260,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                ShadInput(
                  key: const ValueKey('disabled'),
                  enabled: false,
                  initialValue: 'locked',
                  onChanged: (_) => changed++,
                ),
                ShadInput(
                  key: const ValueKey('readOnly'),
                  readOnly: true,
                  initialValue: 'readonly',
                  onChanged: (_) => changed++,
                ),
              ],
            ),
          ),
        ),
      );

      final disabledSemantics = tester.getSemantics(
        find.byKey(const ValueKey('disabled')),
      );
      expect(disabledSemantics.flagsCollection.isEnabled, Tristate.isFalse);

      final readOnlyEditable = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey('readOnly')),
          matching: find.byType(EditableText),
        ),
      );
      expect(readOnlyEditable.readOnly, isTrue);

      await tester.tap(find.byKey(const ValueKey('disabled')));
      await tester.pump();
      expect(changed, 0);
    });
  });
}
