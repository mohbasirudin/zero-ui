import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/code_block.dart';
import 'package:zero_ui/shadcn/components/trace.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';
import 'package:zero_ui/shadcn/utils/shad_shimmer.dart';

import '../test_helpers.dart';

void main() {
  group('ShadTrace', () {
    testWidgets(
      'renders all trace statuses with shimmer, error, and pending styling',
      (tester) async {
        await pumpShadApp(
          tester,
          const SizedBox(
            width: 380,
            child: ShadTrace(
              children: [
                ShadTraceLine(
                  status: ShadTraceStatus.none,
                  children: [
                    ShadTraceIcon(child: ShadIcon(ShadIconData.checkCircle)),
                    ShadTraceTitle(text: 'Ran pnpm install'),
                    ShadTraceDescription(text: '4s'),
                  ],
                ),
                ShadTraceLine(
                  status: ShadTraceStatus.running,
                  children: [
                    ShadTraceIcon(child: ShadIcon(ShadIconData.loader)),
                    ShadTraceTitle(text: 'Running pnpm build'),
                  ],
                ),
                ShadTraceLine(
                  status: ShadTraceStatus.error,
                  children: [
                    ShadTraceIcon(child: ShadIcon(ShadIconData.alertCircle)),
                    ShadTraceTitle(text: 'Failed to run pnpm lint'),
                  ],
                ),
                ShadTraceLine(
                  status: ShadTraceStatus.pending,
                  children: [
                    ShadTraceIcon(child: ShadIcon(ShadIconData.circle)),
                    ShadTraceTitle(text: 'Run pnpm test'),
                  ],
                ),
              ],
            ),
          ),
        );

        expect(find.text('Ran pnpm install'), findsOneWidget);
        expect(find.text('4s'), findsOneWidget);
        expect(find.text('Running pnpm build'), findsOneWidget);
        expect(find.text('Failed to run pnpm lint'), findsOneWidget);
        expect(find.text('Run pnpm test'), findsOneWidget);

        // Running line wraps title in ShadShimmer
        expect(
          find.ancestor(
            of: find.text('Running pnpm build'),
            matching: find.byType(ShadShimmer),
          ),
          findsOneWidget,
        );
        // Non-running line does not shimmer
        expect(
          find.ancestor(
            of: find.text('Ran pnpm install'),
            matching: find.byType(ShadShimmer),
          ),
          findsNothing,
        );

        // Error line uses destructive color
        final errorText = tester.widget<Text>(
          find.text('Failed to run pnpm lint'),
        );
        expect(
          errorText.style?.color,
          const ShadThemeData.light().colors.destructive,
        );

        // Pending line uses reduced opacity
        final pendingOpacity = tester.widget<Opacity>(
          find.ancestor(
            of: find.text('Run pnpm test'),
            matching: find.byType(Opacity),
          ),
        );
        expect(pendingOpacity.opacity, lessThan(1.0));
      },
    );

    testWidgets('uncontrolled ShadTraceCollapsible toggles content on tap', (
      tester,
    ) async {
      var lastOpen = false;
      await pumpShadApp(
        tester,
        SizedBox(
          width: 380,
          child: ShadTrace(
            children: [
              ShadTraceCollapsible(
                onOpenChange: (open) => lastOpen = open,
                children: const [
                  ShadTraceCollapsibleTrigger(
                    child: ShadTraceLine(
                      icon: ShadTraceIcon(
                        child: ShadIcon(ShadIconData.terminal),
                      ),
                      title: ShadTraceTitle(text: 'Ran node --version'),
                    ),
                  ),
                  ShadTraceCollapsibleContent(child: Text('v24.18.0')),
                ],
              ),
            ],
          ),
        ),
      );

      expect(find.text('v24.18.0'), findsNothing);

      await tester.tap(find.byType(ShadTraceCollapsibleTrigger));
      await tester.pumpAndSettle();

      expect(lastOpen, isTrue);
      expect(find.text('v24.18.0'), findsOneWidget);

      await tester.tap(find.byType(ShadTraceCollapsibleTrigger));
      await tester.pumpAndSettle();

      expect(lastOpen, isFalse);
      expect(find.text('v24.18.0'), findsNothing);
    });

    testWidgets(
      'controlled ShadTraceCollapsible respects open prop and defaultOpen',
      (tester) async {
        var open = false;
        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: 380,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ShadTraceCollapsible(
                      defaultOpen: true,
                      trigger: ShadTraceCollapsibleTrigger(
                        child: ShadTraceLine(
                          title: ShadTraceTitle(text: 'Default Open Row'),
                        ),
                      ),
                      content: ShadTraceCollapsibleContent(
                        child: Text('Initially Visible'),
                      ),
                    ),
                    ShadTraceCollapsible(
                      open: open,
                      onOpenChange: (next) => setState(() => open = next),
                      trigger: const ShadTraceCollapsibleTrigger(
                        child: ShadTraceLine(
                          title: ShadTraceTitle(text: 'Controlled Row'),
                        ),
                      ),
                      content: const ShadTraceCollapsibleContent(
                        child: Text('Controlled Detail'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );

        expect(find.text('Initially Visible'), findsOneWidget);
        expect(find.text('Controlled Detail'), findsNothing);

        await tester.tap(find.text('Controlled Row'));
        await tester.pumpAndSettle();

        expect(open, isTrue);
        expect(find.text('Controlled Detail'), findsOneWidget);
      },
    );

    testWidgets(
      'nested trace rows with keepMounted and embedded ShadCodeBlock',
      (tester) async {
        await pumpShadApp(
          tester,
          const SizedBox(
            width: 400,
            child: ShadTraceCollapsible(
              defaultOpen: true,
              trigger: ShadTraceCollapsibleTrigger(
                child: ShadTraceLine(
                  status: ShadTraceStatus.error,
                  title: ShadTraceTitle(
                    text: 'Worked for 2m, 1 command failed',
                  ),
                ),
              ),
              content: ShadTraceCollapsibleContent(
                keepMounted: true,
                child: ShadTrace(
                  children: [
                    ShadTraceLine(
                      icon: ShadTraceIcon(
                        child: ShadIcon(ShadIconData.terminal),
                      ),
                      title: ShadTraceTitle(text: 'Ran node --version'),
                      description: ShadTraceDescription(
                        text: '+12 -3',
                        monospace: true,
                      ),
                    ),
                    ShadTraceCollapsible(
                      trigger: ShadTraceCollapsibleTrigger(
                        child: ShadTraceLine(
                          status: ShadTraceStatus.error,
                          title: ShadTraceTitle(text: 'Failed to run pnpm'),
                        ),
                      ),
                      content: ShadTraceCollapsibleContent(
                        child: ShadCodeBlock(
                          size: ShadCodeBlockSize.sm,
                          variant: ShadCodeBlockVariant.destructive,
                          content: ShadCodeBlockContent(
                            code: 'command not found: pnpm',
                            wrap: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        // Expand nested row
        await tester.tap(find.text('Failed to run pnpm'));
        await tester.pumpAndSettle();
        expect(find.text('command not found: pnpm'), findsOneWidget);

        // Collapse outer row (keepMounted: true preserves nested open state)
        await tester.tap(find.text('Worked for 2m, 1 command failed'));
        await tester.pumpAndSettle();

        // Re-open outer row -> nested row is still open
        await tester.tap(find.text('Worked for 2m, 1 command failed'));
        await tester.pumpAndSettle();
        expect(find.text('command not found: pnpm'), findsOneWidget);
      },
    );

    testWidgets('interactive trace line fires onTap and works in RTL', (
      tester,
    ) async {
      var tapped = false;
      await pumpShadApp(
        tester,
        SizedBox(
          width: 360,
          child: ShadTrace(
            children: [
              ShadTraceLine(
                onTap: () => tapped = true,
                icon: const ShadTraceIcon(child: ShadIcon(ShadIconData.globe)),
                title: const ShadTraceTitle(text: 'Source Link'),
                trailing: const ShadTraceIcon(
                  child: ShadIcon(ShadIconData.arrowUpRight),
                ),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      await tester.tap(find.text('Source Link'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
