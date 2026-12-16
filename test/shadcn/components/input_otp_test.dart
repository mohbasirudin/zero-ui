import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/input_otp.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadInputOTP', () {
    testWidgets(
      'renders groups, slots, and separators with defaultValue in light & dark',
      (tester) async {
        for (final theme in const [
          ShadThemeData.light(),
          ShadThemeData.dark(),
        ]) {
          await pumpShadApp(
            tester,
            const Center(
              child: ShadInputOTP(
                maxLength: 6,
                defaultValue: '123456',
                children: [
                  ShadInputOTPGroup(
                    children: [
                      ShadInputOTPSlot(index: 0),
                      ShadInputOTPSlot(index: 1),
                      ShadInputOTPSlot(index: 2),
                    ],
                  ),
                  ShadInputOTPSeparator(),
                  ShadInputOTPGroup(
                    children: [
                      ShadInputOTPSlot(index: 3),
                      ShadInputOTPSlot(index: 4),
                      ShadInputOTPSlot(index: 5),
                    ],
                  ),
                ],
              ),
            ),
            theme: theme,
          );

          for (final ch in ['1', '2', '3', '4', '5', '6']) {
            expect(find.text(ch), findsOneWidget);
          }
          expect(find.byType(ShadInputOTPSlot), findsNWidgets(6));
          expect(find.byType(ShadInputOTPSeparator), findsOneWidget);
        }
      },
    );

    testWidgets(
      'handles typing, paste filtering via pattern, backspace, and onComplete',
      (tester) async {
        final changes = <String>[];
        final completions = <String>[];

        await pumpShadApp(
          tester,
          Center(
            child: ShadInputOTP(
              maxLength: 6,
              pattern: shadOtpOnlyDigits,
              onChanged: changes.add,
              onComplete: completions.add,
              children: const [
                ShadInputOTPGroup(
                  children: [
                    ShadInputOTPSlot(index: 0),
                    ShadInputOTPSlot(index: 1),
                    ShadInputOTPSlot(index: 2),
                  ],
                ),
                ShadInputOTPSeparator(),
                ShadInputOTPGroup(
                  children: [
                    ShadInputOTPSlot(index: 3),
                    ShadInputOTPSlot(index: 4),
                    ShadInputOTPSlot(index: 5),
                  ],
                ),
              ],
            ),
          ),
        );

        // Focus by tapping first slot -> shows fake caret in slot 0.
        await tester.tap(find.byType(ShadInputOTPSlot).first);
        await tester.pump();

        // Paste string with non-digits and extra length -> filtered to 6 digits.
        await tester.enterText(find.byType(ShadInputOTP), '12a-34b5678');
        await tester.pump();

        expect(changes.last, '123456');
        expect(completions, ['123456']);
        expect(find.text('1'), findsOneWidget);
        expect(find.text('6'), findsOneWidget);

        // Backspace removes the last character.
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pump();
        expect(changes.last, '12345');
        expect(find.text('6'), findsNothing);
      },
    );

    testWidgets('supports controlled mode and alphanumeric pattern', (
      tester,
    ) async {
      var code = 'AB';

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: ShadInputOTP(
                maxLength: 4,
                value: code,
                pattern: shadOtpOnlyDigitsAndChars,
                onChanged: (next) => setState(() => code = next),
                child: const ShadInputOTPGroup(
                  children: [
                    ShadInputOTPSlot(index: 0),
                    ShadInputOTPSlot(index: 1),
                    ShadInputOTPSlot(index: 2),
                    ShadInputOTPSlot(index: 3),
                  ],
                ),
              ),
            );
          },
        ),
      );

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);

      await tester.enterText(find.byType(ShadInputOTP), 'A9!z2');
      await tester.pump();
      expect(code, 'A9z2');
      expect(find.text('z'), findsOneWidget);
    });

    testWidgets(
      'supports disabled, invalid (group & per-slot), and active caret',
      (tester) async {
        const light = ShadThemeData.light();
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        var disabledChanged = 0;

        await pumpShadApp(
          tester,
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                ShadInputOTP(
                  key: const ValueKey('disabled'),
                  maxLength: 4,
                  defaultValue: '1234',
                  disabled: true,
                  onChanged: (_) => disabledChanged++,
                  child: const ShadInputOTPGroup(
                    children: [
                      ShadInputOTPSlot(index: 0),
                      ShadInputOTPSlot(index: 1),
                      ShadInputOTPSlot(index: 2),
                      ShadInputOTPSlot(index: 3),
                    ],
                  ),
                ),
                ShadInputOTP(
                  key: const ValueKey('invalid'),
                  maxLength: 4,
                  focusNode: focusNode,
                  child: const ShadInputOTPGroup(
                    children: [
                      ShadInputOTPSlot(index: 0, invalid: true),
                      ShadInputOTPSlot(index: 1),
                      ShadInputOTPSlot(index: 2),
                      ShadInputOTPSlot(index: 3),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

        final disabledSemantics = tester.getSemantics(
          find.byKey(const ValueKey('disabled')),
        );
        expect(disabledSemantics.flagsCollection.isEnabled, Tristate.isFalse);
        expect(disabledChanged, 0);

        // Focus the empty invalid OTP so slot 0 shows active ring & fake caret.
        focusNode.requestFocus();
        await tester.pumpAndSettle();

        final slot0Box = tester.widget<AnimatedContainer>(
          find
              .descendant(
                of: find.byKey(const ValueKey('invalid')),
                matching: find.byType(AnimatedContainer),
              )
              .first,
        );
        final deco = slot0Box.decoration! as BoxDecoration;
        expect((deco.border! as Border).top.color, light.colors.destructive);
        expect(deco.boxShadow!.any((s) => s.spreadRadius == 3.0), isTrue);
      },
    );

    testWidgets('keeps slots strictly LTR inside RTL ambient layouts', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: ShadInputOTP(
            maxLength: 4,
            defaultValue: '1234',
            child: ShadInputOTPGroup(
              children: [
                ShadInputOTPSlot(index: 0, key: ValueKey('s0')),
                ShadInputOTPSlot(index: 1, key: ValueKey('s1')),
                ShadInputOTPSlot(index: 2, key: ValueKey('s2')),
                ShadInputOTPSlot(index: 3, key: ValueKey('s3')),
              ],
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      // Even under ambient RTL, slot 0 stays to the left of slot 3.
      expect(
        tester.getCenter(find.byKey(const ValueKey('s0'))).dx,
        lessThan(tester.getCenter(find.byKey(const ValueKey('s3'))).dx),
      );
    });
  });
}
