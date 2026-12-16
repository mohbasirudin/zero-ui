import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/checkbox.dart';
import 'package:zero_ui/shadcn/components/data_table.dart';
import 'package:zero_ui/shadcn/components/dropdown_menu.dart';
import 'package:zero_ui/shadcn/components/select.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

class _Payment {
  const _Payment({
    required this.id,
    required this.email,
    required this.status,
    required this.amount,
  });

  final String id;
  final String email;
  final String status;
  final double amount;
}

final List<_Payment> _samplePayments = [
  for (var i = 1; i <= 12; i++)
    _Payment(
      id: 'pay_$i',
      email: '${String.fromCharCode(96 + i)}user@example.com',
      status: i.isEven ? 'success' : 'processing',
      amount: (13 - i) * 100.0,
    ),
];

void main() {
  group('ShadDataTable', () {
    testWidgets(
      'renders rows, sorts ascending/descending, filters text, and displays empty state',
      (tester) async {
        ShadDataTableSortState? lastSort;

        await pumpShadApp(
          tester,
          SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: 720,
                child: ShadDataTable<_Payment>(
                  data: _samplePayments.take(4).toList(),
                  rowId: (p) => p.id,
                  filterPlaceholder: 'Filter emails...',
                  onSortChanged: (s) => lastSort = s,
                  columns: [
                    ShadDataColumn<_Payment>(
                      id: 'status',
                      header: 'Status',
                      accessor: (p) => p.status,
                    ),
                    ShadDataColumn<_Payment>(
                      id: 'email',
                      header: 'Email',
                      accessor: (p) => p.email,
                      sortable: true,
                    ),
                    ShadDataColumn<_Payment>(
                      id: 'amount',
                      header: 'Amount',
                      accessor: (p) => p.amount,
                      sortable: true,
                      alignment: AlignmentDirectional.centerEnd,
                      cellBuilder: (context, p) =>
                          Text('\$${p.amount.toStringAsFixed(0)}'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(find.text('auser@example.com'), findsOneWidget);
        expect(find.text('duser@example.com'), findsOneWidget);

        // Sort by Amount ascending: $900 should appear above $1200.
        await tester.tap(find.text('Amount'));
        await tester.pump();
        expect(
          lastSort,
          const ShadDataTableSortState(
            columnId: 'amount',
            direction: ShadSortDirection.ascending,
          ),
        );
        expect(
          tester.getTopLeft(find.text('\$900')).dy,
          lessThan(tester.getTopLeft(find.text('\$1200')).dy),
        );

        // Tap Amount again -> descending: $1200 above $900.
        await tester.tap(find.text('Amount'));
        await tester.pump();
        expect(
          lastSort,
          const ShadDataTableSortState(
            columnId: 'amount',
            direction: ShadSortDirection.descending,
          ),
        );
        expect(
          tester.getTopLeft(find.text('\$1200')).dy,
          lessThan(tester.getTopLeft(find.text('\$900')).dy),
        );

        // Filter emails to "cuser".
        await tester.enterText(find.byType(EditableText), 'cuser');
        await tester.pump();
        expect(find.text('cuser@example.com'), findsOneWidget);
        expect(find.text('auser@example.com'), findsNothing);

        // Filter with no matches -> empty state.
        await tester.enterText(find.byType(EditableText), 'nonexistent');
        await tester.pump();
        expect(find.text('No results.'), findsOneWidget);
      },
    );

    testWidgets(
      'supports pagination controls (first/prev/next/last & page size selector)',
      (tester) async {
        await pumpShadApp(
          tester,
          SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: 720,
                child: ShadDataTable<_Payment>(
                  data: _samplePayments,
                  defaultPageSize: 5,
                  pageSizeOptions: const [5, 10, 20],
                  columns: [
                    ShadDataColumn<_Payment>(
                      id: 'email',
                      header: 'Email',
                      accessor: (p) => p.email,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(find.text('Page 1 of 3'), findsOneWidget);
        expect(find.text('auser@example.com'), findsOneWidget);
        expect(find.text('fuser@example.com'), findsNothing);

        // Next page -> Page 2 of 3.
        await tester.tap(find.bySemanticsLabel('Go to next page'));
        await tester.pump();
        expect(find.text('Page 2 of 3'), findsOneWidget);
        expect(find.text('fuser@example.com'), findsOneWidget);
        expect(find.text('auser@example.com'), findsNothing);

        // Last page -> Page 3 of 3.
        await tester.tap(find.bySemanticsLabel('Go to last page'));
        await tester.pump();
        expect(find.text('Page 3 of 3'), findsOneWidget);
        expect(find.text('luser@example.com'), findsOneWidget);

        // First page -> Page 1 of 3.
        await tester.tap(find.bySemanticsLabel('Go to first page'));
        await tester.pump();
        expect(find.text('Page 1 of 3'), findsOneWidget);

        // Change page size from 5 to 10 via ShadSelect.
        await tester.tap(find.byType(ShadSelectTrigger));
        await tester.pump();
        await tester.tap(find.text('10').last);
        await tester.pump();
        expect(find.text('Page 1 of 2'), findsOneWidget);
        expect(find.text('juser@example.com'), findsOneWidget);
      },
    );

    testWidgets(
      'supports row selection with indeterminate select-all, column visibility, and row actions',
      (tester) async {
        Set<_Payment> selected = const {};
        String? actionClickedId;
        final items = _samplePayments.take(3).toList();

        await pumpShadApp(
          tester,
          SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: 720,
                child: ShadDataTable<_Payment>(
                  data: items,
                  rowId: (p) => p.id,
                  selectable: true,
                  onSelectionChanged: (s) => selected = s,
                  rowActionsBuilder: (context, p) => ShadButton(
                    variant: ShadButtonVariant.ghost,
                    size: ShadButtonSize.iconXs,
                    semanticLabel: 'Action ${p.id}',
                    onPressed: () => actionClickedId = p.id,
                    child: const ShadIcon(
                      ShadIconData.moreHorizontal,
                      size: 14,
                    ),
                  ),
                  columns: [
                    ShadDataColumn<_Payment>(
                      id: 'email',
                      header: 'Email',
                      accessor: (p) => p.email,
                      hideable: false,
                    ),
                    ShadDataColumn<_Payment>(
                      id: 'status',
                      header: 'Status',
                      accessor: (p) => p.status,
                      hideable: true,
                    ),
                    ShadDataColumn<_Payment>(
                      id: 'amount',
                      header: 'Amount',
                      accessor: (p) => p.amount,
                      hideable: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(find.text('0 of 3 row(s) selected.'), findsOneWidget);

        // Select first row -> header checkbox becomes indeterminate!
        final rowCheckboxes = find.bySemanticsLabel('Select row');
        expect(rowCheckboxes, findsNWidgets(3));
        await tester.tap(rowCheckboxes.first);
        await tester.pump();
        expect(selected.length, 1);
        expect(find.text('1 of 3 row(s) selected.'), findsOneWidget);

        final headerCheckbox = tester.widget<ShadCheckbox>(
          find.byWidgetPredicate(
            (w) => w is ShadCheckbox && w.semanticLabel == 'Select all',
          ),
        );
        expect(headerCheckbox.indeterminate, isTrue);

        // Tap Select all -> selects all 3 rows.
        await tester.tap(find.bySemanticsLabel('Select all'));
        await tester.pump();
        expect(selected.length, 3);
        expect(find.text('3 of 3 row(s) selected.'), findsOneWidget);

        // Tap Select all again -> deselects all rows.
        await tester.tap(find.bySemanticsLabel('Select all'));
        await tester.pump();
        expect(selected, isEmpty);
        expect(find.text('0 of 3 row(s) selected.'), findsOneWidget);

        // Trigger custom row action.
        await tester.tap(find.bySemanticsLabel('Action pay_2'));
        await tester.pump();
        expect(actionClickedId, 'pay_2');

        // Toggle column visibility: open Columns dropdown and hide Status.
        await tester.tap(find.text('Columns'));
        await tester.pump();
        expect(find.text('Toggle columns'), findsOneWidget);
        // Email is hideable: false so only Status & Amount appear in the menu.
        await tester.tap(
          find.descendant(
            of: find.byType(ShadDropdownMenuCheckboxItem),
            matching: find.text('Status'),
          ),
        );
        await tester.pump();
        // Close menu via trigger tap and verify Status column is gone.
        await tester.tap(find.text('Columns'));
        await tester.pump();
        expect(find.text('Status'), findsNothing);
        expect(find.text('Email'), findsOneWidget);
        expect(find.text('Amount'), findsOneWidget);
      },
    );

    testWidgets(
      'supports column header dropdown menu mode and RTL layout mirroring',
      (tester) async {
        ShadDataTableSortState? sortState;
        Map<String, bool> visibility = const {};

        await pumpShadApp(
          tester,
          SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: 680,
                child: ShadDataTable<_Payment>(
                  data: _samplePayments.take(3).toList(),
                  useColumnHeaderMenu: true,
                  onSortChanged: (s) => sortState = s,
                  onColumnVisibilityChanged: (v) => visibility = v,
                  columns: [
                    ShadDataColumn<_Payment>(
                      id: 'email',
                      header: 'Email',
                      accessor: (p) => p.email,
                      sortable: true,
                      hideable: true,
                    ),
                    ShadDataColumn<_Payment>(
                      id: 'status',
                      header: 'Status',
                      accessor: (p) => p.status,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        // Open header dropdown menu and choose Desc.
        await tester.tap(find.text('Email'));
        await tester.pump();
        expect(find.text('Asc'), findsOneWidget);
        expect(find.text('Desc'), findsOneWidget);
        expect(find.text('Hide'), findsOneWidget);

        await tester.tap(find.text('Desc'));
        await tester.pump();
        expect(
          sortState,
          const ShadDataTableSortState(
            columnId: 'email',
            direction: ShadSortDirection.descending,
          ),
        );

        // Open header dropdown menu and Hide the Email column.
        await tester.tap(find.text('Email'));
        await tester.pump();
        await tester.tap(find.text('Hide'));
        await tester.pump();
        expect(visibility['email'], isFalse);
        expect(find.text('Email'), findsNothing);

        // RTL layout verification: first column on the right, pagination arrows flip.
        await pumpShadApp(
          tester,
          SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: 680,
                child: ShadDataTable<_Payment>(
                  key: const ValueKey('rtl-data-table'),
                  data: _samplePayments.take(3).toList(),
                  columnsLabel: 'الأعمدة',
                  columns: [
                    ShadDataColumn<_Payment>(
                      id: 'email',
                      headerBuilder: (_) =>
                          const Text('البريد', key: ValueKey('rtl-dt-col1')),
                      accessor: (p) => p.email,
                    ),
                    ShadDataColumn<_Payment>(
                      id: 'amount',
                      headerBuilder: (_) =>
                          const Text('المبلغ', key: ValueKey('rtl-dt-col2')),
                      accessor: (p) => p.amount,
                    ),
                  ],
                ),
              ),
            ),
          ),
          textDirection: TextDirection.rtl,
        );

        final col1Rect = tester.getRect(
          find.byKey(const ValueKey('rtl-dt-col1')),
        );
        final col2Rect = tester.getRect(
          find.byKey(const ValueKey('rtl-dt-col2')),
        );
        expect(col1Rect.left, greaterThan(col2Rect.right - 1.0));

        // In RTL, Previous page icon is chevronRight and Next page icon is chevronLeft.
        final prevIcon = tester.widget<ShadIcon>(
          find.descendant(
            of: find.bySemanticsLabel('Go to previous page'),
            matching: find.byType(ShadIcon),
          ),
        );
        final nextIcon = tester.widget<ShadIcon>(
          find.descendant(
            of: find.bySemanticsLabel('Go to next page'),
            matching: find.byType(ShadIcon),
          ),
        );
        expect(prevIcon.icon, ShadIconData.chevronRight);
        expect(nextIcon.icon, ShadIconData.chevronLeft);
      },
    );

    testWidgets(
      'standalone ShadDataTableColumnHeader, ShadDataTableViewOptions, and ShadDataTablePagination work independently',
      (tester) async {
        ShadSortDirection? pickedDir;
        int? pickedPage;
        int? pickedSize;
        String? toggledCol;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 640,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  ShadDataTableColumnHeader(
                    title: 'Standalone Header',
                    sortDirection: ShadSortDirection.ascending,
                    onSort: (d) => pickedDir = d,
                  ),
                  ShadDataTableViewOptions(
                    columns: const [
                      ShadDataTableColumnOption(
                        id: 'col_a',
                        label: 'Column A',
                        visible: true,
                      ),
                    ],
                    onColumnVisibilityChanged: (id, _) => toggledCol = id,
                  ),
                  ShadDataTablePagination(
                    pageIndex: 1,
                    pageCount: 4,
                    pageSize: 10,
                    totalRows: 35,
                    selectedRowCount: 2,
                    onPageChanged: (p) => pickedPage = p,
                    onPageSizeChanged: (s) => pickedSize = s,
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Standalone Header'));
        await tester.pump();
        expect(pickedDir, ShadSortDirection.descending);

        await tester.tap(find.text('Columns'));
        await tester.pump();
        await tester.tap(find.text('Column A'));
        await tester.pump();
        expect(toggledCol, 'col_a');

        // Dismiss menu before interacting with pagination.
        await tester.tap(find.text('Columns'));
        await tester.pump();

        await tester.tap(find.bySemanticsLabel('Go to next page'));
        await tester.pump();
        expect(pickedPage, 2);

        await tester.tap(find.byType(ShadSelectTrigger));
        await tester.pump();
        await tester.tap(find.text('20'));
        await tester.pump();
        expect(pickedSize, 20);
      },
    );
  });
}
