import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';

import '../widgets/showcase_section.dart';

List<ShowcaseEntry> buildDataDatesChartsEntries() {
  return [
    ShowcaseEntry(
      id: 'calendar',
      title: 'Calendar',
      category: 'Data, Dates & Charts',
      description: 'Month/year dropdown calendar supporting single, multiple, and range modes.',
      builder: (_) => ShadCalendar(
        mode: ShadCalendarMode.single,
        captionLayout: ShadCalendarCaptionLayout.dropdown,
        defaultSelected: DateTime(2026, 12, 16),
        defaultMonth: DateTime(2026, 12, 1),
        bordered: true,
      ),
    ),
    ShowcaseEntry(
      id: 'carousel',
      title: 'Carousel',
      category: 'Data, Dates & Charts',
      description: 'Swipeable slide carousel with controller API and prev/next buttons.',
      builder: (_) => SizedBox(
        width: 320,
        child: ShadCarousel(
          opts: const ShadCarouselOptions(loop: true),
          children: [
            ShadCarouselContent(
              height: 120,
              gap: 8,
              children: [
                for (var i = 1; i <= 4; i++)
                  ShadCarouselItem(
                    child: ShadCard(
                      child: ShadCardContent(
                        child: Center(child: ShadH3('Slide $i')),
                      ),
                    ),
                  ),
              ],
            ),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                ShadCarouselPrevious(),
                ShadCarouselNext(),
              ],
            ),
          ],
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'chart',
      title: 'Chart',
      category: 'Data, Dates & Charts',
      description: 'Interactive Bar, Line, Area, and Pie/Donut charts with theme colors, tooltips, and legends.',
      builder: (_) => const _ChartShowcase(),
    ),
    ShowcaseEntry(
      id: 'data-table',
      title: 'Data Table',
      category: 'Data, Dates & Charts',
      description: 'Sorting, filtering, column visibility toggle, row selection, and pagination.',
      builder: (_) => ShadDataTable<Map<String, Object>>(
        data: const [
          {'id': '1', 'name': 'Kenji', 'status': 'Paid', 'amount': 316.0},
          {'id': '2', 'name': 'Abraham', 'status': 'Pending', 'amount': 242.0},
          {'id': '3', 'name': 'Monserrat', 'status': 'Paid', 'amount': 837.0},
          {'id': '4', 'name': 'Silas', 'status': 'Failed', 'amount': 874.0},
        ],
        selectable: true,
        filterable: true,
        showColumnVisibility: true,
        showPagination: true,
        defaultPageSize: 3,
        pageSizeOptions: const [3, 5, 10],
        columns: [
          ShadDataColumn<Map<String, Object>>(
            id: 'name',
            header: 'Customer',
            sortable: true,
            accessor: (r) => r['name'],
          ),
          ShadDataColumn<Map<String, Object>>(
            id: 'status',
            header: 'Status',
            sortable: true,
            accessor: (r) => r['status'],
          ),
          ShadDataColumn<Map<String, Object>>(
            id: 'amount',
            header: 'Amount',
            sortable: true,
            alignment: AlignmentDirectional.centerEnd,
            accessor: (r) => r['amount'],
            cellBuilder: (_, r) => Text('\$${r['amount']}'),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'date-picker',
      title: 'Date Picker',
      category: 'Data, Dates & Charts',
      description: 'Single, range, datetime, and natural-language ("tomorrow") date pickers.',
      builder: (_) => Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          ShadDatePicker(
            placeholder: 'Pick a date',
            onChanged: (_) {},
          ),
          ShadDateRangePicker(
            numberOfMonths: 1,
            placeholder: 'Pick date range',
            onChanged: (_) {},
          ),
          SizedBox(
            width: 240,
            child: ShadDateInputPicker(
              placeholder: 'Tomorrow or 2026-12-25',
              onChanged: (_) {},
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'resizable',
      title: 'Resizable',
      category: 'Data, Dates & Charts',
      description: 'Draggable & keyboard-accessible split panel groups.',
      builder: (context) {
        final theme = ShadTheme.of(context);
        return SizedBox(
          height: 130,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: theme.radii.borderRadiusMd,
              border: Border.all(color: theme.colors.border),
            ),
            child: const ShadResizablePanelGroup(
              direction: ShadResizableDirection.horizontal,
              children: [
                ShadResizablePanel(
                  defaultSize: 40,
                  minSize: 20,
                  child: Center(child: Text('Left Panel')),
                ),
                ShadResizableHandle(withHandle: true),
                ShadResizablePanel(
                  defaultSize: 60,
                  minSize: 25,
                  child: Center(child: Text('Right Panel')),
                ),
              ],
            ),
          ),
        );
      },
    ),
    ShowcaseEntry(
      id: 'table',
      title: 'Table',
      category: 'Data, Dates & Charts',
      description: 'Responsive table with header, body, footer, and caption.',
      builder: (_) => const ShadTable(
        bordered: true,
        caption: ShadTableCaption(child: Text('Recent invoices')),
        header: ShadTableHeader(
          children: [
            ShadTableRow(
              children: [
                ShadTableHead(child: Text('Invoice')),
                ShadTableHead(child: Text('Method')),
                ShadTableHead(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text('Amount'),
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
                ShadTableCell(child: Text('Credit Card')),
                ShadTableCell(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text('\$250.00'),
                ),
              ],
            ),
            ShadTableRow(
              children: [
                ShadTableCell(child: Text('INV002')),
                ShadTableCell(child: Text('Bank Transfer')),
                ShadTableCell(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text('\$150.00'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  ];
}

class _ChartShowcase extends StatefulWidget {
  const _ChartShowcase();

  @override
  State<_ChartShowcase> createState() => _ChartShowcaseState();
}

class _ChartShowcaseState extends State<_ChartShowcase> {
  String _chartType = 'bar';

  static const _data = [
    ShadChartDataPoint(label: 'Jan', values: {'desktop': 186, 'mobile': 80}),
    ShadChartDataPoint(label: 'Feb', values: {'desktop': 305, 'mobile': 200}),
    ShadChartDataPoint(label: 'Mar', values: {'desktop': 237, 'mobile': 120}),
    ShadChartDataPoint(label: 'Apr', values: {'desktop': 173, 'mobile': 190}),
  ];

  static const _config = {
    'desktop': ShadChartSeriesConfig(
      label: 'Desktop',
      lightColor: Color(0xFF2563EB),
      darkColor: Color(0xFF60A5FA),
    ),
    'mobile': ShadChartSeriesConfig(
      label: 'Mobile',
      color: Color(0xFF10B981),
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        ShadToggleGroup<String>(
          type: ShadToggleGroupType.single,
          variant: ShadToggleVariant.outline,
          value: _chartType,
          onChanged: (next) {
            if (next != null) setState(() => _chartType = next);
          },
          children: const [
            ShadToggleGroupItem(value: 'bar', child: Text('Bar')),
            ShadToggleGroupItem(value: 'line', child: Text('Line')),
            ShadToggleGroupItem(value: 'area', child: Text('Area')),
            ShadToggleGroupItem(value: 'pie', child: Text('Donut')),
          ],
        ),
        ShadChartContainer(
          height: 220,
          config: _config,
          child: switch (_chartType) {
            'line' => const ShadLineChart(
                data: _data,
                showTooltip: true,
                showLegend: true,
              ),
            'area' => const ShadAreaChart(
                data: _data,
                stacked: true,
                showTooltip: true,
                showLegend: true,
              ),
            'pie' => const ShadPieChart(
                slices: [
                  ShadPieChartSlice(key: 'desktop', value: 901),
                  ShadPieChartSlice(key: 'mobile', value: 590),
                ],
                innerRadiusRatio: 0.55,
                centerTitle: '1,491',
                centerSubtitle: 'Visitors',
                showTooltip: true,
                showLegend: true,
              ),
            _ => const ShadBarChart(
                data: _data,
                showTooltip: true,
                showLegend: true,
              ),
          },
        ),
      ],
    );
  }
}
