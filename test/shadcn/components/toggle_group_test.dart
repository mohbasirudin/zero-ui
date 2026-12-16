import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/toggle.dart';
import 'package:zero_ui/shadcn/components/toggle_group.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadToggleGroup', () {
    testWidgets('single mode toggles items and allows deselection', (
      tester,
    ) async {
      String? lastSingle;
      Set<String>? lastSet;

      await pumpShadApp(
        tester,
        Center(
          child: ShadToggleGroup<String>(
            type: ShadToggleGroupType.single,
            defaultValue: 'a',
            onChanged: (v) => lastSingle = v,
            onValuesChanged: (s) => lastSet = s,
            children: const [
              ShadToggleGroupItem(value: 'a', child: Text('A')),
              ShadToggleGroupItem(value: 'b', child: Text('B')),
              ShadToggleGroupItem(value: 'c', child: Text('C')),
            ],
          ),
        ),
      );

      // Select B (replaces A)
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(lastSingle, 'b');
      expect(lastSet, {'b'});

      // Tap B again -> deselects to null / empty
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(lastSingle, isNull);
      expect(lastSet, isEmpty);
    });

    testWidgets(
      'multiple mode supports controlled and uncontrolled multi-select',
      (tester) async {
        Set<String> selected = {'bold'};

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: ShadToggleGroup<String>(
                  type: ShadToggleGroupType.multiple,
                  values: selected,
                  variant: ShadToggleVariant.outline,
                  onValuesChanged: (next) => setState(() => selected = next),
                  children: const [
                    ShadToggleGroupItem(value: 'bold', child: Text('Bold')),
                    ShadToggleGroupItem(value: 'italic', child: Text('Italic')),
                    ShadToggleGroupItem(
                      value: 'underline',
                      child: Text('Underline'),
                    ),
                  ],
                ),
              );
            },
          ),
        );

        await tester.tap(find.text('Italic'));
        await tester.pump();
        expect(selected, {'bold', 'italic'});

        await tester.tap(find.text('Bold'));
        await tester.pump();
        expect(selected, {'italic'});
      },
    );

    testWidgets(
      'merges borders & corners when spacing == 0 and separates when spacing > 0',
      (tester) async {
        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShadToggleGroup<String>(
                key: ValueKey('connected'),
                variant: ShadToggleVariant.outline,
                spacing: 0,
                children: [
                  ShadToggleGroupItem(
                    key: ValueKey('c1'),
                    value: '1',
                    child: Text('One'),
                  ),
                  ShadToggleGroupItem(
                    key: ValueKey('c2'),
                    value: '2',
                    child: Text('Two'),
                  ),
                  ShadToggleGroupItem(
                    key: ValueKey('c3'),
                    value: '3',
                    child: Text('Three'),
                  ),
                ],
              ),
              SizedBox(height: 16),
              ShadToggleGroup<String>(
                key: ValueKey('spaced'),
                variant: ShadToggleVariant.outline,
                spacing: 8,
                size: ShadToggleSize.sm,
                children: [
                  ShadToggleGroupItem(
                    key: ValueKey('s1'),
                    value: '1',
                    child: Text('S1'),
                  ),
                  ShadToggleGroupItem(
                    key: ValueKey('s2'),
                    value: '2',
                    child: Text('S2'),
                  ),
                ],
              ),
            ],
          ),
          theme: theme,
        );

        BoxDecoration decoOf(String key) {
          final c = tester.widget<AnimatedContainer>(
            find.descendant(
              of: find.byKey(ValueKey(key)),
              matching: find.byType(AnimatedContainer),
            ),
          );
          return c.decoration! as BoxDecoration;
        }

        final r = Radius.circular(theme.radii.md);
        expect(decoOf('c1').borderRadius, BorderRadius.horizontal(left: r));
        expect(decoOf('c2').borderRadius, BorderRadius.zero);
        expect(decoOf('c3').borderRadius, BorderRadius.horizontal(right: r));

        // Middle & last items drop left border to avoid double seams
        expect((decoOf('c1').border! as Border).left.width, 1.0);
        expect((decoOf('c2').border! as Border).left, BorderSide.none);
        expect((decoOf('c3').border! as Border).left, BorderSide.none);

        // Spaced group keeps full radius and full border on every item
        expect(decoOf('s1').borderRadius, theme.radii.borderRadiusMd);
        expect(decoOf('s2').borderRadius, theme.radii.borderRadiusMd);
        expect((decoOf('s2').border! as Border).left.width, 1.0);
        expect(tester.getSize(find.byKey(const ValueKey('s1'))).height, 32.0);
      },
    );

    testWidgets(
      'supports vertical orientation, disabled items, and keyboard navigation',
      (tester) async {
        final f1 = FocusNode();
        final f2 = FocusNode();
        final f3 = FocusNode();
        addTearDown(f1.dispose);
        addTearDown(f2.dispose);
        addTearDown(f3.dispose);

        Set<String> values = {'bold'};

        await pumpShadApp(
          tester,
          Center(
            child: ShadToggleGroup<String>(
              type: ShadToggleGroupType.multiple,
              orientation: ShadToggleGroupOrientation.vertical,
              variant: ShadToggleVariant.outline,
              defaultValues: const {'bold'},
              onValuesChanged: (v) => values = v,
              children: [
                ShadToggleGroupItem(
                  value: 'bold',
                  focusNode: f1,
                  child: const Text('Bold'),
                ),
                ShadToggleGroupItem(
                  value: 'italic',
                  disabled: true,
                  focusNode: f2,
                  child: const Text('Italic'),
                ),
                ShadToggleGroupItem(
                  value: 'underline',
                  focusNode: f3,
                  child: const Text('Underline'),
                ),
              ],
            ),
          ),
        );

        // Tapping disabled item does nothing
        await tester.tap(find.text('Italic'));
        await tester.pump();
        expect(values, {'bold'});

        // Vertical arrow navigation skips disabled middle item
        f1.requestFocus();
        await tester.pump();
        expect(f1.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(f3.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(values, {'bold', 'underline'});

        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pump();
        expect(f1.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        expect(f3.hasFocus, isTrue);
      },
    );

    testWidgets('mirrors connected borders, corners, and arrow keys in RTL', (
      tester,
    ) async {
      const theme = ShadThemeData.light();
      final f1 = FocusNode();
      final f2 = FocusNode();
      addTearDown(f1.dispose);
      addTearDown(f2.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: ShadToggleGroup<String>(
            variant: ShadToggleVariant.outline,
            defaultValue: 'list',
            children: [
              ShadToggleGroupItem(
                key: const ValueKey('rtl1'),
                value: 'list',
                focusNode: f1,
                child: const Text('قائمة'),
              ),
              ShadToggleGroupItem(
                key: const ValueKey('rtl2'),
                value: 'grid',
                focusNode: f2,
                child: const Text('شبكة'),
              ),
            ],
          ),
        ),
        theme: theme,
        textDirection: TextDirection.rtl,
      );

      // First item is on the right in RTL
      expect(
        tester.getCenter(find.byKey(const ValueKey('rtl1'))).dx,
        greaterThan(tester.getCenter(find.byKey(const ValueKey('rtl2'))).dx),
      );

      final r = Radius.circular(theme.radii.md);
      final deco1 =
          tester
                  .widget<AnimatedContainer>(
                    find.descendant(
                      of: find.byKey(const ValueKey('rtl1')),
                      matching: find.byType(AnimatedContainer),
                    ),
                  )
                  .decoration!
              as BoxDecoration;
      final deco2 =
          tester
                  .widget<AnimatedContainer>(
                    find.descendant(
                      of: find.byKey(const ValueKey('rtl2')),
                      matching: find.byType(AnimatedContainer),
                    ),
                  )
                  .decoration!
              as BoxDecoration;

      expect(deco1.borderRadius, BorderRadius.horizontal(right: r));
      expect(deco2.borderRadius, BorderRadius.horizontal(left: r));
      expect((deco2.border! as Border).right, BorderSide.none);

      // In RTL, ArrowLeft advances from first item to second item
      f1.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(f2.hasFocus, isTrue);
    });

    testWidgets('group-level disabled blocks all items', (tester) async {
      var changed = false;
      await pumpShadApp(
        tester,
        Center(
          child: ShadToggleGroup<String>(
            disabled: true,
            onChanged: (_) => changed = true,
            children: const [
              ShadToggleGroupItem(value: 'a', child: Text('A')),
              ShadToggleGroupItem(value: 'b', child: Text('B')),
            ],
          ),
        ),
      );

      await tester.tap(find.text('A'));
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(changed, isFalse);
    });

    testWidgets(
      'animates LTR <-> RTL, spacing, and dark <-> light without border errors',
      (tester) async {
        Future<void> pumpConfig({
          required ShadThemeData theme,
          required TextDirection dir,
          double spacing = 0.0,
        }) async {
          await tester.pumpWidget(
            ShadTheme(
              data: theme,
              child: Directionality(
                textDirection: dir,
                child: Center(
                  child: ShadToggleGroup<String>(
                    type: ShadToggleGroupType.single,
                    variant: ShadToggleVariant.outline,
                    defaultValue: 'a',
                    spacing: spacing,
                    children: const [
                      ShadToggleGroupItem(value: 'a', child: Text('A')),
                      ShadToggleGroupItem(value: 'b', child: Text('B')),
                      ShadToggleGroupItem(value: 'c', child: Text('C')),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        Future<void> pumpAnimationFrames() async {
          for (final ms in [16, 32, 48, 80, 120, 200]) {
            await tester.pump(Duration(milliseconds: ms));
            expect(tester.takeException(), isNull);
          }
        }

        // Start in dark mode LTR (where BorderSide.none + white input color collide).
        await pumpConfig(theme: ShadThemeData.dark(), dir: TextDirection.ltr);
        await tester.pump();

        // Flip LTR -> RTL and step through intermediate animation frames.
        await pumpConfig(theme: ShadThemeData.dark(), dir: TextDirection.rtl);
        await pumpAnimationFrames();

        // Flip RTL -> LTR + Dark -> Light simultaneously.
        await pumpConfig(theme: ShadThemeData.light(), dir: TextDirection.ltr);
        await pumpAnimationFrames();

        // Toggle grouped -> separated spacing in Dark RTL.
        await pumpConfig(
          theme: ShadThemeData.dark(),
          dir: TextDirection.rtl,
          spacing: 8.0,
        );
        await pumpAnimationFrames();

        await pumpConfig(
          theme: ShadThemeData.dark(),
          dir: TextDirection.rtl,
          spacing: 0.0,
        );
        await pumpAnimationFrames();
      },
    );
  });
}
