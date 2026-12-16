import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/table.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadTable', () {
    testWidgets(
      'renders header, body, footer with colSpan alignment, and bottom caption',
      (tester) async {
        await pumpShadApp(
          tester,
          const Center(
            child: SizedBox(
              width: 500,
              child: ShadTable(
                bordered: true,
                children: [
                  ShadTableCaption(
                    key: ValueKey('tbl-caption'),
                    text: 'A list of your recent invoices.',
                  ),
                  ShadTableHeader(
                    children: [
                      ShadTableRow(
                        children: [
                          ShadTableHead(
                            key: ValueKey('head-invoice'),
                            width: 100,
                            child: Text('Invoice'),
                          ),
                          ShadTableHead(child: Text('Status')),
                          ShadTableHead(child: Text('Method')),
                          ShadTableHead(
                            key: ValueKey('head-amount'),
                            textAlign: TextAlign.end,
                            child: Text('Amount'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ShadTableBody(
                    children: [
                      ShadTableRow(
                        children: [
                          ShadTableCell(
                            key: ValueKey('cell-inv1'),
                            child: Text('INV001'),
                          ),
                          ShadTableCell(child: Text('Paid')),
                          ShadTableCell(child: Text('Credit Card')),
                          ShadTableCell(
                            key: ValueKey('cell-amt1'),
                            textAlign: TextAlign.end,
                            child: Text('\$250.00'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ShadTableFooter(
                    children: [
                      ShadTableRow(
                        children: [
                          ShadTableCell(
                            key: ValueKey('footer-total'),
                            colSpan: 3,
                            child: Text('Total'),
                          ),
                          ShadTableCell(
                            key: ValueKey('footer-amount'),
                            textAlign: TextAlign.end,
                            child: Text('\$2,500.00'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Invoice'), findsOneWidget);
        expect(find.text('INV001'), findsOneWidget);
        expect(find.text('Total'), findsOneWidget);
        expect(find.text('\$2,500.00'), findsOneWidget);
        expect(find.text('A list of your recent invoices.'), findsOneWidget);

        // Fixed column width applies consistently from header to body.
        final headInv = tester.getRect(
          find.byKey(const ValueKey('head-invoice')),
        );
        final cellInv = tester.getRect(find.byKey(const ValueKey('cell-inv1')));
        expect(headInv.width, closeTo(100.0, 1.0));
        expect(cellInv.width, closeTo(100.0, 1.0));

        // Footer colSpan=3 aligns footer amount column directly beneath header amount column!
        final headAmt = tester.getRect(
          find.byKey(const ValueKey('head-amount')),
        );
        final cellAmt = tester.getRect(find.byKey(const ValueKey('cell-amt1')));
        final footerAmt = tester.getRect(
          find.byKey(const ValueKey('footer-amount')),
        );
        expect(cellAmt.left, closeTo(headAmt.left, 1.0));
        expect(footerAmt.left, closeTo(headAmt.left, 1.0));
        expect(footerAmt.width, closeTo(headAmt.width, 1.0));

        // Caption renders at the bottom even though declared first in children.
        final captionRect = tester.getRect(
          find.byKey(const ValueKey('tbl-caption')),
        );
        final captionTextRect = tester.getRect(
          find.text('A list of your recent invoices.'),
        );
        expect(captionRect.top, greaterThanOrEqualTo(footerAmt.bottom));
        expect(captionTextRect.top, greaterThan(footerAmt.bottom));
      },
    );

    testWidgets('supports selected row, hover highlight, and onTap callback', (
      tester,
    ) async {
      var selectedRow = 0;
      const theme = ShadThemeData.light();

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: SizedBox(
                width: 400,
                child: ShadTable(
                  header: const ShadTableHeader(
                    children: [
                      ShadTableRow(
                        children: [
                          ShadTableHead(child: Text('Name')),
                          ShadTableHead(child: Text('Role')),
                        ],
                      ),
                    ],
                  ),
                  body: ShadTableBody(
                    children: [
                      ShadTableRow(
                        key: const ValueKey('row-0'),
                        selected: selectedRow == 0,
                        onTap: () => setState(() => selectedRow = 0),
                        children: const [
                          ShadTableCell(child: Text('Alice')),
                          ShadTableCell(child: Text('Admin')),
                        ],
                      ),
                      ShadTableRow(
                        key: const ValueKey('row-1'),
                        selected: selectedRow == 1,
                        onTap: () => setState(() => selectedRow = 1),
                        children: const [
                          ShadTableCell(child: Text('Bob')),
                          ShadTableCell(child: Text('Editor')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        theme: theme,
      );

      Color? rowBg(Key key) {
        final anim = tester.widget<AnimatedContainer>(
          find
              .descendant(
                of: find.byKey(key),
                matching: find.byType(AnimatedContainer),
              )
              .first,
        );
        return (anim.decoration! as BoxDecoration).color;
      }

      // Row 0 is initially selected (muted fill); Row 1 is transparent.
      expect(rowBg(const ValueKey('row-0')), theme.colors.muted);
      expect(rowBg(const ValueKey('row-1')), const Color(0x00000000));

      // Hovering row 1 applies muted/50 highlight.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byKey(const ValueKey('row-1'))));
      await tester.pump();
      expect(
        rowBg(const ValueKey('row-1')),
        theme.colors.muted.withValues(alpha: 0.5),
      );

      // Tapping row 1 selects it.
      await tester.tap(find.text('Bob'));
      await tester.pump();
      expect(selectedRow, 1);
      expect(rowBg(const ValueKey('row-1')), theme.colors.muted);
    });

    testWidgets(
      'scrolls horizontally on narrow viewports and mirrors columns in RTL',
      (tester) async {
        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);

        // Narrow viewport (200px) with 4 columns requiring 400px -> scrolls horizontally!
        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 200,
              child: ShadTable(
                scrollController: scrollController,
                minWidth: 400,
                header: const ShadTableHeader(
                  children: [
                    ShadTableRow(
                      children: [
                        ShadTableHead(child: Text('Col 1')),
                        ShadTableHead(child: Text('Col 2')),
                        ShadTableHead(child: Text('Col 3')),
                        ShadTableHead(child: Text('Col 4')),
                      ],
                    ),
                  ],
                ),
                body: const ShadTableBody(
                  children: [
                    ShadTableRow(
                      children: [
                        ShadTableCell(child: Text('A1')),
                        ShadTableCell(child: Text('A2')),
                        ShadTableCell(child: Text('A3')),
                        ShadTableCell(child: Text('A4')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(scrollController.position.maxScrollExtent, closeTo(200.0, 1.0));
        scrollController.jumpTo(150.0);
        await tester.pump();
        expect(scrollController.offset, 150.0);

        // RTL reverses column visual order (first column on right).
        await pumpShadApp(
          tester,
          const Center(
            child: SizedBox(
              width: 400,
              child: ShadTable(
                header: ShadTableHeader(
                  children: [
                    ShadTableRow(
                      children: [
                        ShadTableHead(
                          key: ValueKey('rtl-col-1'),
                          child: Text('الفاتورة'),
                        ),
                        ShadTableHead(
                          key: ValueKey('rtl-col-2'),
                          child: Text('المبلغ'),
                        ),
                      ],
                    ),
                  ],
                ),
                body: ShadTableBody(
                  children: [
                    ShadTableRow(
                      children: [
                        ShadTableCell(child: Text('INV001')),
                        ShadTableCell(child: Text('\$250.00')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          textDirection: TextDirection.rtl,
        );

        final col1 = tester.getRect(find.byKey(const ValueKey('rtl-col-1')));
        final col2 = tester.getRect(find.byKey(const ValueKey('rtl-col-2')));
        expect(col1.left, greaterThanOrEqualTo(col2.right - 1.0));
      },
    );
  });
}
