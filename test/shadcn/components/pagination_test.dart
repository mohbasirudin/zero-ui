import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/pagination.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadPagination', () {
    testWidgets(
      'renders full pagination with active, prev, next, and ellipsis',
      (tester) async {
        int? tappedPage;
        var prevTapped = false;
        var nextTapped = false;

        await pumpShadApp(
          tester,
          Center(
            child: ShadPagination(
              child: ShadPaginationContent(
                children: [
                  ShadPaginationItem(
                    child: ShadPaginationPrevious(
                      onTap: () => prevTapped = true,
                    ),
                  ),
                  ShadPaginationItem(
                    child: ShadPaginationLink(
                      onTap: () => tappedPage = 1,
                      child: const Text('1'),
                    ),
                  ),
                  ShadPaginationItem(
                    child: ShadPaginationLink(
                      isActive: true,
                      onTap: () => tappedPage = 2,
                      child: const Text('2'),
                    ),
                  ),
                  ShadPaginationItem(
                    child: ShadPaginationLink(
                      onTap: () => tappedPage = 3,
                      child: const Text('3'),
                    ),
                  ),
                  const ShadPaginationItem(child: ShadPaginationEllipsis()),
                  ShadPaginationItem(
                    child: ShadPaginationNext(onTap: () => nextTapped = true),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Previous'), findsOneWidget);
        expect(find.text('1'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
        expect(find.text('Next'), findsOneWidget);
        expect(find.byType(ShadPaginationEllipsis), findsOneWidget);

        await tester.tap(find.text('Previous'));
        await tester.pump();
        expect(prevTapped, isTrue);

        await tester.tap(find.text('3'));
        await tester.pump();
        expect(tappedPage, 3);

        await tester.tap(find.text('Next'));
        await tester.pump();
        expect(nextTapped, isTrue);
      },
    );

    testWidgets(
      'active link uses outline border and stays opaque without onTap',
      (tester) async {
        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          theme: theme,
          const Center(
            child: ShadPagination(
              children: [
                ShadPaginationItem(
                  child: ShadPaginationLink(isActive: true, child: Text('2')),
                ),
                ShadPaginationItem(child: ShadPaginationLink(child: Text('3'))),
              ],
            ),
          ),
        );

        final activeContainer = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is ShadPaginationLink && w.isActive,
            ),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final activeDec = activeContainer.decoration as BoxDecoration;
        expect(activeDec.border, isNotNull);

        final inactiveContainer = tester.widget<AnimatedContainer>(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is ShadPaginationLink && !w.isActive,
            ),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final inactiveDec = inactiveContainer.decoration as BoxDecoration;
        expect(inactiveDec.border, isNull);

        // Active link with onTap == null is not dimmed.
        expect(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is ShadPaginationLink && w.isActive,
            ),
            matching: find.byType(Opacity),
          ),
          findsNothing,
        );
      },
    );

    testWidgets('supports iconOnly, custom labels, sizes, and disabled state', (
      tester,
    ) async {
      var prevCalls = 0;
      var nextCalls = 0;

      await pumpShadApp(
        tester,
        Center(
          child: ShadPagination(
            children: [
              ShadPaginationItem(
                child: ShadPaginationPrevious(
                  iconOnly: true,
                  disabled: true,
                  onTap: () => prevCalls++,
                ),
              ),
              const ShadPaginationItem(
                child: ShadPaginationLink(
                  size: ShadButtonSize.iconSm,
                  child: Text('1'),
                ),
              ),
              ShadPaginationItem(
                child: ShadPaginationNext(
                  label: 'Forward',
                  onTap: () => nextCalls++,
                ),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Previous'), findsNothing);
      expect(find.text('Forward'), findsOneWidget);

      await tester.tap(find.byType(ShadPaginationPrevious));
      await tester.pump();
      expect(prevCalls, 0);

      final prevOpacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(ShadPaginationPrevious),
          matching: find.byType(Opacity),
        ),
      );
      expect(prevOpacity.opacity, 0.5);

      await tester.tap(find.text('Forward'));
      await tester.pump();
      expect(nextCalls, 1);

      final smallLinkSize = tester.getSize(
        find.byWidgetPredicate(
          (w) => w is ShadPaginationLink && w.size == ShadButtonSize.iconSm,
        ),
      );
      expect(smallLinkSize, const Size(32.0, 32.0));
    });

    testWidgets('supports keyboard Enter and Space activation', (tester) async {
      var count = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: ShadPagination(
            children: [
              ShadPaginationItem(
                child: ShadPaginationLink(
                  focusNode: focusNode,
                  onTap: () => count++,
                  child: const Text('4'),
                ),
              ),
            ],
          ),
        ),
      );

      focusNode.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(count, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(count, 2);
    });

    testWidgets('mirrors Previous and Next chevrons and layout order in RTL', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        textDirection: TextDirection.rtl,
        const Center(
          child: ShadPagination(
            children: [
              ShadPaginationItem(
                child: ShadPaginationPrevious(label: 'السابق'),
              ),
              ShadPaginationItem(
                child: ShadPaginationLink(isActive: true, child: Text('١')),
              ),
              ShadPaginationItem(child: ShadPaginationNext(label: 'التالي')),
            ],
          ),
        ),
      );

      final prevIcon = tester.widget<ShadIcon>(
        find.descendant(
          of: find.byType(ShadPaginationPrevious),
          matching: find.byType(ShadIcon),
        ),
      );
      final nextIcon = tester.widget<ShadIcon>(
        find.descendant(
          of: find.byType(ShadPaginationNext),
          matching: find.byType(ShadIcon),
        ),
      );

      expect(prevIcon.icon, ShadIconData.chevronRight);
      expect(nextIcon.icon, ShadIconData.chevronLeft);

      final prevX = tester.getCenter(find.text('السابق')).dx;
      final nextX = tester.getCenter(find.text('التالي')).dx;
      expect(prevX, greaterThan(nextX));
    });
  });
}
