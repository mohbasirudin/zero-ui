import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/chart.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  const sampleData = <ShadChartDataPoint>[
    ShadChartDataPoint(label: 'Jan', values: {'desktop': 186, 'mobile': 80}),
    ShadChartDataPoint(label: 'Feb', values: {'desktop': 305, 'mobile': 200}),
    ShadChartDataPoint(label: 'Mar', values: {'desktop': 237, 'mobile': 120}),
    ShadChartDataPoint(label: 'Apr', values: {'desktop': 73, 'mobile': 190}),
  ];

  const sampleConfig = <String, ShadChartSeriesConfig>{
    'desktop': ShadChartSeriesConfig(
      label: 'Desktop',
      lightColor: Color(0xFF2563EB),
      darkColor: Color(0xFF60A5FA),
    ),
    'mobile': ShadChartSeriesConfig(label: 'Mobile', color: Color(0xFF10B981)),
  };

  group('ShadChartConfig & ShadChartContainer', () {
    testWidgets(
      'resolves lightColor vs darkColor automatically from ShadTheme',
      (tester) async {
        Color? lightResolved;
        Color? darkResolved;

        await pumpShadApp(
          tester,
          ShadChartContainer(
            config: sampleConfig,
            minHeight: 200,
            child: Builder(
              builder: (context) {
                lightResolved = ShadChartContainer.resolveSeriesColor(
                  context,
                  'desktop',
                );
                return const SizedBox();
              },
            ),
          ),
          theme: const ShadThemeData.light(),
        );

        await pumpShadApp(
          tester,
          ShadChartContainer(
            config: sampleConfig,
            minHeight: 200,
            child: Builder(
              builder: (context) {
                darkResolved = ShadChartContainer.resolveSeriesColor(
                  context,
                  'desktop',
                );
                return const SizedBox();
              },
            ),
          ),
          theme: const ShadThemeData.dark(),
        );

        expect(lightResolved, const Color(0xFF2563EB));
        expect(darkResolved, const Color(0xFF60A5FA));
      },
    );

    testWidgets(
      'renders ShadChartTooltipContent with indicators, formatter, and hide flags',
      (tester) async {
        await pumpShadApp(
          tester,
          Center(
            child: ShadChartContainer(
              config: sampleConfig,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ShadChartTooltip(
                    label: 'January',
                    indicator: ShadChartTooltipIndicator.dot,
                    items: [
                      ShadChartTooltipItem(key: 'desktop', value: 12486),
                      ShadChartTooltipItem(key: 'mobile', value: 80),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ShadChartTooltipContent(
                    label: 'Views',
                    indicator: ShadChartTooltipIndicator.dashed,
                    hideLabel: true,
                    hideIndicator: false,
                    formatter: (k, v) => '\$${v.toStringAsFixed(0)}',
                    items: const [
                      ShadChartTooltipItem(key: 'desktop', value: 500),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const ShadChartTooltipContent(
                    label: 'Line Style',
                    indicator: ShadChartTooltipIndicator.line,
                    items: [ShadChartTooltipItem(key: 'mobile', value: 42)],
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('January'), findsOneWidget);
        expect(find.text('Desktop'), findsNWidgets(2));
        expect(find.text('12,486'), findsOneWidget);
        expect(find.text('Mobile'), findsNWidgets(2));
        expect(find.text('80'), findsOneWidget);
        expect(find.text('Views'), findsNothing); // hideLabel: true
        expect(find.text('\$500'), findsOneWidget);
        expect(find.text('Line Style'), findsOneWidget);
        expect(find.text('42'), findsOneWidget);
      },
    );

    testWidgets(
      'renders ShadChartLegend and ShadChartLegendContent with icons and hideIcon',
      (tester) async {
        const iconConfig = <String, ShadChartSeriesConfig>{
          'desktop': ShadChartSeriesConfig(
            label: 'Desktop Users',
            icon: ShadIcon(ShadIconData.globe),
            color: Color(0xFF2563EB),
          ),
          'mobile': ShadChartSeriesConfig(
            label: 'Mobile Users',
            color: Color(0xFF10B981),
          ),
        };

        await pumpShadApp(
          tester,
          const Center(
            child: ShadChartContainer(
              config: iconConfig,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShadChartLegend(
                    verticalAlign: ShadChartLegendAlign.top,
                    gap: 20,
                  ),
                  ShadChartLegendContent(hideIcon: true, keys: ['desktop']),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Desktop Users'), findsNWidgets(2));
        expect(find.text('Mobile Users'), findsOneWidget);
        expect(
          find.byType(ShadIcon),
          findsOneWidget,
        ); // hidden in second legend
      },
    );
  });

  group('ShadBarChart', () {
    testWidgets(
      'renders grouped bar chart with legend and displays tooltip on tap and hover',
      (tester) async {
        int? activeIdx;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 400,
              height: 280,
              child: ShadChartContainer(
                config: sampleConfig,
                height: 280,
                child: ShadBarChart(
                  data: sampleData,
                  seriesKeys: const ['desktop', 'mobile'],
                  showGrid: true,
                  showXAxis: true,
                  showYAxis: true,
                  showTooltip: true,
                  showLegend: true,
                  onActiveIndexChanged: (i) => activeIdx = i,
                ),
              ),
            ),
          ),
        );

        // Legend displays configured series labels.
        expect(find.text('Desktop'), findsOneWidget);
        expect(find.text('Mobile'), findsOneWidget);
        expect(find.byType(ShadChartTooltipContent), findsNothing);

        // Tap inside the chart plot area -> pins tooltip readout.
        final chartRect = tester.getRect(find.byType(ShadBarChart));
        await tester.tapAt(Offset(chartRect.left + 80, chartRect.center.dy));
        await tester.pump();

        expect(activeIdx, isNotNull);
        expect(find.byType(ShadChartTooltipContent), findsOneWidget);

        // Hover over another bar column -> updates tooltip readout.
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        await mouse.moveTo(Offset(chartRect.right - 60, chartRect.center.dy));
        await tester.pump();
        expect(activeIdx, 3);
        expect(find.text('Apr'), findsOneWidget);
        expect(find.text('73'), findsOneWidget);
      },
    );

    testWidgets(
      'renders stacked, horizontal, and RTL bar charts without error',
      (tester) async {
        await pumpShadApp(
          tester,
          const Center(
            child: SizedBox(
              width: 360,
              height: 240,
              child: ShadChartContainer(
                config: sampleConfig,
                aspectRatio: 1.5,
                child: ShadBarChart(
                  data: sampleData,
                  stacked: true,
                  horizontal: true,
                  barRadius: 6,
                  initialActiveIndex: 1,
                ),
              ),
            ),
          ),
          textDirection: TextDirection.rtl,
        );

        expect(find.byType(ShadBarChart), findsOneWidget);
        expect(find.text('Feb'), findsOneWidget);
        expect(find.text('305'), findsOneWidget);
      },
    );
  });

  group('ShadLineChart', () {
    testWidgets(
      'renders curved and linear line charts with tooltip and legend',
      (tester) async {
        await pumpShadApp(
          tester,
          const Center(
            child: SizedBox(
              width: 380,
              height: 260,
              child: ShadChartContainer(
                config: sampleConfig,
                height: 260,
                child: ShadLineChart(
                  data: sampleData,
                  seriesKeys: ['desktop', 'mobile'],
                  curved: true,
                  showDots: true,
                  strokeWidth: 2.5,
                  showGrid: true,
                  showXAxis: true,
                  showYAxis: true,
                  showTooltip: true,
                  showLegend: true,
                  initialActiveIndex: 2,
                ),
              ),
            ),
          ),
        );

        expect(find.byType(ShadLineChart), findsOneWidget);
        expect(find.text('Mar'), findsOneWidget);
        expect(find.text('237'), findsOneWidget);
        expect(find.text('120'), findsOneWidget);
        expect(find.byType(ShadChartLegendContent), findsOneWidget);
      },
    );
  });

  group('ShadAreaChart', () {
    testWidgets('renders stacked area chart with legend and tap tooltip', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 380,
            height: 260,
            child: ShadChartContainer(
              config: sampleConfig,
              height: 260,
              child: ShadAreaChart(
                data: sampleData,
                seriesKeys: ['desktop', 'mobile'],
                stacked: true,
                curved: true,
                fillOpacity: 0.4,
                showGrid: true,
                showXAxis: true,
                showYAxis: true,
                showTooltip: true,
                showLegend: true,
              ),
            ),
          ),
        ),
        theme: const ShadThemeData.dark(),
      );

      expect(find.byType(ShadAreaChart), findsOneWidget);
      expect(find.byType(ShadChartLegendContent), findsOneWidget);

      final rect = tester.getRect(find.byType(ShadAreaChart));
      await tester.tapAt(Offset(rect.center.dx, rect.center.dy));
      await tester.pump();
      expect(find.byType(ShadChartTooltipContent), findsOneWidget);
    });
  });

  group('ShadPieChart', () {
    testWidgets(
      'renders donut chart with center title/subtitle, legend, and slice tap tooltip',
      (tester) async {
        const browserConfig = <String, ShadChartSeriesConfig>{
          'chrome': ShadChartSeriesConfig(
            label: 'Chrome',
            color: Color(0xFFF54A00),
          ),
          'safari': ShadChartSeriesConfig(
            label: 'Safari',
            color: Color(0xFF009689),
          ),
          'firefox': ShadChartSeriesConfig(
            label: 'Firefox',
            color: Color(0xFF104E64),
          ),
        };

        const slices = <ShadPieChartSlice>[
          ShadPieChartSlice(key: 'chrome', value: 275),
          ShadPieChartSlice(key: 'safari', value: 200),
          ShadPieChartSlice(key: 'firefox', value: 187),
        ];

        int? activeSlice;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 320,
              height: 280,
              child: ShadChartContainer(
                config: browserConfig,
                height: 280,
                child: ShadPieChart(
                  slices: slices,
                  innerRadiusRatio: 0.55,
                  centerTitle: '662',
                  centerSubtitle: 'Visitors',
                  showTooltip: true,
                  showLegend: true,
                  onActiveIndexChanged: (i) => activeSlice = i,
                ),
              ),
            ),
          ),
        );

        expect(find.text('662'), findsOneWidget);
        expect(find.text('Visitors'), findsOneWidget);
        expect(find.text('Chrome'), findsOneWidget);
        expect(find.text('Safari'), findsOneWidget);
        expect(find.text('Firefox'), findsOneWidget);

        // Tap inside the top-right quadrant of the donut ring (Chrome slice).
        final pieRect = tester.getRect(
          find.descendant(
            of: find.byType(ShadPieChart),
            matching: find.byType(CustomPaint),
          ),
        );
        final tapPoint = Offset(
          pieRect.center.dx + pieRect.shortestSide * 0.35,
          pieRect.center.dy - pieRect.shortestSide * 0.2,
        );
        await tester.tapAt(tapPoint);
        await tester.pump();

        expect(activeSlice, 0);
        expect(find.byType(ShadChartTooltipContent), findsOneWidget);
        expect(find.text('275'), findsOneWidget);
      },
    );

    testWidgets(
      'supports data-based solid pie chart and handles empty data gracefully',
      (tester) async {
        await pumpShadApp(
          tester,
          const Center(
            child: SizedBox(
              width: 300,
              height: 220,
              child: ShadChartContainer(
                config: sampleConfig,
                child: ShadPieChart(
                  data: [
                    ShadChartDataPoint(
                      label: 'Traffic',
                      values: {'desktop': 300, 'mobile': 150},
                    ),
                  ],
                  initialActiveIndex: 0,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Desktop'), findsOneWidget);
        expect(find.text('300'), findsOneWidget);

        // Empty data should render cleanly without throwing.
        await pumpShadApp(
          tester,
          const Center(
            child: SizedBox(
              width: 300,
              height: 220,
              child: ShadChartContainer(
                config: sampleConfig,
                child: Column(
                  children: [
                    Expanded(child: ShadBarChart(data: [])),
                    Expanded(child: ShadLineChart(data: [])),
                    Expanded(child: ShadAreaChart(data: [])),
                    Expanded(child: ShadPieChart(slices: [])),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(find.byType(ShadBarChart), findsOneWidget);
        expect(find.byType(ShadPieChart), findsOneWidget);
      },
    );
  });
}
