import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/item.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadItem', () {
    testWidgets('renders all 3 variants with expected surface styling', (
      tester,
    ) async {
      const theme = ShadThemeData.light();

      await pumpShadApp(
        tester,
        theme: theme,
        const Center(
          child: SizedBox(
            width: 400,
            child: ShadItemGroup(
              gap: 12,
              children: [
                ShadItem(
                  variant: ShadItemVariant.defaultVariant,
                  children: [
                    ShadItemContent(
                      children: [ShadItemTitle(text: 'Default Item')],
                    ),
                  ],
                ),
                ShadItem(
                  variant: ShadItemVariant.outline,
                  children: [
                    ShadItemContent(
                      children: [ShadItemTitle(text: 'Outline Item')],
                    ),
                  ],
                ),
                ShadItem(
                  variant: ShadItemVariant.muted,
                  children: [
                    ShadItemContent(
                      children: [ShadItemTitle(text: 'Muted Item')],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      final boxes = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .toList();
      expect(boxes.length, 3);

      final defaultDec = boxes[0].decoration as BoxDecoration;
      final outlineDec = boxes[1].decoration as BoxDecoration;
      final mutedDec = boxes[2].decoration as BoxDecoration;

      expect(defaultDec.color, const Color(0x00000000));
      expect((outlineDec.border as Border).top.color, theme.colors.border);
      expect(mutedDec.color, theme.colors.muted.withValues(alpha: 0.5));
    });

    testWidgets('renders all 3 sizes with distinct padding', (tester) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShadItem(
                  size: ShadItemSize.defaultSize,
                  children: [
                    ShadItemContent(children: [ShadItemTitle(text: 'Default')]),
                  ],
                ),
                ShadItem(
                  size: ShadItemSize.sm,
                  children: [
                    ShadItemContent(children: [ShadItemTitle(text: 'Small')]),
                  ],
                ),
                ShadItem(
                  size: ShadItemSize.xs,
                  children: [
                    ShadItemContent(
                      children: [ShadItemTitle(text: 'Extra Small')],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      final boxes = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .toList();
      expect(boxes[0].padding, const EdgeInsets.all(16.0));
      expect(
        boxes[1].padding,
        const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      );
      expect(
        boxes[2].padding,
        const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      );
    });

    testWidgets('renders media variants, header, footer, actions, separator', (
      tester,
    ) async {
      var actionPressed = false;

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 420,
            child: ShadItemGroup(
              children: [
                ShadItem(
                  variant: ShadItemVariant.outline,
                  children: [
                    const ShadItemHeader(child: Text('Header Banner')),
                    const ShadItemMedia(
                      variant: ShadItemMediaVariant.icon,
                      child: ShadIcon(ShadIconData.info),
                    ),
                    const ShadItemContent(
                      children: [
                        ShadItemTitle(text: 'Security Alert'),
                        ShadItemDescription(
                          text: 'New login detected from an unknown device.',
                        ),
                      ],
                    ),
                    ShadItemActions(
                      child: ShadButton(
                        variant: ShadButtonVariant.outline,
                        size: ShadButtonSize.sm,
                        onPressed: () => actionPressed = true,
                        child: const Text('Review'),
                      ),
                    ),
                    const ShadItemFooter(child: Text('Updated 2m ago')),
                  ],
                ),
                const ShadItemSeparator(),
                const ShadItem(
                  size: ShadItemSize.xs,
                  children: [
                    ShadItemMedia(
                      variant: ShadItemMediaVariant.image,
                      child: ColoredBox(color: Color(0xFF123456)),
                    ),
                    ShadItemContent(
                      children: [ShadItemTitle(text: 'Compact Track')],
                    ),
                    ShadItemContent(
                      expand: false,
                      children: [ShadItemDescription(text: '3:45')],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Header Banner'), findsOneWidget);
      expect(find.text('Security Alert'), findsOneWidget);
      expect(
        find.text('New login detected from an unknown device.'),
        findsOneWidget,
      );
      expect(find.text('Updated 2m ago'), findsOneWidget);
      expect(find.text('3:45'), findsOneWidget);
      expect(find.byType(ShadItemSeparator), findsOneWidget);

      // Header sits above title, footer sits below title.
      final headerY = tester.getCenter(find.text('Header Banner')).dy;
      final titleY = tester.getCenter(find.text('Security Alert')).dy;
      final footerY = tester.getCenter(find.text('Updated 2m ago')).dy;
      expect(headerY, lessThan(titleY));
      expect(titleY, lessThan(footerY));

      // Image media in xs item sizes to 32x32.
      final imageSize = tester.getSize(
        find.byWidgetPredicate(
          (w) => w is ShadItemMedia && w.variant == ShadItemMediaVariant.image,
        ),
      );
      expect(imageSize, const Size(32.0, 32.0));

      await tester.tap(find.text('Review'));
      await tester.pump();
      expect(actionPressed, isTrue);
    });

    testWidgets(
      'supports interactive onTap, keyboard activation, and disabled',
      (tester) async {
        var tapCount = 0;
        var disabledTapCount = 0;
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShadItem(
                    variant: ShadItemVariant.outline,
                    focusNode: focusNode,
                    onTap: () => tapCount++,
                    children: const [
                      ShadItemContent(
                        children: [ShadItemTitle(text: 'Clickable Item')],
                      ),
                    ],
                  ),
                  ShadItem(
                    variant: ShadItemVariant.outline,
                    disabled: true,
                    onTap: () => disabledTapCount++,
                    children: const [
                      ShadItemContent(
                        children: [ShadItemTitle(text: 'Disabled Item')],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Clickable Item'));
        await tester.pump();
        expect(tapCount, 1);

        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(tapCount, 2);

        await tester.tap(find.text('Disabled Item'));
        await tester.pump();
        expect(disabledTapCount, 0);
      },
    );

    testWidgets('reverses media and actions layout order in RTL', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        textDirection: TextDirection.rtl,
        const Center(
          child: SizedBox(
            width: 400,
            child: ShadItem(
              variant: ShadItemVariant.outline,
              children: [
                ShadItemMedia(
                  variant: ShadItemMediaVariant.icon,
                  child: ShadIcon(ShadIconData.check),
                ),
                ShadItemContent(children: [ShadItemTitle(text: 'عنصر أساسي')]),
                ShadItemActions(child: Text('إجراء')),
              ],
            ),
          ),
        ),
      );

      final mediaX = tester.getCenter(find.byType(ShadItemMedia)).dx;
      final actionsX = tester.getCenter(find.byType(ShadItemActions)).dx;
      expect(mediaX, greaterThan(actionsX));
    });
  });
}
