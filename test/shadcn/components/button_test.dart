import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadButton', () {
    testWidgets('renders all 6 variants in light and dark themes', (
      tester,
    ) async {
      for (final theme in const [ShadThemeData.light(), ShadThemeData.dark()]) {
        await pumpShadApp(
          tester,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final variant in ShadButtonVariant.values)
                ShadButton(
                  variant: variant,
                  onPressed: () {},
                  child: Text(variant.name),
                ),
            ],
          ),
          theme: theme,
        );

        for (final variant in ShadButtonVariant.values) {
          expect(find.text(variant.name), findsOneWidget);
        }
        expect(
          find.byType(ShadButton),
          findsNWidgets(ShadButtonVariant.values.length),
        );
      }
    });

    testWidgets('renders all 8 sizes with exact shadcn dimensions', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        SingleChildScrollView(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ShadButton(
                key: const ValueKey('defaultSize'),
                size: ShadButtonSize.defaultSize,
                onPressed: () {},
                child: const Text('Default'),
              ),
              ShadButton(
                key: const ValueKey('xs'),
                size: ShadButtonSize.xs,
                onPressed: () {},
                child: const Text('XS'),
              ),
              ShadButton(
                key: const ValueKey('sm'),
                size: ShadButtonSize.sm,
                onPressed: () {},
                child: const Text('SM'),
              ),
              ShadButton(
                key: const ValueKey('lg'),
                size: ShadButtonSize.lg,
                onPressed: () {},
                child: const Text('LG'),
              ),
              ShadButton(
                key: const ValueKey('icon'),
                size: ShadButtonSize.icon,
                onPressed: () {},
                semanticLabel: 'Icon',
                child: const ShadIcon(ShadIconData.arrowUp),
              ),
              ShadButton(
                key: const ValueKey('iconXs'),
                size: ShadButtonSize.iconXs,
                onPressed: () {},
                semanticLabel: 'Icon XS',
                child: const ShadIcon(ShadIconData.arrowUp),
              ),
              ShadButton(
                key: const ValueKey('iconSm'),
                size: ShadButtonSize.iconSm,
                onPressed: () {},
                semanticLabel: 'Icon SM',
                child: const ShadIcon(ShadIconData.arrowUp),
              ),
              ShadButton(
                key: const ValueKey('iconLg'),
                size: ShadButtonSize.iconLg,
                onPressed: () {},
                semanticLabel: 'Icon LG',
                child: const ShadIcon(ShadIconData.arrowUp),
              ),
            ],
          ),
        ),
      );

      expect(
        tester.getSize(find.byKey(const ValueKey('defaultSize'))).height,
        36.0,
      );
      expect(tester.getSize(find.byKey(const ValueKey('xs'))).height, 24.0);
      expect(tester.getSize(find.byKey(const ValueKey('sm'))).height, 32.0);
      expect(tester.getSize(find.byKey(const ValueKey('lg'))).height, 40.0);
      expect(
        tester.getSize(find.byKey(const ValueKey('icon'))),
        const Size(36.0, 36.0),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('iconXs'))),
        const Size(24.0, 24.0),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('iconSm'))),
        const Size(32.0, 32.0),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('iconLg'))),
        const Size(40.0, 40.0),
      );
    });

    testWidgets(
      'fires onPressed on tap, longPress, and Enter/Space keyboard activation',
      (tester) async {
        var presses = 0;
        var longPresses = 0;
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: ShadButton(
              focusNode: focusNode,
              onPressed: () => presses++,
              onLongPress: () => longPresses++,
              child: const Text('Submit'),
            ),
          ),
        );

        await tester.tap(find.text('Submit'));
        await tester.pump();
        expect(presses, 1);

        await tester.longPress(find.text('Submit'));
        await tester.pump();
        expect(longPresses, 1);

        focusNode.requestFocus();
        await tester.pump();
        expect(focusNode.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(presses, 2);

        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(presses, 3);
      },
    );

    testWidgets('respects disabled flag, null onPressed, and loading state', (
      tester,
    ) async {
      var taps = 0;

      await pumpShadApp(
        tester,
        Column(
          children: [
            ShadButton(
              key: const ValueKey('disabled'),
              disabled: true,
              onPressed: () => taps++,
              child: const Text('Disabled'),
            ),
            const ShadButton(
              key: ValueKey('nullCallback'),
              onPressed: null,
              child: Text('No Action'),
            ),
            ShadButton(
              key: const ValueKey('loading'),
              loading: true,
              onPressed: () => taps++,
              child: const Text('Generating'),
            ),
            ShadButton(
              key: const ValueKey('loadingIcon'),
              size: ShadButtonSize.icon,
              loading: true,
              onPressed: () => taps++,
              child: const ShadIcon(ShadIconData.plus),
            ),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.byKey(const ValueKey('disabled')));
      await tester.tap(find.byKey(const ValueKey('nullCallback')));
      await tester.tap(find.byKey(const ValueKey('loading')));
      await tester.tap(find.byKey(const ValueKey('loadingIcon')));
      await tester.pump();

      expect(taps, 0);
      expect(find.byType(Opacity), findsNWidgets(4));
      // Both loading buttons render the built-in loader ShadIcon.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('loading')),
          matching: find.byType(ShadIcon),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('loadingIcon')),
          matching: find.byType(ShadIcon),
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders leading and trailing widgets and mirrors in RTL', (
      tester,
    ) async {
      Future<void> pumpWithIcons(TextDirection dir) async {
        await pumpShadApp(
          tester,
          Center(
            child: ShadButton(
              variant: ShadButtonVariant.outline,
              onPressed: () {},
              leading: const ShadIcon(
                ShadIconData.plus,
                key: ValueKey('leading'),
              ),
              trailing: const ShadIcon(
                ShadIconData.arrowRight,
                key: ValueKey('trailing'),
              ),
              child: const Text('إرسال'),
            ),
          ),
          textDirection: dir,
        );
      }

      await pumpWithIcons(TextDirection.ltr);
      expect(
        tester.getCenter(find.byKey(const ValueKey('leading'))).dx,
        lessThan(tester.getCenter(find.byKey(const ValueKey('trailing'))).dx),
      );

      await pumpWithIcons(TextDirection.rtl);
      expect(
        tester.getCenter(find.byKey(const ValueKey('leading'))).dx,
        greaterThan(
          tester.getCenter(find.byKey(const ValueKey('trailing'))).dx,
        ),
      );
    });

    testWidgets(
      'supports rounded, borderRadius, fullWidth, hover/focus ring, and ShadButtonGroupScope',
      (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShadButton(
                    key: const ValueKey('rounded'),
                    rounded: true,
                    fullWidth: true,
                    focusNode: focusNode,
                    onPressed: () {},
                    child: const Text('Get Started'),
                  ),
                  ShadButtonGroupScope(
                    borderRadius: BorderRadius.zero,
                    border: const Border(
                      top: BorderSide(color: Color(0xFFE5E5E5)),
                      bottom: BorderSide(color: Color(0xFFE5E5E5)),
                      right: BorderSide(color: Color(0xFFE5E5E5)),
                    ),
                    orientation: Axis.horizontal,
                    child: ShadButton(
                      key: const ValueKey('grouped'),
                      variant: ShadButtonVariant.outline,
                      onPressed: () {},
                      child: const Text('Report'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(
          tester.getSize(find.byKey(const ValueKey('rounded'))).width,
          closeTo(300.0, 0.01),
        );

        final roundedContainer = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const ValueKey('rounded')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        expect(
          (roundedContainer.decoration! as BoxDecoration).borderRadius,
          const ShadThemeData.light().radii.borderRadiusFull,
        );

        final groupedContainer = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const ValueKey('grouped')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        expect(
          (groupedContainer.decoration! as BoxDecoration).borderRadius,
          BorderRadius.zero,
        );

        // Focus adds focus ring shadow
        focusNode.requestFocus();
        await tester.pumpAndSettle();
        final focusedContainer = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byKey(const ValueKey('rounded')),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final shadows =
            (focusedContainer.decoration! as BoxDecoration).boxShadow ?? [];
        expect(shadows.any((s) => s.spreadRadius == 3.0), isTrue);

        // Hover state test
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(
          tester.getCenter(find.byKey(const ValueKey('rounded'))),
        );
        await tester.pumpAndSettle();
      },
    );

    test(
      'shadButtonStyle & shadButtonDecoration match all variants and states',
      () {
        const light = ShadThemeData.light();
        const dark = ShadThemeData.dark();

        for (final theme in const [light, dark]) {
          for (final variant in ShadButtonVariant.values) {
            for (final size in ShadButtonSize.values) {
              final style = shadButtonStyle(
                theme,
                variant: variant,
                size: size,
                hovered: true,
                focused: true,
              );
              final deco = shadButtonDecoration(
                theme,
                variant: variant,
                size: size,
                hovered: true,
                focused: true,
              );
              expect(deco, style.decoration);
              expect(style.height, greaterThan(0));
              if (size.isIcon) {
                expect(style.width, style.height);
              }
            }
          }
        }

        final linkHover = shadButtonStyle(
          light,
          variant: ShadButtonVariant.link,
          hovered: true,
        );
        expect(linkHover.textStyle.decoration, TextDecoration.underline);
      },
    );
  });
}
