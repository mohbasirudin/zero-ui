import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import 'button.dart';
import 'calendar.dart';
import 'input.dart';
import 'popover.dart';

export 'calendar.dart'
    show
        ShadCalendarCaptionLayout,
        ShadCalendarMode,
        ShadCalendarPreset,
        ShadDateRange;
export 'popover.dart' show ShadAlign, ShadSide;

const List<String> _fullMonths = <String>[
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

const List<String> _shortMonths = <String>[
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

const Map<String, int> _monthLookup = <String, int>{
  'jan': 1,
  'january': 1,
  'feb': 2,
  'february': 2,
  'mar': 3,
  'march': 3,
  'apr': 4,
  'april': 4,
  'may': 5,
  'jun': 6,
  'june': 6,
  'jul': 7,
  'july': 7,
  'aug': 8,
  'august': 8,
  'sep': 9,
  'sept': 9,
  'september': 9,
  'oct': 10,
  'october': 10,
  'nov': 11,
  'november': 11,
  'dec': 12,
  'december': 12,
};

const Map<String, int> _weekdayLookup = <String, int>{
  'mon': DateTime.monday,
  'monday': DateTime.monday,
  'tue': DateTime.tuesday,
  'tues': DateTime.tuesday,
  'tuesday': DateTime.tuesday,
  'wed': DateTime.wednesday,
  'wednesday': DateTime.wednesday,
  'thu': DateTime.thursday,
  'thur': DateTime.thursday,
  'thurs': DateTime.thursday,
  'thursday': DateTime.thursday,
  'fri': DateTime.friday,
  'friday': DateTime.friday,
  'sat': DateTime.saturday,
  'saturday': DateTime.saturday,
  'sun': DateTime.sunday,
  'sunday': DateTime.sunday,
};

/// Formats [date] as `"June 01, 2025"`.
String shadFormatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  return '${_fullMonths[date.month - 1]} $day, ${date.year}';
}

/// Formats [date] in compact form as `"Jun 01, 2025"`.
String shadFormatShortDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  return '${_shortMonths[date.month - 1]} $day, ${date.year}';
}

/// Formats a [ShadDateRange] as `"Jun 01, 2025 - Jun 20, 2025"` or
/// `"Jun 01, 2025"` when only [ShadDateRange.start] is chosen.
String shadFormatDateRange(ShadDateRange range) {
  if (range.start == null) return '';
  final startText = shadFormatShortDate(range.start!);
  if (range.end == null) return startText;
  return '$startText - ${shadFormatShortDate(range.end!)}';
}

DateTime? _validatedDate(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final candidate = DateTime(year, month, day);
  if (candidate.year != year ||
      candidate.month != month ||
      candidate.day != day) {
    return null;
  }
  return candidate;
}

DateTime _addMonthsClamped(DateTime base, int deltaMonths) {
  final totalMonths = (base.year * 12 + (base.month - 1)) + deltaMonths;
  final targetYear = totalMonths ~/ 12;
  final targetMonth = (totalMonths % 12) + 1;
  final lastDayOfTarget = DateTime(targetYear, targetMonth + 1, 0).day;
  return DateTime(
    targetYear,
    targetMonth,
    base.day.clamp(1, lastDayOfTarget),
  );
}

int? _parseCountToken(String token) {
  switch (token) {
    case 'a':
    case 'an':
    case 'one':
      return 1;
    case 'two':
      return 2;
    case 'three':
      return 3;
    case 'four':
      return 4;
    case 'five':
      return 5;
    case 'six':
      return 6;
    case 'seven':
      return 7;
    case 'ten':
      return 10;
    default:
      return int.tryParse(token);
  }
}

/// Parses ISO-8601 (`2025-06-01`), US numeric (`06/01/2025`), named month
/// (`June 01, 2025`, `1 Jun 2025`), and natural-language relative phrases
/// (`today`, `tomorrow`, `yesterday`, `in 2 days`, `3 days ago`, `in a week`,
/// `next week`, `last month`, `next monday`, etc.) into a local date-only
/// [DateTime], or returns `null` if [input] cannot be parsed.
DateTime? shadParseDate(String input, {DateTime? now}) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return null;

  final ref = now ?? DateTime.now();
  final base = DateTime(ref.year, ref.month, ref.day);
  final lower = trimmed.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  // 1. Direct relative keywords.
  switch (lower) {
    case 'today':
    case 'now':
      return base;
    case 'tomorrow':
    case 'tmrw':
      return DateTime(base.year, base.month, base.day + 1);
    case 'yesterday':
      return DateTime(base.year, base.month, base.day - 1);
    case 'next week':
      return DateTime(base.year, base.month, base.day + 7);
    case 'last week':
      return DateTime(base.year, base.month, base.day - 7);
    case 'next month':
      return _addMonthsClamped(base, 1);
    case 'last month':
      return _addMonthsClamped(base, -1);
    case 'next year':
      return _addMonthsClamped(base, 12);
    case 'last year':
      return _addMonthsClamped(base, -12);
  }

  // 2. "in <N> <unit>" or "<N> <unit> from now".
  final inMatch = RegExp(
    r'^(?:in\s+(\w+)\s+(day|days|week|weeks|month|months|year|years)|(\w+)\s+(day|days|week|weeks|month|months|year|years)\s+from\s+now)$',
  ).firstMatch(lower);
  if (inMatch != null) {
    final countStr = inMatch.group(1) ?? inMatch.group(3)!;
    final unit = inMatch.group(2) ?? inMatch.group(4)!;
    final count = _parseCountToken(countStr);
    if (count != null) {
      if (unit.startsWith('day')) {
        return DateTime(base.year, base.month, base.day + count);
      }
      if (unit.startsWith('week')) {
        return DateTime(base.year, base.month, base.day + count * 7);
      }
      if (unit.startsWith('month')) {
        return _addMonthsClamped(base, count);
      }
      if (unit.startsWith('year')) {
        return _addMonthsClamped(base, count * 12);
      }
    }
  }

  // 3. "<N> <unit> ago".
  final agoMatch = RegExp(
    r'^(\w+)\s+(day|days|week|weeks|month|months|year|years)\s+ago$',
  ).firstMatch(lower);
  if (agoMatch != null) {
    final count = _parseCountToken(agoMatch.group(1)!);
    final unit = agoMatch.group(2)!;
    if (count != null) {
      if (unit.startsWith('day')) {
        return DateTime(base.year, base.month, base.day - count);
      }
      if (unit.startsWith('week')) {
        return DateTime(base.year, base.month, base.day - count * 7);
      }
      if (unit.startsWith('month')) {
        return _addMonthsClamped(base, -count);
      }
      if (unit.startsWith('year')) {
        return _addMonthsClamped(base, -count * 12);
      }
    }
  }

  // 4. "next/last/this <weekday>".
  final weekdayMatch =
      RegExp(r'^(next|last|this)\s+([a-z]+)$').firstMatch(lower);
  if (weekdayMatch != null) {
    final qualifier = weekdayMatch.group(1)!;
    final targetWd = _weekdayLookup[weekdayMatch.group(2)!];
    if (targetWd != null) {
      if (qualifier == 'next') {
        var diff = (targetWd - base.weekday + 7) % 7;
        if (diff == 0) diff = 7;
        return DateTime(base.year, base.month, base.day + diff);
      } else if (qualifier == 'last') {
        var diff = (base.weekday - targetWd + 7) % 7;
        if (diff == 0) diff = 7;
        return DateTime(base.year, base.month, base.day - diff);
      } else {
        final diff = (targetWd - base.weekday + 7) % 7;
        return DateTime(base.year, base.month, base.day + diff);
      }
    }
  }

  // 5. ISO date: YYYY-MM-DD or YYYY/MM/DD.
  final isoMatch =
      RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$').firstMatch(trimmed);
  if (isoMatch != null) {
    return _validatedDate(
      int.parse(isoMatch.group(1)!),
      int.parse(isoMatch.group(2)!),
      int.parse(isoMatch.group(3)!),
    );
  }

  // 6. US numeric date: MM/DD/YYYY or MM-DD-YYYY.
  final usMatch =
      RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$').firstMatch(trimmed);
  if (usMatch != null) {
    return _validatedDate(
      int.parse(usMatch.group(3)!),
      int.parse(usMatch.group(1)!),
      int.parse(usMatch.group(2)!),
    );
  }

  // 7. Named month: "June 01, 2025", "Jun 1st, 2025", "June 1 2025", "June 1".
  final monthFirstMatch = RegExp(
    r'^([a-z]+)\s+(\d{1,2})(?:st|nd|rd|th)?(?:(?:,|\s)+(\d{4}))?$',
  ).firstMatch(lower);
  if (monthFirstMatch != null) {
    final month = _monthLookup[monthFirstMatch.group(1)!];
    if (month != null) {
      final day = int.parse(monthFirstMatch.group(2)!);
      final year = monthFirstMatch.group(3) != null
          ? int.parse(monthFirstMatch.group(3)!)
          : base.year;
      return _validatedDate(year, month, day);
    }
  }

  // 8. Day first: "01 June 2025", "1st Jun 2025", "1 June".
  final dayFirstMatch = RegExp(
    r'^(\d{1,2})(?:st|nd|rd|th)?\s+([a-z]+)(?:(?:,|\s)+(\d{4}))?$',
  ).firstMatch(lower);
  if (dayFirstMatch != null) {
    final month = _monthLookup[dayFirstMatch.group(2)!];
    if (month != null) {
      final day = int.parse(dayFirstMatch.group(1)!);
      final year = dayFirstMatch.group(3) != null
          ? int.parse(dayFirstMatch.group(3)!)
          : base.year;
      return _validatedDate(year, month, day);
    }
  }

  // 9. Full ISO-8601 timestamp fallback (e.g., 2025-06-01T10:30:00Z).
  if (trimmed.contains('T')) {
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) {
      return DateTime(parsed.year, parsed.month, parsed.day);
    }
  }

  return null;
}

/// Single-date picker composing [ShadPopover], [ShadButton], and
/// [ShadCalendar], matching shadcn/ui `DatePicker`.
///
/// Supports controlled ([value]) and uncontrolled ([defaultValue]) selection,
/// quick [presets], [placeholder], optional [clearable] button, [disabled] and
/// [invalid] states, dropdown caption layout, and RTL mirroring.
class ShadDatePicker extends StatefulWidget {
  const ShadDatePicker({
    super.key,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.placeholder = 'Pick a date',
    this.dateFormat,
    this.presets,
    this.captionLayout = ShadCalendarCaptionLayout.label,
    this.minDate,
    this.maxDate,
    this.startYear,
    this.endYear,
    this.disabledDates,
    this.disabledDatePredicate,
    this.bookedDates,
    this.showOutsideDays = true,
    this.showWeekNumbers = false,
    this.firstDayOfWeek = DateTime.sunday,
    this.cellSize = 32.0,
    this.clearable = false,
    this.closeOnSelect = true,
    this.disabled = false,
    this.invalid = false,
    this.width = 240.0,
    this.side = ShadSide.bottom,
    this.align = ShadAlign.start,
    this.sideOffset = 4.0,
    this.leadingIcon,
    this.trailingIcon,
    this.monthNames,
    this.shortMonthNames,
    this.weekdayNames,
    this.textDirection,
    this.clearSemanticLabel = 'Clear date',
    this.semanticLabel,
  });

  final DateTime? value;
  final DateTime? defaultValue;
  final ValueChanged<DateTime?>? onChanged;
  final bool? open;
  final bool defaultOpen;
  final ValueChanged<bool>? onOpenChange;
  final String placeholder;
  final String Function(DateTime date)? dateFormat;
  final List<ShadCalendarPreset>? presets;
  final ShadCalendarCaptionLayout captionLayout;
  final DateTime? minDate;
  final DateTime? maxDate;
  final int? startYear;
  final int? endYear;
  final List<DateTime>? disabledDates;
  final bool Function(DateTime date)? disabledDatePredicate;
  final List<DateTime>? bookedDates;
  final bool showOutsideDays;
  final bool showWeekNumbers;
  final int firstDayOfWeek;
  final double cellSize;
  final bool clearable;
  final bool closeOnSelect;
  final bool disabled;
  final bool invalid;
  final double? width;
  final ShadSide side;
  final ShadAlign align;
  final double sideOffset;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final List<String>? monthNames;
  final List<String>? shortMonthNames;
  final List<String>? weekdayNames;
  final TextDirection? textDirection;
  final String clearSemanticLabel;
  final String? semanticLabel;

  @override
  State<ShadDatePicker> createState() => _ShadDatePickerState();
}

class _ShadDatePickerState extends State<ShadDatePicker> {
  DateTime? _uncontrolledValue;
  late bool _uncontrolledOpen;
  bool _wasControlled = false;

  bool get _isControlled => widget.value != null || _wasControlled;
  DateTime? get _currentValue =>
      _isControlled ? widget.value : _uncontrolledValue;
  bool get _isOpen => !widget.disabled && (widget.open ?? _uncontrolledOpen);

  @override
  void initState() {
    super.initState();
    _wasControlled = widget.value != null;
    _uncontrolledValue = widget.value ?? widget.defaultValue;
    _uncontrolledOpen = widget.defaultOpen;
  }

  @override
  void didUpdateWidget(ShadDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null) {
      _wasControlled = true;
    }
    if (widget.disabled && _uncontrolledOpen) {
      _uncontrolledOpen = false;
    }
  }

  void _setOpen(bool next) {
    if (widget.disabled && next) return;
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
    }
    widget.onOpenChange?.call(next);
  }

  void _handleSelect(DateTime? next) {
    if (!_isControlled) {
      setState(() => _uncontrolledValue = next);
    }
    widget.onChanged?.call(next);
    if (widget.closeOnSelect && next != null) {
      _setOpen(false);
    }
  }

  void _handleClear() {
    if (widget.disabled) return;
    if (!_isControlled) {
      setState(() => _uncontrolledValue = null);
    }
    widget.onChanged?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final dir = widget.textDirection ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;
    final current = _currentValue;
    final formatted = current != null
        ? (widget.dateFormat?.call(current) ?? shadFormatDate(current))
        : null;

    final hasExplicitWidth = widget.width != null;
    final Widget triggerRow = Row(
      mainAxisSize: hasExplicitWidth ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        widget.leadingIcon ??
            ShadIcon(
              ShadIconData.calendar,
              size: 16.0,
              color: c.mutedForeground,
            ),
        const SizedBox(width: 8.0),
        Flexible(
          fit: hasExplicitWidth ? FlexFit.tight : FlexFit.loose,
          child: Text(
            formatted ?? widget.placeholder,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.resolve(
              const TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w400,
                height: 1.2,
              ),
              color: formatted != null ? c.foreground : c.mutedForeground,
            ),
          ),
        ),
        if (widget.clearable && current != null && !widget.disabled) ...[
          const SizedBox(width: 4.0),
          Semantics(
            button: true,
            label: widget.clearSemanticLabel,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _handleClear,
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: ShadIcon(
                  ShadIconData.x,
                  size: 14.0,
                  color: c.mutedForeground,
                ),
              ),
            ),
          ),
        ],
        if (widget.trailingIcon != null) ...[
          const SizedBox(width: 4.0),
          widget.trailingIcon!,
        ] else ...[
          const SizedBox(width: 4.0),
          ShadIcon(
            ShadIconData.chevronDown,
            size: 14.0,
            color: c.mutedForeground,
          ),
        ],
      ],
    );

    final Widget triggerButton = ShadButton(
      variant: ShadButtonVariant.outline,
      disabled: widget.disabled,
      width: widget.width,
      fullWidth: hasExplicitWidth,
      padding: const EdgeInsetsDirectional.fromSTEB(12.0, 0.0, 10.0, 0.0),
      borderColor: widget.invalid ? c.destructive : null,
      semanticLabel: widget.semanticLabel ?? formatted ?? widget.placeholder,
      onPressed: widget.disabled ? null : () => _setOpen(!_isOpen),
      child: hasExplicitWidth ? Expanded(child: triggerRow) : triggerRow,
    );

    Widget popover = ShadPopover(
      open: _isOpen,
      onOpenChange: _setOpen,
      side: widget.side,
      align: widget.align,
      sideOffset: widget.sideOffset,
      trigger: ShadPopoverTrigger(
        enabled: !widget.disabled,
        builder: (context, _) => triggerButton,
      ),
      content: ShadPopoverContent(
        side: widget.side,
        align: widget.align,
        sideOffset: widget.sideOffset,
        padding: EdgeInsets.zero,
        maxWidth: double.infinity,
        child: Directionality(
          textDirection: dir,
          child: ShadCalendar(
            mode: ShadCalendarMode.single,
            selected: current,
            defaultMonth: current,
            onSelect: _handleSelect,
            captionLayout: widget.captionLayout,
            minDate: widget.minDate,
            maxDate: widget.maxDate,
            startYear: widget.startYear,
            endYear: widget.endYear,
            disabled: widget.disabled,
            disabledDates: widget.disabledDates,
            disabledDatePredicate: widget.disabledDatePredicate,
            bookedDates: widget.bookedDates,
            showOutsideDays: widget.showOutsideDays,
            showWeekNumbers: widget.showWeekNumbers,
            firstDayOfWeek: widget.firstDayOfWeek,
            cellSize: widget.cellSize,
            presets: widget.presets,
            bordered: false,
            backgroundColor: c.popover,
            monthNames: widget.monthNames,
            shortMonthNames: widget.shortMonthNames,
            weekdayNames: widget.weekdayNames,
            textDirection: dir,
          ),
        ),
      ),
    );

    if (widget.textDirection != null) {
      popover = Directionality(
        textDirection: widget.textDirection!,
        child: popover,
      );
    }

    return popover;
  }
}

/// Date range picker composing [ShadPopover], [ShadButton], and
/// [ShadCalendar] in [ShadCalendarMode.range] (defaulting to 2 visible months),
/// matching shadcn/ui `DatePickerWithRange`.
class ShadDateRangePicker extends StatefulWidget {
  const ShadDateRangePicker({
    super.key,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.numberOfMonths = 2,
    this.placeholder = 'Pick a date range',
    this.rangeFormat,
    this.presets,
    this.captionLayout = ShadCalendarCaptionLayout.label,
    this.minDate,
    this.maxDate,
    this.startYear,
    this.endYear,
    this.disabledDates,
    this.disabledDatePredicate,
    this.bookedDates,
    this.showOutsideDays = true,
    this.showWeekNumbers = false,
    this.firstDayOfWeek = DateTime.sunday,
    this.cellSize = 32.0,
    this.clearable = false,
    this.closeOnSelect = false,
    this.disabled = false,
    this.invalid = false,
    this.width = 280.0,
    this.side = ShadSide.bottom,
    this.align = ShadAlign.start,
    this.sideOffset = 4.0,
    this.monthNames,
    this.shortMonthNames,
    this.weekdayNames,
    this.textDirection,
    this.clearSemanticLabel = 'Clear date range',
    this.semanticLabel,
  }) : assert(numberOfMonths >= 1, 'numberOfMonths must be at least 1');

  final ShadDateRange? value;
  final ShadDateRange? defaultValue;
  final ValueChanged<ShadDateRange?>? onChanged;
  final bool? open;
  final bool defaultOpen;
  final ValueChanged<bool>? onOpenChange;
  final int numberOfMonths;
  final String placeholder;
  final String Function(ShadDateRange range)? rangeFormat;
  final List<ShadCalendarPreset>? presets;
  final ShadCalendarCaptionLayout captionLayout;
  final DateTime? minDate;
  final DateTime? maxDate;
  final int? startYear;
  final int? endYear;
  final List<DateTime>? disabledDates;
  final bool Function(DateTime date)? disabledDatePredicate;
  final List<DateTime>? bookedDates;
  final bool showOutsideDays;
  final bool showWeekNumbers;
  final int firstDayOfWeek;
  final double cellSize;
  final bool clearable;
  final bool closeOnSelect;
  final bool disabled;
  final bool invalid;
  final double? width;
  final ShadSide side;
  final ShadAlign align;
  final double sideOffset;
  final List<String>? monthNames;
  final List<String>? shortMonthNames;
  final List<String>? weekdayNames;
  final TextDirection? textDirection;
  final String clearSemanticLabel;
  final String? semanticLabel;

  @override
  State<ShadDateRangePicker> createState() => _ShadDateRangePickerState();
}

class _ShadDateRangePickerState extends State<ShadDateRangePicker> {
  ShadDateRange? _uncontrolledValue;
  late bool _uncontrolledOpen;
  bool _wasControlled = false;

  bool get _isControlled => widget.value != null || _wasControlled;
  ShadDateRange? get _currentValue =>
      _isControlled ? widget.value : _uncontrolledValue;
  bool get _isOpen => !widget.disabled && (widget.open ?? _uncontrolledOpen);

  @override
  void initState() {
    super.initState();
    _wasControlled = widget.value != null;
    _uncontrolledValue = widget.value ?? widget.defaultValue;
    _uncontrolledOpen = widget.defaultOpen;
  }

  @override
  void didUpdateWidget(ShadDateRangePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null) {
      _wasControlled = true;
    }
    if (widget.disabled && _uncontrolledOpen) {
      _uncontrolledOpen = false;
    }
  }

  void _setOpen(bool next) {
    if (widget.disabled && next) return;
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
    }
    widget.onOpenChange?.call(next);
  }

  void _handleSelectRange(ShadDateRange? next) {
    if (!_isControlled) {
      setState(() => _uncontrolledValue = next);
    }
    widget.onChanged?.call(next);
    if (widget.closeOnSelect && next != null && next.isComplete) {
      _setOpen(false);
    }
  }

  void _handleClear() {
    if (widget.disabled) return;
    if (!_isControlled) {
      setState(() => _uncontrolledValue = null);
    }
    widget.onChanged?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final dir = widget.textDirection ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;
    final current = _currentValue;
    final hasRange = current != null && current.start != null;
    final formatted = hasRange
        ? (widget.rangeFormat?.call(current) ?? shadFormatDateRange(current))
        : null;

    final hasExplicitWidth = widget.width != null;
    final Widget triggerRow = Row(
      mainAxisSize: hasExplicitWidth ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ShadIcon(
          ShadIconData.calendar,
          size: 16.0,
          color: c.mutedForeground,
        ),
        const SizedBox(width: 8.0),
        Flexible(
          fit: hasExplicitWidth ? FlexFit.tight : FlexFit.loose,
          child: Text(
            formatted ?? widget.placeholder,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.resolve(
              const TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w400,
                height: 1.2,
              ),
              color: formatted != null ? c.foreground : c.mutedForeground,
            ),
          ),
        ),
        if (widget.clearable && hasRange && !widget.disabled) ...[
          const SizedBox(width: 4.0),
          Semantics(
            button: true,
            label: widget.clearSemanticLabel,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _handleClear,
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: ShadIcon(
                  ShadIconData.x,
                  size: 14.0,
                  color: c.mutedForeground,
                ),
              ),
            ),
          ),
        ],
      ],
    );

    final Widget triggerButton = ShadButton(
      variant: ShadButtonVariant.outline,
      disabled: widget.disabled,
      width: widget.width,
      fullWidth: hasExplicitWidth,
      padding: const EdgeInsetsDirectional.fromSTEB(12.0, 0.0, 10.0, 0.0),
      borderColor: widget.invalid ? c.destructive : null,
      semanticLabel: widget.semanticLabel ?? formatted ?? widget.placeholder,
      onPressed: widget.disabled ? null : () => _setOpen(!_isOpen),
      child: hasExplicitWidth ? Expanded(child: triggerRow) : triggerRow,
    );

    Widget popover = ShadPopover(
      open: _isOpen,
      onOpenChange: _setOpen,
      side: widget.side,
      align: widget.align,
      sideOffset: widget.sideOffset,
      trigger: ShadPopoverTrigger(
        enabled: !widget.disabled,
        builder: (context, _) => triggerButton,
      ),
      content: ShadPopoverContent(
        side: widget.side,
        align: widget.align,
        sideOffset: widget.sideOffset,
        padding: EdgeInsets.zero,
        maxWidth: double.infinity,
        child: Directionality(
          textDirection: dir,
          child: ShadCalendar(
            mode: ShadCalendarMode.range,
            selectedRange: current,
            defaultMonth: current?.start,
            onSelectRange: _handleSelectRange,
            numberOfMonths: widget.numberOfMonths,
            captionLayout: widget.captionLayout,
            minDate: widget.minDate,
            maxDate: widget.maxDate,
            startYear: widget.startYear,
            endYear: widget.endYear,
            disabled: widget.disabled,
            disabledDates: widget.disabledDates,
            disabledDatePredicate: widget.disabledDatePredicate,
            bookedDates: widget.bookedDates,
            showOutsideDays: widget.showOutsideDays,
            showWeekNumbers: widget.showWeekNumbers,
            firstDayOfWeek: widget.firstDayOfWeek,
            cellSize: widget.cellSize,
            presets: widget.presets,
            bordered: false,
            backgroundColor: c.popover,
            monthNames: widget.monthNames,
            shortMonthNames: widget.shortMonthNames,
            weekdayNames: widget.weekdayNames,
            textDirection: dir,
          ),
        ),
      ),
    );

    if (widget.textDirection != null) {
      popover = Directionality(
        textDirection: widget.textDirection!,
        child: popover,
      );
    }

    return popover;
  }
}

/// Combined date and time picker composing [ShadDatePicker] with numeric
/// hour, minute, and optional second [ShadInput] controls, matching shadcn/ui
/// `DatePickerTime`.
class ShadDateTimePicker extends StatefulWidget {
  const ShadDateTimePicker({
    super.key,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.showSeconds = true,
    this.placeholder = 'Select date',
    this.dateLabel,
    this.timeLabel,
    this.dateFormat,
    this.captionLayout = ShadCalendarCaptionLayout.dropdown,
    this.minDate,
    this.maxDate,
    this.disabledDates,
    this.disabledDatePredicate,
    this.bookedDates,
    this.presets,
    this.clearable = false,
    this.disabled = false,
    this.invalid = false,
    this.dateWidth = 180.0,
    this.textDirection,
    this.semanticLabel,
  });

  final DateTime? value;
  final DateTime? defaultValue;
  final ValueChanged<DateTime?>? onChanged;
  final bool showSeconds;
  final String placeholder;
  final String? dateLabel;
  final String? timeLabel;
  final String Function(DateTime date)? dateFormat;
  final ShadCalendarCaptionLayout captionLayout;
  final DateTime? minDate;
  final DateTime? maxDate;
  final List<DateTime>? disabledDates;
  final bool Function(DateTime date)? disabledDatePredicate;
  final List<DateTime>? bookedDates;
  final List<ShadCalendarPreset>? presets;
  final bool clearable;
  final bool disabled;
  final bool invalid;
  final double dateWidth;
  final TextDirection? textDirection;
  final String? semanticLabel;

  @override
  State<ShadDateTimePicker> createState() => _ShadDateTimePickerState();
}

class _ShadDateTimePickerState extends State<ShadDateTimePicker> {
  DateTime? _uncontrolledValue;
  bool _wasControlled = false;

  late final TextEditingController _hourController;
  late final TextEditingController _minuteController;
  late final TextEditingController _secondController;
  late final FocusNode _hourFocus;
  late final FocusNode _minuteFocus;
  late final FocusNode _secondFocus;

  int _hour = 0;
  int _minute = 0;
  int _second = 0;

  bool get _isControlled => widget.value != null || _wasControlled;
  DateTime? get _currentValue =>
      _isControlled ? widget.value : _uncontrolledValue;

  @override
  void initState() {
    super.initState();
    _wasControlled = widget.value != null;
    _uncontrolledValue = widget.value ?? widget.defaultValue;
    final initial = _currentValue;
    _hour = initial?.hour ?? 0;
    _minute = initial?.minute ?? 0;
    _second = initial?.second ?? 0;

    _hourController =
        TextEditingController(text: _hour.toString().padLeft(2, '0'));
    _minuteController =
        TextEditingController(text: _minute.toString().padLeft(2, '0'));
    _secondController =
        TextEditingController(text: _second.toString().padLeft(2, '0'));
    _hourFocus = FocusNode(onKeyEvent: (_, e) => _handleTimeKey(e, 0));
    _minuteFocus = FocusNode(onKeyEvent: (_, e) => _handleTimeKey(e, 1));
    _secondFocus = FocusNode(onKeyEvent: (_, e) => _handleTimeKey(e, 2));
  }

  @override
  void didUpdateWidget(ShadDateTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null) {
      _wasControlled = true;
      if (widget.value != oldWidget.value) {
        _syncTimeControllers(widget.value!);
      }
    }
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _secondController.dispose();
    _hourFocus.dispose();
    _minuteFocus.dispose();
    _secondFocus.dispose();
    super.dispose();
  }

  void _syncTimeControllers(DateTime dt) {
    _hour = dt.hour;
    _minute = dt.minute;
    _second = dt.second;
    final hText = _hour.toString().padLeft(2, '0');
    final mText = _minute.toString().padLeft(2, '0');
    final sText = _second.toString().padLeft(2, '0');
    if (_hourController.text != hText) _hourController.text = hText;
    if (_minuteController.text != mText) _minuteController.text = mText;
    if (_secondController.text != sText) _secondController.text = sText;
  }

  void _emitDateTime(DateTime? next) {
    if (!_isControlled) {
      setState(() => _uncontrolledValue = next);
    }
    widget.onChanged?.call(next);
  }

  void _handleDateSelected(DateTime? dateOnly) {
    if (dateOnly == null) {
      _emitDateTime(null);
      return;
    }
    _emitDateTime(
      DateTime(
        dateOnly.year,
        dateOnly.month,
        dateOnly.day,
        _hour,
        _minute,
        widget.showSeconds ? _second : 0,
      ),
    );
  }

  void _updateTimeComponent({int? hour, int? minute, int? second}) {
    if (widget.disabled) return;
    if (hour != null) _hour = hour.clamp(0, 23);
    if (minute != null) _minute = minute.clamp(0, 59);
    if (second != null) _second = second.clamp(0, 59);

    final base = _currentValue ?? DateTime.now();
    _emitDateTime(
      DateTime(
        base.year,
        base.month,
        base.day,
        _hour,
        _minute,
        widget.showSeconds ? _second : 0,
      ),
    );
  }

  KeyEventResult _handleTimeKey(KeyEvent event, int part) {
    if (widget.disabled) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final delta = event.logicalKey == LogicalKeyboardKey.arrowUp
        ? 1
        : event.logicalKey == LogicalKeyboardKey.arrowDown
            ? -1
            : 0;
    if (delta == 0) return KeyEventResult.ignored;

    if (part == 0) {
      final next = (_hour + delta + 24) % 24;
      _hourController.text = next.toString().padLeft(2, '0');
      _updateTimeComponent(hour: next);
    } else if (part == 1) {
      final next = (_minute + delta + 60) % 60;
      _minuteController.text = next.toString().padLeft(2, '0');
      _updateTimeComponent(minute: next);
    } else {
      final next = (_second + delta + 60) % 60;
      _secondController.text = next.toString().padLeft(2, '0');
      _updateTimeComponent(second: next);
    }
    return KeyEventResult.handled;
  }

  Widget _buildSegmentInput({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String semanticLabel,
    required int maxValue,
    required ValueChanged<int> onValidNumber,
  }) {
    return SizedBox(
      width: 34.0,
      child: ShadInput(
        controller: controller,
        focusNode: focusNode,
        enabled: !widget.disabled,
        borderless: true,
        height: 34.0,
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLength: 2,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        semanticLabel: semanticLabel,
        onChanged: (raw) {
          if (raw.isEmpty) return;
          final parsed = int.tryParse(raw);
          if (parsed == null) return;
          final clamped = parsed.clamp(0, maxValue);
          onValidNumber(clamped);
        },
        onEditingComplete: () {
          final parsed = int.tryParse(controller.text) ?? 0;
          final clamped = parsed.clamp(0, maxValue);
          controller.text = clamped.toString().padLeft(2, '0');
          onValidNumber(clamped);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final dir = widget.textDirection ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;

    final labelStyle = theme.typography.resolve(
      theme.typography.label,
      color: c.foreground,
    );

    final dateColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.dateLabel != null) ...[
          Text(widget.dateLabel!, style: labelStyle),
          const SizedBox(height: 6.0),
        ],
        ShadDatePicker(
          value: _currentValue,
          onChanged: _handleDateSelected,
          placeholder: widget.placeholder,
          dateFormat: widget.dateFormat,
          captionLayout: widget.captionLayout,
          minDate: widget.minDate,
          maxDate: widget.maxDate,
          disabledDates: widget.disabledDates,
          disabledDatePredicate: widget.disabledDatePredicate,
          bookedDates: widget.bookedDates,
          presets: widget.presets,
          clearable: widget.clearable,
          disabled: widget.disabled,
          invalid: widget.invalid,
          width: widget.dateWidth,
          textDirection: dir,
        ),
      ],
    );

    final timeBoxBorder = widget.invalid ? c.destructive : c.input;
    final colonStyle = theme.typography.resolve(
      theme.typography.body,
      color: c.mutedForeground,
    );

    Widget timeBox = Container(
      height: 36.0,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? c.input.withValues(alpha: 0.3)
            : c.background,
        borderRadius: theme.radii.borderRadiusMd,
        border: Border.all(color: timeBoxBorder, width: 1.0),
        boxShadow: shadFocusRingShadows(
          theme,
          focused: false,
          invalid: widget.invalid,
          baseShadows: theme.shadows.xs,
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ShadIcon(
              ShadIconData.clock,
              size: 14.0,
              color: c.mutedForeground,
            ),
            const SizedBox(width: 4.0),
            _buildSegmentInput(
              controller: _hourController,
              focusNode: _hourFocus,
              semanticLabel: 'Hours',
              maxValue: 23,
              onValidNumber: (h) => _updateTimeComponent(hour: h),
            ),
            Text(':', style: colonStyle),
            _buildSegmentInput(
              controller: _minuteController,
              focusNode: _minuteFocus,
              semanticLabel: 'Minutes',
              maxValue: 59,
              onValidNumber: (m) => _updateTimeComponent(minute: m),
            ),
            if (widget.showSeconds) ...[
              Text(':', style: colonStyle),
              _buildSegmentInput(
                controller: _secondController,
                focusNode: _secondFocus,
                semanticLabel: 'Seconds',
                maxValue: 59,
                onValidNumber: (s) => _updateTimeComponent(second: s),
              ),
            ],
          ],
        ),
      ),
    );

    if (widget.disabled) {
      timeBox = Opacity(opacity: 0.5, child: timeBox);
    }

    final timeColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.timeLabel != null) ...[
          Text(widget.timeLabel!, style: labelStyle),
          const SizedBox(height: 6.0),
        ],
        timeBox,
      ],
    );

    Widget result = Wrap(
      spacing: 12.0,
      runSpacing: 8.0,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [dateColumn, timeColumn],
    );

    if (widget.textDirection != null) {
      result = Directionality(textDirection: widget.textDirection!, child: result);
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      enabled: !widget.disabled,
      child: result,
    );
  }
}

/// Editable date input with an inline calendar popover trigger and automatic
/// natural-language / ISO date parsing via [shadParseDate], matching shadcn/ui
/// `DatePickerInput` and `DatePickerNaturalLanguage`.
class ShadDateInputPicker extends StatefulWidget {
  const ShadDateInputPicker({
    super.key,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.controller,
    this.initialText,
    this.placeholder = 'June 01, 2025',
    this.dateFormat,
    this.dateParser,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.captionLayout = ShadCalendarCaptionLayout.dropdown,
    this.minDate,
    this.maxDate,
    this.startYear,
    this.endYear,
    this.disabledDates,
    this.disabledDatePredicate,
    this.bookedDates,
    this.presets,
    this.clearable = false,
    this.disabled = false,
    this.invalid = false,
    this.width = 240.0,
    this.side = ShadSide.bottom,
    this.align = ShadAlign.end,
    this.sideOffset = 8.0,
    this.helperTextBuilder,
    this.monthNames,
    this.shortMonthNames,
    this.weekdayNames,
    this.textDirection,
    this.calendarButtonSemanticLabel = 'Select date',
    this.clearSemanticLabel = 'Clear date',
    this.semanticLabel,
  });

  final DateTime? value;
  final DateTime? defaultValue;
  final ValueChanged<DateTime?>? onChanged;
  final TextEditingController? controller;
  final String? initialText;
  final String placeholder;
  final String Function(DateTime date)? dateFormat;
  final DateTime? Function(String input)? dateParser;
  final bool? open;
  final bool defaultOpen;
  final ValueChanged<bool>? onOpenChange;
  final ShadCalendarCaptionLayout captionLayout;
  final DateTime? minDate;
  final DateTime? maxDate;
  final int? startYear;
  final int? endYear;
  final List<DateTime>? disabledDates;
  final bool Function(DateTime date)? disabledDatePredicate;
  final List<DateTime>? bookedDates;
  final List<ShadCalendarPreset>? presets;
  final bool clearable;
  final bool disabled;
  final bool invalid;
  final double? width;
  final ShadSide side;
  final ShadAlign align;
  final double sideOffset;
  final Widget Function(BuildContext context, DateTime? date)?
      helperTextBuilder;
  final List<String>? monthNames;
  final List<String>? shortMonthNames;
  final List<String>? weekdayNames;
  final TextDirection? textDirection;
  final String calendarButtonSemanticLabel;
  final String clearSemanticLabel;
  final String? semanticLabel;

  @override
  State<ShadDateInputPicker> createState() => _ShadDateInputPickerState();
}

class _ShadDateInputPickerState extends State<ShadDateInputPicker> {
  TextEditingController? _internalController;
  late final FocusNode _inputFocusNode;

  DateTime? _uncontrolledValue;
  DateTime? _displayedMonth;
  late bool _uncontrolledOpen;
  bool _wasControlled = false;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  bool get _isControlled => widget.value != null || _wasControlled;
  DateTime? get _currentValue =>
      _isControlled ? widget.value : _uncontrolledValue;
  bool get _isOpen => !widget.disabled && (widget.open ?? _uncontrolledOpen);

  String _format(DateTime? d) =>
      d == null ? '' : (widget.dateFormat?.call(d) ?? shadFormatDate(d));

  DateTime? _parse(String text) =>
      widget.dateParser != null ? widget.dateParser!(text) : shadParseDate(text);

  bool _isAllowedDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    if (widget.minDate != null) {
      final minD = DateTime(
        widget.minDate!.year,
        widget.minDate!.month,
        widget.minDate!.day,
      );
      if (d.isBefore(minD)) return false;
    }
    if (widget.maxDate != null) {
      final maxD = DateTime(
        widget.maxDate!.year,
        widget.maxDate!.month,
        widget.maxDate!.day,
      );
      if (d.isAfter(maxD)) return false;
    }
    if (widget.disabledDates != null &&
        widget.disabledDates!.any(
          (item) =>
              item.year == d.year && item.month == d.month && item.day == d.day,
        )) {
      return false;
    }
    if (widget.bookedDates != null &&
        widget.bookedDates!.any(
          (item) =>
              item.year == d.year && item.month == d.month && item.day == d.day,
        )) {
      return false;
    }
    if (widget.disabledDatePredicate?.call(d) ?? false) return false;
    return true;
  }

  @override
  void initState() {
    super.initState();
    _wasControlled = widget.value != null;
    _uncontrolledOpen = widget.defaultOpen;

    DateTime? seedDate = widget.value ?? widget.defaultValue;
    String seedText;
    if (widget.controller != null) {
      seedText = widget.controller!.text;
      seedDate ??= _parse(seedText);
    } else if (widget.initialText != null) {
      seedText = widget.initialText!;
      seedDate ??= _parse(seedText);
      _internalController = TextEditingController(text: seedText);
    } else {
      seedText = _format(seedDate);
      _internalController = TextEditingController(text: seedText);
    }

    _uncontrolledValue = seedDate;
    if (seedDate != null) {
      _displayedMonth = DateTime(seedDate.year, seedDate.month, 1);
    }

    _inputFocusNode = FocusNode(onKeyEvent: _handleInputKeyEvent);
  }

  @override
  void didUpdateWidget(ShadDateInputPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null && widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      } else if (oldWidget.controller != null && widget.controller == null) {
        _internalController =
            TextEditingController(text: _format(widget.value));
      }
    }
    if (widget.value != null) {
      _wasControlled = true;
      if (widget.value != oldWidget.value) {
        _displayedMonth = DateTime(widget.value!.year, widget.value!.month, 1);
        final formatted = _format(widget.value);
        if (_effectiveController.text != formatted &&
            !_inputFocusNode.hasFocus) {
          _effectiveController.text = formatted;
        }
      }
    }
    if (widget.disabled && _uncontrolledOpen) {
      _uncontrolledOpen = false;
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _setOpen(bool next) {
    if (widget.disabled && next) return;
    if (_isOpen == next) return;
    if (widget.open == null) {
      setState(() => _uncontrolledOpen = next);
    }
    widget.onOpenChange?.call(next);
  }

  KeyEventResult _handleInputKeyEvent(FocusNode node, KeyEvent event) {
    if (widget.disabled || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _setOpen(true);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape && _isOpen) {
      _setOpen(false);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _handleTextChanged(String text) {
    if (text.trim().isEmpty) {
      setState(() {
        if (!_isControlled) {
          _uncontrolledValue = null;
        }
      });
      widget.onChanged?.call(null);
      return;
    }
    final parsed = _parse(text);
    if (parsed != null && _isAllowedDate(parsed)) {
      setState(() {
        if (!_isControlled) {
          _uncontrolledValue = parsed;
        }
        _displayedMonth = DateTime(parsed.year, parsed.month, 1);
      });
      widget.onChanged?.call(parsed);
    } else if (widget.clearable) {
      setState(() {});
    }
  }

  void _handleCalendarSelect(DateTime? next) {
    if (!_isControlled) {
      setState(() => _uncontrolledValue = next);
    }
    if (next != null) {
      _displayedMonth = DateTime(next.year, next.month, 1);
      _effectiveController.text = _format(next);
      _setOpen(false);
    } else {
      _effectiveController.clear();
    }
    widget.onChanged?.call(next);
  }

  void _handleClear() {
    if (widget.disabled) return;
    _effectiveController.clear();
    if (!_isControlled) {
      setState(() => _uncontrolledValue = null);
    }
    widget.onChanged?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final dir = widget.textDirection ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;
    final current = _currentValue;

    final Widget calendarTrigger = ShadPopover(
      open: _isOpen,
      onOpenChange: _setOpen,
      side: widget.side,
      align: widget.align,
      sideOffset: widget.sideOffset,
      dismissOnEscape: true,
      trigger: ShadPopoverTrigger(
        enabled: !widget.disabled,
        builder: (context, toggle) {
          return ShadButton(
            variant: ShadButtonVariant.ghost,
            size: ShadButtonSize.iconXs,
            disabled: widget.disabled,
            semanticLabel: widget.calendarButtonSemanticLabel,
            onPressed: widget.disabled ? null : toggle,
            child: ShadIcon(
              ShadIconData.calendar,
              size: 14.0,
              color: c.mutedForeground,
            ),
          );
        },
      ),
      content: ShadPopoverContent(
        side: widget.side,
        align: widget.align,
        sideOffset: widget.sideOffset,
        padding: EdgeInsets.zero,
        maxWidth: double.infinity,
        child: Directionality(
          textDirection: dir,
          child: ShadCalendar(
            mode: ShadCalendarMode.single,
            selected: current,
            month: _displayedMonth,
            onMonthChange: (m) => setState(() => _displayedMonth = m),
            onSelect: _handleCalendarSelect,
            captionLayout: widget.captionLayout,
            minDate: widget.minDate,
            maxDate: widget.maxDate,
            startYear: widget.startYear,
            endYear: widget.endYear,
            disabled: widget.disabled,
            disabledDates: widget.disabledDates,
            disabledDatePredicate: widget.disabledDatePredicate,
            bookedDates: widget.bookedDates,
            presets: widget.presets,
            bordered: false,
            backgroundColor: c.popover,
            monthNames: widget.monthNames,
            shortMonthNames: widget.shortMonthNames,
            weekdayNames: widget.weekdayNames,
            textDirection: dir,
          ),
        ),
      ),
    );

    final trailingControls = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.clearable &&
            !widget.disabled &&
            (_effectiveController.text.isNotEmpty || current != null)) ...[
          ShadButton(
            variant: ShadButtonVariant.ghost,
            size: ShadButtonSize.iconXs,
            semanticLabel: widget.clearSemanticLabel,
            onPressed: _handleClear,
            child: ShadIcon(
              ShadIconData.x,
              size: 13.0,
              color: c.mutedForeground,
            ),
          ),
          const SizedBox(width: 2.0),
        ],
        calendarTrigger,
      ],
    );

    Widget result = ShadInput(
      controller: _effectiveController,
      focusNode: _inputFocusNode,
      placeholder: widget.placeholder,
      enabled: !widget.disabled,
      invalid: widget.invalid,
      width: widget.width,
      padding: const EdgeInsetsDirectional.fromSTEB(12.0, 0.0, 6.0, 0.0),
      trailing: trailingControls,
      onChanged: _handleTextChanged,
      textDirection: widget.textDirection,
      semanticLabel: widget.semanticLabel,
    );

    if (widget.helperTextBuilder != null) {
      result = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          result,
          const SizedBox(height: 6.0),
          DefaultTextStyle.merge(
            style: theme.typography.resolve(
              theme.typography.bodySm,
              color: c.mutedForeground,
            ),
            child: widget.helperTextBuilder!(context, current),
          ),
        ],
      );
    }

    if (widget.textDirection != null) {
      result = Directionality(
        textDirection: widget.textDirection!,
        child: result,
      );
    }

    return result;
  }
}
