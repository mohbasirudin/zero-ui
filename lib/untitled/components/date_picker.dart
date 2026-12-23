import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_portal.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import 'buttons.dart';
import 'inputs.dart';

// ---------------------------------------------------------------------------
// Date helpers
// ---------------------------------------------------------------------------

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool _sameDay(DateTime? a, DateTime? b) =>
    a != null &&
    b != null &&
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day;

DateTime _addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

DateTime _addMonths(DateTime d, int months) {
  final first = DateTime(d.year, d.month + months);
  final last = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(first.year, first.month, math.min(d.day, last));
}

DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

int _monthIndex(DateTime d) => d.year * 12 + d.month - 1;

/// Column of [d] in a week starting on [firstDayOfWeek] (1 = Monday …
/// 7 = Sunday, as in [DateTime.weekday]).
int _column(DateTime d, int firstDayOfWeek) => (d.weekday - firstDayOfWeek) % 7;

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const _weekdayNames = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

/// Width of a 7-column grid of 40px day cells.
const double _kGridWidth = 280;

/// Formats a date as "Jan 6, 2025".
String uuiFormatDate(DateTime d) =>
    '${_monthNames[d.month - 1].substring(0, 3)} ${d.day}, ${d.year}';

String _formatMonth(DateTime d) => '${_monthNames[d.month - 1]} ${d.year}';

String _formatInput(DateTime d) =>
    '${d.month.toString().padLeft(2, '0')}/'
    '${d.day.toString().padLeft(2, '0')}/${d.year}';

DateTime? _parseInput(String text) {
  final m = RegExp(r'^\s*(\d{1,2})\s*/\s*(\d{1,2})\s*/\s*(\d{4})\s*$')
      .firstMatch(text);
  if (m == null) return null;
  final month = int.parse(m[1]!), day = int.parse(m[2]!);
  final year = int.parse(m[3]!);
  final d = DateTime(year, month, day);
  return d.month == month && d.day == day ? d : null;
}

/// An inclusive range of dates.
@immutable
class UuiDateRange {
  const UuiDateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  bool contains(DateTime d) {
    final day = _dateOnly(d);
    return !day.isBefore(_dateOnly(start)) && !day.isAfter(_dateOnly(end));
  }

  @override
  bool operator ==(Object other) =>
      other is UuiDateRange &&
      _sameDay(other.start, start) &&
      _sameDay(other.end, end);

  @override
  int get hashCode => Object.hash(
    start.year,
    start.month,
    start.day,
    end.year,
    end.month,
    end.day,
  );

  @override
  String toString() => '${uuiFormatDate(start)} – ${uuiFormatDate(end)}';
}

/// A named date range shown as a shortcut in [UuiDateRangePicker].
@immutable
class UuiDateRangePreset {
  const UuiDateRangePreset(this.label, this.range);

  final String label;
  final UuiDateRange range;
}

/// The presets used by Untitled UI's date range picker: Today, Yesterday,
/// This / Last week, This / Last month, This / Last year and All time.
List<UuiDateRangePreset> uuiDefaultDateRangePresets({
  DateTime? now,
  int firstDayOfWeek = DateTime.sunday,
}) {
  final today = _dateOnly(now ?? DateTime.now());
  final weekStart = _addDays(today, -_column(today, firstDayOfWeek));
  final weekEnd = _addDays(weekStart, 6);
  final monthStart = DateTime(today.year, today.month);
  final monthEnd = DateTime(today.year, today.month + 1, 0);
  return [
    UuiDateRangePreset('Today', UuiDateRange(today, today)),
    UuiDateRangePreset(
      'Yesterday',
      UuiDateRange(_addDays(today, -1), _addDays(today, -1)),
    ),
    UuiDateRangePreset('This week', UuiDateRange(weekStart, weekEnd)),
    UuiDateRangePreset(
      'Last week',
      UuiDateRange(_addDays(weekStart, -7), _addDays(weekEnd, -7)),
    ),
    UuiDateRangePreset('This month', UuiDateRange(monthStart, monthEnd)),
    UuiDateRangePreset(
      'Last month',
      UuiDateRange(
        DateTime(today.year, today.month - 1),
        DateTime(today.year, today.month, 0),
      ),
    ),
    UuiDateRangePreset(
      'This year',
      UuiDateRange(DateTime(today.year), DateTime(today.year, 12, 31)),
    ),
    UuiDateRangePreset(
      'Last year',
      UuiDateRange(DateTime(today.year - 1), DateTime(today.year - 1, 12, 31)),
    ),
    UuiDateRangePreset('All time', UuiDateRange(DateTime(2000), today)),
  ];
}

// ---------------------------------------------------------------------------
// Calendars
// ---------------------------------------------------------------------------

/// Untitled UI `Calendar`: a single-date month calendar with a date input and
/// a "Today" button.
///
/// Keyboard: arrow keys move the focused day, Page Up / Page Down change the
/// month (with Shift, the year), Home / End jump to the start / end of the
/// week, Enter or Space selects.
class UuiCalendar extends StatelessWidget {
  const UuiCalendar({
    super.key,
    required this.value,
    required this.onChanged,
    this.highlightedDates = const [],
    this.minDate,
    this.maxDate,
    this.isDateDisabled,
    this.firstDayOfWeek = DateTime.sunday,
    this.showInputRow = true,
    this.extra,
  });

  final DateTime? value;
  final ValueChanged<DateTime>? onChanged;

  /// Dates marked with a small brand dot (today is always marked).
  final List<DateTime> highlightedDates;
  final DateTime? minDate;
  final DateTime? maxDate;
  final bool Function(DateTime date)? isDateDisabled;

  /// First day of the week, as a [DateTime.weekday] value.
  final int firstDayOfWeek;

  /// Show the date input and "Today" button below the header.
  final bool showInputRow;

  /// Custom content between the header and the grid; replaces the input row.
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return _CalendarView(
      range: false,
      selected: value,
      onDateSelected: onChanged,
      highlightedDates: highlightedDates,
      minDate: minDate,
      maxDate: maxDate,
      isDateDisabled: isDateDisabled,
      firstDayOfWeek: firstDayOfWeek,
      months: 1,
      extras: (context, state) => [
        if (extra != null)
          extra!
        else if (showInputRow)
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: _DateInput(
                  value: value,
                  onChanged: onChanged == null
                      ? null
                      : (d) {
                          onChanged!(d);
                          state.focusDate(d);
                        },
                ),
              ),
              UuiButton(
                size: UuiButtonSize.sm,
                color: UuiButtonColor.secondary,
                onPressed: onChanged == null
                    ? null
                    : () {
                        final today = _dateOnly(DateTime.now());
                        onChanged!(today);
                        state.focusDate(today);
                      },
                child: const Text('Today'),
              ),
            ],
          ),
      ],
    );
  }
}

/// Untitled UI `RangeCalendar`: selects a start and end date. Shows two
/// months side by side on wide screens (≥ 768px) and one month with date
/// inputs and preset shortcuts on narrow screens.
class UuiRangeCalendar extends StatelessWidget {
  const UuiRangeCalendar({
    super.key,
    required this.value,
    required this.onChanged,
    this.visibleMonths,
    this.presets = const [],
    this.showPresetsOnDesktop = false,
    this.showOutOfRangeDates = false,
    this.highlightedDates = const [],
    this.minDate,
    this.maxDate,
    this.isDateDisabled,
    this.firstDayOfWeek = DateTime.sunday,
  });

  final UuiDateRange? value;
  final ValueChanged<UuiDateRange>? onChanged;

  /// Number of months shown; defaults to 2 on wide screens, else 1.
  final int? visibleMonths;

  /// Shortcut links shown above the grid on narrow screens.
  final List<UuiDateRangePreset> presets;
  final bool showPresetsOnDesktop;

  /// Show the leading / trailing days of adjacent months in the first grid.
  final bool showOutOfRangeDates;
  final List<DateTime> highlightedDates;
  final DateTime? minDate;
  final DateTime? maxDate;
  final bool Function(DateTime date)? isDateDisabled;
  final int firstDayOfWeek;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 768;
    final months = visibleMonths ?? (wide ? 2 : 1);
    final v = value;
    return _CalendarView(
      range: true,
      selectedRange: v,
      onRangeSelected: onChanged,
      highlightedDates: highlightedDates,
      minDate: minDate,
      maxDate: maxDate,
      isDateDisabled: isDateDisabled,
      firstDayOfWeek: firstDayOfWeek,
      months: months,
      showOutsideDays: showOutOfRangeDates,
      panelPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      extras: (context, state) => [
        if (!wide)
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _DateInput(
                  value: v?.start,
                  semanticLabel: 'Start date',
                  onChanged: onChanged == null
                      ? null
                      : (d) {
                          final end = v == null || v.end.isBefore(d)
                              ? d
                              : v.end;
                          onChanged!(UuiDateRange(d, end));
                          state.focusDate(d);
                        },
                ),
              ),
              const _Dash(),
              Expanded(
                child: _DateInput(
                  value: v?.end,
                  semanticLabel: 'End date',
                  onChanged: onChanged == null
                      ? null
                      : (d) {
                          final start = v == null || v.start.isAfter(d)
                              ? d
                              : v.start;
                          onChanged!(UuiDateRange(start, d));
                          state.focusDate(d);
                        },
                ),
              ),
            ],
          ),
        if ((showPresetsOnDesktop || !wide) && presets.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 8,
              children: [
                for (final p in presets)
                  UuiButton(
                    size: UuiButtonSize.sm,
                    color: UuiButtonColor.linkColor,
                    onPressed: onChanged == null
                        ? null
                        : () {
                            onChanged!(p.range);
                            state.focusDate(p.range.start);
                          },
                    child: Text(p.label),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Dash extends StatelessWidget {
  const _Dash();

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    return Text(
      '–',
      style: theme.typography.md.copyWith(color: theme.colors.textQuaternary),
    );
  }
}

class _CalendarView extends StatefulWidget {
  const _CalendarView({
    required this.range,
    required this.months,
    required this.highlightedDates,
    required this.firstDayOfWeek,
    required this.extras,
    this.selected,
    this.selectedRange,
    this.onDateSelected,
    this.onRangeSelected,
    this.minDate,
    this.maxDate,
    this.isDateDisabled,
    this.showOutsideDays = true,
    this.panelPadding = EdgeInsets.zero,
  });

  final bool range;
  final int months;
  final DateTime? selected;
  final UuiDateRange? selectedRange;
  final ValueChanged<DateTime>? onDateSelected;
  final ValueChanged<UuiDateRange>? onRangeSelected;
  final List<DateTime> highlightedDates;
  final DateTime? minDate;
  final DateTime? maxDate;
  final bool Function(DateTime date)? isDateDisabled;
  final int firstDayOfWeek;
  final bool showOutsideDays;
  final EdgeInsets panelPadding;
  final List<Widget> Function(BuildContext context, _CalendarViewState state)
  extras;

  @override
  State<_CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<_CalendarView> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'UuiCalendar');
  late DateTime _month;
  late DateTime _focused;
  DateTime? _hovered;
  DateTime? _anchor;

  DateTime? get _initial =>
      widget.range ? widget.selectedRange?.start : widget.selected;

  @override
  void initState() {
    super.initState();
    _focused = _dateOnly(_initial ?? DateTime.now());
    _month = _monthOf(_focused);
    _focusNode.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void didUpdateWidget(_CalendarView old) {
    super.didUpdateWidget(old);
    final changed = widget.range
        ? old.selectedRange != widget.selectedRange
        : !_sameDay(old.selected, widget.selected);
    final initial = _initial;
    if (changed && initial != null && !_isVisible(initial)) {
      _focused = _dateOnly(initial);
      _month = _monthOf(initial);
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  bool get _enabled => widget.range
      ? widget.onRangeSelected != null
      : widget.onDateSelected != null;

  bool _isVisible(DateTime d) {
    final i = _monthIndex(d) - _monthIndex(_month);
    return i >= 0 && i < widget.months;
  }

  /// Moves keyboard focus to [d], scrolling the visible months if needed.
  void focusDate(DateTime d) {
    setState(() {
      _focused = _dateOnly(d);
      if (!_isVisible(d)) {
        _month = _monthIndex(d) < _monthIndex(_month)
            ? _monthOf(d)
            : _addMonths(_monthOf(d), -(widget.months - 1));
      }
    });
  }

  bool _isDisabled(DateTime d) {
    final min = widget.minDate, max = widget.maxDate;
    if (min != null && d.isBefore(_dateOnly(min))) return true;
    if (max != null && d.isAfter(_dateOnly(max))) return true;
    return widget.isDateDisabled?.call(d) ?? false;
  }

  UuiDateRange? get _displayRange {
    final a = _anchor;
    if (a == null) return widget.selectedRange;
    final b = _hovered ?? (_focusNode.hasFocus ? _focused : a);
    return b.isBefore(a) ? UuiDateRange(b, a) : UuiDateRange(a, b);
  }

  void _select(DateTime d) {
    if (!_enabled || _isDisabled(d)) return;
    setState(() => _focused = d);
    if (!widget.range) {
      widget.onDateSelected!(d);
      return;
    }
    final a = _anchor;
    if (a == null) {
      setState(() => _anchor = d);
    } else {
      setState(() => _anchor = null);
      widget.onRangeSelected!(
        d.isBefore(a) ? UuiDateRange(d, a) : UuiDateRange(a, d),
      );
    }
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = _addMonths(_month, delta);
      _focused = _addMonths(_focused, delta);
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    DateTime? next;
    if (key == LogicalKeyboardKey.arrowLeft) {
      next = _addDays(_focused, rtl ? 1 : -1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      next = _addDays(_focused, rtl ? -1 : 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      next = _addDays(_focused, -7);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      next = _addDays(_focused, 7);
    } else if (key == LogicalKeyboardKey.pageUp) {
      next = _addMonths(_focused, shift ? -12 : -1);
    } else if (key == LogicalKeyboardKey.pageDown) {
      next = _addMonths(_focused, shift ? 12 : 1);
    } else if (key == LogicalKeyboardKey.home) {
      next = _addDays(_focused, -_column(_focused, widget.firstDayOfWeek));
    } else if (key == LogicalKeyboardKey.end) {
      next = _addDays(_focused, 6 - _column(_focused, widget.firstDayOfWeek));
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      _select(_focused);
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.escape && _anchor != null) {
      setState(() => _anchor = null);
      return KeyEventResult.handled;
    }
    if (next == null) return KeyEventResult.ignored;
    focusDate(next);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final months = widget.months;
    final today = _dateOnly(DateTime.now());
    final range = _displayRange;
    final showFocus = uuiFocusVisible(_focusNode.hasFocus);
    final extras = widget.extras(context, this);

    Widget navButton(bool previous) => UuiButton(
      size: UuiButtonSize.sm,
      color: UuiButtonColor.tertiary,
      semanticLabel: previous ? 'Previous month' : 'Next month',
      iconLeading: UuiIcon(
        previous ? UuiIcons.chevronLeft : UuiIcons.chevronRight,
      ),
      onPressed: () => _shiftMonth(previous ? -1 : 1),
    );

    Widget header(int index) {
      final title = Text(
        _formatMonth(_addMonths(_month, index)),
        style: theme.typography.sm.semibold.copyWith(color: c.fgSecondary),
      );
      return SizedBox(
        height: 36,
        child: Stack(
          alignment: Alignment.center,
          children: [
            title,
            if (index == 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: navButton(true),
              ),
            if (index == months - 1)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: navButton(false),
              ),
          ],
        ),
      );
    }

    int weeksOf(DateTime month) {
      final lead = _column(month, widget.firstDayOfWeek);
      final days = DateTime(month.year, month.month + 1, 0).day;
      return ((lead + days) / 7).ceil();
    }

    final minWeeks = [
      for (var i = 0; i < months; i++) weeksOf(_addMonths(_month, i)),
    ].reduce(math.max);

    Widget panel(int index) {
      final month = _addMonths(_month, index);
      return Container(
        width: _kGridWidth + widget.panelPadding.horizontal,
        padding: widget.panelPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            header(index),
            if (index == 0) ...extras,
            _MonthGrid(
              month: month,
              minWeeks: minWeeks,
              firstDayOfWeek: widget.firstDayOfWeek,
              today: today,
              rangeMode: widget.range,
              selected: widget.selected,
              range: range,
              focused: showFocus ? _focused : null,
              hovered: _hovered,
              showOutsideDays: widget.range
                  ? (index == 0 && widget.showOutsideDays)
                  : true,
              highlighted: (d) =>
                  _sameDay(d, today) ||
                  widget.highlightedDates.any((h) => _sameDay(h, d)),
              isDisabled: (d) => !_enabled || _isDisabled(d),
              onTap: (d) {
                _focusNode.requestFocus();
                _select(d);
              },
              onHover: (d) {
                if (!_sameDay(d, _hovered)) setState(() => _hovered = d);
              },
            ),
          ],
        ),
      );
    }

    return Focus(
      focusNode: _focusNode,
      onKeyEvent: _onKey,
      child: MouseRegion(
        onExit: (_) => setState(() => _hovered = null),
        // Scale the fixed-width grid down on screens narrower than it.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.topStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < months; i++)
                if (i == 0)
                  panel(i)
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: c.borderSecondary),
                      ),
                    ),
                    child: panel(i),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.minWeeks,
    required this.firstDayOfWeek,
    required this.today,
    required this.rangeMode,
    required this.selected,
    required this.range,
    required this.focused,
    required this.hovered,
    required this.showOutsideDays,
    required this.highlighted,
    required this.isDisabled,
    required this.onTap,
    required this.onHover,
  });

  final DateTime month;
  final int minWeeks;
  final int firstDayOfWeek;
  final DateTime today;
  final bool rangeMode;
  final DateTime? selected;
  final UuiDateRange? range;
  final DateTime? focused;
  final DateTime? hovered;
  final bool showOutsideDays;
  final bool Function(DateTime) highlighted;
  final bool Function(DateTime) isDisabled;
  final ValueChanged<DateTime> onTap;
  final ValueChanged<DateTime?> onHover;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final lead = _column(month, firstDayOfWeek);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final weeks = math.max(minWeeks, ((lead + daysInMonth) / 7).ceil());
    final start = _addDays(month, -lead);

    final headerStyle = theme.typography.sm.medium.copyWith(
      color: c.textSecondary,
    );
    final rows = <Widget>[
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 7; i++)
            SizedBox.square(
              dimension: 40,
              child: Center(
                child: Text(
                  _weekdayNames[(firstDayOfWeek - 1 + i) % 7],
                  style: headerStyle,
                ),
              ),
            ),
        ],
      ),
    ];
    for (var w = 0; w < weeks; w++) {
      rows.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 7; i++)
              _cell(context, _addDays(start, w * 7 + i), i),
          ],
        ),
      );
    }
    return Semantics(
      container: true,
      label: _formatMonth(month),
      child: Column(mainAxisSize: MainAxisSize.min, spacing: 4, children: rows),
    );
  }

  Widget _cell(BuildContext context, DateTime d, int col) {
    final outside = d.month != month.month;
    final lastRow = _addDays(
      month,
      DateTime(month.year, month.month + 1, 0).day - 1,
    );
    final beyond = d.isAfter(
      _addDays(lastRow, 6 - _column(lastRow, firstDayOfWeek)),
    );
    if ((outside && !showOutsideDays) || beyond) {
      return const SizedBox.square(dimension: 40);
    }
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final disabled = isDisabled(d);
    final r = range;
    final inRange = rangeMode && r != null && r.contains(d);
    final isStart = inRange && _sameDay(d, r.start);
    final isEnd = inRange && _sameDay(d, r.end);
    final isSelected = rangeMode ? inRange : _sameDay(d, selected);
    final marked = rangeMode ? (isStart || isEnd) : (isSelected && !disabled);
    final isToday = _sameDay(d, today);
    final hover = !disabled && _sameDay(d, hovered);
    final focus = _sameDay(d, focused);

    Color? fill;
    Color text = c.textSecondary;
    var medium = false;
    if (marked) {
      fill = hover ? c.bgBrandSolidHover : c.bgBrandSolid;
      text = c.fgWhite;
      medium = true;
    } else if (!isSelected && isToday) {
      fill = hover ? c.bgSecondaryHover : c.bgSecondary;
      medium = true;
    } else if (!isSelected && hover) {
      fill = c.bgPrimaryHover;
      text = c.textSecondaryHover;
      medium = true;
    } else if (isSelected) {
      medium = true;
    }
    if (disabled) text = text.withValues(alpha: text.a * 0.5);

    final style = theme.typography.sm.copyWith(color: text);
    Widget inner = Container(
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text('${d.day}', style: medium ? style.medium : style),
    );
    if (highlighted(d)) {
      inner = Stack(
        alignment: Alignment.center,
        children: [
          inner,
          Positioned(
            bottom: 4,
            child: Opacity(
              opacity: disabled ? 0.5 : 1,
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: marked ? c.fgWhite : c.fgBrandPrimary,
                ),
              ),
            ),
          ),
        ],
      );
    }
    inner = UuiFocusOutline(
      visible: focus,
      borderRadius: BorderRadius.circular(20),
      color: c.focusRing,
      child: inner,
    );

    final roundLeft = isStart || col == 0;
    final roundRight = isEnd || col == 6;
    Widget cell = Container(
      width: 40,
      height: 40,
      decoration: inRange
          ? BoxDecoration(
              color: c.bgSecondary,
              borderRadius: BorderRadius.horizontal(
                left: roundLeft ? const Radius.circular(20) : Radius.zero,
                right: roundRight ? const Radius.circular(20) : Radius.zero,
              ),
            )
          : null,
      child: inner,
    );
    if (outside) cell = Opacity(opacity: 0.5, child: cell);

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: !disabled,
      label: uuiFormatDate(d),
      excludeSemantics: true,
      child: MouseRegion(
        cursor: disabled ? MouseCursor.defer : SystemMouseCursors.click,
        onEnter: (_) => onHover(d),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: disabled ? null : () => onTap(d),
          child: cell,
        ),
      ),
    );
  }
}

/// A small "MM/DD/YYYY" text field that commits on submit or focus loss.
class _DateInput extends StatefulWidget {
  const _DateInput({
    required this.value,
    required this.onChanged,
    this.semanticLabel = 'Date',
  });

  final DateTime? value;
  final ValueChanged<DateTime>? onChanged;
  final String semanticLabel;

  @override
  State<_DateInput> createState() => _DateInputState();
}

class _DateInputState extends State<_DateInput> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value == null ? '' : _formatInput(widget.value!),
  );
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) _commit(_controller.text);
    });
  }

  @override
  void didUpdateWidget(_DateInput old) {
    super.didUpdateWidget(old);
    if (!_sameDay(old.value, widget.value) && !_focusNode.hasFocus) {
      _controller.text = widget.value == null
          ? ''
          : _formatInput(widget.value!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _commit(String text) {
    final parsed = _parseInput(text);
    if (parsed == null) {
      _controller.text = widget.value == null
          ? ''
          : _formatInput(widget.value!);
      return;
    }
    _controller.text = _formatInput(parsed);
    if (!_sameDay(parsed, widget.value)) widget.onChanged?.call(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return UuiInput(
      controller: _controller,
      focusNode: _focusNode,
      size: UuiInputSize.sm,
      placeholder: 'mm/dd/yyyy',
      semanticLabel: widget.semanticLabel,
      isDisabled: widget.onChanged == null,
      keyboardType: TextInputType.datetime,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9/]'))],
      onSubmitted: _commit,
    );
  }
}

// ---------------------------------------------------------------------------
// Pickers
// ---------------------------------------------------------------------------

class _PickerDialog extends StatelessWidget {
  const _PickerDialog({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final radius = BorderRadius.circular(16);
    return Container(
      decoration: BoxDecoration(
        color: c.bgPrimary,
        borderRadius: radius,
        boxShadow: UuiShadows.xl,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: c.borderSecondaryAlt),
      ),
      child: ClipRRect(borderRadius: radius, child: child),
    );
  }
}

/// Untitled UI `DatePicker`: a secondary button showing the date that opens
/// a [UuiCalendar] popover with Cancel / Apply.
///
/// The selection is a draft until Apply is pressed, which calls [onChanged];
/// Cancel discards it.
class UuiDatePicker extends StatefulWidget {
  const UuiDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = UuiButtonSize.sm,
    this.placeholder = 'Select date',
    this.formatDate = uuiFormatDate,
    this.highlightedDates = const [],
    this.minDate,
    this.maxDate,
    this.isDateDisabled,
    this.firstDayOfWeek = DateTime.sunday,
    this.isDisabled = false,
    this.onApply,
    this.onCancel,
  });

  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final UuiButtonSize size;
  final String placeholder;
  final String Function(DateTime date) formatDate;
  final List<DateTime> highlightedDates;
  final DateTime? minDate;
  final DateTime? maxDate;
  final bool Function(DateTime date)? isDateDisabled;
  final int firstDayOfWeek;
  final bool isDisabled;
  final VoidCallback? onApply;
  final VoidCallback? onCancel;

  @override
  State<UuiDatePicker> createState() => _UuiDatePickerState();
}

class _UuiDatePickerState extends State<UuiDatePicker> {
  bool _open = false;
  DateTime? _draft;

  void _setOpen(bool open) {
    if (_open == open) return;
    setState(() {
      _open = open;
      _draft = widget.value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final v = widget.value;
    return ShadPortal(
      open: _open,
      side: ShadSide.bottom,
      align: ShadAlign.end,
      sideOffset: 8,
      onDismiss: () {
        widget.onCancel?.call();
        _setOpen(false);
      },
      overlayBuilder: (context) => UuiTheme(
        data: theme,
        child: StatefulBuilder(
          builder: (context, setLocal) => _PickerDialog(
            child: SizedBox(
              width: _kGridWidth + 48,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    child: UuiCalendar(
                      value: _draft,
                      onChanged: (d) => setLocal(() => _draft = d),
                      highlightedDates: widget.highlightedDates,
                      minDate: widget.minDate,
                      maxDate: widget.maxDate,
                      isDateDisabled: widget.isDateDisabled,
                      firstDayOfWeek: widget.firstDayOfWeek,
                    ),
                  ),
                  _Footer(
                    buttonSize: UuiButtonSize.md,
                    onCancel: () {
                      widget.onCancel?.call();
                      _setOpen(false);
                    },
                    onApply: () {
                      widget.onChanged?.call(_draft);
                      widget.onApply?.call();
                      _setOpen(false);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      child: UuiButton(
        size: widget.size,
        color: UuiButtonColor.secondary,
        iconLeading: const UuiIcon(UuiIcons.calendar),
        isDisabled: widget.isDisabled,
        onPressed: () => _setOpen(!_open),
        child: Text(v == null ? widget.placeholder : widget.formatDate(v)),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.buttonSize,
    required this.onCancel,
    required this.onApply,
    this.leading,
  });

  final UuiButtonSize buttonSize;
  final VoidCallback onCancel;
  final VoidCallback onApply;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final cancel = UuiButton(
      size: buttonSize,
      color: UuiButtonColor.secondary,
      onPressed: onCancel,
      fullWidth: leading == null,
      child: const Text('Cancel'),
    );
    final apply = UuiButton(
      size: buttonSize,
      color: UuiButtonColor.primary,
      onPressed: onApply,
      fullWidth: leading == null,
      child: const Text('Apply'),
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.borderSecondary)),
      ),
      child: leading == null
          ? Row(
              spacing: 12,
              children: [
                Expanded(child: cancel),
                Expanded(child: apply),
              ],
            )
          : Row(
              spacing: 12,
              children: [
                Expanded(child: leading!),
                cancel,
                apply,
              ],
            ),
    );
  }
}

/// Untitled UI `DateRangePicker`: a button showing the range that opens a
/// [UuiRangeCalendar] popover with presets (on large screens), start / end
/// inputs and Cancel / Apply.
///
/// The selection is a draft until Apply is pressed, which calls [onChanged];
/// Cancel discards it.
class UuiDateRangePicker extends StatefulWidget {
  const UuiDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = UuiButtonSize.sm,
    this.placeholder = 'Select dates',
    this.formatDate = uuiFormatDate,
    this.presets,
    this.mobilePresetLabels = const ['Last week', 'Last month', 'Last year'],
    this.minDate,
    this.maxDate,
    this.isDateDisabled,
    this.firstDayOfWeek = DateTime.sunday,
    this.isDisabled = false,
    this.onApply,
    this.onCancel,
  });

  final UuiDateRange? value;
  final ValueChanged<UuiDateRange?>? onChanged;
  final UuiButtonSize size;
  final String placeholder;
  final String Function(DateTime date) formatDate;

  /// Sidebar presets; defaults to [uuiDefaultDateRangePresets].
  final List<UuiDateRangePreset>? presets;

  /// Labels of the presets also shown as links on narrow screens.
  final List<String> mobilePresetLabels;
  final DateTime? minDate;
  final DateTime? maxDate;
  final bool Function(DateTime date)? isDateDisabled;
  final int firstDayOfWeek;
  final bool isDisabled;
  final VoidCallback? onApply;
  final VoidCallback? onCancel;

  @override
  State<UuiDateRangePicker> createState() => _UuiDateRangePickerState();
}

class _UuiDateRangePickerState extends State<UuiDateRangePicker> {
  bool _open = false;
  UuiDateRange? _draft;

  void _setOpen(bool open) {
    if (_open == open) return;
    setState(() {
      _open = open;
      _draft = widget.value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final v = widget.value;
    final presets =
        widget.presets ??
        uuiDefaultDateRangePresets(firstDayOfWeek: widget.firstDayOfWeek);
    final mobilePresets = [
      for (final p in presets)
        if (widget.mobilePresetLabels.contains(p.label)) p,
    ];

    return ShadPortal(
      open: _open,
      side: ShadSide.bottom,
      align: ShadAlign.end,
      sideOffset: 8,
      onDismiss: () {
        widget.onCancel?.call();
        _setOpen(false);
      },
      overlayBuilder: (context) => UuiTheme(
        data: theme,
        child: StatefulBuilder(
          builder: (context, setLocal) {
            final width = MediaQuery.sizeOf(context).width;
            final wide = width >= 768;
            final showSidebar = width >= 1024;
            void set(UuiDateRange r) => setLocal(() => _draft = r);
            final d = _draft;
            final inputs = Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                SizedBox(
                  width: 136,
                  child: _DateInput(
                    value: d?.start,
                    semanticLabel: 'Start date',
                    onChanged: (s) => set(
                      UuiDateRange(
                        s,
                        d == null || d.end.isBefore(s) ? s : d.end,
                      ),
                    ),
                  ),
                ),
                const _Dash(),
                SizedBox(
                  width: 136,
                  child: _DateInput(
                    value: d?.end,
                    semanticLabel: 'End date',
                    onChanged: (e) => set(
                      UuiDateRange(
                        d == null || d.start.isAfter(e) ? e : d.start,
                        e,
                      ),
                    ),
                  ),
                ),
              ],
            );
            final months = wide ? 2 : 1;
            final calendarWidth =
                months * (_kGridWidth + 48) + (months - 1) * 1.0;
            return _PickerDialog(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showSidebar)
                    Container(
                      width: 152,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 2,
                        children: [
                          for (final p in presets)
                            _PresetButton(
                              label: p.label,
                              selected: d == p.range,
                              onPressed: () => set(p.range),
                            ),
                        ],
                      ),
                    ),
                  Container(
                    width: calendarWidth + (showSidebar ? 1 : 0),
                    decoration: showSidebar
                        ? BoxDecoration(
                            border: Border(
                              left: BorderSide(color: c.borderSecondary),
                            ),
                          )
                        : null,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        UuiRangeCalendar(
                          value: d,
                          visibleMonths: months,
                          onChanged: set,
                          presets: mobilePresets,
                          highlightedDates: [DateTime.now()],
                          minDate: widget.minDate,
                          maxDate: widget.maxDate,
                          isDateDisabled: widget.isDateDisabled,
                          firstDayOfWeek: widget.firstDayOfWeek,
                        ),
                        _Footer(
                          buttonSize: UuiButtonSize.sm,
                          leading: wide
                              ? Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: inputs,
                                )
                              : null,
                          onCancel: () {
                            widget.onCancel?.call();
                            _setOpen(false);
                          },
                          onApply: () {
                            widget.onChanged?.call(_draft);
                            widget.onApply?.call();
                            _setOpen(false);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      child: UuiButton(
        size: widget.size,
        color: UuiButtonColor.secondary,
        iconLeading: const UuiIcon(UuiIcons.calendar),
        isDisabled: widget.isDisabled,
        onPressed: () => _setOpen(!_open),
        child: v == null
            ? Text(
                widget.placeholder,
                style: TextStyle(color: c.textPlaceholder),
              )
            : Text(
                '${widget.formatDate(v.start)} – ${widget.formatDate(v.end)}',
              ),
      ),
    );
  }
}

class _PresetButton extends StatefulWidget {
  const _PresetButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  State<_PresetButton> createState() => _PresetButtonState();
}

class _PresetButtonState extends State<_PresetButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final selected = widget.selected;
    final bg = selected
        ? (_hovered ? c.bgSecondaryHover : c.bgSecondary)
        : (_hovered ? c.bgPrimaryHover : null);
    final fg = selected || _hovered ? c.textSecondaryHover : c.textSecondary;
    return FocusableActionDetector(
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      mouseCursor: SystemMouseCursors.click,
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onPressed();
            return null;
          },
        ),
      },
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: UuiFocusOutline(
            visible: _focused,
            borderRadius: BorderRadius.circular(6),
            color: c.focusRing,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                widget.label,
                style: theme.typography.sm.medium.copyWith(color: fg),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
