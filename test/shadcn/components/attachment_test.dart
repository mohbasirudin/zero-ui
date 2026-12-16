import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/attachment.dart';
import 'package:zero_ui/shadcn/components/spinner.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';
import 'package:zero_ui/shadcn/utils/shad_scroll_fade.dart';
import 'package:zero_ui/shadcn/utils/shad_shimmer.dart';

import '../test_helpers.dart';

void main() {
  group('ShadAttachment', () {
    testWidgets(
      'renders all 5 states with shimmer, progress, and error styling',
      (tester) async {
        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          theme: theme,
          const SingleChildScrollView(
            child: SizedBox(
              width: 360,
              child: Column(
                spacing: 8,
                children: [
                  ShadAttachment(
                    state: ShadAttachmentState.idle,
                    children: [
                      ShadAttachmentMedia(child: ShadIcon(ShadIconData.clock)),
                      ShadAttachmentContent(
                        children: [
                          ShadAttachmentTitle(text: 'idle-file.pdf'),
                          ShadAttachmentDescription(text: 'Ready to upload'),
                        ],
                      ),
                    ],
                  ),
                  ShadAttachment(
                    state: ShadAttachmentState.uploading,
                    progress: 0.64,
                    children: [
                      ShadAttachmentMedia(child: ShadSpinner(animate: false)),
                      ShadAttachmentContent(
                        children: [
                          ShadAttachmentTitle(text: 'uploading.zip'),
                          ShadAttachmentDescription(text: 'Uploading · 64%'),
                        ],
                      ),
                    ],
                  ),
                  ShadAttachment(
                    state: ShadAttachmentState.processing,
                    children: [
                      ShadAttachmentMedia(child: ShadIcon(ShadIconData.file)),
                      ShadAttachmentContent(
                        children: [
                          ShadAttachmentTitle(text: 'processing.pdf'),
                          ShadAttachmentDescription(
                            text: 'Processing document',
                          ),
                        ],
                      ),
                    ],
                  ),
                  ShadAttachment(
                    state: ShadAttachmentState.error,
                    children: [
                      ShadAttachmentMedia(
                        child: ShadIcon(ShadIconData.alertTriangle),
                      ),
                      ShadAttachmentContent(
                        children: [
                          ShadAttachmentTitle(text: 'failed.xlsx'),
                          ShadAttachmentDescription(
                            text: 'Upload failed. Try again.',
                          ),
                        ],
                      ),
                    ],
                  ),
                  ShadAttachment(
                    state: ShadAttachmentState.done,
                    children: [
                      ShadAttachmentMedia(child: ShadIcon(ShadIconData.check)),
                      ShadAttachmentContent(
                        children: [
                          ShadAttachmentTitle(text: 'done-report.pdf'),
                          ShadAttachmentDescription(text: 'Uploaded · 1.8 MB'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        // Shimmer appears ONLY on uploading & processing titles (2 total)
        expect(find.byType(ShadShimmer), findsNWidgets(2));
        expect(
          find.ancestor(
            of: find.text('uploading.zip'),
            matching: find.byType(ShadShimmer),
          ),
          findsOneWidget,
        );
        expect(
          find.ancestor(
            of: find.text('processing.pdf'),
            matching: find.byType(ShadShimmer),
          ),
          findsOneWidget,
        );
        expect(
          find.ancestor(
            of: find.text('done-report.pdf'),
            matching: find.byType(ShadShimmer),
          ),
          findsNothing,
        );

        // Progress bar renders with widthFactor 0.64
        final progressBar = tester.widget<AnimatedFractionallySizedBox>(
          find.byType(AnimatedFractionallySizedBox),
        );
        expect(progressBar.widthFactor, closeTo(0.64, 0.001));

        // Error state conveys failure message text and destructive border color
        expect(find.text('Upload failed. Try again.'), findsOneWidget);
        final errorAttachment = find.byWidgetPredicate(
          (w) => w is ShadAttachment && w.state == ShadAttachmentState.error,
        );
        final errorContainer = tester.widget<AnimatedContainer>(
          find.descendant(
            of: errorAttachment,
            matching: find.byType(AnimatedContainer),
          ),
        );
        final errorDec = errorContainer.decoration as BoxDecoration;
        expect(
          (errorDec.border as Border).top.color,
          theme.colors.destructive.withValues(alpha: 0.45),
        );
      },
    );

    testWidgets('renders all variants, sizes, and vertical image orientation', (
      tester,
    ) async {
      const theme = ShadThemeData.light();

      await pumpShadApp(
        tester,
        theme: theme,
        const SingleChildScrollView(
          child: SizedBox(
            width: 360,
            child: Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShadAttachment(
                  size: ShadAttachmentSize.defaultSize,
                  variant: ShadAttachmentVariant.defaultVariant,
                  children: [
                    ShadAttachmentMedia(child: ShadIcon(ShadIconData.file)),
                    ShadAttachmentContent(
                      children: [
                        ShadAttachmentTitle(text: 'Default size'),
                        ShadAttachmentDescription(text: 'PDF · 2.4 MB'),
                      ],
                    ),
                  ],
                ),
                ShadAttachment(
                  size: ShadAttachmentSize.sm,
                  variant: ShadAttachmentVariant.outline,
                  children: [
                    ShadAttachmentMedia(child: ShadIcon(ShadIconData.file)),
                    ShadAttachmentContent(
                      children: [ShadAttachmentTitle(text: 'Small size')],
                    ),
                  ],
                ),
                ShadAttachment(
                  size: ShadAttachmentSize.xs,
                  variant: ShadAttachmentVariant.muted,
                  children: [
                    ShadAttachmentMedia(child: ShadIcon(ShadIconData.file)),
                    ShadAttachmentContent(
                      children: [ShadAttachmentTitle(text: 'XS size')],
                    ),
                  ],
                ),
                ShadAttachment(
                  variant: ShadAttachmentVariant.ghost,
                  orientation: ShadAttachmentOrientation.vertical,
                  children: [
                    ShadAttachmentMedia(
                      variant: ShadAttachmentMediaVariant.image,
                      child: ColoredBox(color: Color(0xFF3366FF)),
                    ),
                    ShadAttachmentContent(
                      children: [
                        ShadAttachmentTitle(text: 'workspace.png'),
                        ShadAttachmentDescription(text: 'PNG · 820 KB'),
                      ],
                    ),
                    ShadAttachmentActions(
                      child: ShadAttachmentAction(
                        semanticLabel: 'Remove workspace.png',
                        child: ShadIcon(ShadIconData.x),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      final mediaBoxes = find.byType(ShadAttachmentMedia);
      expect(mediaBoxes, findsNWidgets(4));

      // Horizontal icon media shrinks from 36 -> 28 -> 20 across sizes
      expect(tester.getSize(mediaBoxes.at(0)), const Size(36.0, 36.0));
      expect(tester.getSize(mediaBoxes.at(1)), const Size(28.0, 28.0));
      expect(tester.getSize(mediaBoxes.at(2)), const Size(20.0, 20.0));

      // Vertical image media stacks above title
      final imageRect = tester.getRect(mediaBoxes.at(3));
      final titleRect = tester.getRect(find.text('workspace.png'));
      expect(imageRect.bottom, lessThanOrEqualTo(titleRect.top));
    });

    testWidgets(
      'trigger activates card while actions stay independently clickable and removable',
      (tester) async {
        var triggerCount = 0;
        var retryCount = 0;
        final files = <String>['alpha.pdf', 'beta.tsx'];

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    for (final file in files)
                      ShadAttachment(
                        key: ValueKey(file),
                        children: [
                          const ShadAttachmentMedia(
                            child: ShadIcon(ShadIconData.file),
                          ),
                          ShadAttachmentContent(
                            children: [
                              ShadAttachmentTitle(text: file),
                              const ShadAttachmentDescription(
                                text: 'Open preview',
                              ),
                            ],
                          ),
                          ShadAttachmentActions(
                            children: [
                              ShadAttachmentAction(
                                semanticLabel: 'Copy $file',
                                onPressed: () => retryCount++,
                                child: const ShadIcon(ShadIconData.copy),
                              ),
                              ShadAttachmentAction(
                                semanticLabel: 'Remove $file',
                                onPressed: () =>
                                    setState(() => files.remove(file)),
                                child: const ShadIcon(ShadIconData.x),
                              ),
                            ],
                          ),
                          ShadAttachmentTrigger(
                            semanticLabel: 'Preview $file',
                            onTap: () => triggerCount++,
                          ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
        );

        // Tapping at the title's coordinates activates trigger, NOT actions
        await tester.tapAt(tester.getCenter(find.text('alpha.pdf')));
        await tester.pump();
        expect(triggerCount, 1);
        expect(retryCount, 0);
        expect(files, ['alpha.pdf', 'beta.tsx']);

        // Tapping trigger by semantic label also activates trigger cleanly
        await tester.tap(find.bySemanticsLabel('Preview alpha.pdf'));
        await tester.pump();
        expect(triggerCount, 2);
        expect(retryCount, 0);

        // Tapping copy action activates ONLY copy action, NOT trigger
        await tester.tap(find.bySemanticsLabel('Copy alpha.pdf'));
        await tester.pump();
        expect(triggerCount, 2);
        expect(retryCount, 1);

        // Tapping remove action removes alpha.pdf without firing trigger
        await tester.tap(find.bySemanticsLabel('Remove alpha.pdf'));
        await tester.pump();
        expect(triggerCount, 2);
        expect(files, ['beta.tsx']);
        expect(find.text('alpha.pdf'), findsNothing);
      },
    );

    testWidgets(
      'ShadAttachmentGroup scrolls with edge fade and keyboard support',
      (tester) async {
        final controller = ScrollController();
        final focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 300,
              child: ShadAttachmentGroup(
                controller: controller,
                focusable: true,
                focusNode: focusNode,
                snapExtent: 180,
                semanticLabel: 'Uploaded attachments',
                children: [
                  for (var i = 0; i < 4; i++)
                    ShadAttachment(
                      width: 180,
                      children: [
                        const ShadAttachmentMedia(
                          child: ShadIcon(ShadIconData.file),
                        ),
                        ShadAttachmentContent(
                          children: [ShadAttachmentTitle(text: 'file-$i.pdf')],
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );

        expect(find.byType(ShadScrollFade), findsOneWidget);
        expect(controller.offset, 0.0);

        // Keyboard arrowRight scrolls horizontally when focused
        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(controller.offset, greaterThan(0.0));
      },
    );

    testWidgets('mirrors layout cleanly in RTL direction', (tester) async {
      await pumpShadApp(
        tester,
        textDirection: TextDirection.rtl,
        Center(
          child: SizedBox(
            width: 320,
            child: ShadAttachment(
              children: [
                const ShadAttachmentMedia(child: ShadIcon(ShadIconData.file)),
                const ShadAttachmentContent(
                  children: [
                    ShadAttachmentTitle(text: 'مستند.pdf'),
                    ShadAttachmentDescription(text: '٢.٤ ميجابايت'),
                  ],
                ),
                ShadAttachmentActions(
                  child: ShadAttachmentAction(
                    semanticLabel: 'حذف',
                    onPressed: () {},
                    child: const ShadIcon(ShadIconData.x),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final mediaRect = tester.getRect(find.byType(ShadAttachmentMedia));
      final contentRect = tester.getRect(find.byType(ShadAttachmentContent));
      final actionsRect = tester.getRect(find.byType(ShadAttachmentActions));

      // In RTL: media on right, content in middle, actions on left
      expect(mediaRect.left, greaterThan(contentRect.left));
      expect(contentRect.left, greaterThan(actionsRect.left));
    });
  });
}
