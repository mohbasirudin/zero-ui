import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/textarea.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadTextarea', () {
    testWidgets(
      'renders placeholder in light and dark themes and hides on input',
      (tester) async {
        for (final theme in const [
          ShadThemeData.light(),
          ShadThemeData.dark(),
        ]) {
          String? lastValue;
          await pumpShadApp(
            tester,
            Center(
              child: SizedBox(
                width: 320,
                child: ShadTextarea(
                  placeholder: 'Type your message here.',
                  onChanged: (v) => lastValue = v,
                ),
              ),
            ),
            theme: theme,
          );

          expect(find.text('Type your message here.'), findsOneWidget);

          await tester.enterText(
            find.byType(ShadTextarea),
            'Line 1\nLine 2\nLine 3',
          );
          await tester.pump();

          expect(lastValue, 'Line 1\nLine 2\nLine 3');
          expect(find.text('Type your message here.'), findsNothing);

          await tester.enterText(find.byType(ShadTextarea), '');
          await tester.pump();

          expect(lastValue, '');
          expect(find.text('Type your message here.'), findsOneWidget);
        }
      },
    );

    testWidgets('supports initialValue and external controller', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 300,
            child: ShadTextarea(
              initialValue: 'Initial feedback',
              placeholder: 'Placeholder',
            ),
          ),
        ),
      );

      expect(find.text('Placeholder'), findsNothing);
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.controller.text, 'Initial feedback');
      expect(editable.minLines, 3);
      expect(editable.maxLines, isNull);

      final controller = TextEditingController(text: 'Controlled text');
      addTearDown(controller.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            child: ShadTextarea(
              controller: controller,
              placeholder: 'Placeholder',
              minLines: 4,
              maxLines: 6,
            ),
          ),
        ),
      );

      expect(find.text('Placeholder'), findsNothing);
      controller.clear();
      await tester.pump();
      expect(find.text('Placeholder'), findsOneWidget);
    });

    testWidgets('enforces maxLength and safely clamps minLines <= maxLines', (
      tester,
    ) async {
      String? lastValue;
      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            child: ShadTextarea(
              maxLines: 2,
              maxLength: 5,
              onChanged: (v) => lastValue = v,
            ),
          ),
        ),
      );

      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.minLines, 2);
      expect(editable.maxLines, 2);

      await tester.enterText(find.byType(ShadTextarea), '123456789');
      await tester.pump();

      expect(lastValue, '12345');
      expect(editable.controller.text, '12345');
    });

    testWidgets('supports disabled and readOnly states', (tester) async {
      var changed = false;
      final disabledFocus = FocusNode();
      final readOnlyFocus = FocusNode();
      addTearDown(disabledFocus.dispose);
      addTearDown(readOnlyFocus.dispose);

      await pumpShadApp(
        tester,
        Column(
          children: [
            ShadTextarea(
              key: const ValueKey('disabled'),
              disabled: true,
              focusNode: disabledFocus,
              placeholder: 'Disabled message',
              onChanged: (_) => changed = true,
            ),
            ShadTextarea(
              key: const ValueKey('readOnly'),
              readOnly: true,
              focusNode: readOnlyFocus,
              initialValue: 'Immutable content',
              onChanged: (_) => changed = true,
            ),
          ],
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('disabled')),
          matching: find.byType(Opacity),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('disabled')));
      await tester.pump();
      expect(disabledFocus.hasFocus, isFalse);
      expect(changed, isFalse);

      // readOnly allows focus but preserves text
      await tester.tap(find.byKey(const ValueKey('readOnly')));
      await tester.pump();
      expect(readOnlyFocus.hasFocus, isTrue);
      final readOnlyEditable = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey('readOnly')),
          matching: find.byType(EditableText),
        ),
      );
      expect(readOnlyEditable.readOnly, isTrue);
    });

    testWidgets(
      'renders focus ring, invalid destructive border & ring, and borderless mode',
      (tester) async {
        const theme = ShadThemeData.light();
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Column(
            children: [
              ShadTextarea(
                key: const ValueKey('focused'),
                focusNode: focusNode,
                padding: const EdgeInsets.all(16),
                borderRadius: BorderRadius.circular(12),
              ),
              const ShadTextarea(key: ValueKey('invalid'), invalid: true),
              const ShadTextarea(key: ValueKey('borderless'), borderless: true),
            ],
          ),
          theme: theme,
        );

        focusNode.requestFocus();
        await tester.pumpAndSettle();

        final focusedBox = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const ValueKey('focused')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final focusedDeco = focusedBox.decoration! as BoxDecoration;
        expect(focusedDeco.borderRadius, BorderRadius.circular(12));
        expect(focusedBox.padding, const EdgeInsets.all(16));
        expect(
          focusedDeco.boxShadow?.any((s) => s.spreadRadius == 3.0),
          isTrue,
        );

        final invalidBox = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const ValueKey('invalid')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final invalidDeco = invalidBox.decoration! as BoxDecoration;
        expect(
          (invalidDeco.border! as Border).top.color,
          theme.colors.destructive,
        );
        expect(
          invalidDeco.boxShadow?.any(
            (s) =>
                s.spreadRadius == 3.0 &&
                s.color == theme.colors.destructive.withValues(alpha: 0.25),
          ),
          isTrue,
        );

        final borderlessBox = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const ValueKey('borderless')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final borderlessDeco = borderlessBox.decoration! as BoxDecoration;
        expect(borderlessDeco.border, isNull);
        expect(borderlessDeco.boxShadow, isNull);
      },
    );

    testWidgets('supports autofocus, semantics, and RTL directionality', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            child: ShadTextarea(
              autofocus: true,
              focusNode: focusNode,
              placeholder: 'تعليقاتك تساعدنا على التحسين...',
              semanticLabel: 'Feedback message',
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      await tester.pump();

      expect(focusNode.hasFocus, isTrue);
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.textDirection, TextDirection.rtl);
      expect(find.bySemanticsLabel('Feedback message'), findsOneWidget);
    });
  });
}
