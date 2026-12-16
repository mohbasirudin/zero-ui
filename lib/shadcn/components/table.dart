import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

enum _ShadTableSection {
  header,
  body,
  footer,
}

class _ShadTableLayoutScope extends InheritedWidget {
  const _ShadTableLayoutScope({
    required this.columnWidths,
    required this.hoverable,
    required this.section,
    required super.child,
  });

  final List<double> columnWidths;
  final bool hoverable;
  final _ShadTableSection section;

  static _ShadTableLayoutScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadTableLayoutScope>();
  }

  @override
  bool updateShouldNotify(_ShadTableLayoutScope oldWidget) {
    if (hoverable != oldWidget.hoverable || section != oldWidget.section) {
      return true;
    }
    if (columnWidths.length != oldWidget.columnWidths.length) return true;
    for (var i = 0; i < columnWidths.length; i++) {
      if (columnWidths[i] != oldWidget.columnWidths[i]) return true;
    }
    return false;
  }
}

class _ShadTableRowMeta extends InheritedWidget {
  const _ShadTableRowMeta({
    required this.isLastRow,
    required super.child,
  });

  final bool isLastRow;

  static _ShadTableRowMeta? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadTableRowMeta>();
  }

  @override
  bool updateShouldNotify(_ShadTableRowMeta oldWidget) {
    return isLastRow != oldWidget.isLastRow;
  }
}

/// Responsive data table container with horizontal overflow scrolling, aligned
/// columns across header/body/footer (including `colSpan`), hoverable and
/// selectable rows, bottom caption, and RTL support, matching shadcn/ui `Table`.
class ShadTable extends StatelessWidget {
  const ShadTable({
    super.key,
    this.children,
    this.header,
    this.body,
    this.footer,
    this.caption,
    this.columnWidths,
    this.columnFlex,
    this.defaultMinColumnWidth = 80.0,
    this.minWidth,
    this.bordered = false,
    this.hoverable = true,
    this.borderRadius,
    this.scrollController,
    this.textDirection,
    this.semanticLabel,
  }) : assert(
          children != null || header != null || body != null || footer != null,
          'Provide children or at least one of header, body, or footer.',
        );

  /// Composable sections (`ShadTableHeader`, `ShadTableBody`,
  /// `ShadTableFooter`, `ShadTableCaption`).
  final List<Widget>? children;

  /// Optional explicit header section.
  final ShadTableHeader? header;

  /// Optional explicit body section.
  final ShadTableBody? body;

  /// Optional explicit footer section.
  final ShadTableFooter? footer;

  /// Optional explicit caption rendered beneath the table.
  final ShadTableCaption? caption;

  /// Optional fixed pixel widths keyed by zero-based column index.
  final Map<int, double>? columnWidths;

  /// Optional relative flex weights for non-fixed columns keyed by column index.
  final Map<int, int>? columnFlex;

  /// Minimum width allocated to each non-fixed column before triggering
  /// horizontal scrolling (defaults to `80.0`).
  final double defaultMinColumnWidth;

  /// Optional minimum total width of the table.
  final double? minWidth;

  /// Wraps the table in a bordered rounded container when `true`.
  final bool bordered;

  /// Highlights body rows on pointer hover when `true` (default).
  final bool hoverable;

  final BorderRadiusGeometry? borderRadius;
  final ScrollController? scrollController;
  final TextDirection? textDirection;
  final String? semanticLabel;

  static int _cellColSpan(Widget cell) {
    if (cell is ShadTableHead) return cell.colSpan;
    if (cell is ShadTableCell) return cell.colSpan;
    return 1;
  }

  static double? _cellWidth(Widget cell) {
    if (cell is ShadTableHead) return cell.width;
    if (cell is ShadTableCell) return cell.width;
    return null;
  }

  static int? _cellFlex(Widget cell) {
    if (cell is ShadTableHead) return cell.flex;
    if (cell is ShadTableCell) return cell.flex;
    return null;
  }

  static List<ShadTableRow> _extractRows(Widget section) {
    if (section is ShadTableHeader) {
      return section.children.whereType<ShadTableRow>().toList();
    }
    if (section is ShadTableBody) {
      return section.children.whereType<ShadTableRow>().toList();
    }
    if (section is ShadTableFooter) {
      return section.children.whereType<ShadTableRow>().toList();
    }
    if (section is ShadTableRow) {
      return [section];
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;

    final tableSections = <Widget>[];
    final captions = <Widget>[];

    if (children != null) {
      for (final item in children!) {
        if (item is ShadTableCaption) {
          captions.add(item);
        } else {
          tableSections.add(item);
        }
      }
    }
    if (header != null) tableSections.add(header!);
    if (body != null) tableSections.add(body!);
    if (footer != null) tableSections.add(footer!);
    if (caption != null) captions.add(caption!);

    // Analyze column count, fixed widths, and flex weights across all rows.
    var colCount = 0;
    final fixedWidths = <int, double>{...?columnWidths};
    final flexWeights = <int, int>{...?columnFlex};

    for (final section in tableSections) {
      for (final row in _extractRows(section)) {
        var colCursor = 0;
        for (final cell in row.children) {
          final span = math.max(1, _cellColSpan(cell));
          if (span == 1) {
            final w = _cellWidth(cell);
            if (w != null && !fixedWidths.containsKey(colCursor)) {
              fixedWidths[colCursor] = w;
            }
            final f = _cellFlex(cell);
            if (f != null && !flexWeights.containsKey(colCursor)) {
              flexWeights[colCursor] = f;
            }
          }
          colCursor += span;
        }
        if (colCursor > colCount) {
          colCount = colCursor;
        }
      }
    }

    Widget result = LayoutBuilder(
      builder: (context, constraints) {
        final viewportWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : (minWidth ?? math.max(320.0, colCount * defaultMinColumnWidth));

        var requiredMinWidth = 0.0;
        var fixedTotal = 0.0;
        var totalFlex = 0;

        for (var i = 0; i < colCount; i++) {
          final fixed = fixedWidths[i];
          if (fixed != null) {
            fixedTotal += fixed;
            requiredMinWidth += fixed;
          } else {
            final f = math.max(1, flexWeights[i] ?? 1);
            totalFlex += f;
            requiredMinWidth += defaultMinColumnWidth * f;
          }
        }

        final effectiveMinTableWidth =
            math.max(requiredMinWidth, minWidth ?? 0.0);
        final resolvedTableWidth =
            math.max(viewportWidth, effectiveMinTableWidth);
        final remainingWidth = math.max(0.0, resolvedTableWidth - fixedTotal);

        final resolvedColWidths = List<double>.generate(colCount, (i) {
          final fixed = fixedWidths[i];
          if (fixed != null) return fixed;
          final f = math.max(1, flexWeights[i] ?? 1);
          return totalFlex > 0 ? (remainingWidth * f / totalFlex) : 0.0;
        });

        Widget tableColumn = SizedBox(
          width: colCount > 0 ? resolvedTableWidth : viewportWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final section in tableSections)
                _ShadTableLayoutScope(
                  columnWidths: resolvedColWidths,
                  hoverable: hoverable,
                  section: section is ShadTableHeader
                      ? _ShadTableSection.header
                      : section is ShadTableFooter
                          ? _ShadTableSection.footer
                          : _ShadTableSection.body,
                  child: section,
                ),
            ],
          ),
        );

        if (bordered) {
          final radius = borderRadius ?? theme.radii.borderRadiusMd;
          tableColumn = DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: colors.border, width: 1.0),
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: tableColumn,
            ),
          );
        }

        final scrollable = SingleChildScrollView(
          controller: scrollController,
          scrollDirection: Axis.horizontal,
          child: tableColumn,
        );

        if (captions.isEmpty) {
          return scrollable;
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            scrollable,
            ...captions,
          ],
        );
      },
    );

    if (textDirection != null) {
      result = Directionality(
        textDirection: textDirection!,
        child: result,
      );
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      child: result,
    );
  }
}

/// Header section of a [ShadTable], matching shadcn/ui `TableHeader`.
class ShadTableHeader extends StatelessWidget {
  const ShadTableHeader({
    super.key,
    required this.children,
    this.backgroundColor,
  });

  final List<Widget> children;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++)
          _ShadTableRowMeta(
            isLastRow: false,
            child: children[i],
          ),
      ],
    );

    if (backgroundColor != null) {
      content = ColoredBox(color: backgroundColor!, child: content);
    }

    return content;
  }
}

/// Main body section of a [ShadTable], matching shadcn/ui `TableBody`.
class ShadTableBody extends StatelessWidget {
  const ShadTableBody({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++)
          _ShadTableRowMeta(
            isLastRow: i == children.length - 1,
            child: children[i],
          ),
      ],
    );
  }
}

/// Footer summary section of a [ShadTable] with subtle muted surface and top
/// hairline border, matching shadcn/ui `TableFooter`.
class ShadTableFooter extends StatelessWidget {
  const ShadTableFooter({
    super.key,
    required this.children,
    this.backgroundColor,
    this.borderColor,
  });

  final List<Widget> children;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.muted.withValues(alpha: 0.5),
        border: Border(
          top: BorderSide(
            color: borderColor ?? colors.border,
            width: 1.0,
          ),
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontWeight: FontWeight.w500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++)
              _ShadTableRowMeta(
                isLastRow: i == children.length - 1,
                child: children[i],
              ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal row of [ShadTableHead] or [ShadTableCell] widgets inside a
/// [ShadTableHeader], [ShadTableBody], or [ShadTableFooter], matching
/// shadcn/ui `TableRow`.
class ShadTableRow extends StatefulWidget {
  const ShadTableRow({
    super.key,
    required this.children,
    this.selected = false,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.showBottomBorder,
    this.semanticLabel,
  });

  final List<Widget> children;

  /// Renders the row with selected muted fill (`data-[state=selected]:bg-muted`).
  final bool selected;

  /// Optional tap callback enabling pointer click cursor and activation.
  final VoidCallback? onTap;

  final Color? backgroundColor;
  final Color? borderColor;
  final bool? showBottomBorder;
  final String? semanticLabel;

  @override
  State<ShadTableRow> createState() => _ShadTableRowState();
}

class _ShadTableRowState extends State<ShadTableRow> {
  bool _hovered = false;

  static int _colSpanOf(Widget cell) {
    if (cell is ShadTableHead) return cell.colSpan;
    if (cell is ShadTableCell) return cell.colSpan;
    return 1;
  }

  static double? _widthOf(Widget cell) {
    if (cell is ShadTableHead) return cell.width;
    if (cell is ShadTableCell) return cell.width;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final layoutScope = _ShadTableLayoutScope.maybeOf(context);
    final rowMeta = _ShadTableRowMeta.maybeOf(context);

    final isHeader = layoutScope?.section == _ShadTableSection.header;
    final isHoverable = (layoutScope?.hoverable ?? true) && !isHeader;
    final isLastRow = rowMeta?.isLastRow ?? false;
    final shouldShowBorder = widget.showBottomBorder ?? (isHeader || !isLastRow);

    final Color bgColor;
    if (widget.backgroundColor != null) {
      bgColor = widget.backgroundColor!;
    } else if (widget.selected) {
      bgColor = colors.muted;
    } else if (isHoverable && _hovered) {
      bgColor = colors.muted.withValues(alpha: 0.5);
    } else {
      bgColor = const Color(0x00000000);
    }

    final colWidths = layoutScope?.columnWidths;
    final rowCells = <Widget>[];
    var colCursor = 0;

    for (final cell in widget.children) {
      final span = math.max(1, _colSpanOf(cell));
      if (colWidths != null && colWidths.isNotEmpty) {
        var spanWidth = 0.0;
        for (var c = colCursor; c < colCursor + span && c < colWidths.length; c++) {
          spanWidth += colWidths[c];
        }
        rowCells.add(SizedBox(width: spanWidth, child: cell));
      } else {
        final explicitWidth = _widthOf(cell);
        if (explicitWidth != null) {
          rowCells.add(SizedBox(width: explicitWidth, child: cell));
        } else {
          rowCells.add(Expanded(flex: span, child: cell));
        }
      }
      colCursor += span;
    }

    Widget row = AnimatedContainer(
      duration: theme.animationDuration,
      decoration: BoxDecoration(
        color: bgColor,
        border: shouldShowBorder
            ? Border(
                bottom: BorderSide(
                  color: widget.borderColor ?? colors.border,
                  width: 1.0,
                ),
              )
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: rowCells,
      ),
    );

    if (isHoverable || widget.onTap != null) {
      row = MouseRegion(
        cursor: widget.onTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        onEnter: isHoverable ? (_) => setState(() => _hovered = true) : null,
        onExit: isHoverable ? (_) => setState(() => _hovered = false) : null,
        child: widget.onTap != null
            ? GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onTap,
                child: row,
              )
            : row,
      );
    }

    return Semantics(
      selected: widget.selected,
      label: widget.semanticLabel,
      child: row,
    );
  }
}

/// Column header cell inside a [ShadTableHeader] row, matching shadcn/ui
/// `TableHead`.
class ShadTableHead extends StatelessWidget {
  const ShadTableHead({
    super.key,
    required this.child,
    this.width,
    this.flex,
    this.colSpan = 1,
    this.height = 40.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 8.0),
    this.alignment,
    this.textAlign,
    this.style,
  }) : assert(colSpan >= 1, 'colSpan must be at least 1');

  final Widget child;

  /// Optional fixed pixel width for this column.
  final double? width;

  /// Optional relative flex weight when [width] is omitted.
  final int? flex;

  /// Number of columns spanned by this header cell.
  final int colSpan;

  /// Minimum height of the header cell (defaults to `40.0`, matching `h-10`).
  final double height;

  final EdgeInsetsGeometry padding;
  final AlignmentGeometry? alignment;
  final TextAlign? textAlign;
  final TextStyle? style;

  AlignmentGeometry _resolveAlignment() {
    if (alignment != null) return alignment!;
    return switch (textAlign) {
      TextAlign.right => Alignment.centerRight,
      TextAlign.end => AlignmentDirectional.centerEnd,
      TextAlign.center => Alignment.center,
      TextAlign.left => Alignment.centerLeft,
      TextAlign.start || TextAlign.justify || null =>
        AlignmentDirectional.centerStart,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 14.0,
            fontWeight: FontWeight.w500,
            height: 1.25,
          ),
          color: theme.colors.foreground,
        )
        .merge(style);

    return Semantics(
      header: true,
      child: Container(
        constraints: BoxConstraints(minHeight: height),
        padding: padding,
        alignment: _resolveAlignment(),
        child: DefaultTextStyle.merge(
          style: effectiveStyle,
          textAlign: textAlign ?? TextAlign.start,
          child: child,
        ),
      ),
    );
  }
}

/// Standard data cell inside a [ShadTableRow], supporting [colSpan], custom
/// [alignment]/[textAlign], and optional [width]/[flex], matching shadcn/ui
/// `TableCell`.
class ShadTableCell extends StatelessWidget {
  const ShadTableCell({
    super.key,
    required this.child,
    this.width,
    this.flex,
    this.colSpan = 1,
    this.padding = const EdgeInsets.all(8.0),
    this.alignment,
    this.textAlign,
    this.style,
  }) : assert(colSpan >= 1, 'colSpan must be at least 1');

  final Widget child;

  /// Optional fixed pixel width for this column.
  final double? width;

  /// Optional relative flex weight when [width] is omitted.
  final int? flex;

  /// Number of columns spanned by this cell (e.g., `colSpan: 3` in footer).
  final int colSpan;

  final EdgeInsetsGeometry padding;
  final AlignmentGeometry? alignment;
  final TextAlign? textAlign;
  final TextStyle? style;

  AlignmentGeometry _resolveAlignment() {
    if (alignment != null) return alignment!;
    return switch (textAlign) {
      TextAlign.right => Alignment.centerRight,
      TextAlign.end => AlignmentDirectional.centerEnd,
      TextAlign.center => Alignment.center,
      TextAlign.left => Alignment.centerLeft,
      TextAlign.start || TextAlign.justify || null =>
        AlignmentDirectional.centerStart,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.body,
          color: theme.colors.foreground,
        )
        .merge(style);

    return Container(
      padding: padding,
      alignment: _resolveAlignment(),
      child: DefaultTextStyle.merge(
        style: effectiveStyle,
        textAlign: textAlign ?? TextAlign.start,
        child: child,
      ),
    );
  }
}

/// Caption rendered beneath a [ShadTable], matching shadcn/ui `TableCaption`.
class ShadTableCaption extends StatelessWidget {
  const ShadTableCaption({
    super.key,
    this.child,
    this.text,
    this.padding = const EdgeInsets.only(top: 16.0),
    this.textAlign = TextAlign.center,
    this.style,
  }) : assert(
          (child != null) != (text != null),
          'Provide either child or text, but not both.',
        );

  final Widget? child;
  final String? text;
  final EdgeInsetsGeometry padding;
  final TextAlign textAlign;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.muted,
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return Padding(
      padding: padding,
      child: DefaultTextStyle.merge(
        style: effectiveStyle,
        textAlign: textAlign,
        child: child ?? Text(text!, textAlign: textAlign),
      ),
    );
  }
}
