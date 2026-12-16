import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/code_block.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';
import 'package:zero_ui/shadcn/utils/shad_scroll_fade.dart';

import '../test_helpers.dart';

void main() {
  group('ShadCodeBlock', () {
    testWidgets('renders header, title, actions, content, and footer', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 420,
            child: ShadCodeBlock(
              children: [
                ShadCodeBlockHeader(
                  children: [
                    ShadCodeBlockTitle(
                      leading: ShadIcon(ShadIconData.terminal),
                      text: 'Terminal',
                    ),
                    ShadCodeBlockActions(
                      children: [ShadCodeBlockCopyButton(value: 'echo hi')],
                    ),
                  ],
                ),
                ShadCodeBlockContent(code: 'echo hi\nhi'),
                ShadCodeBlockFooter(child: Text('Show more')),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Terminal'), findsOneWidget);
      expect(find.text('echo hi\nhi'), findsOneWidget);
      expect(find.text('Show more'), findsOneWidget);
      expect(find.byType(ShadCodeBlockHeader), findsOneWidget);
      expect(find.byType(ShadCodeBlockActions), findsOneWidget);
      expect(find.byType(ShadCodeBlockCopyButton), findsOneWidget);
      expect(find.byType(ShadCodeBlockFooter), findsOneWidget);
    });

    testWidgets('supports sm size and destructive variant', (tester) async {
      await pumpShadApp(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShadCodeBlock(
              size: ShadCodeBlockSize.sm,
              variant: ShadCodeBlockVariant.destructive,
              header: ShadCodeBlockHeader(
                title: ShadCodeBlockTitle(text: 'Error'),
              ),
              content: ShadCodeBlockContent(
                code: 'TypeError: null check operator used on a null value',
                wrap: true,
              ),
            ),
          ],
        ),
      );

      expect(find.text('Error'), findsOneWidget);
      expect(
        find.text('TypeError: null check operator used on a null value'),
        findsOneWidget,
      );
      final textWidget = tester.widget<Text>(
        find.text('TypeError: null check operator used on a null value'),
      );
      expect(textWidget.style?.fontSize, 12.0);
      expect(
        textWidget.style?.color,
        const ShadThemeData.light().colors.destructive,
      );
    });

    testWidgets('copy button writes to clipboard and shows check feedback', (
      tester,
    ) async {
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText =
                (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      var onCopiedCount = 0;
      await pumpShadApp(
        tester,
        Center(
          child: ShadCodeBlock(
            children: [
              ShadCodeBlockHeader(
                title: const ShadCodeBlockTitle(text: 'snippet.dart'),
                actions: ShadCodeBlockActions(
                  children: [
                    ShadCodeBlockCopyButton(
                      value: 'final x = 42;',
                      copiedDuration: const Duration(milliseconds: 500),
                      onCopied: () => onCopiedCount++,
                    ),
                  ],
                ),
              ),
              const ShadCodeBlockContent(code: 'final x = 42;'),
            ],
          ),
        ),
      );

      expect(
        tester.widget<ShadIcon>(find.byType(ShadIcon)).icon,
        ShadIconData.copy,
      );

      await tester.tap(find.byType(ShadCodeBlockCopyButton));
      await tester.pump();

      expect(copiedText, 'final x = 42;');
      expect(onCopiedCount, 1);
      expect(
        tester.widget<ShadIcon>(find.byType(ShadIcon)).icon,
        ShadIconData.check,
      );

      await tester.pump(const Duration(milliseconds: 600));
      expect(
        tester.widget<ShadIcon>(find.byType(ShadIcon)).icon,
        ShadIconData.copy,
      );
    });

    testWidgets(
      'floating actions stay hidden until hover or focus when no header',
      (tester) async {
        final copyFocusNode = FocusNode();
        addTearDown(copyFocusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 360,
              child: ShadCodeBlock(
                children: [
                  ShadCodeBlockActions(
                    children: [
                      ShadCodeBlockCopyButton(
                        value: 'npm test',
                        focusNode: copyFocusNode,
                      ),
                    ],
                  ),
                  const ShadCodeBlockContent(code: 'npm test'),
                ],
              ),
            ),
          ),
        );

        // Initially hidden
        expect(
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
          0.0,
        );

        // Hover reveals floating actions
        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await gesture.moveTo(tester.getCenter(find.byType(ShadCodeBlock)));
        await tester.pumpAndSettle();

        expect(
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
          1.0,
        );

        // Move pointer away -> hidden again
        await gesture.moveTo(const Offset(1, 1));
        await tester.pumpAndSettle();
        expect(
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
          0.0,
        );

        // Focus inside reveals floating actions for keyboard users
        copyFocusNode.requestFocus();
        await tester.pumpAndSettle();
        expect(
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
          1.0,
        );
      },
    );

    testWidgets('lineNumbers, startLine, highlighted, and diff line variants', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 440,
            child: ShadCodeBlock(
              content: ShadCodeBlockContent(
                lineNumbers: true,
                startLine: 995,
                lines: [
                  ShadCodeBlockLine(text: 'const a = 1;'),
                  ShadCodeBlockLine(
                    variant: ShadCodeBlockLineVariant.removed,
                    text: 'const b = 2;',
                  ),
                  ShadCodeBlockLine(
                    variant: ShadCodeBlockLineVariant.added,
                    text: 'const b = 3;',
                  ),
                  ShadCodeBlockLine(
                    variant: ShadCodeBlockLineVariant.highlighted,
                    text: 'return a + b;',
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('995'), findsOneWidget);
      expect(find.text('996'), findsOneWidget);
      expect(find.text('997'), findsOneWidget);
      expect(find.text('998'), findsOneWidget);
      expect(find.text('+'), findsOneWidget);
      expect(find.text('\u2212'), findsOneWidget);
      expect(find.text('return a + b;'), findsOneWidget);
    });

    testWidgets('supports wrap, maxHeight scrolling, and ShadScrollFade', (
      tester,
    ) async {
      final verticalController = ScrollController();
      addTearDown(verticalController.dispose);
      final logs = List.generate(
        30,
        (i) => 'Log line ${i + 1}: GET /api 200',
      ).join('\n');

      await pumpShadApp(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            child: ShadCodeBlock(
              content: ShadCodeBlockContent(
                code: logs,
                wrap: true,
                maxHeight: 120,
                scrollFade: true,
                verticalController: verticalController,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ShadScrollFade), findsOneWidget);
      expect(verticalController.position.maxScrollExtent, greaterThan(0));
      verticalController.jumpTo(80);
      await tester.pump();
      expect(verticalController.offset, 80.0);
    });

    testWidgets('code content is always LTR even inside RTL directionality', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 380,
            child: ShadCodeBlock(
              children: [
                ShadCodeBlockHeader(
                  title: ShadCodeBlockTitle(text: 'الطرفية'),
                  actions: ShadCodeBlockActions(
                    children: [
                      ShadButton(
                        size: ShadButtonSize.iconXs,
                        variant: ShadButtonVariant.ghost,
                        child: ShadIcon(ShadIconData.wrapText),
                      ),
                    ],
                  ),
                ),
                ShadCodeBlockContent(code: 'pnpm dev', lineNumbers: true),
              ],
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      // Header follows RTL (title is on the right of actions)
      final titleRect = tester.getRect(find.text('الطرفية'));
      final actionRect = tester.getRect(find.byType(ShadButton));
      expect(titleRect.left, greaterThan(actionRect.left));

      // Content is forced LTR (line number '1' is to the left of 'pnpm dev')
      final lineNumRect = tester.getRect(find.text('1'));
      final codeRect = tester.getRect(find.text('pnpm dev'));
      expect(lineNumRect.left, lessThan(codeRect.left));
    });

    test(
      'shadHighlightCode highlights Dart/TS, JSON, ANSI, and unknown text',
      () {
        const theme = ShadThemeData.light();

        final dartSpans = shadHighlightCode(
          'final count = 42;\n// comment\n',
          language: 'dart',
          theme: theme,
        );
        expect(dartSpans.length, 2); // trailing newline ignored
        expect((dartSpans[0] as TextSpan).toPlainText(), 'final count = 42;');
        expect((dartSpans[0] as TextSpan).children, isNotEmpty);

        final jsonSpans = shadHighlightCode(
          '{"ok": true, "n": 3}',
          language: 'json',
          theme: theme,
        );
        expect(jsonSpans.length, 1);
        expect((jsonSpans[0] as TextSpan).children!.length, greaterThan(3));

        final ansiSpans = shadHighlightCode(
          '\x1b[32mPASS\x1b[39m ok\n\x1b[31mFAIL\x1b[39m',
          language: 'ansi',
          theme: theme,
        );
        expect(ansiSpans.length, 2);
        expect((ansiSpans[0] as TextSpan).toPlainText(), 'PASS ok');
        expect((ansiSpans[1] as TextSpan).toPlainText(), 'FAIL');
        final firstToken =
            (ansiSpans[0] as TextSpan).children!.first as TextSpan;
        expect(firstToken.style?.color, theme.colors.success);

        final plainSpans = shadHighlightCode(
          'plain line',
          language: 'unknown-lang',
          theme: theme,
        );
        expect(plainSpans.length, 1);
        expect((plainSpans[0] as TextSpan).text, 'plain line');
      },
    );
  });
}
