import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/button_group.dart';
import 'package:zero_ui/shadcn/components/input.dart';
import 'package:zero_ui/shadcn/components/separator.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadButtonGroup', () {
    testWidgets('merges horizontal corners in LTR and dark theme', (
      tester,
    ) async {
      const dark = ShadThemeData.dark();
      final r = dark.radii.md;

      await pumpShadApp(
        tester,
        Center(
          child: ShadButtonGroup(
            semanticLabel: 'Actions',
            children: [
              ShadButton(
                key: const ValueKey('first'),
                variant: ShadButtonVariant.outline,
                onPressed: () {},
                child: const Text('Archive'),
              ),
              ShadButton(
                key: const ValueKey('middle'),
                variant: ShadButtonVariant.outline,
                onPressed: () {},
                child: const Text('Report'),
              ),
              ShadButton(
                key: const ValueKey('last'),
                variant: ShadButtonVariant.outline,
                onPressed: () {},
                child: const Text('Snooze'),
              ),
            ],
          ),
        ),
        theme: dark,
      );

      BoxDecoration decoOf(String key) {
        final container = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(AnimatedContainer),
          ),
        );
        return container.decoration! as BoxDecoration;
      }

      final firstRadius = decoOf('first').borderRadius!
          .resolve(TextDirection.ltr);
      final middleRadius = decoOf('middle').borderRadius!
          .resolve(TextDirection.ltr);
      final lastRadius = decoOf('last').borderRadius!
          .resolve(TextDirection.ltr);

      expect(firstRadius.topLeft, Radius.circular(r));
      expect(firstRadius.bottomLeft, Radius.circular(r));
      expect(firstRadius.topRight, Radius.zero);
      expect(firstRadius.bottomRight, Radius.zero);

      expect(middleRadius, BorderRadius.zero);

      expect(lastRadius.topLeft, Radius.zero);
      expect(lastRadius.bottomLeft, Radius.zero);
      expect(lastRadius.topRight, Radius.circular(r));
      expect(lastRadius.bottomRight, Radius.circular(r));

      // Adjacent outline buttons overlap cleanly by 1px.
      final firstRect = tester.getRect(find.byKey(const ValueKey('first')));
      final middleRect = tester.getRect(find.byKey(const ValueKey('middle')));
      expect(middleRect.left, closeTo(firstRect.right - 1.0, 0.01));

      final semantics = tester.getSemantics(find.byType(ShadButtonGroup));
      expect(semantics.label, contains('Actions'));
    });

    testWidgets('mirrors merged start/end corners in RTL', (tester) async {
      const light = ShadThemeData.light();
      final r = light.radii.md;

      await pumpShadApp(
        tester,
        Center(
          child: ShadButtonGroup(
            children: [
              ShadButton(
                key: const ValueKey('start'),
                variant: ShadButtonVariant.outline,
                onPressed: () {},
                child: const Text('أرشفة'),
              ),
              ShadButton(
                key: const ValueKey('end'),
                variant: ShadButtonVariant.outline,
                onPressed: () {},
                child: const Text('تقرير'),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      // In RTL, 'start' is on the right and 'end' is on the left.
      expect(
        tester.getCenter(find.byKey(const ValueKey('start'))).dx,
        greaterThan(tester.getCenter(find.byKey(const ValueKey('end'))).dx),
      );

      final startBox = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byKey(const ValueKey('start')),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final endBox = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byKey(const ValueKey('end')),
          matching: find.byType(AnimatedContainer),
        ),
      );

      final startRadius = (startBox.decoration! as BoxDecoration).borderRadius!
          .resolve(TextDirection.rtl);
      final endRadius = (endBox.decoration! as BoxDecoration).borderRadius!
          .resolve(TextDirection.rtl);

      expect(startRadius.topRight, Radius.circular(r));
      expect(startRadius.bottomRight, Radius.circular(r));
      expect(startRadius.topLeft, Radius.zero);

      expect(endRadius.topLeft, Radius.circular(r));
      expect(endRadius.bottomLeft, Radius.circular(r));
      expect(endRadius.topRight, Radius.zero);
    });

    testWidgets('supports vertical orientation and vertical corner merging', (
      tester,
    ) async {
      const light = ShadThemeData.light();
      final r = light.radii.md;

      await pumpShadApp(
        tester,
        Center(
          child: ShadButtonGroup(
            orientation: ShadButtonGroupOrientation.vertical,
            children: [
              ShadButton(
                key: const ValueKey('top'),
                variant: ShadButtonVariant.outline,
                size: ShadButtonSize.icon,
                onPressed: () {},
                child: const ShadIcon(ShadIconData.plus),
              ),
              ShadButton(
                key: const ValueKey('bottom'),
                variant: ShadButtonVariant.outline,
                size: ShadButtonSize.icon,
                onPressed: () {},
                child: const ShadIcon(ShadIconData.minus),
              ),
            ],
          ),
        ),
      );

      final topRect = tester.getRect(find.byKey(const ValueKey('top')));
      final bottomRect = tester.getRect(find.byKey(const ValueKey('bottom')));
      expect(bottomRect.top, closeTo(topRect.bottom - 1.0, 0.01));

      final topBox = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byKey(const ValueKey('top')),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final bottomBox = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byKey(const ValueKey('bottom')),
          matching: find.byType(AnimatedContainer),
        ),
      );

      final topRadius = (topBox.decoration! as BoxDecoration).borderRadius!
          .resolve(TextDirection.ltr);
      final bottomRadius = (bottomBox.decoration! as BoxDecoration)
          .borderRadius!
          .resolve(TextDirection.ltr);

      expect(topRadius.topLeft, Radius.circular(r));
      expect(topRadius.topRight, Radius.circular(r));
      expect(topRadius.bottomLeft, Radius.zero);

      expect(bottomRadius.bottomLeft, Radius.circular(r));
      expect(bottomRadius.bottomRight, Radius.circular(r));
      expect(bottomRadius.topLeft, Radius.zero);
    });

    testWidgets(
      'supports nested ShadButtonGroup with gap and inherited radius',
      (tester) async {
        const pillRadius = BorderRadius.all(Radius.circular(9999));

        await pumpShadApp(
          tester,
          Center(
            child: ShadButtonGroup(
              gap: 12.0,
              borderRadius: pillRadius,
              children: [
                ShadButtonGroup(
                  children: [
                    ShadButton(
                      key: const ValueKey('back'),
                      variant: ShadButtonVariant.outline,
                      size: ShadButtonSize.icon,
                      onPressed: () {},
                      child: const ShadIcon(ShadIconData.arrowLeft),
                    ),
                  ],
                ),
                ShadButtonGroup(
                  children: [
                    ShadButton(
                      key: const ValueKey('archive'),
                      variant: ShadButtonVariant.outline,
                      onPressed: () {},
                      child: const Text('Archive'),
                    ),
                    ShadButton(
                      key: const ValueKey('report'),
                      variant: ShadButtonVariant.outline,
                      onPressed: () {},
                      child: const Text('Report'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        final backRect = tester.getRect(find.byKey(const ValueKey('back')));
        final archiveRect = tester.getRect(
          find.byKey(const ValueKey('archive')),
        );
        expect(archiveRect.left - backRect.right, closeTo(12.0, 0.01));

        // Single-button nested group keeps full inherited pill radius.
        final backBox = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const ValueKey('back')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        expect((backBox.decoration! as BoxDecoration).borderRadius, pillRadius);
      },
    );

    testWidgets(
      'renders ShadButtonGroupSeparator, ShadButtonGroupText, and ShadInput composition',
      (tester) async {
        var copyCount = 0;
        var pasteCount = 0;

        await pumpShadApp(
          tester,
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                ShadButtonGroup(
                  children: [
                    ShadButton(
                      variant: ShadButtonVariant.secondary,
                      size: ShadButtonSize.sm,
                      onPressed: () => copyCount++,
                      child: const Text('Copy'),
                    ),
                    const ShadButtonGroupSeparator(key: ValueKey('hSep')),
                    ShadButton(
                      variant: ShadButtonVariant.secondary,
                      size: ShadButtonSize.sm,
                      onPressed: () => pasteCount++,
                      child: const Text('Paste'),
                    ),
                  ],
                ),
                ShadButtonGroup(
                  orientation: ShadButtonGroupOrientation.vertical,
                  children: [
                    ShadButton(
                      variant: ShadButtonVariant.secondary,
                      onPressed: () {},
                      child: const Text('Up'),
                    ),
                    const ShadButtonGroupSeparator(key: ValueKey('vSep')),
                    ShadButton(
                      variant: ShadButtonVariant.secondary,
                      onPressed: () {},
                      child: const Text('Down'),
                    ),
                  ],
                ),
                ShadButtonGroup(
                  children: [
                    const ShadButtonGroupText(
                      key: ValueKey('prefix'),
                      text: 'https://',
                    ),
                    const ShadInput(
                      key: ValueKey('urlInput'),
                      placeholder: 'example.com',
                    ),
                    ShadButton(
                      variant: ShadButtonVariant.outline,
                      onPressed: () {},
                      child: const Text('Go'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        // Separator inside horizontal group is vertical and stretches to button height (32).
        final hSepWidget = tester.widget<ShadSeparator>(
          find.descendant(
            of: find.byKey(const ValueKey('hSep')),
            matching: find.byType(ShadSeparator),
          ),
        );
        expect(hSepWidget.orientation, ShadSeparatorOrientation.vertical);
        expect(tester.getSize(find.byKey(const ValueKey('hSep'))).height, 32.0);

        // Separator inside vertical group is horizontal.
        final vSepWidget = tester.widget<ShadSeparator>(
          find.descendant(
            of: find.byKey(const ValueKey('vSep')),
            matching: find.byType(ShadSeparator),
          ),
        );
        expect(vSepWidget.orientation, ShadSeparatorOrientation.horizontal);

        // Text + Input + Button compose without overflow.
        expect(find.text('https://'), findsOneWidget);
        expect(find.text('example.com'), findsOneWidget);
        expect(find.text('Go'), findsOneWidget);

        await tester.tap(find.text('Copy'));
        await tester.tap(find.text('Paste'));
        await tester.pump();
        expect(copyCount, 1);
        expect(pasteCount, 1);
      },
    );
  });
}
