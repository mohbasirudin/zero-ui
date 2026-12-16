import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/typography.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadTypography', () {
    testWidgets(
      'renders all heading, body, code, lead, large, small, and muted styles',
      (tester) async {
        const light = ShadThemeData.light();

        await pumpShadApp(
          tester,
          const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                ShadH1('Heading One'),
                ShadH1.rich(TextSpan(text: 'Rich H1')),
                ShadH2('Heading Two'),
                ShadH2('No Border H2', showBorder: false),
                ShadH2.rich(TextSpan(text: 'Rich H2')),
                ShadH3('Heading Three'),
                ShadH3.rich(TextSpan(text: 'Rich H3')),
                ShadH4('Heading Four'),
                ShadH4.rich(TextSpan(text: 'Rich H4')),
                ShadP('Paragraph text'),
                ShadP.rich(
                  TextSpan(
                    text: 'Rich ',
                    children: [TextSpan(text: 'paragraph')],
                  ),
                ),
                ShadInlineCode('@radix-ui/react-alert-dialog'),
                ShadInlineCode.rich(TextSpan(text: 'const x = 1;')),
                ShadLead('Lead intro copy'),
                ShadLead.rich(TextSpan(text: 'Rich lead')),
                ShadLarge('Are you absolutely sure?'),
                ShadLarge.rich(TextSpan(text: 'Rich large')),
                ShadSmall('Email address'),
                ShadSmall.rich(TextSpan(text: 'Rich small')),
                ShadMuted('Enter your email address.'),
                ShadMuted.rich(TextSpan(text: 'Rich muted')),
              ],
            ),
          ),
        );

        // Verify styles & semantics on headings.
        final h1Text = tester.widget<Text>(find.text('Heading One'));
        expect(h1Text.style?.fontSize, light.typography.h1.fontSize);
        expect(h1Text.style?.fontWeight, FontWeight.w800);
        expect(
          tester
              .getSemantics(find.text('Heading One'))
              .flagsCollection
              .isHeader,
          isTrue,
        );

        final h2Text = tester.widget<Text>(find.text('Heading Two'));
        expect(h2Text.style?.fontSize, light.typography.h2.fontSize);
        expect(
          tester
              .getSemantics(find.text('Heading Two'))
              .flagsCollection
              .isHeader,
          isTrue,
        );

        // ShadH2 with showBorder: true has bottom border; showBorder: false has none.
        final h2WithBorder = tester.widget<Container>(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is ShadH2 && w.data == 'Heading Two',
            ),
            matching: find.byType(Container),
          ),
        );
        expect(h2WithBorder.decoration, isNotNull);

        final h2NoBorder = tester.widget<Container>(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is ShadH2 && w.data == 'No Border H2',
            ),
            matching: find.byType(Container),
          ),
        );
        expect(h2NoBorder.decoration, isNull);

        expect(
          tester.widget<Text>(find.text('Heading Three')).style?.fontSize,
          light.typography.h3.fontSize,
        );
        expect(
          tester
              .getSemantics(find.text('Heading Three'))
              .flagsCollection
              .isHeader,
          isTrue,
        );
        expect(
          tester.widget<Text>(find.text('Heading Four')).style?.fontSize,
          light.typography.h4.fontSize,
        );
        expect(
          tester
              .getSemantics(find.text('Heading Four'))
              .flagsCollection
              .isHeader,
          isTrue,
        );

        // Paragraph, inline code, lead, large, small, muted.
        expect(
          tester.widget<Text>(find.text('Paragraph text')).style?.height,
          light.typography.p.height,
        );
        expect(find.text('Rich paragraph'), findsOneWidget);

        final codeText = tester.widget<Text>(
          find.text('@radix-ui/react-alert-dialog'),
        );
        expect(codeText.style?.fontFamily, 'monospace');
        final codeBox = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(ShadInlineCode).first,
            matching: find.byType(DecoratedBox),
          ),
        );
        expect((codeBox.decoration as BoxDecoration).color, light.colors.muted);

        expect(
          tester.widget<Text>(find.text('Lead intro copy')).style?.color,
          light.colors.mutedForeground,
        );
        expect(
          tester
              .widget<Text>(find.text('Are you absolutely sure?'))
              .style
              ?.fontWeight,
          FontWeight.w600,
        );
        expect(
          tester.widget<Text>(find.text('Email address')).style?.fontWeight,
          FontWeight.w500,
        );
        expect(
          tester
              .widget<Text>(find.text('Enter your email address.'))
              .style
              ?.color,
          light.colors.mutedForeground,
        );
      },
    );

    testWidgets(
      'ShadBlockquote renders text, rich, child variants with RTL-aware start border',
      (tester) async {
        await pumpShadApp(
          tester,
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              ShadBlockquote('After all, everyone enjoys a good joke.'),
              ShadBlockquote.rich(TextSpan(text: 'Rich quote')),
              ShadBlockquote.child(child: Text('Child quote')),
            ],
          ),
        );

        final quoteText = tester.widget<Text>(
          find.text('After all, everyone enjoys a good joke.'),
        );
        expect(quoteText.style?.fontStyle, FontStyle.italic);

        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(ShadBlockquote).first,
            matching: find.byType(DecoratedBox),
          ),
        );
        final deco = box.decoration as BoxDecoration;
        expect(deco.border, isA<BorderDirectional>());
        expect(find.text('Rich quote'), findsOneWidget);
        expect(find.text('Child quote'), findsOneWidget);
      },
    );

    testWidgets(
      'ShadList renders unordered, ordered, custom startIndex, and RTL layout',
      (tester) async {
        await pumpShadApp(
          tester,
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                ShadList.text(
                  items: const [
                    '1st level of puns: 5 gold coins',
                    '2nd level of jokes: 10 gold coins',
                  ],
                ),
                const ShadList.ordered(
                  startIndex: 3,
                  children: [Text('Third item'), Text('Fourth item')],
                ),
                ShadList(
                  markerBuilder: (_, i) => Text('[${i + 1}]'),
                  children: const [Text('Custom marker item')],
                ),
              ],
            ),
          ),
        );

        expect(find.text('1st level of puns: 5 gold coins'), findsOneWidget);
        expect(find.text('3.'), findsOneWidget);
        expect(find.text('4.'), findsOneWidget);
        expect(find.text('Third item'), findsOneWidget);
        expect(find.text('[1]'), findsOneWidget);

        // In RTL, ordered marker sits to the right of item text.
        await pumpShadApp(
          tester,
          const ShadList.ordered(children: [Text('العنصر الأول')]),
          textDirection: TextDirection.rtl,
        );
        expect(
          tester.getTopLeft(find.text('1.')).dx,
          greaterThan(tester.getTopLeft(find.text('العنصر الأول')).dx),
        );
      },
    );

    testWidgets(
      'ShadTypographyTable renders headers, zebra rows, borders, alignments, scrollable, and RTL',
      (tester) async {
        const light = ShadThemeData.light();

        await pumpShadApp(
          tester,
          SingleChildScrollView(
            child: Column(
              spacing: 16,
              children: [
                ShadTypographyTable.text(
                  key: const Key('striped-table'),
                  headers: const ["King's Treasury", "People's happiness"],
                  rows: const [
                    ['Empty', 'Overflowing'],
                    ['Modest', 'Satisfied'],
                    ['Full', 'Ecstatic'],
                  ],
                  columnAlignments: const [TextAlign.start, TextAlign.right],
                ),
                ShadTypographyTable.text(
                  key: const Key('unstriped-table'),
                  striped: false,
                  scrollable: true,
                  headers: const ['Col A', 'Col B'],
                  rows: const [
                    ['Only one cell'],
                    ['A2', 'B2'],
                  ],
                ),
                const ShadTypographyTable(key: Key('empty-table'), rows: []),
              ],
            ),
          ),
        );

        expect(find.text("King's Treasury"), findsOneWidget);
        expect(find.text('Satisfied'), findsOneWidget);
        expect(find.text('Only one cell'), findsOneWidget);

        // Verify zebra striping on row index 1 (second body row = 1-based even row).
        final table = tester.widget<Table>(
          find.descendant(
            of: find.byKey(const Key('striped-table')),
            matching: find.byType(Table),
          ),
        );
        // children[0] = header, children[1] = row 0 (unstriped), children[2] = row 1 (muted).
        expect(table.children[1].decoration, isNull);
        expect(
          (table.children[2].decoration! as BoxDecoration).color,
          light.colors.muted,
        );
        expect(table.children[3].decoration, isNull);
        expect(table.border, isNotNull);

        // Unstriped table has no row decoration and wraps in horizontal scroll view.
        final unstripedTable = tester.widget<Table>(
          find.descendant(
            of: find.byKey(const Key('unstriped-table')),
            matching: find.byType(Table),
          ),
        );
        expect(unstripedTable.children[2].decoration, isNull);

        // Empty table renders SizedBox.shrink.
        expect(tester.getSize(find.byKey(const Key('empty-table'))), Size.zero);

        // RTL reverses table column order & dark theme applies dark colors.
        const dark = ShadThemeData.dark();
        await pumpShadApp(
          tester,
          ShadTypographyTable.text(
            headers: const ['خزينة الملك', 'سعادة الشعب'],
            rows: const [
              ['فارغة', 'فائضة'],
              ['متواضعة', 'راضٍ'],
            ],
          ),
          theme: dark,
          textDirection: TextDirection.rtl,
        );

        expect(
          tester.getTopLeft(find.text('خزينة الملك')).dx,
          greaterThan(tester.getTopLeft(find.text('سعادة الشعب')).dx),
        );

        final darkTable = tester.widget<Table>(find.byType(Table));
        expect(
          (darkTable.children[2].decoration! as BoxDecoration).color,
          dark.colors.muted,
        );
      },
    );
  });
}
