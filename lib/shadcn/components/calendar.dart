import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_breakpoints.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import 'button.dart';

/// Selection mode for [ShadCalendar], matching shadcn/ui & React DayPicker.
enum ShadCalendarMode { single, multiple, range }

/// Caption header layout for [ShadCalendar].
enum ShadCalendarCaptionLayout {
  label,
  dropdown,
  dropdownMonths,
  dropdownYears,
}

/// Immutable date range value used by [ShadCalendar] (`ShadCalendarMode.range`)
/// and `ShadDateRangePicker`.
@immutable
class ShadDateRange {
  const ShadDateRange({this.start, this.end});

  /// Inclusive start date of the range.
  final DateTime? start;

  /// Inclusive end date of the range.
  final DateTime? end;

  /// Alias for [start], matching React DayPicker's `from`.
  DateTime? get from => start;

  /// Alias for [end], matching React DayPicker's `to`.
  DateTime? get to => end;

  /// Whether both [start] and [end] are defined.
  bool get isComplete => start != null && end != null;

  /// Returns `true` when [date] falls inclusively between [start] and [end]
  /// (comparing calendar year/month/day only).
  bool contains(DateTime date) {
    if (start == null) return false;
    final d = _dateOnly(date);
    final s = _dateOnly(start!);
    if (end == null) return _isSameDay(d, s);
    final e = _dateOnly(end!);
    return !d.isBefore(s) && !d.isAfter(e);
  }

  /// Duration between [start] and [end], or `null` if incomplete.
  Duration? get duration {
    if (start == null || end == null) return null;
    return _dateOnly(end!).difference(_dateOnly(start!));
  }

  ShadDateRange copyWith({
    DateTime? start,
    DateTime? end,
    bool clearStart = false,
    bool clearEnd = false,
  }) {
    return ShadDateRange(
      start: clearStart ? null : (start ?? this.start),
      end: clearEnd ? null : (end ?? this.end),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ShadDateRange) return false;
    final sameStart =
        (start == null && other.start == null) ||
        (start != null &&
            other.start != null &&
            _isSameDay(start!, other.start!));
    final sameEnd =
        (end == null && other.end == null) ||
        (end != null && other.end != null && _isSameDay(end!, other.end!));
    return sameStart && sameEnd;
  }

  @override
  int get hashCode => Object.hash(
    start == null ? null : _dateKey(start!),
    end == null ? null : _dateKey(end!),
  );

  @override
  String toString() => 'ShadDateRange(start: $start, end: $end)';
}

/// Quick-selection preset action displayed in the footer of [ShadCalendar] or
/// date picker popovers.
@immutable
class ShadCalendarPreset {
  const ShadCalendarPreset({
    required this.label,
    this.date,
    this.range,
    this.dates,
  });

  final String label;
  final DateTime? date;
  final ShadDateRange? range;
  final List<DateTime>? dates;
}

/// Visual and interactive state passed to custom day builders in [ShadCalendar].
@immutable
class ShadCalendarDayState {
  const ShadCalendarDayState({
    required this.selected,
    required this.rangeStart,
    required this.rangeEnd,
    required this.rangeMiddle,
    required this.today,
    required this.outside,
    required this.disabled,
    required this.booked,
    required this.focused,
    required this.onSelect,
    required this.cellSize,
    required this.focusNode,
  });

  final bool selected;
  final bool rangeStart;
  final bool rangeEnd;
  final bool rangeMiddle;
  final bool today;
  final bool outside;
  final bool disabled;
  final bool booked;
  final bool focused;
  final VoidCallback? onSelect;
  final double cellSize;
  final FocusNode focusNode;
}

/// Builder signature for customizing individual day cells in [ShadCalendar].
typedef ShadCalendarDayBuilder = Widget Function(
  BuildContext context,
  DateTime date,
  ShadCalendarDayState state,
);

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int _dateKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

int _isoWeekNumber(DateTime date) {
  final utc = DateTime.utc(date.year, date.month, date.day);
  final thursday = utc.add(Duration(days: 4 - utc.weekday));
  final jan1 = DateTime.utc(thursday.year, 1, 1);
  final dayOfYear = thursday.difference(jan1).inDays + 1;
  return ((dayOfYear - 1) ~/ 7) + 1;
}

const List<String> _defaultMonthNames = <String>[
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

const List<String> _defaultShortMonthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Indexed by `date.weekday % 7`: 0 = Sun, 1 = Mon, ..., 6 = Sat.
const List<String> _defaultWeekdayNames = <String>[
  'Su',
  'Mo',
  'Tu',
  'We',
  'Th',
  'Fr',
  'Sa',
];

/// Individual day cell button used by [ShadCalendar], matching shadcn/ui's
/// `CalendarDayButton`.
///
/// Can also be composed inside [ShadCalendar.dayBuilder] to render custom day
/// content (such as prices or indicators beneath the day number).
class ShadCalendarDayButton extends StatelessWidget {
  const ShadCalendarDayButton({
    super.key,
    required this.date,
    this.child,
    this.onPressed,
    this.selected = false,
    this.rangeStart = false,
    this.rangeEnd = false,
    this.rangeMiddle = false,
    this.today = false,
    this.outside = false,
    this.disabled = false,
    this.booked = false,
    this.focused = false,
    this.cellSize = 32.0,
    this.focusNode,
    this.onFocusChange,
    this.semanticLabel,
  });

  final DateTime date;
  final Widget? child;
  final VoidCallback? onPressed;
  final bool selected;
  final bool rangeStart;
  final bool rangeEnd;
  final bool rangeMiddle;
  final bool today;
  final bool outside;
  final bool disabled;
  final bool booked;
  final bool focused;
  final double cellSize;
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocusChange;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final radius = Radius.circular(theme.radii.sm);

    final isSingleSelected =
        selected && !rangeStart && !rangeEnd && !rangeMiddle;
    final isRangeCap = rangeStart || rangeEnd;
    final isEffectiveDisabled = disabled || booked || onPressed == null;

    final BorderRadiusGeometry effectiveRadius;
    if (rangeMiddle) {
      effectiveRadius = BorderRadius.zero;
    } else if (rangeStart && rangeEnd) {
      effectiveRadius = BorderRadius.all(radius);
    } else if (rangeStart) {
      effectiveRadius = BorderRadiusDirectional.horizontal(start: radius);
    } else if (rangeEnd) {
      effectiveRadius = BorderRadiusDirectional.horizontal(end: radius);
    } else {
      effectiveRadius = BorderRadius.all(radius);
    }

    final defaultLabel =
        semanticLabel ??
        '${_defaultMonthNames[date.month - 1]} ${date.day}, ${date.year}'
            '${today ? ', today' : ''}'
            '${booked ? ', booked' : ''}';

    final button = ShadInteractive(
      enabled: !isEffectiveDisabled,
      onTap: onPressed,
      focusNode: focusNode,
      onFocusChange: onFocusChange,
      cursor: isEffectiveDisabled
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      semanticLabel: defaultLabel,
      semanticButton: true,
      semanticSelected: selected || rangeStart || rangeEnd || rangeMiddle,
      builder: (context, state) {
        final isFocused = focused || state.focused;
        final Color bgColor;
        final Color fgColor;

        if (isSingleSelected || isRangeCap) {
          bgColor = c.primary;
          fgColor = c.primaryForeground;
        } else if (rangeMiddle) {
          bgColor = c.accent;
          fgColor = c.accentForeground;
        } else if (state.hovered && !isEffectiveDisabled) {
          bgColor = c.accent;
          fgColor = c.accentForeground;
        } else if (today) {
          bgColor = c.accent;
          fgColor = c.accentForeground;
        } else {
          bgColor = const Color(0x00000000);
          fgColor = (outside || disabled) ? c.mutedForeground : c.foreground;
        }

        final textStyle = theme.typography
            .resolve(
              TextStyle(
                fontSize: 13.5,
                fontWeight: (isSingleSelected || isRangeCap || today)
                    ? FontWeight.w500
                    : FontWeight.w400,
                height: 1.0,
              ),
              color: fgColor,
            )
            .copyWith(
              decoration: booked
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              decorationColor: fgColor,
            );

        final shadows = shadFocusRingShadows(
          theme,
          focused: isFocused && !isEffectiveDisabled,
        );

        Widget cell = AnimatedContainer(
          duration: theme.animationDuration,
          width: cellSize,
          height: cellSize,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: effectiveRadius,
            border: isFocused && !isEffectiveDisabled
                ? Border.all(color: c.ring, width: 1.0)
                : null,
            boxShadow: shadows,
          ),
          alignment: Alignment.center,
          child: DefaultTextStyle.merge(
            style: textStyle,
            child: child ?? Text('${date.day}'),
          ),
        );

        if (disabled && !booked) {
          cell = Opacity(opacity: 0.5, child: cell);
        }

        return cell;
      },
    );

    // Subtle connecting accent band behind range start/end caps when the range
    // spans more than one day.
    final showStartConnector = rangeStart && !rangeEnd;
    final showEndConnector = rangeEnd && !rangeStart;
    if (showStartConnector || showEndConnector) {
      return SizedBox(
        width: cellSize,
        height: cellSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: showStartConnector
                      ? BorderRadiusDirectional.horizontal(start: radius)
                      : BorderRadiusDirectional.horizontal(end: radius),
                ),
              ),
            ),
            button,
          ],
        ),
      );
    }

    return button;
  }
}

/// Interactive calendar widget supporting single, multiple, and range date
/// selection, month/year dropdowns, multi-month views, week numbers, booked
/// and disabled dates, quick presets, keyboard navigation, and RTL mirroring,
/// matching the shadcn/ui `Calendar` component.
class ShadCalendar extends StatefulWidget {
  const ShadCalendar({
    super.key,
    this.mode = ShadCalendarMode.single,
    this.selected,
    this.defaultSelected,
    this.onSelect,
    this.selectedDates,
    this.defaultSelectedDates,
    this.onSelectMultiple,
    this.selectedRange,
    this.defaultSelectedRange,
    this.onSelectRange,
    this.month,
    this.defaultMonth,
    this.onMonthChange,
    this.captionLayout = ShadCalendarCaptionLayout.label,
    this.numberOfMonths = 1,
    this.minDate,
    this.maxDate,
    this.startYear,
    this.endYear,
    this.disabled = false,
    this.disabledDates,
    this.disabledDatePredicate,
    this.bookedDates,
    this.showOutsideDays = true,
    this.fixedWeeks = false,
    this.showWeekNumbers = false,
    this.cellSize = 32.0,
    this.firstDayOfWeek = DateTime.sunday,
    this.required = false,
    this.presets,
    this.buttonVariant = ShadButtonVariant.ghost,
    this.bordered = true,
    this.padding = const EdgeInsets.all(12.0),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.dayBuilder,
    this.monthNames,
    this.shortMonthNames,
    this.weekdayNames,
    this.formatCaption,
    this.formatMonthDropdown,
    this.previousMonthSemanticLabel = 'Previous month',
    this.nextMonthSemanticLabel = 'Next month',
    this.textDirection,
    this.semanticLabel = 'Calendar',
  }) : assert(numberOfMonths >= 1, 'numberOfMonths must be at least 1'),
       assert(cellSize > 0, 'cellSize must be greater than zero'),
       assert(
         firstDayOfWeek >= 0 && firstDayOfWeek <= 7,
         'firstDayOfWeek must be in 0..7 (DateTime.monday..DateTime.sunday, or 0 for Sunday)',
       );

  /// Selection mode (`single`, `multiple`, or `range`).
  final ShadCalendarMode mode;

  /// Controlled selected date for [ShadCalendarMode.single].
  final DateTime? selected;

  /// Initial selected date in uncontrolled single mode.
  final DateTime? defaultSelected;

  /// Called when a date is selected or deselected in single mode.
  final ValueChanged<DateTime?>? onSelect;

  /// Controlled selected dates for [ShadCalendarMode.multiple].
  final List<DateTime>? selectedDates;

  /// Initial selected dates in uncontrolled multiple mode.
  final List<DateTime>? defaultSelectedDates;

  /// Called whenever the selected dates list changes in multiple mode.
  final ValueChanged<List<DateTime>>? onSelectMultiple;

  /// Controlled selected date range for [ShadCalendarMode.range].
  final ShadDateRange? selectedRange;

  /// Initial selected range in uncontrolled range mode.
  final ShadDateRange? defaultSelectedRange;

  /// Called whenever the selected range changes in range mode.
  final ValueChanged<ShadDateRange?>? onSelectRange;

  /// Controlled currently displayed month (first month when
  /// [numberOfMonths] > 1).
  final DateTime? month;

  /// Initial displayed month when uncontrolled.
  final DateTime? defaultMonth;

  /// Called when the displayed month changes via navigation or dropdowns.
  final ValueChanged<DateTime>? onMonthChange;

  /// Header caption layout (`label`, `dropdown`, `dropdownMonths`,
  /// `dropdownYears`).
  final ShadCalendarCaptionLayout captionLayout;

  /// Number of consecutive months to display side-by-side (defaults to `1`).
  final int numberOfMonths;

  /// Earliest selectable date (inclusive).
  final DateTime? minDate;

  /// Latest selectable date (inclusive).
  final DateTime? maxDate;

  /// Earliest year listed in year dropdowns.
  final int? startYear;

  /// Latest year listed in year dropdowns.
  final int? endYear;

  /// Disables the entire calendar when `true`.
  final bool disabled;

  /// Explicit list of disabled dates.
  final List<DateTime>? disabledDates;

  /// Custom predicate returning `true` for disabled dates.
  final bool Function(DateTime date)? disabledDatePredicate;

  /// Dates styled as booked (line-through) and unavailable for selection.
  final List<DateTime>? bookedDates;

  /// Renders leading/trailing days from adjacent months when `true`.
  final bool showOutsideDays;

  /// Always renders 6 rows per month when `true`.
  final bool fixedWeeks;

  /// Displays an ISO-8601 week number column at inline-start when `true`.
  final bool showWeekNumbers;

  /// Width and height of each square day cell in logical pixels (default `32`).
  final double cellSize;

  /// First day of the week (`DateTime.monday` = 1 .. `DateTime.sunday` = 7;
  /// `0` is also accepted as Sunday). Defaults to [DateTime.sunday].
  final int firstDayOfWeek;

  /// Prevents deselecting the active date in single mode when `true`.
  final bool required;

  /// Optional quick-selection preset buttons rendered below the calendar grid.
  final List<ShadCalendarPreset>? presets;

  /// Button variant used for previous/next navigation arrows.
  final ShadButtonVariant buttonVariant;

  /// Renders a rounded border card surface around the calendar when `true`.
  final bool bordered;

  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadiusGeometry? borderRadius;

  /// Optional custom day cell builder.
  final ShadCalendarDayBuilder? dayBuilder;

  /// Optional 12-item full month names (`January`..`December`).
  final List<String>? monthNames;

  /// Optional 12-item short month names (`Jan`..`Dec`).
  final List<String>? shortMonthNames;

  /// Optional 7-item weekday headers indexed Sun(0), Mon(1), ..., Sat(6).
  final List<String>? weekdayNames;

  /// Custom month caption formatter for [ShadCalendarCaptionLayout.label].
  final String Function(DateTime month)? formatCaption;

  /// Custom month dropdown formatter (1-based month index 1..12).
  final String Function(int month)? formatMonthDropdown;

  final String previousMonthSemanticLabel;
  final String nextMonthSemanticLabel;
  final TextDirection? textDirection;
  final String? semanticLabel;

  @override
  State<ShadCalendar> createState() => _ShadCalendarState();
}

enum _CalendarDropdownKind { month, year }

class _ShadCalendarState extends State<ShadCalendar> {
  late DateTime _internalMonth;
  DateTime? _internalSingle;
  late List<DateTime> _internalMultiple;
  ShadDateRange? _internalRange;

  late DateTime _focusedDate;
  final Map<int, FocusNode> _dayFocusNodes = {};
  _CalendarDropdownKind? _openDropdownKind;
  int? _openDropdownMonthOffset;

  DateTime get _displayedMonth {
    final m = widget.month ?? _internalMonth;
    return DateTime(m.year, m.month, 1);
  }

  DateTime? get _effectiveSingle =>
      widget.selected != null ? _dateOnly(widget.selected!) : _internalSingle;

  List<DateTime> get _effectiveMultiple => widget.selectedDates != null
      ? widget.selectedDates!.map(_dateOnly).toList()
      : _internalMultiple;

  ShadDateRange? get _effectiveRange => widget.selectedRange ?? _internalRange;

  int get _normalizedFirstDayOfWeek =>
      widget.firstDayOfWeek == 0 ? DateTime.sunday : widget.firstDayOfWeek;

  List<String> get _monthNames =>
      (widget.monthNames != null && widget.monthNames!.length == 12)
      ? widget.monthNames!
      : _defaultMonthNames;

  List<String> get _shortMonthNames =>
      (widget.shortMonthNames != null && widget.shortMonthNames!.length == 12)
      ? widget.shortMonthNames!
      : _defaultShortMonthNames;

  List<String> get _weekdayNames =>
      (widget.weekdayNames != null && widget.weekdayNames!.length == 7)
      ? widget.weekdayNames!
      : _defaultWeekdayNames;

  int get _effectiveStartYear =>
      widget.startYear ?? widget.minDate?.year ?? (DateTime.now().year - 100);

  int get _effectiveEndYear =>
      widget.endYear ?? widget.maxDate?.year ?? (DateTime.now().year + 10);

  @override
  void initState() {
    super.initState();
    _internalSingle = widget.selected != null
        ? _dateOnly(widget.selected!)
        : (widget.defaultSelected != null
              ? _dateOnly(widget.defaultSelected!)
              : null);
    _internalMultiple =
        (widget.selectedDates ??
                widget.defaultSelectedDates ??
                const <DateTime>[])
            .map(_dateOnly)
            .toList();
    _internalRange = widget.selectedRange ?? widget.defaultSelectedRange;

    final seedDate =
        widget.month ??
        widget.defaultMonth ??
        _internalSingle ??
        _internalRange?.start ??
        (_internalMultiple.isNotEmpty ? _internalMultiple.first : null) ??
        DateTime.now();
    _internalMonth = DateTime(seedDate.year, seedDate.month, 1);
    _focusedDate = _dateOnly(seedDate);
  }

  @override
  void didUpdateWidget(ShadCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != null && widget.selected != oldWidget.selected) {
      _internalSingle = _dateOnly(widget.selected!);
    } else if (oldWidget.selected != null && widget.selected == null) {
      _internalSingle = null;
    }
    if (widget.selectedDates != null &&
        widget.selectedDates != oldWidget.selectedDates) {
      _internalMultiple = widget.selectedDates!.map(_dateOnly).toList();
    }
    if (widget.selectedRange != oldWidget.selectedRange) {
      _internalRange = widget.selectedRange;
    }
    if (widget.month != null &&
        (oldWidget.month == null ||
            widget.month!.year != oldWidget.month!.year ||
            widget.month!.month != oldWidget.month!.month)) {
      _internalMonth = DateTime(widget.month!.year, widget.month!.month, 1);
    }
    if (widget.disabled && _openDropdownKind != null) {
      _openDropdownKind = null;
      _openDropdownMonthOffset = null;
    }
  }

  @override
  void dispose() {
    for (final node in _dayFocusNodes.values) {
      node.dispose();
    }
    _dayFocusNodes.clear();
    super.dispose();
  }

  FocusNode _focusNodeFor(DateTime date) {
    final key = _dateKey(date);
    return _dayFocusNodes.putIfAbsent(key, FocusNode.new);
  }

  bool _isBooked(DateTime date) {
    final booked = widget.bookedDates;
    if (booked == null || booked.isEmpty) return false;
    return booked.any((d) => _isSameDay(d, date));
  }

  bool _isDateDisabled(DateTime date) {
    if (widget.disabled) return true;
    final d = _dateOnly(date);
    if (widget.minDate != null && d.isBefore(_dateOnly(widget.minDate!))) {
      return true;
    }
    if (widget.maxDate != null && d.isAfter(_dateOnly(widget.maxDate!))) {
      return true;
    }
    if (_isBooked(d)) return true;
    if (widget.disabledDates != null &&
        widget.disabledDates!.any((item) => _isSameDay(item, d))) {
      return true;
    }
    if (widget.disabledDatePredicate?.call(d) ?? false) {
      return true;
    }
    return false;
  }

  bool _canGoPreviousMonth() {
    if (widget.disabled) return false;
    final prevEnd = DateTime(_displayedMonth.year, _displayedMonth.month, 0);
    if (widget.minDate != null &&
        prevEnd.isBefore(_dateOnly(widget.minDate!))) {
      return false;
    }
    if (prevEnd.year < _effectiveStartYear) return false;
    return true;
  }

  bool _canGoNextMonth() {
    if (widget.disabled) return false;
    final nextStart = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      1,
    );
    if (widget.maxDate != null &&
        nextStart.isAfter(_dateOnly(widget.maxDate!))) {
      return false;
    }
    if (nextStart.year > _effectiveEndYear) return false;
    return true;
  }

  void _setDisplayedMonth(DateTime nextMonth) {
    final normalized = DateTime(nextMonth.year, nextMonth.month, 1);
    if (widget.month == null) {
      setState(() {
        _internalMonth = normalized;
        _openDropdownKind = null;
        _openDropdownMonthOffset = null;
      });
    } else if (_openDropdownKind != null) {
      setState(() {
        _openDropdownKind = null;
        _openDropdownMonthOffset = null;
      });
    }
    widget.onMonthChange?.call(normalized);
  }

  void _goPreviousMonth() {
    if (!_canGoPreviousMonth()) return;
    _setDisplayedMonth(
      DateTime(_displayedMonth.year, _displayedMonth.month - 1, 1),
    );
  }

  void _goNextMonth() {
    if (!_canGoNextMonth()) return;
    _setDisplayedMonth(
      DateTime(_displayedMonth.year, _displayedMonth.month + 1, 1),
    );
  }

  void _handleSelectDate(DateTime rawDate) {
    final date = _dateOnly(rawDate);
    if (_isDateDisabled(date)) return;

    setState(() {
      _focusedDate = date;
      _openDropdownKind = null;
      _openDropdownMonthOffset = null;
    });

    switch (widget.mode) {
      case ShadCalendarMode.single:
        final current = _effectiveSingle;
        final DateTime? next;
        if (current != null && _isSameDay(current, date)) {
          next = widget.required ? current : null;
        } else {
          next = date;
        }
        if (widget.selected == null) {
          setState(() => _internalSingle = next);
        }
        widget.onSelect?.call(next);

      case ShadCalendarMode.multiple:
        final current = List<DateTime>.from(_effectiveMultiple);
        final existingIdx = current.indexWhere((d) => _isSameDay(d, date));
        if (existingIdx >= 0) {
          if (!widget.required || current.length > 1) {
            current.removeAt(existingIdx);
          }
        } else {
          current.add(date);
          current.sort((a, b) => a.compareTo(b));
        }
        if (widget.selectedDates == null) {
          setState(() => _internalMultiple = current);
        }
        widget.onSelectMultiple?.call(List<DateTime>.unmodifiable(current));

      case ShadCalendarMode.range:
        final current = _effectiveRange;
        final ShadDateRange next;
        if (current == null || current.start == null || current.end != null) {
          next = ShadDateRange(start: date, end: null);
        } else {
          final s = _dateOnly(current.start!);
          if (date.isBefore(s)) {
            next = ShadDateRange(start: date, end: s);
          } else {
            next = ShadDateRange(start: s, end: date);
          }
        }
        if (widget.selectedRange == null) {
          setState(() => _internalRange = next);
        }
        widget.onSelectRange?.call(next);
    }
  }

  void _handlePresetTap(ShadCalendarPreset preset) {
    if (widget.disabled) return;
    switch (widget.mode) {
      case ShadCalendarMode.single:
        final target = preset.date ?? preset.range?.start;
        if (target == null || _isDateDisabled(target)) return;
        final normalized = _dateOnly(target);
        if (widget.selected == null) {
          setState(() => _internalSingle = normalized);
        }
        _focusedDate = normalized;
        _setDisplayedMonth(DateTime(normalized.year, normalized.month, 1));
        widget.onSelect?.call(normalized);

      case ShadCalendarMode.range:
        final targetRange =
            preset.range ??
            (preset.date != null
                ? ShadDateRange(
                    start: _dateOnly(preset.date!),
                    end: _dateOnly(preset.date!),
                  )
                : null);
        if (targetRange == null) return;
        if (widget.selectedRange == null) {
          setState(() => _internalRange = targetRange);
        }
        if (targetRange.start != null) {
          _focusedDate = _dateOnly(targetRange.start!);
          _setDisplayedMonth(
            DateTime(targetRange.start!.year, targetRange.start!.month, 1),
          );
        }
        widget.onSelectRange?.call(targetRange);

      case ShadCalendarMode.multiple:
        final list =
            (preset.dates ??
                    (preset.date != null ? <DateTime>[preset.date!] : null))
                ?.map(_dateOnly)
                .where((d) => !_isDateDisabled(d))
                .toList();
        if (list == null) return;
        list.sort((a, b) => a.compareTo(b));
        if (widget.selectedDates == null) {
          setState(() => _internalMultiple = list);
        }
        if (list.isNotEmpty) {
          _focusedDate = list.first;
          _setDisplayedMonth(DateTime(list.first.year, list.first.month, 1));
        }
        widget.onSelectMultiple?.call(List<DateTime>.unmodifiable(list));
    }
  }

  void _moveFocusedDate(DateTime target) {
    final normalized = _dateOnly(target);
    final firstVisible = _displayedMonth;
    final lastVisible = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + widget.numberOfMonths,
      0,
    );

    if (normalized.isBefore(firstVisible)) {
      _setDisplayedMonth(DateTime(normalized.year, normalized.month, 1));
    } else if (normalized.isAfter(lastVisible)) {
      _setDisplayedMonth(
        DateTime(
          normalized.year,
          normalized.month - widget.numberOfMonths + 1,
          1,
        ),
      );
    }

    setState(() => _focusedDate = normalized);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodeFor(normalized).requestFocus();
      }
    });
  }

  KeyEventResult _handleGridKeyEvent(TextDirection dir, KeyEvent event) {
    if (widget.disabled) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape && _openDropdownKind != null) {
      setState(() {
        _openDropdownKind = null;
        _openDropdownMonthOffset = null;
      });
      return KeyEventResult.handled;
    }
    if (_openDropdownKind != null) return KeyEventResult.ignored;

    final isRtl = dir == TextDirection.rtl;
    final horizontalSign = isRtl ? -1 : 1;

    if (key == LogicalKeyboardKey.arrowRight) {
      _moveFocusedDate(
        DateTime(
          _focusedDate.year,
          _focusedDate.month,
          _focusedDate.day + horizontalSign,
        ),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      _moveFocusedDate(
        DateTime(
          _focusedDate.year,
          _focusedDate.month,
          _focusedDate.day - horizontalSign,
        ),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _moveFocusedDate(
        DateTime(_focusedDate.year, _focusedDate.month, _focusedDate.day + 7),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _moveFocusedDate(
        DateTime(_focusedDate.year, _focusedDate.month, _focusedDate.day - 7),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      final delta = (_focusedDate.weekday - _normalizedFirstDayOfWeek + 7) % 7;
      _moveFocusedDate(
        DateTime(
          _focusedDate.year,
          _focusedDate.month,
          _focusedDate.day - delta,
        ),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      final delta = (_focusedDate.weekday - _normalizedFirstDayOfWeek + 7) % 7;
      _moveFocusedDate(
        DateTime(
          _focusedDate.year,
          _focusedDate.month,
          _focusedDate.day + (6 - delta),
        ),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageUp) {
      final shift = HardwareKeyboard.instance.isShiftPressed;
      final target = DateTime(
        shift ? _focusedDate.year - 1 : _focusedDate.year,
        shift ? _focusedDate.month : _focusedDate.month - 1,
        1,
      );
      final maxDay = DateTime(target.year, target.month + 1, 0).day;
      _moveFocusedDate(
        DateTime(target.year, target.month, _focusedDate.day.clamp(1, maxDay)),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageDown) {
      final shift = HardwareKeyboard.instance.isShiftPressed;
      final target = DateTime(
        shift ? _focusedDate.year + 1 : _focusedDate.year,
        shift ? _focusedDate.month : _focusedDate.month + 1,
        1,
      );
      final maxDay = DateTime(target.year, target.month + 1, 0).day;
      _moveFocusedDate(
        DateTime(target.year, target.month, _focusedDate.day.clamp(1, maxDay)),
      );
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter ||
            key == LogicalKeyboardKey.space)) {
      _handleSelectDate(_focusedDate);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  List<List<DateTime>> _buildWeeksForMonth(DateTime monthDate) {
    final firstOfMonth = DateTime(monthDate.year, monthDate.month, 1);
    final daysInMonth = DateTime(monthDate.year, monthDate.month + 1, 0).day;
    final leadingDays =
        (firstOfMonth.weekday - _normalizedFirstDayOfWeek + 7) % 7;

    final totalCells = widget.fixedWeeks
        ? 42
        : (((leadingDays + daysInMonth) + 6) ~/ 7) * 7;

    final weeks = <List<DateTime>>[];
    for (var i = 0; i < totalCells; i += 7) {
      final week = <DateTime>[];
      for (var j = 0; j < 7; j++) {
        final dayOffset = (i + j) - leadingDays;
        week.add(DateTime(monthDate.year, monthDate.month, 1 + dayOffset));
      }
      weeks.add(week);
    }
    return weeks;
  }

  bool _isSelected(DateTime date) {
    switch (widget.mode) {
      case ShadCalendarMode.single:
        final s = _effectiveSingle;
        return s != null && _isSameDay(s, date);
      case ShadCalendarMode.multiple:
        return _effectiveMultiple.any((d) => _isSameDay(d, date));
      case ShadCalendarMode.range:
        final r = _effectiveRange;
        if (r == null || r.start == null) return false;
        if (r.end == null) return _isSameDay(r.start!, date);
        return r.contains(date);
    }
  }

  void _toggleDropdown(_CalendarDropdownKind kind, int monthOffset) {
    if (widget.disabled) return;
    setState(() {
      if (_openDropdownKind == kind &&
          _openDropdownMonthOffset == monthOffset) {
        _openDropdownKind = null;
        _openDropdownMonthOffset = null;
      } else {
        _openDropdownKind = kind;
        _openDropdownMonthOffset = monthOffset;
      }
    });
  }

  Widget _buildDropdownPill({
    required ShadThemeData theme,
    required String label,
    required bool open,
    required VoidCallback onTap,
    required String semanticLabel,
  }) {
    final c = theme.colors;
    return ShadInteractive(
      enabled: !widget.disabled,
      onTap: onTap,
      semanticLabel: semanticLabel,
      semanticButton: true,
      builder: (context, state) {
        return AnimatedContainer(
          duration: theme.animationDuration,
          height: widget.cellSize,
          padding: const EdgeInsetsDirectional.fromSTEB(6.0, 0.0, 3.0, 0.0),
          decoration: BoxDecoration(
            color: state.hovered && !widget.disabled
                ? c.accent.withValues(alpha: 0.5)
                : const Color(0x00000000),
            borderRadius: theme.radii.borderRadiusMd,
            border: Border.all(
              color: (state.focused || open) ? c.ring : c.input,
              width: 1.0,
            ),
            boxShadow: shadFocusRingShadows(
              theme,
              focused: (state.focused || open) && !widget.disabled,
              baseShadows: theme.shadows.xs,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                label,
                style: theme.typography.resolve(
                  const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                  color: c.foreground,
                ),
              ),
              const SizedBox(width: 2.0),
              ShadIcon(
                ShadIconData.chevronDown,
                size: 12.0,
                color: c.mutedForeground,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDropdownOverlay(
    BuildContext context,
    ShadThemeData theme,
    DateTime monthDate,
    int monthOffset,
  ) {
    final c = theme.colors;
    final kind = _openDropdownKind!;

    final List<({String label, bool selected, VoidCallback onTap})> entries;
    if (kind == _CalendarDropdownKind.month) {
      entries = [
        for (var m = 1; m <= 12; m++)
          (
            label:
                widget.formatMonthDropdown?.call(m) ?? _shortMonthNames[m - 1],
            selected: monthDate.month == m,
            onTap: () {
              final target = DateTime(monthDate.year, m - monthOffset, 1);
              _setDisplayedMonth(target);
            },
          ),
      ];
    } else {
      final startY = _effectiveStartYear;
      final endY = _effectiveEndYear < startY ? startY : _effectiveEndYear;
      entries = [
        for (var y = startY; y <= endY; y++)
          (
            label: '$y',
            selected: monthDate.year == y,
            onTap: () {
              final target = DateTime(y, monthDate.month - monthOffset, 1);
              _setDisplayedMonth(target);
            },
          ),
      ];
    }

    return Positioned.fill(
      top: widget.cellSize + 6.0,
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: 112.0,
            maxWidth: 168.0,
            maxHeight: 210.0,
          ),
          decoration: BoxDecoration(
            color: c.popover,
            borderRadius: theme.radii.borderRadiusMd,
            border: Border.all(color: c.border, width: 1.0),
            boxShadow: theme.shadows.md,
          ),
          child: ClipRRect(
            borderRadius: theme.radii.borderRadiusMd,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(4.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in entries)
                    _CalendarDropdownOption(
                      label: entry.label,
                      selected: entry.selected,
                      onTap: entry.onTap,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCaption(
    BuildContext context,
    ShadThemeData theme,
    DateTime monthDate,
    int monthOffset,
  ) {
    final c = theme.colors;
    final monthShort =
        widget.formatMonthDropdown?.call(monthDate.month) ??
        _shortMonthNames[monthDate.month - 1];
    final fullLabel =
        widget.formatCaption?.call(monthDate) ??
        '${_monthNames[monthDate.month - 1]} ${monthDate.year}';

    final showMonthDropdown =
        widget.captionLayout == ShadCalendarCaptionLayout.dropdown ||
        widget.captionLayout == ShadCalendarCaptionLayout.dropdownMonths;
    final showYearDropdown =
        widget.captionLayout == ShadCalendarCaptionLayout.dropdown ||
        widget.captionLayout == ShadCalendarCaptionLayout.dropdownYears;

    if (!showMonthDropdown && !showYearDropdown) {
      return Text(
        fullLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.typography.resolve(
          const TextStyle(
            fontSize: 14.0,
            fontWeight: FontWeight.w500,
            height: 1.25,
          ),
          color: c.foreground,
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showMonthDropdown)
            _buildDropdownPill(
              theme: theme,
              label: monthShort,
              open:
                  _openDropdownKind == _CalendarDropdownKind.month &&
                  _openDropdownMonthOffset == monthOffset,
              onTap: () =>
                  _toggleDropdown(_CalendarDropdownKind.month, monthOffset),
              semanticLabel: 'Select month',
            )
          else
            Text(
              _monthNames[monthDate.month - 1],
              style: theme.typography.resolve(
                const TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w500,
                  height: 1.25,
                ),
                color: c.foreground,
              ),
            ),
          const SizedBox(width: 4.0),
          if (showYearDropdown)
            _buildDropdownPill(
              theme: theme,
              label: '${monthDate.year}',
              open:
                  _openDropdownKind == _CalendarDropdownKind.year &&
                  _openDropdownMonthOffset == monthOffset,
              onTap: () =>
                  _toggleDropdown(_CalendarDropdownKind.year, monthOffset),
              semanticLabel: 'Select year',
            )
          else
            Text(
              '${monthDate.year}',
              style: theme.typography.resolve(
                const TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w500,
                  height: 1.25,
                ),
                color: c.foreground,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMonthView(
    BuildContext context,
    ShadThemeData theme,
    TextDirection dir,
    int monthOffset,
  ) {
    final c = theme.colors;
    final isRtl = dir == TextDirection.rtl;
    final monthDate = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + monthOffset,
      1,
    );
    final weeks = _buildWeeksForMonth(monthDate);
    final today = _dateOnly(DateTime.now());
    final range = _effectiveRange;
    final colCount = widget.showWeekNumbers ? 8 : 7;
    final gridWidth = colCount * widget.cellSize;

    final isFirst = monthOffset == 0;
    final isLast = monthOffset == widget.numberOfMonths - 1;
    final canPrev = _canGoPreviousMonth();
    final canNext = _canGoNextMonth();

    final prevIcon = isRtl
        ? ShadIconData.chevronRight
        : ShadIconData.chevronLeft;
    final nextIcon = isRtl
        ? ShadIconData.chevronLeft
        : ShadIconData.chevronRight;

    final weekdayOrder = List<int>.generate(
      7,
      (i) => ((_normalizedFirstDayOfWeek % 7) + i) % 7,
    );

    final Widget headerRow = SizedBox(
      height: widget.cellSize,
      width: gridWidth,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.cellSize),
            child: _buildCaption(context, theme, monthDate, monthOffset),
          ),
          if (isFirst)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShadButton(
                variant: widget.buttonVariant,
                size: ShadButtonSize.icon,
                width: widget.cellSize,
                height: widget.cellSize,
                disabled: !canPrev,
                onPressed: canPrev ? _goPreviousMonth : null,
                semanticLabel: widget.previousMonthSemanticLabel,
                child: ShadIcon(prevIcon, size: 16.0),
              ),
            ),
          if (isLast)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ShadButton(
                variant: widget.buttonVariant,
                size: ShadButtonSize.icon,
                width: widget.cellSize,
                height: widget.cellSize,
                disabled: !canNext,
                onPressed: canNext ? _goNextMonth : null,
                semanticLabel: widget.nextMonthSemanticLabel,
                child: ShadIcon(nextIcon, size: 16.0),
              ),
            ),
        ],
      ),
    );

    final weekdayTextStyle = theme.typography.resolve(
      const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400, height: 1.2),
      color: c.mutedForeground,
    );

    final weekdayRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showWeekNumbers)
          SizedBox(width: widget.cellSize, height: 22.0),
        for (final wd in weekdayOrder)
          SizedBox(
            width: widget.cellSize,
            height: 22.0,
            child: Center(
              child: Text(_weekdayNames[wd], style: weekdayTextStyle),
            ),
          ),
      ],
    );

    final weekRows = <Widget>[];
    for (final week in weeks) {
      final weekCells = <Widget>[];
      if (widget.showWeekNumbers) {
        final weekNum = _isoWeekNumber(week.first);
        weekCells.add(
          SizedBox(
            width: widget.cellSize,
            height: widget.cellSize,
            child: Center(child: Text('$weekNum', style: weekdayTextStyle)),
          ),
        );
      }

      for (final day in week) {
        final isOutside = day.month != monthDate.month;
        if (isOutside && !widget.showOutsideDays) {
          weekCells.add(
            SizedBox(width: widget.cellSize, height: widget.cellSize),
          );
          continue;
        }

        final isDisabled = _isDateDisabled(day);
        final isBooked = _isBooked(day);
        final isToday = _isSameDay(day, today);
        final isSelected = !isOutside && _isSelected(day);

        var isRangeStart = false;
        var isRangeEnd = false;
        var isRangeMiddle = false;

        if (!isOutside &&
            widget.mode == ShadCalendarMode.range &&
            range != null &&
            range.start != null) {
          final s = _dateOnly(range.start!);
          final e = range.end != null ? _dateOnly(range.end!) : null;
          isRangeStart = _isSameDay(day, s);
          isRangeEnd = e != null && _isSameDay(day, e);
          if (e != null && day.isAfter(s) && day.isBefore(e)) {
            isRangeMiddle = true;
          }
        }

        final focusNode = _focusNodeFor(day);
        final isFocused = _isSameDay(day, _focusedDate) && focusNode.hasFocus;
        final VoidCallback? onTap = isDisabled
            ? null
            : () => _handleSelectDate(day);

        final dayWidget = widget.dayBuilder != null
            ? widget.dayBuilder!(
                context,
                day,
                ShadCalendarDayState(
                  selected: isSelected,
                  rangeStart: isRangeStart,
                  rangeEnd: isRangeEnd,
                  rangeMiddle: isRangeMiddle,
                  today: isToday,
                  outside: isOutside,
                  disabled: isDisabled,
                  booked: isBooked,
                  focused: isFocused,
                  onSelect: onTap,
                  cellSize: widget.cellSize,
                  focusNode: focusNode,
                ),
              )
            : ShadCalendarDayButton(
                date: day,
                onPressed: onTap,
                selected: isSelected,
                rangeStart: isRangeStart,
                rangeEnd: isRangeEnd,
                rangeMiddle: isRangeMiddle,
                today: isToday,
                outside: isOutside,
                disabled: isDisabled,
                booked: isBooked,
                focused: isFocused,
                cellSize: widget.cellSize,
                focusNode: focusNode,
                onFocusChange: (focused) {
                  if (focused && !_isSameDay(_focusedDate, day)) {
                    setState(() => _focusedDate = day);
                  }
                },
              );

        weekCells.add(dayWidget);
      }

      weekRows.add(
        Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Row(mainAxisSize: MainAxisSize.min, children: weekCells),
        ),
      );
    }

    final monthColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        headerRow,
        const SizedBox(height: 12.0),
        weekdayRow,
        ...weekRows,
      ],
    );

    final hasOpenDropdown =
        _openDropdownKind != null && _openDropdownMonthOffset == monthOffset;

    if (!hasOpenDropdown) {
      return monthColumn;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        monthColumn,
        _buildDropdownOverlay(context, theme, monthDate, monthOffset),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final dir =
        widget.textDirection ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;

    // shadcn/ui: `flex flex-col gap-4 md:flex-row` — multiple months stack
    // vertically on phone-sized windows and sit side by side from `md` up.
    final stackMonths = widget.numberOfMonths > 1 && context.shadIsMobile;
    final monthWidgets = <Widget>[];
    for (var i = 0; i < widget.numberOfMonths; i++) {
      if (i > 0) {
        monthWidgets.add(
          stackMonths
              ? const SizedBox(height: 16.0)
              : const SizedBox(width: 16.0),
        );
      }
      monthWidgets.add(_buildMonthView(context, theme, dir, i));
    }

    Widget body = stackMonths
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: monthWidgets,
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: monthWidgets,
          );

    if (widget.presets != null && widget.presets!.isNotEmpty) {
      body = IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            body,
            const SizedBox(height: 12.0),
            Container(
              padding: const EdgeInsets.only(top: 10.0),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.border, width: 1.0)),
              ),
              child: Wrap(
                spacing: 6.0,
                runSpacing: 6.0,
                children: [
                  for (final preset in widget.presets!)
                    ShadButton(
                      variant: ShadButtonVariant.outline,
                      size: ShadButtonSize.sm,
                      disabled: widget.disabled,
                      onPressed: widget.disabled
                          ? null
                          : () => _handlePresetTap(preset),
                      child: Text(preset.label),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget container = Container(
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? c.background,
        borderRadius: widget.bordered
            ? (widget.borderRadius ?? theme.radii.borderRadiusLg)
            : widget.borderRadius,
        border: widget.bordered
            ? Border.all(color: widget.borderColor ?? c.border, width: 1.0)
            : null,
      ),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) => _handleGridKeyEvent(dir, event),
        child: body,
      ),
    );

    if (widget.textDirection != null) {
      container = Directionality(
        textDirection: widget.textDirection!,
        child: container,
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      enabled: !widget.disabled,
      child: container,
    );
  }
}

class _CalendarDropdownOption extends StatelessWidget {
  const _CalendarDropdownOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    return ShadInteractive(
      onTap: onTap,
      semanticSelected: selected,
      semanticButton: true,
      builder: (context, state) {
        final highlighted = state.hovered || state.focused;
        final bg = highlighted ? c.accent : const Color(0x00000000);
        final fg = highlighted ? c.accentForeground : c.popoverForeground;
        return Container(
          padding: const EdgeInsetsDirectional.fromSTEB(8.0, 6.0, 8.0, 6.0),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: theme.radii.borderRadiusSm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: theme.typography.resolve(
                  theme.typography.bodySm,
                  color: fg,
                ),
              ),
              if (selected) ShadIcon(ShadIconData.check, size: 13.0, color: fg),
            ],
          ),
        );
      },
    );
  }
}
