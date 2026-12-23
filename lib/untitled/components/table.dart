import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import 'badges.dart';
import 'checkbox.dart';
import 'dropdown.dart';
import 'inputs.dart';

/// Density of a [UuiTable] and [UuiTableCard].
enum UuiTableSize { sm, md }

/// Row selection behavior of a [UuiTable].
enum UuiTableSelectionMode { none, single, multiple }

/// Sort direction of a [UuiTableSort].
enum UuiSortDirection { ascending, descending }

/// The column a [UuiTable] is sorted by.
@immutable
class UuiTableSort {
  const UuiTableSort(this.columnId, this.direction);

  final Object columnId;
  final UuiSortDirection direction;

  @override
  bool operator ==(Object other) =>
      other is UuiTableSort &&
      other.columnId == columnId &&
      other.direction == direction;

  @override
  int get hashCode => Object.hash(columnId, direction);
}

/// A column of a [UuiTable].
///
/// Columns either have a fixed [width] or share the remaining space by
/// [flex], never shrinking below [minWidth]. When the minimum widths don't
/// fit, the table scrolls horizontally.
@immutable
class UuiTableColumn<T> {
  const UuiTableColumn({
    required this.id,
    required this.cellBuilder,
    this.label,
    this.header,
    this.tooltip,
    this.width,
    this.flex = 1,
    this.minWidth = 120,
    this.allowsSorting = false,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final Object id;

  /// Heading text (`text-xs font-semibold text-quaternary`).
  final String? label;

  /// Extra heading content shown after [label].
  final Widget? header;

  /// Help text shown in a tooltip next to the heading.
  final String? tooltip;

  /// Fixed column width, including cell padding.
  final double? width;
  final int flex;
  final double minWidth;

  /// Whether the header can be pressed to sort by this column.
  final bool allowsSorting;

  /// Alignment of the header and cells within the column.
  final AlignmentDirectional alignment;

  /// Builds the cell for a row. The default text style is
  /// `text-sm text-tertiary`.
  final Widget Function(BuildContext context, T row) cellBuilder;
}

class _UuiTableScope extends InheritedWidget {
  const _UuiTableScope({required this.size, required super.child});

  final UuiTableSize size;

  @override
  bool updateShouldNotify(_UuiTableScope old) => old.size != size;
}

/// Width below which tables and table cards use their compact paddings.
const double _kWide = 768;

/// Untitled UI `TableCard.Root` (+ optional `TableCard.Header`): a rounded,
/// bordered card that hosts a [UuiTable] and sets its [size].
class UuiTableCard extends StatelessWidget {
  const UuiTableCard({
    super.key,
    required this.child,
    this.title,
    this.badge,
    this.description,
    this.contentTrailing,
    this.footer,
    this.size = UuiTableSize.md,
  });

  /// The table (or other content).
  final Widget child;

  /// Header title; omit to render no header.
  final String? title;

  /// A string (rendered as a gray modern badge) or any widget.
  final Object? badge;
  final String? description;

  /// Actions shown at the end of the header (stacked below on mobile).
  final Widget? contentTrailing;

  /// Content below the table, e.g. a pagination.
  final Widget? footer;
  final UuiTableSize size;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final radius = BorderRadius.circular(12);
    return _UuiTableScope(
      size: size,
      child: Container(
        decoration: BoxDecoration(
          color: c.bgPrimary,
          borderRadius: radius,
          boxShadow: UuiShadows.xs,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: c.borderSecondary),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                LayoutBuilder(
                  builder: (context, constraints) =>
                      _header(context, constraints.maxWidth >= _kWide),
                ),
              child,
              ?footer,
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool wide) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final sm = size == UuiTableSize.sm;
    final b = badge;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              title!,
              style: theme.typography.md.semibold.copyWith(
                color: c.textPrimary,
              ),
            ),
            if (b is Widget) b,
            if (b != null && b is! Widget)
              UuiBadge(
                size: UuiBadgeSize.sm,
                type: UuiBadgeType.modern,
                child: Text('$b'),
              ),
          ],
        ),
        if (description != null)
          Text(
            description!,
            style: theme.typography.sm.copyWith(color: c.textTertiary),
          ),
      ],
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: wide ? (sm ? 20 : 24) : 16,
        vertical: sm ? 16 : 20,
      ),
      decoration: BoxDecoration(
        color: c.bgPrimary,
        border: Border(bottom: BorderSide(color: c.borderSecondary)),
      ),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                Expanded(child: heading),
                ?contentTrailing,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [heading, ?contentTrailing],
            ),
    );
  }
}

/// Untitled UI `Table`: a header row and data rows with optional checkbox
/// selection, sortable columns and row hover / selected backgrounds.
///
/// The table fills its width and scrolls horizontally when the columns'
/// minimum widths don't fit. It does not scroll vertically; place it in a
/// scroll view (or a [UuiTableCard] inside one) for long data.
class UuiTable<T> extends StatelessWidget {
  const UuiTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.rowKey,
    this.size,
    this.selectionMode = UuiTableSelectionMode.none,
    this.selectedKeys = const {},
    this.onSelectionChange,
    this.sort,
    this.onSortChange,
    this.onRowPressed,
    this.headerBordered = true,
    this.highlightSelectedRow = true,
    this.emptyBuilder,
  });

  final List<UuiTableColumn<T>> columns;
  final List<T> rows;

  /// A unique key for each row, used for selection.
  final Object Function(T row) rowKey;

  /// Density; defaults to the enclosing [UuiTableCard]'s size, then `md`.
  final UuiTableSize? size;
  final UuiTableSelectionMode selectionMode;
  final Set<Object> selectedKeys;
  final ValueChanged<Set<Object>>? onSelectionChange;
  final UuiTableSort? sort;
  final ValueChanged<UuiTableSort>? onSortChange;

  /// Called when a row is pressed. Without it, pressing a row toggles its
  /// selection (when selection is enabled).
  final ValueChanged<T>? onRowPressed;
  final bool headerBordered;
  final bool highlightSelectedRow;

  /// Shown below the header when [rows] is empty.
  final WidgetBuilder? emptyBuilder;

  void _toggle(Object key) {
    final selected = selectedKeys.contains(key);
    switch (selectionMode) {
      case UuiTableSelectionMode.none:
        return;
      case UuiTableSelectionMode.single:
        onSelectionChange?.call(selected ? <Object>{} : {key});
      case UuiTableSelectionMode.multiple:
        onSelectionChange?.call(
          selected ? ({...selectedKeys}..remove(key)) : {...selectedKeys, key},
        );
    }
  }

  void _sortBy(UuiTableColumn<T> column) {
    final current = sort;
    final direction =
        current != null &&
            current.columnId == column.id &&
            current.direction == UuiSortDirection.ascending
        ? UuiSortDirection.descending
        : UuiSortDirection.ascending;
    onSortChange?.call(UuiTableSort(column.id, direction));
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSize =
        size ??
        context.dependOnInheritedWidgetOfExactType<_UuiTableScope>()?.size ??
        UuiTableSize.md;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _kWide;
        final sm = effectiveSize == UuiTableSize.sm;
        final selectable = selectionMode != UuiTableSelectionMode.none;
        final selectionWidth = selectable
            ? (wide ? (sm ? 20 : 24) : 16) + 20.0
            : 0.0;
        final minWidth =
            selectionWidth +
            columns.fold<double>(
              0,
              (sum, col) => sum + (col.width ?? col.minWidth),
            );
        final available = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : minWidth;
        final width = math.max(available, minWidth);

        final layout = _TableLayout<T>(
          columns: columns,
          size: effectiveSize,
          wide: wide,
          selectable: selectable,
          selectionWidth: selectionWidth,
        );

        final allKeys = [for (final r in rows) rowKey(r)];
        final selectedCount = allKeys.where(selectedKeys.contains).length;
        final bool? allState = selectedCount == 0
            ? false
            : selectedCount == allKeys.length
            ? true
            : null;

        final table = SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderRow<T>(
                layout: layout,
                bordered: headerBordered,
                sort: sort,
                onSort: onSortChange == null ? null : _sortBy,
                selectAll: selectionMode == UuiTableSelectionMode.multiple
                    ? (
                        value: allState,
                        onChanged: onSelectionChange == null || allKeys.isEmpty
                            ? null
                            : (bool v) => onSelectionChange!(
                                v
                                    ? {...selectedKeys, ...allKeys}
                                    : ({...selectedKeys}..removeAll(allKeys)),
                              ),
                      )
                    : null,
              ),
              if (rows.isEmpty && emptyBuilder != null) emptyBuilder!(context),
              for (var i = 0; i < rows.length; i++)
                _DataRow<T>(
                  key: ValueKey(allKeys[i]),
                  layout: layout,
                  row: rows[i],
                  last: i == rows.length - 1,
                  selected: selectedKeys.contains(allKeys[i]),
                  highlightSelected: highlightSelectedRow,
                  onSelect: selectable && onSelectionChange != null
                      ? () => _toggle(allKeys[i])
                      : null,
                  onPressed: onRowPressed == null
                      ? null
                      : () => onRowPressed!(rows[i]),
                ),
            ],
          ),
        );
        if (width <= available) return table;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: table,
        );
      },
    );
  }
}

class _TableLayout<T> {
  const _TableLayout({
    required this.columns,
    required this.size,
    required this.wide,
    required this.selectable,
    required this.selectionWidth,
  });

  final List<UuiTableColumn<T>> columns;
  final UuiTableSize size;
  final bool wide;
  final bool selectable;
  final double selectionWidth;

  bool get sm => size == UuiTableSize.sm;
  double get cellPadding => sm ? 20 : 24;

  /// Lays out [cells] (one per column, plus a leading selection cell when
  /// [selectable]) in the shared column widths.
  Widget row(
    Widget? selection,
    List<Widget> cells, {
    CrossAxisAlignment cross = CrossAxisAlignment.stretch,
  }) {
    return Row(
      crossAxisAlignment: cross,
      children: [
        if (selectable)
          SizedBox(
            width: selectionWidth,
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: selectionWidth - 20),
              child: selection,
            ),
          ),
        for (var i = 0; i < columns.length; i++)
          if (columns[i].width != null)
            SizedBox(width: columns[i].width, child: cells[i])
          else
            Expanded(flex: columns[i].flex, child: cells[i]),
      ],
    );
  }

  EdgeInsetsDirectional cellInsets(int index, double vertical) =>
      EdgeInsetsDirectional.fromSTEB(
        index == 0 && selectable ? 12 : cellPadding,
        vertical,
        cellPadding,
        vertical,
      );
}

typedef _SelectAll = ({bool? value, ValueChanged<bool>? onChanged});

class _HeaderRow<T> extends StatelessWidget {
  const _HeaderRow({
    required this.layout,
    required this.bordered,
    required this.sort,
    required this.onSort,
    required this.selectAll,
  });

  final _TableLayout<T> layout;
  final bool bordered;
  final UuiTableSort? sort;
  final ValueChanged<UuiTableColumn<T>>? onSort;
  final _SelectAll? selectAll;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final labelStyle = theme.typography.xs.semibold.copyWith(
      color: c.textQuaternary,
    );
    final cells = <Widget>[];
    for (var i = 0; i < layout.columns.length; i++) {
      final col = layout.columns[i];
      final sorted = sort != null && sort!.columnId == col.id
          ? sort!.direction
          : null;
      final canSort = col.allowsSorting && onSort != null;
      final content = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (col.label != null)
            Flexible(
              child: Text(
                col.label!,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
            ),
          ?col.header,
          if (col.tooltip != null) UuiHelpIcon(tooltip: col.tooltip!),
          if (col.allowsSorting)
            sorted == null
                ? UuiIcon(
                    UuiIcons.chevronSelectorVertical,
                    size: 12,
                    strokeWidth: 3,
                    color: c.fgQuaternary,
                  )
                : RotatedBox(
                    quarterTurns: sorted == UuiSortDirection.ascending ? 2 : 0,
                    child: UuiIcon(
                      UuiIcons.arrowDown,
                      size: 12,
                      strokeWidth: 3,
                      color: c.fgQuaternary,
                    ),
                  ),
        ],
      );
      Widget cell = Padding(
        padding: layout.cellInsets(i, 8),
        child: Align(alignment: col.alignment, child: content),
      );
      if (canSort) {
        final plain = cell;
        cell = ShadInteractive(
          onTap: () => onSort!(col),
          semanticButton: true,
          semanticLabel: col.label,
          cursor: SystemMouseCursors.click,
          builder: (context, state) => UuiFocusOutline(
            visible: uuiFocusVisible(state.focused),
            borderRadius: BorderRadius.zero,
            color: c.focusRing,
            offset: -2,
            child: plain,
          ),
        );
      }
      cells.add(Semantics(header: true, child: cell));
    }

    final selection = selectAll == null
        ? null
        : Align(
            alignment: AlignmentDirectional.centerStart,
            child: UuiCheckbox(
              value: selectAll!.value,
              size: UuiCheckboxSize.md,
              onChanged: selectAll!.onChanged,
              isDisabled: selectAll!.onChanged == null,
            ),
          );

    return Container(
      height: layout.sm ? 36 : 44,
      decoration: BoxDecoration(
        color: c.bgSecondary,
        border: bordered
            ? Border(bottom: BorderSide(color: c.borderSecondary))
            : null,
      ),
      child: layout.row(selection, cells),
    );
  }
}

class _DataRow<T> extends StatefulWidget {
  const _DataRow({
    super.key,
    required this.layout,
    required this.row,
    required this.last,
    required this.selected,
    required this.highlightSelected,
    required this.onSelect,
    required this.onPressed,
  });

  final _TableLayout<T> layout;
  final T row;
  final bool last;
  final bool selected;
  final bool highlightSelected;
  final VoidCallback? onSelect;
  final VoidCallback? onPressed;

  @override
  State<_DataRow<T>> createState() => _DataRowState<T>();
}

class _DataRowState<T> extends State<_DataRow<T>> {
  bool _hovered = false;

  void _hover(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final layout = widget.layout;
    final selected = widget.selected;
    final onSelect = widget.onSelect;
    final tap = widget.onPressed ?? onSelect;
    final child = ShadInteractive(
      enabled: tap != null,
      onTap: tap,
      semanticSelected: layout.selectable ? selected : null,
      cursor: tap == null ? MouseCursor.defer : SystemMouseCursors.click,
      builder: (context, state) {
        final focus = uuiFocusVisible(state.focused);
        final cells = [
          for (var i = 0; i < layout.columns.length; i++)
            Padding(
              padding: layout.cellInsets(i, layout.sm ? 12 : 16),
              child: Align(
                alignment: layout.columns[i].alignment,
                child: DefaultTextStyle.merge(
                  style: theme.typography.sm.copyWith(color: c.textTertiary),
                  child: layout.columns[i].cellBuilder(context, widget.row),
                ),
              ),
            ),
        ];
        final selection = layout.selectable
            ? Align(
                alignment: AlignmentDirectional.centerStart,
                child: UuiCheckbox(
                  value: selected,
                  size: UuiCheckboxSize.md,
                  isDisabled: onSelect == null,
                  onChanged: onSelect == null ? null : (_) => onSelect(),
                ),
              )
            : null;
        return UuiFocusOutline(
          visible: focus,
          borderRadius: BorderRadius.zero,
          color: c.focusRing,
          offset: -2,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: BoxConstraints(minHeight: layout.sm ? 56 : 72),
            decoration: BoxDecoration(
              color: _hovered || (selected && widget.highlightSelected)
                  ? c.bgSecondary
                  : const Color(0x00000000),
              border: widget.last || focus
                  ? null
                  : Border(bottom: BorderSide(color: c.borderSecondary)),
            ),
            child: layout.row(
              selection,
              cells,
              cross: CrossAxisAlignment.center,
            ),
          ),
        );
      },
    );
    return MouseRegion(
      onEnter: (_) => _hover(true),
      onExit: (_) => _hover(false),
      child: child,
    );
  }
}

/// Untitled UI `TableRowActionsDropdown`: a ⋮ button with Edit, Copy link
/// and Delete actions. Pass [entries] to customize the menu.
class UuiTableRowActionsDropdown extends StatelessWidget {
  const UuiTableRowActionsDropdown({
    super.key,
    this.onEdit,
    this.onCopyLink,
    this.onDelete,
    this.entries,
  });

  final VoidCallback? onEdit;
  final VoidCallback? onCopyLink;
  final VoidCallback? onDelete;

  /// Custom menu entries, replacing the default three actions.
  final List<UuiMenuEntry>? entries;

  @override
  Widget build(BuildContext context) {
    return UuiDropdown(
      width: 160,
      entries:
          entries ??
          [
            UuiMenuItem(
              label: 'Edit',
              icon: const UuiIcon(UuiIcons.edit01),
              onSelected: onEdit,
            ),
            UuiMenuItem(
              label: 'Copy link',
              icon: const UuiIcon(UuiIcons.copy01),
              onSelected: onCopyLink,
            ),
            UuiMenuItem(
              label: 'Delete',
              icon: const UuiIcon(UuiIcons.trash01),
              onSelected: onDelete,
            ),
          ],
      triggerBuilder: (context, toggle, open) =>
          UuiDropdownDotsButton(onPressed: toggle),
    );
  }
}
