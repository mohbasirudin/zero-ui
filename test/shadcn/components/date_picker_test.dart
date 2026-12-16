import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/calendar.dart';
import 'package:zero_ui/shadcn/components/date_picker.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('shadParseDate', () {
    final ref = DateTime(2025, 6, 10); // Tuesday

    test('parses ISO, US numeric, and named month formats and rejects invalid dates', () {
      expect(shadParseDate('2025-06-01', now: ref), DateTime(2025, 6, 1));
      expect(shadParseDate('2025/12/25', now: ref), DateTime(2025, 12, 25));
      expect(shadParseDate('06/15/2025', now: ref), DateTime(2025, 6, 15));
      expect(shadParseDate('June 01, 2025', now: ref), DateTime(2025, 6, 1));
      expect(shadParseDate('1st Jun 2025', now: ref), DateTime(2025, 6, 1));
      expect(shadParseDate('2025-02-30', now: ref), isNull);
      expect(shadParseDate('not a date', now: ref), isNull);
      expect(shadParseDate('', now: ref), isNull);
    });

    test('parses natural-language relative date expressions', () {
      expect(shadParseDate('today', now: ref), DateTime(2025, 6, 10));
      expect(shadParseDate('tomorrow', now: ref), DateTime(2025, 6, 11));
      expect(shadParseDate('yesterday', now: ref), DateTime(2025, 6, 9));
      expect(shadParseDate('In 2 days', now: ref), DateTime(2025, 6, 12));
      expect(shadParseDate('3 days ago', now: ref), DateTime(2025, 6, 7));
      expect(shadParseDate('in a week', now: ref), DateTime(2025, 6, 17));
      expect(shadParseDate('next week', now: ref), DateTime(2025, 6, 17));
      expect(shadParseDate('last month', now: ref), DateTime(2025, 5, 10));
      expect(shadParseDate('next monday', now: ref), DateTime(2025, 6, 16));
      expect(shadParseDate('last friday', now: ref), DateTime(2025, 6, 6));
    });
  });

  group('ShadDatePicker', () {
    testWidgets(
      'opens popover, selects date, supports presets, clearable, disabled, invalid, and RTL',
      (tester) async {
        final changes = <DateTime?>[];
        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                ShadDatePicker(
                  key: const ValueKey('primary-picker'),
                  placeholder: 'Pick a date',
                  clearable: true,
                  defaultValue: DateTime(2025, 6, 10),
                  onChanged: changes.add,
                  presets: [
                    ShadCalendarPreset(
                      label: 'Jun 20',
                      date: DateTime(2025, 6, 20),
                    ),
                  ],
                ),
                const ShadDatePicker(
                  key: ValueKey('disabled-picker'),
                  disabled: true,
                  placeholder: 'Disabled picker',
                ),
                const ShadDatePicker(
                  key: ValueKey('invalid-picker'),
                  invalid: true,
                  placeholder: 'Invalid picker',
                ),
              ],
            ),
          ),
          theme: theme,
        );

        expect(find.text('June 10, 2025'), findsOneWidget);

        // Clearable button clears to null without opening calendar.
        await tester.tap(find.bySemanticsLabel('Clear date'));
        await tester.pump();
        expect(changes, [null]);
        expect(find.text('Pick a date'), findsOneWidget);
        expect(find.byType(ShadCalendar), findsNothing);

        // Tap trigger to open calendar popover and select preset.
        await tester.tap(find.text('Pick a date'));
        await tester.pump();
        expect(find.byType(ShadCalendar), findsOneWidget);

        await tester.tap(find.text('Jun 20'));
        await tester.pump();
        expect(changes.last, DateTime(2025, 6, 20));
        expect(find.text('June 20, 2025'), findsOneWidget);
        expect(find.byType(ShadCalendar), findsNothing);

        // Disabled picker ignores tap.
        await tester.tap(find.text('Disabled picker'));
        await tester.pump();
        expect(find.byType(ShadCalendar), findsNothing);

        // Invalid picker has destructive border.
        final invalidContainer = tester.widget<AnimatedContainer>(
          find
              .descendant(
                of: find.byKey(const ValueKey('invalid-picker')),
                matching: find.byType(AnimatedContainer),
              )
              .first,
        );
        expect(
          ((invalidContainer.decoration! as BoxDecoration).border! as Border)
              .top
              .color,
          theme.colors.destructive,
        );

        // RTL alignment mirrors popover to start (right) edge.
        await pumpShadApp(
          tester,
          const Center(
            child: ShadDatePicker(
              key: ValueKey('rtl-date-picker'),
              defaultOpen: true,
              placeholder: 'اختر تاريخًا',
            ),
          ),
          textDirection: TextDirection.rtl,
        );
        final triggerRect = tester.getRect(
          find.byKey(const ValueKey('rtl-date-picker')),
        );
        final calRect = tester.getRect(find.byType(ShadCalendar));
        expect(calRect.right, closeTo(triggerRect.right, 2.0));
      },
    );
  });

  group('ShadDateRangePicker', () {
    testWidgets(
      'shows 2 months by default, selects range, supports presets and clearable',
      (tester) async {
        ShadDateRange? range;

        await pumpShadApp(
          tester,
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 24.0),
              child: ShadDateRangePicker(
                defaultValue: ShadDateRange(
                  start: DateTime(2025, 6, 5),
                  end: DateTime(2025, 6, 15),
                ),
                clearable: true,
                onChanged: (r) => range = r,
                presets: [
                  ShadCalendarPreset(
                    label: 'First Week',
                    range: ShadDateRange(
                      start: DateTime(2025, 6, 1),
                      end: DateTime(2025, 6, 7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Jun 05, 2025 - Jun 15, 2025'), findsOneWidget);

        // Open popover and verify 2 months rendered side-by-side.
        await tester.tap(find.text('Jun 05, 2025 - Jun 15, 2025'));
        await tester.pump();
        expect(find.text('June 2025'), findsOneWidget);
        expect(find.text('July 2025'), findsOneWidget);

        // Tap preset.
        await tester.tap(find.text('First Week'));
        await tester.pump();
        expect(
          range,
          ShadDateRange(start: DateTime(2025, 6, 1), end: DateTime(2025, 6, 7)),
        );
        expect(find.text('Jun 01, 2025 - Jun 07, 2025'), findsOneWidget);

        // Close via Escape, then clear via clear button.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.tap(find.bySemanticsLabel('Clear date range'));
        await tester.pump();
        expect(range, isNull);
        expect(find.text('Pick a date range'), findsOneWidget);
      },
    );
  });

  group('ShadDateTimePicker', () {
    testWidgets(
      'combines date picker with hour/minute/second inputs and arrow stepping',
      (tester) async {
        DateTime? latest;

        await pumpShadApp(
          tester,
          Center(
            child: ShadDateTimePicker(
              dateLabel: 'Date',
              timeLabel: 'Time',
              defaultValue: DateTime(2025, 6, 10, 10, 30, 15),
              onChanged: (dt) => latest = dt,
            ),
          ),
        );

        expect(find.text('Date'), findsOneWidget);
        expect(find.text('Time'), findsOneWidget);
        expect(find.text('June 10, 2025'), findsOneWidget);

        // Edit hours input to 14.
        final hourField = find.descendant(
          of: find.bySemanticsLabel('Hours'),
          matching: find.byType(EditableText),
        );
        await tester.enterText(hourField, '14');
        await tester.pump();
        expect(latest, DateTime(2025, 6, 10, 14, 30, 15));

        // ArrowUp on minutes increments 30 -> 31.
        final minField = find.descendant(
          of: find.bySemanticsLabel('Minutes'),
          matching: find.byType(EditableText),
        );
        await tester.tap(minField);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        expect(latest, DateTime(2025, 6, 10, 14, 31, 15));

        // Without seconds: Seconds input is hidden.
        await pumpShadApp(
          tester,
          const Center(child: ShadDateTimePicker(showSeconds: false)),
        );
        expect(find.bySemanticsLabel('Seconds'), findsNothing);
      },
    );
  });

  group('ShadDateInputPicker', () {
    testWidgets(
      'parses typed natural-language and ISO dates, opens popover on ArrowDown, and syncs calendar selection',
      (tester) async {
        DateTime? parsed;

        await pumpShadApp(
          tester,
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 24.0),
              child: ShadDateInputPicker(
                placeholder: 'Tomorrow or ISO date',
                clearable: true,
                onChanged: (d) => parsed = d,
                helperTextBuilder: (context, date) => Text(
                  date != null
                      ? 'Scheduled: ${shadFormatDate(date)}'
                      : 'No date',
                ),
              ),
            ),
          ),
        );

        expect(find.text('No date'), findsOneWidget);

        // Type ISO date -> parses and updates helper text.
        await tester.enterText(find.byType(EditableText), '2025-07-04');
        await tester.pump();
        expect(parsed, DateTime(2025, 7, 4));
        expect(find.text('Scheduled: July 04, 2025'), findsOneWidget);

        // Type natural language ("tomorrow").
        final now = DateTime.now();
        final tomorrow = DateTime(now.year, now.month, now.day + 1);
        await tester.enterText(find.byType(EditableText), 'tomorrow');
        await tester.pump();
        expect(parsed, tomorrow);

        // ArrowDown opens calendar popover.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(find.byType(ShadCalendar), findsOneWidget);

        // Escape closes popover.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(find.byType(ShadCalendar), findsNothing);

        // Open via calendar icon button and select day 15.
        await tester.enterText(find.byType(EditableText), '2025-06-01');
        await tester.pump();
        await tester.tap(find.bySemanticsLabel('Select date'));
        await tester.pump();
        expect(find.text('Jun'), findsOneWidget);
        await tester.tap(find.text('15').first);
        await tester.pump();
        expect(parsed, DateTime(2025, 6, 15));
        expect(find.byType(ShadCalendar), findsNothing);

        // Clear button clears both text and date.
        await tester.tap(find.bySemanticsLabel('Clear date'));
        await tester.pump();
        expect(parsed, isNull);
        expect(find.text('No date'), findsOneWidget);
      },
    );
  });
}
