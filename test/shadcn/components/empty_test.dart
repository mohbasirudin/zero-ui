import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/empty.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadEmpty', () {
    testWidgets(
      'composes full empty state with header, media, title, description, content',
      (tester) async {
        var createTapped = 0;
        var importTapped = 0;

        await pumpShadApp(
          tester,
          Center(
            child: ShadEmpty(
              semanticLabel: 'Empty projects',
              children: [
                const ShadEmptyHeader(
                  children: [
                    ShadEmptyMedia(
                      variant: ShadEmptyMediaVariant.icon,
                      child: ShadIcon(ShadIconData.file),
                    ),
                    ShadEmptyTitle(text: 'No Projects Yet'),
                    ShadEmptyDescription(
                      text: 'Get started by creating your first project.',
                    ),
                  ],
                ),
                ShadEmptyContent(
                  direction: Axis.horizontal,
                  children: [
                    GestureDetector(
                      onTap: () => createTapped++,
                      child: const Text('Create Project'),
                    ),
                    GestureDetector(
                      onTap: () => importTapped++,
                      child: const Text('Import Project'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        expect(find.byType(ShadEmpty), findsOneWidget);
        expect(find.byType(ShadEmptyHeader), findsOneWidget);
        expect(find.byType(ShadEmptyMedia), findsOneWidget);
        expect(find.byType(ShadEmptyTitle), findsOneWidget);
        expect(find.byType(ShadEmptyDescription), findsOneWidget);
        expect(find.byType(ShadEmptyContent), findsOneWidget);
        expect(find.text('No Projects Yet'), findsOneWidget);
        expect(
          find.text('Get started by creating your first project.'),
          findsOneWidget,
        );

        // Media icon box is 40x40 with muted background.
        final mediaContainer = tester.widget<Container>(
          find.descendant(
            of: find.byType(ShadEmptyMedia),
            matching: find.byType(Container),
          ),
        );
        expect(mediaContainer.constraints?.minWidth, 40.0);
        expect(mediaContainer.constraints?.minHeight, 40.0);
        final mediaDeco = mediaContainer.decoration! as BoxDecoration;
        expect(mediaDeco.color, const ShadThemeData.light().colors.muted);

        // Header semantics on title.
        final semantics = tester.getSemantics(find.text('No Projects Yet'));
        expect(semantics.flagsCollection.isHeader, isTrue);

        // Interactive actions work.
        await tester.tap(find.text('Create Project'));
        await tester.tap(find.text('Import Project'));
        await tester.pump();
        expect(createTapped, 1);
        expect(importTapped, 1);
      },
    );

    testWidgets(
      'supports bordered, dashed, backgroundColor, gradient, and custom padding',
      (tester) async {
        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          SingleChildScrollView(
            child: Column(
              children: [
                ShadEmpty(
                  key: const Key('solid'),
                  bordered: true,
                  backgroundColor: theme.colors.muted,
                  padding: const EdgeInsets.all(32),
                  child: const ShadEmptyTitle(child: Text('Solid Border')),
                ),
                const ShadEmpty(
                  key: Key('dashed'),
                  bordered: true,
                  dashed: true,
                  child: ShadEmptyHeader(
                    child: ShadEmptyDescription(
                      maxWidth: 200,
                      child: Text('Dashed Border'),
                    ),
                  ),
                ),
                const ShadEmpty(
                  key: Key('gradient'),
                  gradient: LinearGradient(
                    colors: [Color(0xFFF5F5F5), Color(0xFFFFFFFF)],
                  ),
                  child: ShadEmptyContent(child: Text('Gradient Empty')),
                ),
              ],
            ),
          ),
        );

        final solidContainer = tester.widget<Container>(
          find.descendant(
            of: find.byKey(const Key('solid')),
            matching: find.byType(Container),
          ),
        );
        final solidDeco = solidContainer.decoration! as BoxDecoration;
        expect(solidDeco.color, theme.colors.muted);
        expect(solidDeco.border, isNotNull);
        expect(solidContainer.padding, const EdgeInsets.all(32));

        // Dashed uses foreground CustomPaint.
        expect(
          find.descendant(
            of: find.byKey(const Key('dashed')),
            matching: find.byType(CustomPaint),
          ),
          findsOneWidget,
        );

        final gradContainer = tester.widget<Container>(
          find.descendant(
            of: find.byKey(const Key('gradient')),
            matching: find.byType(Container),
          ),
        );
        final gradDeco = gradContainer.decoration! as BoxDecoration;
        expect(gradDeco.gradient, isA<LinearGradient>());
        expect(gradDeco.color, isNull);
      },
    );

    testWidgets(
      'ShadEmptyMedia defaultVariant renders unconstrained avatar & wrap content works',
      (tester) async {
        await pumpShadApp(
          tester,
          const Center(
            child: ShadEmpty(
              children: [
                ShadEmptyHeader(
                  children: [
                    ShadEmptyMedia(
                      variant: ShadEmptyMediaVariant.defaultVariant,
                      child: SizedBox(
                        key: Key('avatar'),
                        width: 64,
                        height: 64,
                        child: Text('CN'),
                      ),
                    ),
                    ShadEmptyTitle(text: 'User Offline'),
                  ],
                ),
                ShadEmptyContent(
                  direction: Axis.horizontal,
                  wrap: false,
                  children: [Text('Action A'), Text('Action B')],
                ),
              ],
            ),
          ),
        );

        final avatarSize = tester.getSize(find.byKey(const Key('avatar')));
        expect(avatarSize, const Size(64, 64));
        expect(find.byType(Row), findsOneWidget);
      },
    );

    testWidgets('mirrors horizontal content in RTL and adapts to dark theme', (
      tester,
    ) async {
      const dark = ShadThemeData.dark();

      await pumpShadApp(
        tester,
        const Center(
          child: ShadEmpty(
            bordered: true,
            children: [
              ShadEmptyHeader(
                children: [
                  ShadEmptyMedia(
                    variant: ShadEmptyMediaVariant.icon,
                    child: ShadIcon(ShadIconData.globe),
                  ),
                  ShadEmptyTitle(text: 'لا توجد مشاريع بعد'),
                  ShadEmptyDescription(text: 'ابدأ بإنشاء مشروعك الأول.'),
                ],
              ),
              ShadEmptyContent(
                direction: Axis.horizontal,
                children: [Text('First'), Text('Second')],
              ),
            ],
          ),
        ),
        theme: dark,
        textDirection: TextDirection.rtl,
      );

      // In RTL, 'First' is to the right of 'Second'.
      final firstPos = tester.getTopLeft(find.text('First'));
      final secondPos = tester.getTopLeft(find.text('Second'));
      expect(firstPos.dx, greaterThan(secondPos.dx));

      // Dark theme muted color applied to icon media box.
      final mediaContainer = tester.widget<Container>(
        find.descendant(
          of: find.byType(ShadEmptyMedia),
          matching: find.byType(Container),
        ),
      );
      final mediaDeco = mediaContainer.decoration! as BoxDecoration;
      expect(mediaDeco.color, dark.colors.muted);
    });
  });
}
