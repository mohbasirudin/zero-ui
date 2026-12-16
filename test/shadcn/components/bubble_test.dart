import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/bubble.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/collapsible.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadBubble', () {
    testWidgets('renders all 7 variants with expected visual treatments', (
      tester,
    ) async {
      const theme = ShadThemeData.light();

      await pumpShadApp(
        tester,
        theme: theme,
        const SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: 400,
              child: Column(
                spacing: 12,
                children: [
                  ShadBubble(
                    variant: ShadBubbleVariant.defaultVariant,
                    child: ShadBubbleContent(text: 'Default primary'),
                  ),
                  ShadBubble(
                    variant: ShadBubbleVariant.secondary,
                    child: ShadBubbleContent(text: 'Secondary'),
                  ),
                  ShadBubble(
                    variant: ShadBubbleVariant.muted,
                    child: ShadBubbleContent(text: 'Muted'),
                  ),
                  ShadBubble(
                    variant: ShadBubbleVariant.tinted,
                    child: ShadBubbleContent(text: 'Tinted'),
                  ),
                  ShadBubble(
                    variant: ShadBubbleVariant.outline,
                    child: ShadBubbleContent(text: 'Outline'),
                  ),
                  ShadBubble(
                    variant: ShadBubbleVariant.ghost,
                    child: ShadBubbleContent(text: 'Ghost full width'),
                  ),
                  ShadBubble(
                    variant: ShadBubbleVariant.destructive,
                    child: ShadBubbleContent(text: 'Destructive error'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final contents = find.byType(ShadBubbleContent);
      expect(contents, findsNWidgets(7));

      BoxDecoration decAt(int index) {
        final box = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: contents.at(index),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        return box.decoration as BoxDecoration;
      }

      expect(decAt(0).color, theme.colors.primary);
      expect(decAt(1).color, theme.colors.secondary);
      expect(decAt(2).color, theme.colors.muted);
      expect(decAt(3).color, theme.colors.primary.withValues(alpha: 0.1));
      expect((decAt(4).border as Border).top.color, theme.colors.border);
      expect(decAt(5).color, const Color(0x00000000));
      expect(decAt(5).borderRadius, BorderRadius.zero);
      expect(decAt(6).color, theme.colors.destructive.withValues(alpha: 0.1));

      // Ghost spans full 400px container width
      expect(tester.getSize(contents.at(5)).width, 400.0);
    });

    testWidgets('respects start/end alignment and 80% / explicit maxWidth', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                ShadBubble(
                  align: ShadBubbleAlign.start,
                  child: ShadBubbleContent(
                    text: 'A very long message that should wrap cleanly at eighty percent of the 400px parent container width.',
                  ),
                ),
                ShadBubble(
                  align: ShadBubbleAlign.end,
                  maxWidth: 200,
                  child: ShadBubbleContent(
                    text: 'Explicit maxWidth 200px message aligned to the end edge of the conversation.',
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final startRect = tester.getRect(find.byType(ShadBubbleContent).at(0));
      final endRect = tester.getRect(find.byType(ShadBubbleContent).at(1));

      expect(startRect.width, lessThanOrEqualTo(320.0 + 0.1));
      expect(endRect.width, lessThanOrEqualTo(200.0 + 0.1));
      expect(endRect.right, greaterThan(startRect.left + 200.0));
    });

    testWidgets(
      'ShadBubbleGroup tightens inner corner radii for consecutive bubbles',
      (tester) async {
        await pumpShadApp(
          tester,
          const Center(
            child: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  ShadBubbleGroup(
                    children: [
                      ShadBubble(
                        align: ShadBubbleAlign.start,
                        variant: ShadBubbleVariant.muted,
                        child: ShadBubbleContent(text: 'Start 1'),
                      ),
                      ShadBubble(
                        align: ShadBubbleAlign.start,
                        variant: ShadBubbleVariant.muted,
                        child: ShadBubbleContent(text: 'Start 2'),
                      ),
                      ShadBubble(
                        align: ShadBubbleAlign.start,
                        variant: ShadBubbleVariant.muted,
                        child: ShadBubbleContent(text: 'Start 3'),
                      ),
                    ],
                  ),
                  ShadBubbleGroup(
                    children: [
                      ShadBubble(
                        align: ShadBubbleAlign.end,
                        child: ShadBubbleContent(text: 'End 1'),
                      ),
                      ShadBubble(
                        align: ShadBubbleAlign.end,
                        child: ShadBubbleContent(text: 'End 2'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        BorderRadiusDirectional radiusOf(String label) {
          final content = find.ancestor(
            of: find.text(label),
            matching: find.byType(ShadBubbleContent),
          );
          final dec =
              tester
                      .widget<DecoratedBox>(
                        find.descendant(
                          of: content,
                          matching: find.byType(DecoratedBox),
                        ),
                      )
                      .decoration
                  as BoxDecoration;
          return dec.borderRadius as BorderRadiusDirectional;
        }

        // Start-aligned group: tightens start-side inner corners to 6px
        final s1 = radiusOf('Start 1');
        final s2 = radiusOf('Start 2');
        final s3 = radiusOf('Start 3');
        expect(s1.topStart.x, 18.0);
        expect(s1.bottomStart.x, 6.0);
        expect(s2.topStart.x, 6.0);
        expect(s2.bottomStart.x, 6.0);
        expect(s3.topStart.x, 6.0);
        expect(s3.bottomStart.x, 18.0);

        // End-aligned group: tightens end-side inner corners to 6px
        final e1 = radiusOf('End 1');
        final e2 = radiusOf('End 2');
        expect(e1.topEnd.x, 18.0);
        expect(e1.bottomEnd.x, 6.0);
        expect(e2.topEnd.x, 6.0);
        expect(e2.bottomEnd.x, 18.0);
      },
    );

    testWidgets(
      'supports top/bottom reactions, image semantics, and clickable reaction buttons',
      (tester) async {
        var confirmPressed = false;
        final semanticsHandle = tester.ensureSemantics();

        try {
          await pumpShadApp(
            tester,
            Center(
              child: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    const ShadBubble(
                      align: ShadBubbleAlign.end,
                      children: [
                        ShadBubbleContent(
                          text: 'Tests passed on the first try!',
                        ),
                        ShadBubbleReactions(
                          side: ShadBubbleReactionsSide.top,
                          align: ShadBubbleReactionsAlign.start,
                          isImageSemantics: true,
                          semanticLabel:
                              'Reactions: party popper, clapping hands',
                          children: [Text('🎉'), Text('👏')],
                        ),
                      ],
                    ),
                    ShadBubble(
                      variant: ShadBubbleVariant.destructive,
                      children: [
                        const ShadBubbleContent(
                          text: 'Are you sure I can run this command?',
                        ),
                        ShadBubbleReactions(
                          side: ShadBubbleReactionsSide.bottom,
                          align: ShadBubbleReactionsAlign.end,
                          child: ShadButton(
                            variant: ShadButtonVariant.ghost,
                            size: ShadButtonSize.xs,
                            onPressed: () => confirmPressed = true,
                            child: const Text('Yes, run it'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );

          // Top reaction sits above content bottom; bottom reaction sits below content top
          final topReactionRect = tester.getRect(
            find.byType(ShadBubbleReactions).at(0),
          );
          final topContentRect = tester.getRect(
            find.byType(ShadBubbleContent).at(0),
          );
          expect(topReactionRect.top, lessThan(topContentRect.top));

          final bottomReactionRect = tester.getRect(
            find.byType(ShadBubbleReactions).at(1),
          );
          final bottomContentRect = tester.getRect(
            find.byType(ShadBubbleContent).at(1),
          );
          expect(
            bottomReactionRect.bottom,
            greaterThan(bottomContentRect.bottom),
          );

          // Image semantics hides raw emoji behind single label
          expect(
            find.bySemanticsLabel('Reactions: party popper, clapping hands'),
            findsOneWidget,
          );

          // Interactive button inside bottom reaction pill is hit-testable
          await tester.tap(find.text('Yes, run it'));
          await tester.pump();
          expect(confirmPressed, isTrue);
        } finally {
          semanticsHandle.dispose();
        }
      },
    );

    testWidgets(
      'supports interactive content buttons and ShadCollapsible show more/less',
      (tester) async {
        var replyCount = 0;
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  ShadBubble(
                    variant: ShadBubbleVariant.tinted,
                    align: ShadBubbleAlign.end,
                    child: ShadBubbleContent(
                      focusNode: focusNode,
                      onTap: () => replyCount++,
                      text: 'I forgot my password',
                    ),
                  ),
                  ShadBubble(
                    variant: ShadBubbleVariant.muted,
                    child: ShadBubbleContent(
                      child: ShadCollapsible(
                        defaultOpen: false,
                        children: [
                          const Text('Preview paragraph...'),
                          const ShadCollapsibleContent(
                            child: Text('Full expanded technical details'),
                          ),
                          ShadCollapsibleTrigger(
                            builder: (context, isOpen, toggle) {
                              return ShadButton(
                                variant: ShadButtonVariant.link,
                                size: ShadButtonSize.xs,
                                onPressed: toggle,
                                child: Text(isOpen ? 'Show less' : 'Show more'),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        // Tap + keyboard Enter activate interactive bubble
        await tester.tap(find.text('I forgot my password'));
        await tester.pump();
        expect(replyCount, 1);

        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(replyCount, 2);

        // Collapsible expands & collapses cleanly inside BubbleContent
        expect(find.text('Full expanded technical details'), findsNothing);
        await tester.tap(find.text('Show more'));
        await tester.pumpAndSettle();
        expect(find.text('Full expanded technical details'), findsOneWidget);
        expect(find.text('Show less'), findsOneWidget);

        await tester.tap(find.text('Show less'));
        await tester.pumpAndSettle();
        expect(find.text('Full expanded technical details'), findsNothing);
      },
    );

    testWidgets('mirrors start/end alignment and reaction anchors in RTL', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        textDirection: TextDirection.rtl,
        const Center(
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                ShadBubble(
                  align: ShadBubbleAlign.start,
                  variant: ShadBubbleVariant.muted,
                  child: ShadBubbleContent(text: 'مرحبا'),
                ),
                ShadBubble(
                  align: ShadBubbleAlign.end,
                  children: [
                    ShadBubbleContent(text: 'أهلا بك في المحادثة'),
                    ShadBubbleReactions(
                      align: ShadBubbleReactionsAlign.end,
                      children: [Text('👍')],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      final startRect = tester.getRect(find.byType(ShadBubbleContent).at(0));
      final endRect = tester.getRect(find.byType(ShadBubbleContent).at(1));
      final reactionRect = tester.getRect(find.byType(ShadBubbleReactions));

      // In RTL: start aligns to physical right, end aligns to physical left
      expect(startRect.right, greaterThan(endRect.right));
      expect(endRect.left, lessThan(startRect.left));
      // Reactions with align=end anchor toward physical left edge in RTL
      expect(reactionRect.left, lessThan(endRect.center.dx));
    });
  });
}
