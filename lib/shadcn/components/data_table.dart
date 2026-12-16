import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_icons.dart';
import 'button.dart';
import 'checkbox.dart';
import 'dropdown_menu.dart';
import 'input.dart';
import 'select.dart';
import 'table.dart';

export 'table.dart'
    show
        ShadTable,
        ShadTableBody,
        ShadTableCaption,
        ShadTableCell,
        ShadTableFooter,
        ShadTableHead,
        ShadTableHeader,
        ShadTableRow;

/// Sort ordering direction for [ShadDataTable].
enum ShadSortDirection { ascending, descending }

/// Active sort state for a single column in [ShadDataTable].
@immutable
class ShadDataTableSortState {
  const ShadDataTableSortState({
    required this.columnId,
    required this.direction,
  });

  final String columnId;
  final ShadSortDirection direction;

  ShadDataTableSortState copyWith({
    String? columnId,
    ShadSortDirection? direction,
  }) {
    return ShadDataTableSortState(
      columnId: columnId ?? this.columnId,
      direction: direction ?? this.direction,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShadDataTableSortState &&
        other.columnId == columnId &&
        other.direction == direction;
  }

  @override
  int get hashCode => Object.hash(columnId, direction);

  @override
  String toString() =>
      'ShadDataTableSortState(columnId: $columnId, direction: $direction)';
}

/// Column definition for [ShadDataTable].
@immutable
class ShadDataColumn<T> {
  const ShadDataColumn({
    required this.id,
    this.header,
    this.headerBuilder,
    this.cellBuilder,
    this.accessor,
    this.sortable = false,
    this.filterable = true,
    this.hideable = true,
    this.comparator,
    this.alignment,
    this.width,
    this.flex,
    this.label,
  });

  /// Unique column identifier used for sorting, filtering, and visibility.
  final String id;

  /// Plain header title text. When [sortable] is `true` and [headerBuilder] is
  /// omitted, [ShadDataTable] renders a [ShadDataTableColumnHeader] for this
  /// title.
  final String? header;

  /// Optional custom header widget builder. Inside this builder,
  /// [ShadDataTableColumnHeader] automatically receives sort/hide callbacks for
  /// this column.
  final WidgetBuilder? headerBuilder;

  /// Optional custom cell widget builder for each data item. Falls back to
  /// `Text('${accessor(item) ?? ''}')`.
  final Widget Function(BuildContext context, T item)? cellBuilder;

  /// Extracts the raw value for default cell rendering, sorting, and filtering.
  final Object? Function(T item)? accessor;

  /// Enables sorting for this column when `true`.
  final bool sortable;

  /// Includes this column in text filtering when `true` (default).
  final bool filterable;

  /// Allows hiding/showing this column via [ShadDataTableViewOptions].
  final bool hideable;

  /// Custom comparison function for sorting rows on this column.
  final int Function(T a, T b)? comparator;

  /// Alignment applied to both header and body cells in this column.
  final AlignmentGeometry? alignment;

  /// Optional fixed column width in logical pixels.
  final double? width;

  /// Optional relative flex weight when [width] is omitted.
  final int? flex;

  /// Optional label shown in [ShadDataTableViewOptions] (defaults to
  /// [header] ?? [id]).
  final String? label;

  /// Effective human-readable label for column visibility controls.
  String get displayLabel => label ?? header ?? id;
}

/// Metadata entry describing a toggleable column in [ShadDataTableViewOptions].
@immutable
class ShadDataTableColumnOption {
  const ShadDataTableColumnOption({
    required this.id,
    required this.label,
    required this.visible,
  });

  final String id;
  final String label;
  final bool visible;
}

class _ShadDataColumnScope extends InheritedWidget {
  const _ShadDataColumnScope({
    required this.sortable,
    required this.hideable,
    required this.sortDirection,
    required this.onToggleSort,
    required this.onSetSort,
    required this.onHide,
    required super.child,
  });

  final bool sortable;
  final bool hideable;
  final ShadSortDirection? sortDirection;
  final VoidCallback onToggleSort;
  final ValueChanged<ShadSortDirection> onSetSort;
  final VoidCallback onHide;

  static _ShadDataColumnScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadDataColumnScope>();
  }

  @override
  bool updateShouldNotify(_ShadDataColumnScope oldWidget) {
    return sortable != oldWidget.sortable ||
        hideable != oldWidget.hideable ||
        sortDirection != oldWidget.sortDirection;
  }
}

/// Reusable sortable and optionally hideable column header matching shadcn/ui's
/// `DataTableColumnHeader`.
///
/// Works both standalone (with explicit [sortDirection], [onToggleSort],
/// [onSort], [onHide]) and automatically wired inside
/// [ShadDataColumn.headerBuilder].
class ShadDataTableColumnHeader extends StatelessWidget {
  const ShadDataTableColumnHeader({
    super.key,
    required this.title,
    this.sortDirection,
    this.sortable,
    this.hideable,
    this.useMenu = false,
    this.onToggleSort,
    this.onSort,
    this.onHide,
    this.ascLabel = 'Asc',
    this.descLabel = 'Desc',
    this.hideLabel = 'Hide',
    this.semanticLabel,
  });

  final String title;
  final ShadSortDirection? sortDirection;
  final bool? sortable;
  final bool? hideable;

  /// When `true`, displays a dropdown menu with Asc, Desc, and Hide options
  /// (matching shadcn's Tasks DataTableColumnHeader). When `false` (default),
  /// clicking toggles sorting directly.
  final bool useMenu;

  final VoidCallback? onToggleSort;
  final ValueChanged<ShadSortDirection>? onSort;
  final VoidCallback? onHide;
  final String ascLabel;
  final String descLabel;
  final String hideLabel;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final scope = _ShadDataColumnScope.maybeOf(context);

    final effectiveSortable = sortable ?? scope?.sortable ?? true;
    final effectiveHideable = hideable ?? scope?.hideable ?? false;
    final effectiveDirection = sortDirection ?? scope?.sortDirection;
    final effectiveToggle = onToggleSort ?? scope?.onToggleSort;
    final effectiveSetSort = onSort ?? scope?.onSetSort;
    final effectiveHide = onHide ?? scope?.onHide;

    if (!effectiveSortable) {
      return Text(title, maxLines: 1, overflow: TextOverflow.ellipsis);
    }

    final sortIcon = switch (effectiveDirection) {
      ShadSortDirection.ascending => ShadIconData.arrowUp,
      ShadSortDirection.descending => ShadIconData.arrowDown,
      null => ShadIconData.arrowUpDown,
    };

    final sortSemantic =
        semanticLabel ??
        '$title${effectiveDirection == ShadSortDirection.ascending
            ? ', sorted ascending'
            : effectiveDirection == ShadSortDirection.descending
            ? ', sorted descending'
            : ''}';

    if (!useMenu) {
      return ShadButton(
        variant: ShadButtonVariant.ghost,
        size: ShadButtonSize.sm,
        padding: const EdgeInsets.symmetric(horizontal: 6.0),
        semanticLabel: sortSemantic,
        onPressed: () {
          if (effectiveToggle != null) {
            effectiveToggle();
          } else if (effectiveSetSort != null) {
            effectiveSetSort(
              effectiveDirection == ShadSortDirection.ascending
                  ? ShadSortDirection.descending
                  : ShadSortDirection.ascending,
            );
          }
        },
        trailing: ShadIcon(
          sortIcon,
          size: 14.0,
          color: effectiveDirection != null ? c.foreground : c.mutedForeground,
        ),
        child: Text(title),
      );
    }

    return ShadDropdownMenu(
      align: ShadAlign.start,
      trigger: ShadDropdownMenuTrigger(
        child: ShadButton(
          variant: ShadButtonVariant.ghost,
          size: ShadButtonSize.sm,
          padding: const EdgeInsets.symmetric(horizontal: 6.0),
          semanticLabel: sortSemantic,
          trailing: ShadIcon(
            sortIcon,
            size: 14.0,
            color: effectiveDirection != null
                ? c.foreground
                : c.mutedForeground,
          ),
          child: Text(title),
        ),
      ),
      content: ShadDropdownMenuContent(
        align: ShadAlign.start,
        minWidth: 120.0,
        children: [
          ShadDropdownMenuItem(
            leading: const ShadIcon(ShadIconData.arrowUp, size: 14.0),
            onSelect: () => effectiveSetSort?.call(ShadSortDirection.ascending),
            child: Text(ascLabel),
          ),
          ShadDropdownMenuItem(
            leading: const ShadIcon(ShadIconData.arrowDown, size: 14.0),
            onSelect: () =>
                effectiveSetSort?.call(ShadSortDirection.descending),
            child: Text(descLabel),
          ),
          if (effectiveHideable && effectiveHide != null) ...[
            const ShadDropdownMenuSeparator(),
            ShadDropdownMenuItem(
              leading: const ShadIcon(ShadIconData.eyeOff, size: 14.0),
              onSelect: effectiveHide,
              child: Text(hideLabel),
            ),
          ],
        ],
      ),
    );
  }
}

/// Reusable column visibility dropdown toggle matching shadcn/ui's
/// `DataTableViewOptions`.
class ShadDataTableViewOptions extends StatelessWidget {
  const ShadDataTableViewOptions({
    super.key,
    required this.columns,
    this.onColumnVisibilityChanged,
    this.label = 'Columns',
    this.menuLabel = 'Toggle columns',
    this.align = ShadAlign.end,
    this.textDirection,
  });

  final List<ShadDataTableColumnOption> columns;
  final void Function(String columnId, bool visible)? onColumnVisibilityChanged;
  final String label;
  final String menuLabel;
  final ShadAlign align;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    if (columns.isEmpty) return const SizedBox.shrink();

    return ShadDropdownMenu(
      align: align,
      textDirection: textDirection,
      trigger: ShadDropdownMenuTrigger(
        child: ShadButton(
          variant: ShadButtonVariant.outline,
          size: ShadButtonSize.sm,
          leading: const ShadIcon(ShadIconData.slidersHorizontal, size: 14.0),
          trailing: const ShadIcon(ShadIconData.chevronDown, size: 14.0),
          child: Text(label),
        ),
      ),
      content: ShadDropdownMenuContent(
        align: align,
        minWidth: 160.0,
        textDirection: textDirection,
        children: [
          ShadDropdownMenuLabel(child: Text(menuLabel)),
          const ShadDropdownMenuSeparator(),
          ShadDropdownMenuGroup(
            children: [
              for (final col in columns)
                ShadDropdownMenuCheckboxItem(
                  checked: col.visible,
                  onChanged: (next) =>
                      onColumnVisibilityChanged?.call(col.id, next),
                  child: Text(col.label),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DoubleChevronIcon extends StatelessWidget {
  const _DoubleChevronIcon({required this.pointingRight, required this.size});

  final bool pointingRight;
  final double size;

  @override
  Widget build(BuildContext context) {
    final iconData = pointingRight
        ? ShadIconData.chevronRight
        : ShadIconData.chevronLeft;
    return SizedBox(
      width: size + 4.0,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(left: 0, child: ShadIcon(iconData, size: size)),
          Positioned(right: 0, child: ShadIcon(iconData, size: size)),
        ],
      ),
    );
  }
}

/// Reusable pagination footer with selection summary, rows-per-page selector,
/// page indicator, and first/previous/next/last navigation controls, matching
/// shadcn/ui's `DataTablePagination`.
class ShadDataTablePagination extends StatelessWidget {
  const ShadDataTablePagination({
    super.key,
    required this.pageIndex,
    required this.pageCount,
    required this.pageSize,
    required this.totalRows,
    this.selectedRowCount = 0,
    this.pageSizeOptions = const <int>[10, 20, 30, 40, 50],
    this.showRowSelectionCount = true,
    this.showPageSizeSelector = true,
    this.showFirstLastButtons = true,
    this.onPageChanged,
    this.onPageSizeChanged,
    this.rowsPerPageLabel = 'Rows per page',
    this.pageIndicatorBuilder,
    this.selectionCountBuilder,
    this.firstPageSemanticLabel = 'Go to first page',
    this.previousPageSemanticLabel = 'Go to previous page',
    this.nextPageSemanticLabel = 'Go to next page',
    this.lastPageSemanticLabel = 'Go to last page',
  });

  /// Zero-based current page index.
  final int pageIndex;

  /// Total number of pages (clamped to at least 1 for display).
  final int pageCount;

  /// Current number of rows displayed per page.
  final int pageSize;

  /// Total number of filtered rows across all pages.
  final int totalRows;

  /// Number of selected rows.
  final int selectedRowCount;

  /// Available page sizes shown in the rows-per-page [ShadSelect].
  final List<int> pageSizeOptions;

  final bool showRowSelectionCount;
  final bool showPageSizeSelector;
  final bool showFirstLastButtons;
  final ValueChanged<int>? onPageChanged;
  final ValueChanged<int>? onPageSizeChanged;

  final String rowsPerPageLabel;
  final String Function(int currentPage, int totalPages)? pageIndicatorBuilder;
  final String Function(int selected, int total)? selectionCountBuilder;
  final String firstPageSemanticLabel;
  final String previousPageSemanticLabel;
  final String nextPageSemanticLabel;
  final String lastPageSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final isRtl = dir == TextDirection.rtl;

    final safePageCount = math.max(1, pageCount);
    final safePageIndex = pageIndex.clamp(0, safePageCount - 1);
    final canPrev = safePageIndex > 0;
    final canNext = safePageIndex < safePageCount - 1;

    final mutedStyle = theme.typography.resolve(
      theme.typography.bodySm,
      color: c.mutedForeground,
    );
    final strongStyle = theme.typography.resolve(
      const TextStyle(fontSize: 13.0, fontWeight: FontWeight.w500, height: 1.3),
      color: c.foreground,
    );

    final selectionText =
        selectionCountBuilder?.call(selectedRowCount, totalRows) ??
        '$selectedRowCount of $totalRows row(s) selected.';

    final pageText =
        pageIndicatorBuilder?.call(safePageIndex + 1, safePageCount) ??
        'Page ${safePageIndex + 1} of $safePageCount';

    final effectiveOptions = pageSizeOptions.contains(pageSize)
        ? pageSizeOptions
        : (<int>[...pageSizeOptions, pageSize]..sort());

    final controls = Wrap(
      spacing: 16.0,
      runSpacing: 8.0,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (showPageSizeSelector)
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(rowsPerPageLabel, style: strongStyle),
              const SizedBox(width: 8.0),
              ShadSelect<int>(
                value: pageSize,
                onChanged: onPageSizeChanged,
                children: [
                  const ShadSelectTrigger(
                    size: ShadSelectSize.sm,
                    width: 72.0,
                    semanticLabel: 'Rows per page',
                    child: ShadSelectValue<int>(),
                  ),
                  ShadSelectContent(
                    minWidth: 72.0,
                    children: [
                      for (final opt in effectiveOptions)
                        ShadSelectItem<int>(value: opt, label: '$opt'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        Text(pageText, style: strongStyle),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showFirstLastButtons) ...[
              ShadButton(
                variant: ShadButtonVariant.outline,
                size: ShadButtonSize.iconSm,
                disabled: !canPrev,
                semanticLabel: firstPageSemanticLabel,
                onPressed: canPrev ? () => onPageChanged?.call(0) : null,
                child: _DoubleChevronIcon(pointingRight: isRtl, size: 14.0),
              ),
              const SizedBox(width: 6.0),
            ],
            ShadButton(
              variant: ShadButtonVariant.outline,
              size: ShadButtonSize.iconSm,
              disabled: !canPrev,
              semanticLabel: previousPageSemanticLabel,
              onPressed: canPrev
                  ? () => onPageChanged?.call(safePageIndex - 1)
                  : null,
              child: ShadIcon(
                isRtl ? ShadIconData.chevronRight : ShadIconData.chevronLeft,
                size: 14.0,
              ),
            ),
            const SizedBox(width: 6.0),
            ShadButton(
              variant: ShadButtonVariant.outline,
              size: ShadButtonSize.iconSm,
              disabled: !canNext,
              semanticLabel: nextPageSemanticLabel,
              onPressed: canNext
                  ? () => onPageChanged?.call(safePageIndex + 1)
                  : null,
              child: ShadIcon(
                isRtl ? ShadIconData.chevronLeft : ShadIconData.chevronRight,
                size: 14.0,
              ),
            ),
            if (showFirstLastButtons) ...[
              const SizedBox(width: 6.0),
              ShadButton(
                variant: ShadButtonVariant.outline,
                size: ShadButtonSize.iconSm,
                disabled: !canNext,
                semanticLabel: lastPageSemanticLabel,
                onPressed: canNext
                    ? () => onPageChanged?.call(safePageCount - 1)
                    : null,
                child: _DoubleChevronIcon(pointingRight: !isRtl, size: 14.0),
              ),
            ],
          ],
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runAlignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16.0,
        runSpacing: 8.0,
        children: [
          if (showRowSelectionCount)
            Text(selectionText, style: mutedStyle)
          else
            const SizedBox.shrink(),
          controls,
        ],
      ),
    );
  }
}

/// Full-featured data table composing [ShadTable], [ShadInput], [ShadCheckbox],
/// [ShadDropdownMenu], [ShadSelect], and [ShadButton] with sorting, filtering,
/// pagination, row selection (including indeterminate select-all), column
/// visibility, custom row actions, empty state, and RTL support, matching
/// shadcn/ui `DataTable`.
class ShadDataTable<T> extends StatefulWidget {
  const ShadDataTable({
    super.key,
    required this.data,
    required this.columns,
    this.rowId,
    this.sortState,
    this.defaultSortState,
    this.onSortChanged,
    this.filterable = true,
    this.filterValue,
    this.defaultFilterValue = '',
    this.onFilterChanged,
    this.filterColumnId,
    this.filterPredicate,
    this.filterPlaceholder = 'Filter...',
    this.paginated = true,
    this.pageSize,
    this.defaultPageSize = 10,
    this.onPageSizeChanged,
    this.pageIndex,
    this.defaultPageIndex = 0,
    this.onPageChanged,
    this.pageSizeOptions = const <int>[10, 20, 30, 40, 50],
    this.selectable = false,
    this.selectedRows,
    this.defaultSelectedRows,
    this.onSelectionChanged,
    this.showColumnVisibility = true,
    this.columnVisibility,
    this.defaultColumnVisibility,
    this.onColumnVisibilityChanged,
    this.rowActionsBuilder,
    this.rowActionsHeader,
    this.onRowTap,
    this.showToolbar,
    this.toolbarTrailing,
    this.showPagination,
    this.showPageSizeSelector = true,
    this.showFirstLastButtons = true,
    this.useColumnHeaderMenu = false,
    this.emptyState,
    this.noResultsText = 'No results.',
    this.columnsLabel = 'Columns',
    this.toggleColumnsLabel = 'Toggle columns',
    this.rowsPerPageLabel = 'Rows per page',
    this.selectAllSemanticLabel = 'Select all',
    this.selectRowSemanticLabel = 'Select row',
    this.pageIndicatorBuilder,
    this.selectionCountBuilder,
    this.bordered = true,
    this.hoverable = true,
    this.minWidth,
    this.defaultMinColumnWidth = 100.0,
    this.caption,
    this.textDirection,
    this.semanticLabel = 'Data table',
  }) : assert(defaultPageSize > 0, 'defaultPageSize must be greater than zero');

  final List<T> data;
  final List<ShadDataColumn<T>> columns;

  /// Optional stable key extractor for row selection across sorting/filtering.
  final Object Function(T item)? rowId;

  // Sorting
  final ShadDataTableSortState? sortState;
  final ShadDataTableSortState? defaultSortState;
  final ValueChanged<ShadDataTableSortState?>? onSortChanged;

  // Filtering
  final bool filterable;
  final String? filterValue;
  final String defaultFilterValue;
  final ValueChanged<String>? onFilterChanged;
  final String? filterColumnId;
  final bool Function(T item, String query)? filterPredicate;
  final String filterPlaceholder;

  // Pagination
  final bool paginated;
  final int? pageSize;
  final int defaultPageSize;
  final ValueChanged<int>? onPageSizeChanged;
  final int? pageIndex;
  final int defaultPageIndex;
  final ValueChanged<int>? onPageChanged;
  final List<int> pageSizeOptions;

  // Selection
  final bool selectable;
  final Set<T>? selectedRows;
  final Set<T>? defaultSelectedRows;
  final ValueChanged<Set<T>>? onSelectionChanged;

  // Column visibility
  final bool showColumnVisibility;
  final Map<String, bool>? columnVisibility;
  final Map<String, bool>? defaultColumnVisibility;
  final ValueChanged<Map<String, bool>>? onColumnVisibilityChanged;

  // Row actions & callbacks
  final Widget Function(BuildContext context, T item)? rowActionsBuilder;
  final Widget? rowActionsHeader;
  final ValueChanged<T>? onRowTap;

  // Layout / chrome
  final bool? showToolbar;
  final Widget? toolbarTrailing;
  final bool? showPagination;
  final bool showPageSizeSelector;
  final bool showFirstLastButtons;
  final bool useColumnHeaderMenu;

  // Empty state & i18n
  final Widget? emptyState;
  final String noResultsText;
  final String columnsLabel;
  final String toggleColumnsLabel;
  final String rowsPerPageLabel;
  final String selectAllSemanticLabel;
  final String selectRowSemanticLabel;
  final String Function(int currentPage, int totalPages)? pageIndicatorBuilder;
  final String Function(int selected, int total)? selectionCountBuilder;

  final bool bordered;
  final bool hoverable;
  final double? minWidth;
  final double defaultMinColumnWidth;
  final ShadTableCaption? caption;
  final TextDirection? textDirection;
  final String? semanticLabel;

  @override
  State<ShadDataTable<T>> createState() => _ShadDataTableState<T>();
}

class _ShadDataTableState<T> extends State<ShadDataTable<T>> {
  ShadDataTableSortState? _internalSort;
  late TextEditingController _filterController;
  late String _internalFilter;
  late int _internalPageSize;
  late int _internalPageIndex;
  late Set<Object> _internalSelectedKeys;
  late Map<String, bool> _internalVisibility;

  ShadDataTableSortState? get _currentSort => widget.sortState ?? _internalSort;
  String get _currentFilter => widget.filterValue ?? _internalFilter;
  int get _currentPageSize => widget.pageSize ?? _internalPageSize;
  int get _currentPageIndex => widget.pageIndex ?? _internalPageIndex;
  Map<String, bool> get _currentVisibility =>
      widget.columnVisibility ?? _internalVisibility;

  Object _keyOf(T item) =>
      widget.rowId != null ? widget.rowId!(item) : item as Object;

  Set<Object> get _currentSelectedKeys {
    if (widget.selectedRows != null) {
      return widget.selectedRows!.map(_keyOf).toSet();
    }
    return _internalSelectedKeys;
  }

  @override
  void initState() {
    super.initState();
    _internalSort = widget.sortState ?? widget.defaultSortState;
    _internalFilter = widget.filterValue ?? widget.defaultFilterValue;
    _filterController = TextEditingController(text: _internalFilter);
    _internalPageSize = widget.pageSize ?? widget.defaultPageSize;
    _internalPageIndex = widget.pageIndex ?? widget.defaultPageIndex;
    _internalSelectedKeys =
        (widget.selectedRows ?? widget.defaultSelectedRows ?? const {})
            .map(_keyOf)
            .toSet();
    _internalVisibility = Map<String, bool>.from(
      widget.columnVisibility ?? widget.defaultColumnVisibility ?? const {},
    );
  }

  @override
  void didUpdateWidget(ShadDataTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sortState != null && widget.sortState == null) {
      _internalSort = null;
    } else if (widget.sortState != null) {
      _internalSort = widget.sortState;
    }
    if (widget.filterValue != null &&
        widget.filterValue != _filterController.text) {
      _internalFilter = widget.filterValue!;
      _filterController.text = widget.filterValue!;
    }
    if (widget.pageSize != null) {
      _internalPageSize = widget.pageSize!;
    }
    if (widget.pageIndex != null) {
      _internalPageIndex = widget.pageIndex!;
    }
    if (widget.columnVisibility != null) {
      _internalVisibility = Map<String, bool>.from(widget.columnVisibility!);
    }
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  bool _isColumnVisible(ShadDataColumn<T> col) {
    if (!col.hideable) return true;
    return _currentVisibility[col.id] ?? true;
  }

  void _setSort(ShadDataTableSortState? next) {
    if (widget.sortState == null) {
      setState(() => _internalSort = next);
    }
    widget.onSortChanged?.call(next);
  }

  void _toggleColumnSort(String columnId) {
    final current = _currentSort;
    final ShadDataTableSortState next;
    if (current == null || current.columnId != columnId) {
      next = ShadDataTableSortState(
        columnId: columnId,
        direction: ShadSortDirection.ascending,
      );
    } else if (current.direction == ShadSortDirection.ascending) {
      next = ShadDataTableSortState(
        columnId: columnId,
        direction: ShadSortDirection.descending,
      );
    } else {
      next = ShadDataTableSortState(
        columnId: columnId,
        direction: ShadSortDirection.ascending,
      );
    }
    _setSort(next);
  }

  void _setColumnSortDirection(String columnId, ShadSortDirection direction) {
    _setSort(ShadDataTableSortState(columnId: columnId, direction: direction));
  }

  void _handleFilterChanged(String query) {
    if (widget.filterValue == null) {
      setState(() {
        _internalFilter = query;
        if (widget.pageIndex == null) {
          _internalPageIndex = 0;
        }
      });
    }
    widget.onFilterChanged?.call(query);
    if (widget.pageIndex != null && widget.pageIndex != 0) {
      widget.onPageChanged?.call(0);
    }
  }

  void _handlePageChanged(int nextPage) {
    if (widget.pageIndex == null) {
      setState(() => _internalPageIndex = nextPage);
    }
    widget.onPageChanged?.call(nextPage);
  }

  void _handlePageSizeChanged(int nextSize) {
    if (widget.pageSize == null) {
      setState(() {
        _internalPageSize = nextSize;
        if (widget.pageIndex == null) {
          _internalPageIndex = 0;
        }
      });
    }
    widget.onPageSizeChanged?.call(nextSize);
    if (widget.pageIndex != null && widget.pageIndex != 0) {
      widget.onPageChanged?.call(0);
    }
  }

  void _handleColumnVisibilityChanged(String columnId, bool visible) {
    final next = Map<String, bool>.from(_currentVisibility);
    next[columnId] = visible;
    if (widget.columnVisibility == null) {
      setState(() => _internalVisibility = next);
    }
    widget.onColumnVisibilityChanged?.call(
      Map<String, bool>.unmodifiable(next),
    );
  }

  void _emitSelectionKeys(Set<Object> nextKeys) {
    if (widget.selectedRows == null) {
      setState(() => _internalSelectedKeys = nextKeys);
    }
    final selectedItems = <T>{
      for (final item in widget.data)
        if (nextKeys.contains(_keyOf(item))) item,
    };
    widget.onSelectionChanged?.call(Set<T>.unmodifiable(selectedItems));
  }

  void _toggleRowSelected(T item, bool selected) {
    final next = Set<Object>.from(_currentSelectedKeys);
    final key = _keyOf(item);
    if (selected) {
      next.add(key);
    } else {
      next.remove(key);
    }
    _emitSelectionKeys(next);
  }

  void _togglePageRowsSelected(List<T> pageRows, bool selected) {
    final next = Set<Object>.from(_currentSelectedKeys);
    for (final row in pageRows) {
      final key = _keyOf(row);
      if (selected) {
        next.add(key);
      } else {
        next.remove(key);
      }
    }
    _emitSelectionKeys(next);
  }

  List<T> _computeFilteredRows() {
    final query = _currentFilter.trim().toLowerCase();
    if (query.isEmpty) return List<T>.from(widget.data);

    if (widget.filterPredicate != null) {
      return widget.data
          .where((item) => widget.filterPredicate!(item, _currentFilter.trim()))
          .toList();
    }

    final targetColumns = widget.filterColumnId != null
        ? widget.columns
              .where((col) => col.id == widget.filterColumnId)
              .toList()
        : widget.columns
              .where((col) => col.filterable && col.accessor != null)
              .toList();

    if (targetColumns.isEmpty) return List<T>.from(widget.data);

    return widget.data.where((item) {
      for (final col in targetColumns) {
        final raw = col.accessor?.call(item);
        if (raw != null && raw.toString().toLowerCase().contains(query)) {
          return true;
        }
      }
      return false;
    }).toList();
  }

  int _compareValues(Object? a, Object? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    if (a is num && b is num) return a.compareTo(b);
    if (a is DateTime && b is DateTime) return a.compareTo(b);
    if (a is String && b is String) {
      final lowerCmp = a.toLowerCase().compareTo(b.toLowerCase());
      return lowerCmp != 0 ? lowerCmp : a.compareTo(b);
    }
    if (a is Comparable && b is Comparable && a.runtimeType == b.runtimeType) {
      return a.compareTo(b);
    }
    return a.toString().toLowerCase().compareTo(b.toString().toLowerCase());
  }

  List<T> _computeSortedRows(List<T> rows) {
    final sort = _currentSort;
    if (sort == null) return rows;

    ShadDataColumn<T>? targetCol;
    for (final col in widget.columns) {
      if (col.id == sort.columnId && col.sortable) {
        targetCol = col;
        break;
      }
    }
    if (targetCol == null) return rows;

    final col = targetCol;
    final dirSign = sort.direction == ShadSortDirection.ascending ? 1 : -1;
    final sorted = List<T>.from(rows);
    sorted.sort((a, b) {
      final cmp = col.comparator != null
          ? col.comparator!(a, b)
          : _compareValues(col.accessor?.call(a), col.accessor?.call(b));
      return cmp * dirSign;
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final dir =
        widget.textDirection ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;

    final filtered = _computeFilteredRows();
    final sorted = _computeSortedRows(filtered);
    final totalFiltered = sorted.length;

    final safePageSize = math.max(1, _currentPageSize);
    final pageCount = widget.paginated
        ? math.max(1, (totalFiltered / safePageSize).ceil())
        : 1;
    final safePageIndex = widget.paginated
        ? _currentPageIndex.clamp(0, pageCount - 1)
        : 0;

    final List<T> pageRows;
    if (widget.paginated) {
      final start = safePageIndex * safePageSize;
      final end = math.min(start + safePageSize, totalFiltered);
      pageRows = start < totalFiltered ? sorted.sublist(start, end) : <T>[];
    } else {
      pageRows = sorted;
    }

    final visibleColumns = widget.columns
        .where(_isColumnVisible)
        .toList(growable: false);
    final hideableColumns = widget.columns
        .where((col) => col.hideable)
        .toList(growable: false);

    final selectedKeys = _currentSelectedKeys;
    final filteredSelectedCount = sorted
        .where((item) => selectedKeys.contains(_keyOf(item)))
        .length;
    final selectedOnPageCount = pageRows
        .where((item) => selectedKeys.contains(_keyOf(item)))
        .length;
    final allPageSelected =
        pageRows.isNotEmpty && selectedOnPageCount == pageRows.length;
    final somePageSelected = selectedOnPageCount > 0 && !allPageSelected;

    final hasActionsCol = widget.rowActionsBuilder != null;
    final totalRenderCols =
        (widget.selectable ? 1 : 0) +
        visibleColumns.length +
        (hasActionsCol ? 1 : 0);

    // Header row cells.
    final headerCells = <Widget>[];
    if (widget.selectable) {
      headerCells.add(
        ShadTableHead(
          width: 44.0,
          alignment: Alignment.center,
          child: ShadCheckbox(
            checked: allPageSelected,
            indeterminate: somePageSelected,
            semanticLabel: widget.selectAllSemanticLabel,
            onChanged: pageRows.isEmpty
                ? null
                : (v) => _togglePageRowsSelected(pageRows, v == true),
          ),
        ),
      );
    }

    for (final col in visibleColumns) {
      final colSortDir = _currentSort?.columnId == col.id
          ? _currentSort!.direction
          : null;
      final Widget headerContent;
      if (col.headerBuilder != null) {
        headerContent = _ShadDataColumnScope(
          sortable: col.sortable,
          hideable: col.hideable,
          sortDirection: colSortDir,
          onToggleSort: () => _toggleColumnSort(col.id),
          onSetSort: (d) => _setColumnSortDirection(col.id, d),
          onHide: () => _handleColumnVisibilityChanged(col.id, false),
          child: Builder(builder: col.headerBuilder!),
        );
      } else if (col.sortable) {
        headerContent = ShadDataTableColumnHeader(
          title: col.header ?? col.id,
          sortable: true,
          hideable: col.hideable,
          sortDirection: colSortDir,
          useMenu: widget.useColumnHeaderMenu,
          onToggleSort: () => _toggleColumnSort(col.id),
          onSort: (d) => _setColumnSortDirection(col.id, d),
          onHide: () => _handleColumnVisibilityChanged(col.id, false),
        );
      } else {
        headerContent = Text(
          col.header ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      }

      headerCells.add(
        ShadTableHead(
          width: col.width,
          flex: col.flex,
          alignment: col.alignment,
          child: headerContent,
        ),
      );
    }

    if (hasActionsCol) {
      headerCells.add(
        ShadTableHead(
          width: 56.0,
          alignment: AlignmentDirectional.centerEnd,
          child: widget.rowActionsHeader ?? const SizedBox.shrink(),
        ),
      );
    }

    if (headerCells.isEmpty) {
      headerCells.add(const ShadTableHead(child: SizedBox.shrink()));
    }

    // Body rows.
    final bodyRows = <Widget>[];
    if (pageRows.isEmpty) {
      bodyRows.add(
        ShadTableRow(
          children: [
            ShadTableCell(
              colSpan: math.max(1, totalRenderCols),
              alignment: Alignment.center,
              child:
                  widget.emptyState ??
                  SizedBox(
                    height: 96.0,
                    child: Center(
                      child: Text(
                        widget.noResultsText,
                        style: theme.typography.resolve(
                          theme.typography.muted,
                          color: c.mutedForeground,
                        ),
                      ),
                    ),
                  ),
            ),
          ],
        ),
      );
    } else {
      for (final item in pageRows) {
        final isSelected = selectedKeys.contains(_keyOf(item));
        final rowCells = <Widget>[];

        if (widget.selectable) {
          rowCells.add(
            ShadTableCell(
              width: 44.0,
              alignment: Alignment.center,
              child: ShadCheckbox(
                checked: isSelected,
                semanticLabel: widget.selectRowSemanticLabel,
                onChanged: (v) => _toggleRowSelected(item, v == true),
              ),
            ),
          );
        }

        for (final col in visibleColumns) {
          final cellWidget = col.cellBuilder != null
              ? col.cellBuilder!(context, item)
              : Text(
                  '${col.accessor?.call(item) ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                );
          rowCells.add(
            ShadTableCell(
              width: col.width,
              flex: col.flex,
              alignment: col.alignment,
              child: cellWidget,
            ),
          );
        }

        if (hasActionsCol) {
          rowCells.add(
            ShadTableCell(
              width: 56.0,
              alignment: AlignmentDirectional.centerEnd,
              child: widget.rowActionsBuilder!(context, item),
            ),
          );
        }

        if (rowCells.isEmpty) {
          rowCells.add(const ShadTableCell(child: SizedBox.shrink()));
        }

        bodyRows.add(
          ShadTableRow(
            selected: isSelected,
            onTap: widget.onRowTap != null
                ? () => widget.onRowTap!(item)
                : null,
            children: rowCells,
          ),
        );
      }
    }

    final shouldShowViewOptions =
        widget.showColumnVisibility && hideableColumns.isNotEmpty;
    final shouldShowToolbar =
        widget.showToolbar ??
        (widget.filterable ||
            shouldShowViewOptions ||
            widget.toolbarTrailing != null);
    final shouldShowPagination = widget.showPagination ?? widget.paginated;

    Widget tableColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shouldShowToolbar)
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (widget.filterable)
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320.0),
                      child: ShadInput(
                        controller: _filterController,
                        placeholder: widget.filterPlaceholder,
                        onChanged: _handleFilterChanged,
                        leading: const ShadIcon(
                          ShadIconData.search,
                          size: 14.0,
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
                if (widget.toolbarTrailing != null ||
                    shouldShowViewOptions) ...[
                  const SizedBox(width: 12.0),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (widget.toolbarTrailing != null) ...[
                        widget.toolbarTrailing!,
                        if (shouldShowViewOptions) const SizedBox(width: 8.0),
                      ],
                      if (shouldShowViewOptions)
                        ShadDataTableViewOptions(
                          label: widget.columnsLabel,
                          menuLabel: widget.toggleColumnsLabel,
                          textDirection: dir,
                          columns: [
                            for (final col in hideableColumns)
                              ShadDataTableColumnOption(
                                id: col.id,
                                label: col.displayLabel,
                                visible: _isColumnVisible(col),
                              ),
                          ],
                          onColumnVisibilityChanged:
                              _handleColumnVisibilityChanged,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ShadTable(
          bordered: widget.bordered,
          hoverable: widget.hoverable,
          minWidth: widget.minWidth,
          defaultMinColumnWidth: widget.defaultMinColumnWidth,
          textDirection: dir,
          caption: widget.caption,
          header: ShadTableHeader(
            children: [ShadTableRow(children: headerCells)],
          ),
          body: ShadTableBody(children: bodyRows),
        ),
        if (shouldShowPagination)
          ShadDataTablePagination(
            pageIndex: safePageIndex,
            pageCount: pageCount,
            pageSize: safePageSize,
            totalRows: totalFiltered,
            selectedRowCount: filteredSelectedCount,
            pageSizeOptions: widget.pageSizeOptions,
            showRowSelectionCount: widget.selectable,
            showPageSizeSelector: widget.showPageSizeSelector,
            showFirstLastButtons: widget.showFirstLastButtons,
            onPageChanged: _handlePageChanged,
            onPageSizeChanged: _handlePageSizeChanged,
            rowsPerPageLabel: widget.rowsPerPageLabel,
            pageIndicatorBuilder: widget.pageIndicatorBuilder,
            selectionCountBuilder: widget.selectionCountBuilder,
          ),
      ],
    );

    if (widget.textDirection != null) {
      tableColumn = Directionality(
        textDirection: widget.textDirection!,
        child: tableColumn,
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: tableColumn,
    );
  }
}
