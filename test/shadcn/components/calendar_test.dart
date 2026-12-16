import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/calendar.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadDateRange', () {
    test('supports contains, duration, isComplete, copyWith, and equality', () {
      final r1 = ShadDateRange(
        start: DateTime(2025, 6, 10, 8, 0),
        end: DateTime(2025, 6, 15, 20, 0),
      );
      final r2 = ShadDateRange(
        start: DateTime(2025, 6, 10),
        end: DateTime(2025, 6, 15),
      );
      expect(r1, equals(r2));
      expect(r1.hashCode, equals(r2.hashCode));
      expect(r1.isComplete, isTrue);
      expect(r1.from, r1.start);
      expect(r1.to, r1.end);
      expect(r1.duration, const Duration(days: 5));
      expect(r1.contains(DateTime(2025, 6, 12)), isTrue);
      expect(r1.contains(DateTime(2025, 6, 9)), isFalse);
      expect(r1.contains(DateTime(2025, 6, 16)), isFalse);

      final partial = r1.copyWith(clearEnd: true);
      expect(partial.isComplete, isFalse);
      expect(partial.contains(DateTime(2025, 6, 10)), isTrue);
      expect(partial.contains(DateTime(2025, 6, 11)), isFalse);
    });
  });

  group('ShadCalendar', () {
    testWidgets('single mode selects/deselects dates and navigates months', (
      tester,
    ) async {
      final selectedEvents = <DateTime?>[];
      final monthEvents = <DateTime>[];

      await pumpShadApp(
        tester,
        Center(
          child: ShadCalendar(
            mode: ShadCalendarMode.single,
            defaultMonth: DateTime(2025, 6, 1),
            onSelect: selectedEvents.add,
            onMonthChange: monthEvents.add,
          ),
        ),
      );

      expect(find.text('June 2025'), findsOneWidget);

      // Select June 15.
      await tester.tap(find.text('15').first);
      await tester.pump();
      expect(selectedEvents, [DateTime(2025, 6, 15)]);

      // Tapping again deselects when required == false.
      await tester.tap(find.text('15').first);
      await tester.pump();
      expect(selectedEvents, [DateTime(2025, 6, 15), null]);

      // Navigate to next month (July 2025).
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pump();
      expect(find.text('July 2025'), findsOneWidget);
      expect(monthEvents.last, DateTime(2025, 7, 1));

      // Navigate back to previous month (June 2025).
      await tester.tap(find.bySemanticsLabel('Previous month'));
      await tester.pump();
      expect(find.text('June 2025'), findsOneWidget);
      expect(monthEvents.last, DateTime(2025, 6, 1));
    });

    testWidgets('multiple mode toggles multiple sorted dates', (tester) async {
      List<DateTime> current = const [];

      await pumpShadApp(
        tester,
        Center(
          child: ShadCalendar(
            mode: ShadCalendarMode.multiple,
            defaultMonth: DateTime(2025, 6, 1),
            showOutsideDays: false,
            onSelectMultiple: (dates) => current = dates,
          ),
        ),
      );

      await tester.tap(find.text('18'));
      await tester.pump();
      await tester.tap(find.text('10'));
      await tester.pump();
      expect(current, [DateTime(2025, 6, 10), DateTime(2025, 6, 18)]);

      // Toggle off June 10.
      await tester.tap(find.text('10'));
      await tester.pump();
      expect(current, [DateTime(2025, 6, 18)]);
    });

    testWidgets(
      'range mode supports multi-month view and range normalization',
      (tester) async {
        ShadDateRange? latestRange;

        await pumpShadApp(
          tester,
          Center(
            child: ShadCalendar(
              mode: ShadCalendarMode.range,
              defaultMonth: DateTime(2025, 6, 1),
              numberOfMonths: 2,
              showOutsideDays: false,
              onSelectRange: (r) => latestRange = r,
            ),
          ),
        );

        expect(find.text('June 2025'), findsOneWidget);
        expect(find.text('July 2025'), findsOneWidget);

        // Select start date: June 20.
        await tester.tap(find.text('20').first);
        await tester.pump();
        expect(latestRange, ShadDateRange(start: DateTime(2025, 6, 20)));

        // Select earlier end date: June 12 -> normalizes to [12, 20].
        await tester.tap(find.text('12').first);
        await tester.pump();
        expect(
          latestRange,
          ShadDateRange(
            start: DateTime(2025, 6, 12),
            end: DateTime(2025, 6, 20),
          ),
        );

        // Next click starts a fresh range on July 5 (second month).
        await tester.tap(find.text('5').last);
        await tester.pump();
        expect(latestRange, ShadDateRange(start: DateTime(2025, 7, 5)));
      },
    );

    testWidgets('captionLayout dropdown selects month and year', (
      tester,
    ) async {
      DateTime? lastMonth;

      await pumpShadApp(
        tester,
        Center(
          child: ShadCalendar(
            defaultMonth: DateTime(2025, 6, 1),
            captionLayout: ShadCalendarCaptionLayout.dropdown,
            startYear: 2020,
            endYear: 2028,
            onMonthChange: (m) => lastMonth = m,
          ),
        ),
      );

      expect(find.text('Jun'), findsOneWidget);
      expect(find.text('2025'), findsOneWidget);

      // Open month dropdown and pick Oct.
      await tester.tap(find.text('Jun'));
      await tester.pump();
      await tester.ensureVisible(find.text('Oct'));
      await tester.pump();
      await tester.tap(find.text('Oct'));
      await tester.pump();
      expect(lastMonth, DateTime(2025, 10, 1));
      expect(find.text('Oct'), findsOneWidget);

      // Open year dropdown and pick 2027.
      await tester.tap(find.text('2025'));
      await tester.pump();
      await tester.ensureVisible(find.text('2027'));
      await tester.pump();
      await tester.tap(find.text('2027'));
      await tester.pump();
      expect(lastMonth, DateTime(2027, 10, 1));
      expect(find.text('2027'), findsOneWidget);
    });

    testWidgets(
      'respects disabled calendar, disabledDates, bookedDates, minDate, maxDate, week numbers, presets, and custom dayBuilder',
      (tester) async {
        DateTime? picked;
        final bookedDay = DateTime(2025, 6, 14);
        final disabledDay = DateTime(2025, 6, 15);

        await pumpShadApp(
          tester,
          SingleChildScrollView(
            child: Center(
              child: ShadCalendar(
                defaultMonth: DateTime(2025, 6, 1),
                minDate: DateTime(2025, 6, 10),
                maxDate: DateTime(2025, 6, 25),
                disabledDates: [disabledDay],
                bookedDates: [bookedDay],
                showOutsideDays: false,
                showWeekNumbers: true,
                firstDayOfWeek: DateTime.monday,
                cellSize: 38.0,
                onSelect: (d) => picked = d,
                presets: [
                  ShadCalendarPreset(
                    label: 'Mid June',
                    date: DateTime(2025, 6, 18),
                  ),
                ],
                dayBuilder: (context, date, state) {
                  return ShadCalendarDayButton(
                    date: date,
                    onPressed: state.onSelect,
                    selected: state.selected,
                    booked: state.booked,
                    disabled: state.disabled,
                    cellSize: state.cellSize,
                    focusNode: state.focusNode,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${date.day}'),
                        const Text('\$99', style: TextStyle(fontSize: 8)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );

        // Monday first weekday header check: Mo appears before Su.
        final moRect = tester.getRect(find.text('Mo'));
        final suRect = tester.getRect(find.text('Su'));
        expect(moRect.left, lessThan(suRect.left));

        // ISO week number 23 is visible for June 2025.
        expect(find.text('23'), findsWidgets);

        // Custom dayBuilder content renders.
        expect(find.text('\$99'), findsWidgets);

        // Out-of-range (June 5), disabled (June 15), and booked (June 14) ignore taps.
        await tester.tap(find.text('5').first);
        await tester.pump();
        expect(picked, isNull);

        await tester.tap(find.text('14').first);
        await tester.pump();
        expect(picked, isNull);

        await tester.tap(find.text('15').first);
        await tester.pump();
        expect(picked, isNull);

        // Valid day June 16 works.
        await tester.tap(find.text('16').first);
        await tester.pump();
        expect(picked, DateTime(2025, 6, 16));

        // Preset button selects June 18.
        await tester.tap(find.text('Mid June'));
        await tester.pump();
        expect(picked, DateTime(2025, 6, 18));

        // Entirely disabled calendar ignores taps.
        DateTime? disabledPicked;
        await pumpShadApp(
          tester,
          Center(
            child: ShadCalendar(
              disabled: true,
              defaultMonth: DateTime(2025, 6, 1),
              showOutsideDays: false,
              onSelect: (d) => disabledPicked = d,
            ),
          ),
        );
        await tester.tap(find.text('12'));
        await tester.pump();
        expect(disabledPicked, isNull);
      },
    );

    testWidgets(
      'supports keyboard navigation (Arrow/Page/Enter) and RTL mirroring',
      (tester) async {
        DateTime? picked;

        await pumpShadApp(
          tester,
          Center(
            child: ShadCalendar(
              defaultMonth: DateTime(2025, 6, 1),
              defaultSelected: DateTime(2025, 6, 10),
              showOutsideDays: false,
              onSelect: (d) => picked = d,
            ),
          ),
        );

        // Focus day 10 by tapping or requesting focus, then arrow right -> 11, arrow down -> 18, Enter selects 18.
        final day10 = find.byWidgetPredicate(
          (w) =>
              w is ShadCalendarDayButton &&
              w.date.year == 2025 &&
              w.date.month == 6 &&
              w.date.day == 10,
        );
        final day10Button = tester.widget<ShadCalendarDayButton>(day10);
        day10Button.focusNode!.requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(picked, DateTime(2025, 6, 18));

        // PageDown jumps to July 2025.
        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pump();
        expect(find.text('July 2025'), findsOneWidget);

        // RTL test: weekdays flow right-to-left and navigation icons flip.
        DateTime? rtlPicked;
        await pumpShadApp(
          tester,
          Center(
            child: ShadCalendar(
              key: const ValueKey('rtl-calendar'),
              defaultMonth: DateTime(2025, 6, 1),
              defaultSelected: DateTime(2025, 6, 10),
              showOutsideDays: false,
              onSelect: (d) => rtlPicked = d,
            ),
          ),
          textDirection: TextDirection.rtl,
        );

        final rtlSu = tester.getRect(find.text('Su'));
        final rtlSa = tester.getRect(find.text('Sa'));
        expect(rtlSu.left, greaterThan(rtlSa.right - 1.0));

        // In RTL, Previous month button is on the right and uses chevronRight.
        final prevFinder = find.bySemanticsLabel('Previous month');
        final nextFinder = find.bySemanticsLabel('Next month');
        expect(
          tester.getRect(prevFinder).left,
          greaterThan(tester.getRect(nextFinder).right - 1.0),
        );
        final prevIcon = tester.widget<ShadIcon>(
          find.descendant(of: prevFinder, matching: find.byType(ShadIcon)),
        );
        expect(prevIcon.icon, ShadIconData.chevronRight);

        // In RTL, ArrowLeft moves forward +1 day (10 -> 11).
        final rtlDay10 = tester.widget<ShadCalendarDayButton>(
          find.byWidgetPredicate(
            (w) =>
                w is ShadCalendarDayButton &&
                w.date.year == 2025 &&
                w.date.month == 6 &&
                w.date.day == 10,
          ),
        );
        rtlDay10.focusNode!.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(rtlPicked, DateTime(2025, 6, 11));
      },
    );

    testWidgets(
      'renders cleanly in dark theme and booked dates have lineThrough',
      (tester) async {
        await pumpShadApp(
          tester,
          Center(
            child: ShadCalendar(
              defaultMonth: DateTime(2025, 6, 1),
              bookedDates: [DateTime(2025, 6, 14)],
              showOutsideDays: false,
            ),
          ),
          theme: const ShadThemeData.dark(),
        );

        final day14 = find.byWidgetPredicate(
          (w) => w is ShadCalendarDayButton && w.date.day == 14 && w.booked,
        );
        expect(day14, findsOneWidget);
        final defaultStyle = tester.widget<DefaultTextStyle>(
          find
              .descendant(of: day14, matching: find.byType(DefaultTextStyle))
              .first,
        );
        expect(defaultStyle.style.decoration, TextDecoration.lineThrough);
      },
    );
  });
}
