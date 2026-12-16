import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/marker.dart';
import 'package:zero_ui/shadcn/components/separator.dart';
import 'package:zero_ui/shadcn/components/spinner.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';
import 'package:zero_ui/shadcn/utils/shad_shimmer.dart';

import '../test_helpers.dart';

void main() {
  group('ShadMarker', () {
    testWidgets(
      'renders default, border, and separator variants + shadMarkerStyle',
      (tester) async {
        const theme = ShadThemeData.light();
        final borderStyle = shadMarkerStyle(
          theme,
          variant: ShadMarkerVariant.border,
        );
        expect(borderStyle.border, isNotNull);
        expect(borderStyle.foregroundColor, theme.colors.mutedForeground);

        final hoveredStyle = shadMarkerStyle(theme, hovered: true);
        expect(hoveredStyle.foregroundColor, theme.colors.foreground);

        await pumpShadApp(
          tester,
          theme: theme,
          const Center(
            child: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  ShadMarker(
                    variant: ShadMarkerVariant.defaultVariant,
                    children: [
                      ShadMarkerIcon(child: ShadIcon(ShadIconData.check)),
                      ShadMarkerContent(text: 'Inline note'),
                    ],
                  ),
                  ShadMarker(
                    variant: ShadMarkerVariant.border,
                    children: [
                      ShadMarkerIcon(child: ShadIcon(ShadIconData.file)),
                      ShadMarkerContent(text: 'Opened implementation notes'),
                    ],
                  ),
                  ShadMarker(
                    variant: ShadMarkerVariant.separator,
                    children: [
                      ShadMarkerContent(text: 'Conversation compacted'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Inline note'), findsOneWidget);
        expect(find.text('Opened implementation notes'), findsOneWidget);
        expect(find.text('Conversation compacted'), findsOneWidget);

        // Border variant renders bottom border
        final borderMarker = find.byWidgetPredicate(
          (w) => w is ShadMarker && w.variant == ShadMarkerVariant.border,
        );
        final borderContainer = tester.widget<Container>(
          find
              .descendant(of: borderMarker, matching: find.byType(Container))
              .first,
        );
        final borderDec = borderContainer.decoration as BoxDecoration;
        expect((borderDec.border as Border).bottom.color, theme.colors.border);

        // Separator variant renders 2 decorative flanking ShadSeparators
        final sepMarker = find.byWidgetPredicate(
          (w) => w is ShadMarker && w.variant == ShadMarkerVariant.separator,
        );
        expect(
          find.descendant(of: sepMarker, matching: find.byType(ShadSeparator)),
          findsNWidgets(2),
        );
      },
    );

    testWidgets(
      'supports status liveRegion semantics, shimmer, and decorative icons',
      (tester) async {
        final semanticsHandle = tester.ensureSemantics();

        try {
          await pumpShadApp(
            tester,
            const Center(
              child: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 12,
                  children: [
                    ShadMarker(
                      status: true,
                      shimmer: true,
                      children: [
                        ShadMarkerIcon(child: ShadSpinner(animate: false)),
                        ShadMarkerContent(text: 'Thinking...'),
                      ],
                    ),
                    ShadMarker(
                      role: ShadMarkerRole.status,
                      variant: ShadMarkerVariant.separator,
                      children: [
                        ShadMarkerContent(
                          shimmer: true,
                          text: 'Reading 4 files',
                        ),
                      ],
                    ),
                    ShadMarker(
                      role: ShadMarkerRole.separator,
                      semanticLabel: 'Divider',
                      children: [
                        ShadMarkerIcon(child: ShadIcon(ShadIconData.minus)),
                      ],
                    ),
                    ShadMarker(
                      semanticLabel: 'Synced',
                      children: [
                        ShadMarkerIcon(child: ShadIcon(ShadIconData.check)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );

          // Both shimmered markers wrap their content in ShadShimmer
          expect(find.byType(ShadShimmer), findsNWidgets(2));
          expect(
            find.ancestor(
              of: find.text('Thinking...'),
              matching: find.byType(ShadShimmer),
            ),
            findsOneWidget,
          );
          expect(
            find.ancestor(
              of: find.text('Reading 4 files'),
              matching: find.byType(ShadShimmer),
            ),
            findsOneWidget,
          );

          // Live status semantics are set for status: true and role: status
          final liveSemantics = tester.widgetList<Semantics>(
            find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.liveRegion == true,
            ),
          );
          expect(liveSemantics.length, greaterThanOrEqualTo(2));

          // MarkerIcon uses ExcludeSemantics so decorative icons are hidden
          expect(
            find.descendant(
              of: find.byType(ShadMarkerIcon).first,
              matching: find.byType(ExcludeSemantics),
            ),
            findsOneWidget,
          );

          // Explicit semantic labels on icon-only and unlabeled separator markers
          expect(find.bySemanticsLabel('Divider'), findsOneWidget);
          expect(find.bySemanticsLabel('Synced'), findsOneWidget);
        } finally {
          semanticsHandle.dispose();
        }
      },
    );

    testWidgets(
      'supports vertical stacking and interactive link/button markers',
      (tester) async {
        const theme = ShadThemeData.light();
        var reverted = false;
        var linkOpened = false;
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          theme: theme,
          Center(
            child: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  const ShadMarker(
                    direction: Axis.vertical,
                    children: [
                      ShadMarkerIcon(child: ShadIcon(ShadIconData.checkCircle)),
                      ShadMarkerContent(text: 'Syncing completed'),
                    ],
                  ),
                  ShadMarker(
                    focusNode: focusNode,
                    onTap: () => reverted = true,
                    children: const [
                      ShadMarkerIcon(child: ShadIcon(ShadIconData.arrowLeft)),
                      ShadMarkerContent(text: 'Revert this change'),
                    ],
                  ),
                  ShadMarker(
                    isLink: true,
                    onTap: () => linkOpened = true,
                    children: const [
                      ShadMarkerIcon(
                        child: ShadIcon(ShadIconData.externalLink),
                      ),
                      ShadMarkerContent(text: 'View pull request'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        // Vertical marker stacks icon above content
        final iconRect = tester.getRect(find.byType(ShadMarkerIcon).at(0));
        final textRect = tester.getRect(find.text('Syncing completed'));
        expect(iconRect.bottom, lessThanOrEqualTo(textRect.top));

        // Interactive tap + keyboard Enter
        await tester.tap(find.text('Revert this change'));
        await tester.tap(find.text('View pull request'));
        await tester.pump();
        expect(reverted, isTrue);
        expect(linkOpened, isTrue);

        reverted = false;
        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(reverted, isTrue);

        // Hovering interactive marker transitions foreground color to foreground
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Revert this change')));
        await tester.pumpAndSettle();

        final hoveredDefaultText = tester.widget<DefaultTextStyle>(
          find
              .ancestor(
                of: find.text('Revert this change'),
                matching: find.byType(DefaultTextStyle),
              )
              .first,
        );
        expect(hoveredDefaultText.style.color, theme.colors.foreground);
      },
    );

    testWidgets('mirrors layout cleanly in RTL direction', (tester) async {
      await pumpShadApp(
        tester,
        textDirection: TextDirection.rtl,
        const Center(
          child: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                ShadMarker(
                  variant: ShadMarkerVariant.border,
                  children: [
                    ShadMarkerIcon(child: ShadIcon(ShadIconData.search)),
                    ShadMarkerContent(text: 'تم فحص ٤ ملفات'),
                  ],
                ),
                ShadMarker(
                  variant: ShadMarkerVariant.separator,
                  children: [ShadMarkerContent(text: 'اليوم')],
                ),
              ],
            ),
          ),
        ),
      );

      final iconRect = tester.getRect(find.byType(ShadMarkerIcon));
      final textRect = tester.getRect(find.text('تم فحص ٤ ملفات'));

      // In RTL: icon sits to the right of content
      expect(iconRect.left, greaterThan(textRect.right - 0.1));
      expect(find.text('اليوم'), findsOneWidget);
    });
  });
}
