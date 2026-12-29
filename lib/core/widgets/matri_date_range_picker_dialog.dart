import 'package:flutter/material.dart';

/// Shows a rounded date-range picker popup matching the Material 3 DOB
/// [showDatePicker] dialog: brand header, single-month calendar with chevron
/// navigation and a year picker, and bottom-right Cancel / OK actions.
Future<DateTimeRange?> showMatriDateRangePicker({
  required BuildContext context,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTimeRange? initialDateRange,
  String? confirmText,
  String? cancelText,
  String? helpText,
}) {
  return showDialog<DateTimeRange>(
    context: context,
    builder: (BuildContext context) {
      return MatriDateRangePickerDialog(
        firstDate: firstDate,
        lastDate: lastDate,
        initialDateRange: initialDateRange,
        confirmText: confirmText,
        cancelText: cancelText,
        helpText: helpText,
      );
    },
  );
}

/// Rounded pop-up date-range picker dialog modeled after Material 3's
/// [DatePickerDialog].
class MatriDateRangePickerDialog extends StatefulWidget {
  const MatriDateRangePickerDialog({
    required this.firstDate,
    required this.lastDate,
    this.initialDateRange,
    this.confirmText,
    this.cancelText,
    this.helpText,
    super.key,
  });

  final DateTime firstDate;
  final DateTime lastDate;
  final DateTimeRange? initialDateRange;
  final String? confirmText;
  final String? cancelText;
  final String? helpText;

  @override
  State<MatriDateRangePickerDialog> createState() =>
      _MatriDateRangePickerDialogState();
}

class _MatriDateRangePickerDialogState
    extends State<MatriDateRangePickerDialog> {
  late final DateTime _firstDate;
  late final DateTime _lastDate;
  late final DateTime _today;

  DateTime? _start;
  DateTime? _end;
  late DateTime _displayedMonth;
  bool _showingYearPicker = false;

  @override
  void initState() {
    super.initState();
    _firstDate = DateUtils.dateOnly(widget.firstDate);
    _lastDate = DateUtils.dateOnly(widget.lastDate);
    _today = DateUtils.dateOnly(DateTime.now());

    if (widget.initialDateRange != null) {
      final DateTime s = DateUtils.dateOnly(widget.initialDateRange!.start);
      final DateTime e = DateUtils.dateOnly(widget.initialDateRange!.end);
      if (!s.isBefore(_firstDate) && !e.isAfter(_lastDate) && !s.isAfter(e)) {
        _start = s;
        _end = e;
      }
    }

    final DateTime anchor = _start ?? _today;
    final DateTime clamped = anchor.isBefore(_firstDate)
        ? _firstDate
        : (anchor.isAfter(_lastDate) ? _lastDate : anchor);
    _displayedMonth = DateTime(clamped.year, clamped.month);
  }

  bool get _canConfirm => _start != null && _end != null;

  bool get _isPreviousMonthEnabled {
    final DateTime prev =
        DateTime(_displayedMonth.year, _displayedMonth.month - 1);
    return !prev.isBefore(DateTime(_firstDate.year, _firstDate.month));
  }

  bool get _isNextMonthEnabled {
    final DateTime next =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1);
    return !next.isAfter(DateTime(_lastDate.year, _lastDate.month));
  }

  void _previousMonth() {
    if (!_isPreviousMonthEnabled) return;
    setState(() {
      _displayedMonth =
          DateTime(_displayedMonth.year, _displayedMonth.month - 1);
    });
  }

  void _nextMonth() {
    if (!_isNextMonthEnabled) return;
    setState(() {
      _displayedMonth =
          DateTime(_displayedMonth.year, _displayedMonth.month + 1);
    });
  }

  void _onDayTap(DateTime day) {
    setState(() {
      if (_start == null || _end != null) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _start = day;
        _end = null;
      } else {
        _end = day;
      }
    });
  }

  void _onYearSelected(DateTime pickedYearDate) {
    final DateTime candidate =
        DateTime(pickedYearDate.year, _displayedMonth.month);
    final DateTime minMonth = DateTime(_firstDate.year, _firstDate.month);
    final DateTime maxMonth = DateTime(_lastDate.year, _lastDate.month);
    setState(() {
      _displayedMonth = candidate.isBefore(minMonth)
          ? minMonth
          : (candidate.isAfter(maxMonth) ? maxMonth : candidate);
      _showingYearPicker = false;
    });
  }

  void _handleCancel() => Navigator.of(context).pop();

  void _handleConfirm() {
    if (!_canConfirm) return;
    Navigator.of(context).pop(DateTimeRange(start: _start!, end: _end!));
  }

  String _headerRangeText(MaterialLocalizations ml) {
    final String startText = _start != null
        ? ml.formatShortMonthDay(_start!)
        : ml.dateRangeStartLabel;
    final String endText =
        _end != null ? ml.formatShortMonthDay(_end!) : ml.dateRangeEndLabel;
    if (_start != null && _end != null && DateUtils.isSameDay(_start, _end)) {
      return ml.formatMediumDate(_start!);
    }
    return '$startText – $endText';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final DatePickerThemeData dpTheme = theme.datePickerTheme;
    final MaterialLocalizations ml = MaterialLocalizations.of(context);

    final Color bgColor = dpTheme.rangePickerBackgroundColor ??
        dpTheme.backgroundColor ??
        colorScheme.surface;
    final Color headerBg = dpTheme.rangePickerHeaderBackgroundColor ??
        dpTheme.headerBackgroundColor ??
        colorScheme.primary;
    final Color headerFg = dpTheme.rangePickerHeaderForegroundColor ??
        dpTheme.headerForegroundColor ??
        colorScheme.onPrimary;
    final Color rangeFill = dpTheme.rangeSelectionBackgroundColor ??
        colorScheme.primary.withOpacity(0.14);

    return Dialog(
      backgroundColor: bgColor,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _buildHeader(theme, ml, headerBg, headerFg),
            _buildMonthYearBar(theme, ml, colorScheme),
            SizedBox(
              height: 296,
              child: _showingYearPicker
                  ? _buildYearPicker()
                  : _buildMonthGrid(theme, ml, colorScheme, rangeFill),
            ),
            _buildActions(ml),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    ThemeData theme,
    MaterialLocalizations ml,
    Color headerBg,
    Color headerFg,
  ) {
    final String help = widget.helpText ?? ml.dateRangePickerHelpText;
    final String headline = _headerRangeText(ml);

    return Container(
      color: headerBg,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            help,
            style: theme.textTheme.labelMedium?.copyWith(color: headerFg),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              headline,
              maxLines: 1,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: headerFg,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthYearBar(
    ThemeData theme,
    MaterialLocalizations ml,
    ColorScheme colorScheme,
  ) {
    final Color iconColor = colorScheme.onSurfaceVariant;
    final String monthYearLabel = ml.formatMonthYear(_displayedMonth);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(
        children: <Widget>[
          InkWell(
            key: const Key('range-picker-month-year-toggle'),
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() {
              _showingYearPicker = !_showingYearPicker;
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    monthYearLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _showingYearPicker
                        ? Icons.arrow_drop_up
                        : Icons.arrow_drop_down,
                    color: iconColor,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          if (!_showingYearPicker) ...<Widget>[
            IconButton(
              key: const Key('range-picker-prev-month'),
              tooltip: ml.previousMonthTooltip,
              icon: const Icon(Icons.chevron_left),
              color: _isPreviousMonthEnabled
                  ? iconColor
                  : iconColor.withOpacity(0.3),
              onPressed: _isPreviousMonthEnabled ? _previousMonth : null,
            ),
            IconButton(
              key: const Key('range-picker-next-month'),
              tooltip: ml.nextMonthTooltip,
              icon: const Icon(Icons.chevron_right),
              color: _isNextMonthEnabled
                  ? iconColor
                  : iconColor.withOpacity(0.3),
              onPressed: _isNextMonthEnabled ? _nextMonth : null,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildYearPicker() {
    final DateTime selected =
        DateTime(_displayedMonth.year, _displayedMonth.month);
    return YearPicker(
      firstDate: _firstDate,
      lastDate: _lastDate,
      selectedDate: selected,
      currentDate: _today,
      onChanged: _onYearSelected,
    );
  }

  Widget _buildMonthGrid(
    ThemeData theme,
    MaterialLocalizations ml,
    ColorScheme colorScheme,
    Color rangeFill,
  ) {
    final int firstDayOfWeek = ml.firstDayOfWeekIndex;
    final List<String> weekdayLabels = <String>[
      for (int i = 0; i < 7; i++)
        ml.narrowWeekdays[(firstDayOfWeek + i) % 7],
    ];

    final int year = _displayedMonth.year;
    final int month = _displayedMonth.month;
    final int daysInMonth = DateUtils.getDaysInMonth(year, month);
    final int dayOffset = DateUtils.firstDayOffset(year, month, ml);

    final int totalCells = dayOffset + daysInMonth;
    final int rowCount = (totalCells / 7).ceil();

    final TextStyle? weekdayStyle = theme.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 36,
            child: Row(
              children: weekdayLabels
                  .map(
                    (String label) => Expanded(
                      child: Center(child: Text(label, style: weekdayStyle)),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: Column(
              children: List<Widget>.generate(rowCount, (int row) {
                return Expanded(
                  child: Row(
                    children: List<Widget>.generate(7, (int col) {
                      final int cellIndex = row * 7 + col;
                      final int dayNumber = cellIndex - dayOffset + 1;
                      if (dayNumber < 1 || dayNumber > daysInMonth) {
                        return const Expanded(child: SizedBox.shrink());
                      }
                      final DateTime day = DateTime(year, month, dayNumber);
                      return Expanded(
                        child: _buildDayCell(
                          day: day,
                          theme: theme,
                          ml: ml,
                          colorScheme: colorScheme,
                          rangeFill: rangeFill,
                        ),
                      );
                    }),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell({
    required DateTime day,
    required ThemeData theme,
    required MaterialLocalizations ml,
    required ColorScheme colorScheme,
    required Color rangeFill,
  }) {
    final bool isDisabled =
        day.isBefore(_firstDate) || day.isAfter(_lastDate);
    final bool isStart = _start != null && DateUtils.isSameDay(day, _start);
    final bool isEnd = _end != null && DateUtils.isSameDay(day, _end);
    final bool isSingleDayRange =
        _start != null && _end != null && DateUtils.isSameDay(_start, _end);
    final bool hasRange = _start != null && _end != null && !isSingleDayRange;
    final bool isInRange =
        hasRange && day.isAfter(_start!) && day.isBefore(_end!);
    final bool isSelectedEndpoint = isStart || isEnd;
    final bool isToday = DateUtils.isSameDay(day, _today);

    final Color textColor;
    if (isSelectedEndpoint) {
      textColor = colorScheme.onPrimary;
    } else if (isDisabled) {
      textColor = colorScheme.onSurface.withOpacity(0.35);
    } else if (isToday) {
      textColor = colorScheme.primary;
    } else {
      textColor = colorScheme.onSurface;
    }

    Widget cell = Stack(
      alignment: Alignment.center,
      children: <Widget>[
        if (hasRange && (isInRange || isStart || isEnd))
          Row(
            children: <Widget>[
              Expanded(
                child: Container(
                  height: 36,
                  color: (isInRange || isEnd) ? rangeFill : Colors.transparent,
                ),
              ),
              Expanded(
                child: Container(
                  height: 36,
                  color:
                      (isInRange || isStart) ? rangeFill : Colors.transparent,
                ),
              ),
            ],
          ),
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelectedEndpoint ? colorScheme.primary : null,
            shape: BoxShape.circle,
            border: isToday && !isSelectedEndpoint
                ? Border.all(color: colorScheme.primary, width: 1)
                : null,
          ),
          child: Text(
            ml.formatDecimal(day.day),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: textColor,
              fontWeight:
                  isSelectedEndpoint ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );

    cell = Semantics(
      label: ml.formatFullDate(day),
      button: true,
      selected: isSelectedEndpoint || isInRange,
      enabled: !isDisabled,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isDisabled ? null : () => _onDayTap(day),
        child: cell,
      ),
    );

    return cell;
  }

  Widget _buildActions(MaterialLocalizations ml) {
    final String cancel = widget.cancelText ?? ml.cancelButtonLabel;
    final String confirm = widget.confirmText ?? ml.okButtonLabel;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          TextButton(
            onPressed: _handleCancel,
            child: Text(cancel),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: _canConfirm ? _handleConfirm : null,
            child: Text(confirm),
          ),
        ],
      ),
    );
  }
}
