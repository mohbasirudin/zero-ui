import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// List marker style for [ShadList].
enum ShadListType { unordered, ordered }

Widget _buildText({
  required String? data,
  required InlineSpan? textSpan,
  required TextStyle style,
  TextAlign? textAlign,
  int? maxLines,
  TextOverflow? overflow,
  bool? softWrap,
  String? semanticsLabel,
}) {
  if (textSpan != null) {
    return Text.rich(
      textSpan,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel,
    );
  }
  return Text(
    data!,
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
    softWrap: softWrap,
    semanticsLabel: semanticsLabel,
  );
}

AlignmentGeometry _alignmentForTextAlign(TextAlign? textAlign) {
  switch (textAlign) {
    case TextAlign.center:
      return Alignment.center;
    case TextAlign.right:
      return Alignment.centerRight;
    case TextAlign.left:
      return Alignment.centerLeft;
    case TextAlign.end:
      return AlignmentDirectional.centerEnd;
    case TextAlign.start:
    case TextAlign.justify:
    case null:
      return AlignmentDirectional.centerStart;
  }
}

/// Level-1 heading matching shadcn/ui `TypographyH1`.
class ShadH1 extends StatelessWidget {
  const ShadH1(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : textSpan = null;

  const ShadH1.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.h1, color: theme.colors.foreground)
        .merge(style);

    return Semantics(
      header: true,
      child: _buildText(
        data: data,
        textSpan: textSpan,
        style: resolved,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
        semanticsLabel: semanticsLabel,
      ),
    );
  }
}

/// Level-2 heading with optional bottom border matching shadcn/ui `TypographyH2`.
class ShadH2 extends StatelessWidget {
  const ShadH2(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    this.showBorder = true,
    this.borderColor,
    this.padding,
  }) : textSpan = null;

  const ShadH2.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    this.showBorder = true,
    this.borderColor,
    this.padding,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;
  final bool showBorder;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.h2, color: theme.colors.foreground)
        .merge(style);
    final effectivePadding =
        padding ?? (showBorder ? const EdgeInsets.only(bottom: 8.0) : EdgeInsets.zero);

    return Semantics(
      header: true,
      child: Container(
        alignment: _alignmentForTextAlign(textAlign),
        padding: effectivePadding,
        decoration: showBorder
            ? BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: borderColor ?? theme.colors.border),
                ),
              )
            : null,
        child: _buildText(
          data: data,
          textSpan: textSpan,
          style: resolved,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
          softWrap: softWrap,
          semanticsLabel: semanticsLabel,
        ),
      ),
    );
  }
}

/// Level-3 heading matching shadcn/ui `TypographyH3`.
class ShadH3 extends StatelessWidget {
  const ShadH3(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : textSpan = null;

  const ShadH3.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.h3, color: theme.colors.foreground)
        .merge(style);

    return Semantics(
      header: true,
      child: _buildText(
        data: data,
        textSpan: textSpan,
        style: resolved,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
        semanticsLabel: semanticsLabel,
      ),
    );
  }
}

/// Level-4 heading matching shadcn/ui `TypographyH4`.
class ShadH4 extends StatelessWidget {
  const ShadH4(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : textSpan = null;

  const ShadH4.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.h4, color: theme.colors.foreground)
        .merge(style);

    return Semantics(
      header: true,
      child: _buildText(
        data: data,
        textSpan: textSpan,
        style: resolved,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
        semanticsLabel: semanticsLabel,
      ),
    );
  }
}

/// Body paragraph matching shadcn/ui `TypographyP`.
class ShadP extends StatelessWidget {
  const ShadP(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : textSpan = null;

  const ShadP.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.p, color: theme.colors.foreground)
        .merge(style);

    return _buildText(
      data: data,
      textSpan: textSpan,
      style: resolved,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel,
    );
  }
}

/// Indented italic blockquote with a directional start border (`border-s-2 ps-6`),
/// matching shadcn/ui `TypographyBlockquote`.
class ShadBlockquote extends StatelessWidget {
  const ShadBlockquote(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.borderColor,
    this.borderWidth = 2.0,
    this.padding = const EdgeInsetsDirectional.only(start: 24.0),
    this.semanticsLabel,
  })  : textSpan = null,
        child = null;

  const ShadBlockquote.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.borderColor,
    this.borderWidth = 2.0,
    this.padding = const EdgeInsetsDirectional.only(start: 24.0),
    this.semanticsLabel,
  })  : data = null,
        child = null;

  const ShadBlockquote.child({
    super.key,
    required Widget this.child,
    this.style,
    this.textAlign,
    this.borderColor,
    this.borderWidth = 2.0,
    this.padding = const EdgeInsetsDirectional.only(start: 24.0),
    this.semanticsLabel,
  })  : data = null,
        textSpan = null;

  final String? data;
  final InlineSpan? textSpan;
  final Widget? child;
  final TextStyle? style;
  final TextAlign? textAlign;
  final Color? borderColor;
  final double borderWidth;
  final EdgeInsetsGeometry padding;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.blockquote, color: theme.colors.foreground)
        .merge(style);

    final content = child != null
        ? DefaultTextStyle.merge(
            style: resolved,
            textAlign: textAlign,
            child: child!,
          )
        : _buildText(
            data: data,
            textSpan: textSpan,
            style: resolved,
            textAlign: textAlign,
            semanticsLabel: semanticsLabel,
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(
            color: borderColor ?? theme.colors.border,
            width: borderWidth,
          ),
        ),
      ),
      child: Padding(
        padding: padding,
        child: content,
      ),
    );
  }
}

/// Unordered or ordered list matching shadcn/ui `TypographyList`.
///
/// Uses directional start indentation (`ms-6`) for automatic RTL mirroring.
class ShadList extends StatelessWidget {
  const ShadList({
    super.key,
    required this.children,
    this.type = ShadListType.unordered,
    this.startIndex = 1,
    this.spacing = 8.0,
    this.indent = 16.0,
    this.markerGap = 8.0,
    this.style,
    this.markerColor,
    this.markerBuilder,
    this.padding,
  });

  const ShadList.ordered({
    super.key,
    required this.children,
    this.startIndex = 1,
    this.spacing = 8.0,
    this.indent = 16.0,
    this.markerGap = 8.0,
    this.style,
    this.markerColor,
    this.markerBuilder,
    this.padding,
  }) : type = ShadListType.ordered;

  factory ShadList.text({
    Key? key,
    required List<String> items,
    ShadListType type = ShadListType.unordered,
    int startIndex = 1,
    double spacing = 8.0,
    double indent = 16.0,
    double markerGap = 8.0,
    TextStyle? style,
    Color? markerColor,
    Widget Function(BuildContext context, int index)? markerBuilder,
    EdgeInsetsGeometry? padding,
  }) {
    return ShadList(
      key: key,
      type: type,
      startIndex: startIndex,
      spacing: spacing,
      indent: indent,
      markerGap: markerGap,
      style: style,
      markerColor: markerColor,
      markerBuilder: markerBuilder,
      padding: padding,
      children: [for (final item in items) Text(item)],
    );
  }

  final List<Widget> children;
  final ShadListType type;
  final int startIndex;
  final double spacing;
  final double indent;
  final double markerGap;
  final TextStyle? style;
  final Color? markerColor;
  final Widget Function(BuildContext context, int index)? markerBuilder;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.p, color: theme.colors.foreground)
        .merge(style);
    final effectiveMarkerColor =
        markerColor ?? resolved.color ?? theme.colors.foreground;
    final lineHeight =
        (resolved.fontSize ?? 16.0) * (resolved.height ?? 1.5);
    final effectivePadding =
        padding ?? EdgeInsetsDirectional.only(start: indent);

    return Padding(
      padding: effectivePadding,
      child: DefaultTextStyle.merge(
        style: resolved,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing,
          children: [
            for (var i = 0; i < children.length; i++)
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: markerGap,
                children: [
                  markerBuilder?.call(context, i) ??
                      _buildMarker(
                        index: i,
                        color: effectiveMarkerColor,
                        style: resolved,
                        lineHeight: lineHeight,
                      ),
                  Flexible(child: children[i]),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarker({
    required int index,
    required Color color,
    required TextStyle style,
    required double lineHeight,
  }) {
    if (type == ShadListType.ordered) {
      return Text(
        '${startIndex + index}.',
        style: style.copyWith(
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }

    const bulletSize = 5.0;
    final topOffset = ((lineHeight - bulletSize) / 2).clamp(0.0, double.infinity);
    return Padding(
      padding: EdgeInsets.only(top: topOffset),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: const SizedBox(width: bulletSize, height: bulletSize),
      ),
    );
  }
}

/// Inline monospace code chip matching shadcn/ui `TypographyInlineCode`.
class ShadInlineCode extends StatelessWidget {
  const ShadInlineCode(
    this.data, {
    super.key,
    this.style,
    this.backgroundColor,
    this.borderRadius,
    this.padding = const EdgeInsets.symmetric(horizontal: 5.0, vertical: 3.0),
    this.semanticsLabel,
  }) : textSpan = null;

  const ShadInlineCode.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.backgroundColor,
    this.borderRadius,
    this.padding = const EdgeInsets.symmetric(horizontal: 5.0, vertical: 3.0),
    this.semanticsLabel,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry padding;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final baseCodeStyle = theme.typography.inlineCode.copyWith(
      fontFamily: theme.typography.inlineCode.fontFamily ??
          theme.typography.monoFontFamily,
      color: theme.colors.foreground,
    );
    final resolved = baseCodeStyle.merge(style);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colors.muted,
        borderRadius: borderRadius ?? theme.radii.borderRadiusXs,
      ),
      child: Padding(
        padding: padding,
        child: _buildText(
          data: data,
          textSpan: textSpan,
          style: resolved,
          semanticsLabel: semanticsLabel,
        ),
      ),
    );
  }
}

/// Lead introductory paragraph (`text-xl text-muted-foreground`) matching shadcn/ui `TypographyLead`.
class ShadLead extends StatelessWidget {
  const ShadLead(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : textSpan = null;

  const ShadLead.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.lead, color: theme.colors.mutedForeground)
        .merge(style);

    return _buildText(
      data: data,
      textSpan: textSpan,
      style: resolved,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel,
    );
  }
}

/// Large emphasized text (`text-lg font-semibold`) matching shadcn/ui `TypographyLarge`.
class ShadLarge extends StatelessWidget {
  const ShadLarge(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : textSpan = null;

  const ShadLarge.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.large, color: theme.colors.foreground)
        .merge(style);

    return _buildText(
      data: data,
      textSpan: textSpan,
      style: resolved,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel,
    );
  }
}

/// Small medium-weight text (`text-sm leading-none font-medium`) matching shadcn/ui `TypographySmall`.
class ShadSmall extends StatelessWidget {
  const ShadSmall(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : textSpan = null;

  const ShadSmall.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.small, color: theme.colors.foreground)
        .merge(style);

    return _buildText(
      data: data,
      textSpan: textSpan,
      style: resolved,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel,
    );
  }
}

/// Secondary muted text (`text-sm text-muted-foreground`) matching shadcn/ui `TypographyMuted`.
class ShadMuted extends StatelessWidget {
  const ShadMuted(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : textSpan = null;

  const ShadMuted.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
  }) : data = null;

  final String? data;
  final InlineSpan? textSpan;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final resolved = theme.typography
        .resolve(theme.typography.muted, color: theme.colors.mutedForeground)
        .merge(style);

    return _buildText(
      data: data,
      textSpan: textSpan,
      style: resolved,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      semanticsLabel: semanticsLabel,
    );
  }
}

/// Prose table with full cell borders, bold headers, and zebra-striped rows
/// (`even:bg-muted`), matching shadcn/ui `TypographyTable`.
class ShadTypographyTable extends StatelessWidget {
  const ShadTypographyTable({
    super.key,
    this.headers,
    required this.rows,
    this.columnAlignments,
    this.columnWidths,
    this.defaultColumnWidth = const FlexColumnWidth(),
    this.striped = true,
    this.stripeColor,
    this.borderColor,
    this.cellPadding = const EdgeInsets.symmetric(
      horizontal: 16.0,
      vertical: 8.0,
    ),
    this.headerStyle,
    this.cellStyle,
    this.defaultVerticalAlignment = TableCellVerticalAlignment.middle,
    this.scrollable = false,
  });

  factory ShadTypographyTable.text({
    Key? key,
    List<String>? headers,
    required List<List<String>> rows,
    List<TextAlign>? columnAlignments,
    Map<int, TableColumnWidth>? columnWidths,
    TableColumnWidth defaultColumnWidth = const FlexColumnWidth(),
    bool striped = true,
    Color? stripeColor,
    Color? borderColor,
    EdgeInsetsGeometry cellPadding = const EdgeInsets.symmetric(
      horizontal: 16.0,
      vertical: 8.0,
    ),
    TextStyle? headerStyle,
    TextStyle? cellStyle,
    TableCellVerticalAlignment defaultVerticalAlignment =
        TableCellVerticalAlignment.middle,
    bool scrollable = false,
  }) {
    return ShadTypographyTable(
      key: key,
      headers: headers == null ? null : [for (final h in headers) Text(h)],
      rows: [
        for (final row in rows) [for (final cell in row) Text(cell)],
      ],
      columnAlignments: columnAlignments,
      columnWidths: columnWidths,
      defaultColumnWidth: defaultColumnWidth,
      striped: striped,
      stripeColor: stripeColor,
      borderColor: borderColor,
      cellPadding: cellPadding,
      headerStyle: headerStyle,
      cellStyle: cellStyle,
      defaultVerticalAlignment: defaultVerticalAlignment,
      scrollable: scrollable,
    );
  }

  final List<Widget>? headers;
  final List<List<Widget>> rows;
  final List<TextAlign>? columnAlignments;
  final Map<int, TableColumnWidth>? columnWidths;
  final TableColumnWidth defaultColumnWidth;
  final bool striped;
  final Color? stripeColor;
  final Color? borderColor;
  final EdgeInsetsGeometry cellPadding;
  final TextStyle? headerStyle;
  final TextStyle? cellStyle;
  final TableCellVerticalAlignment defaultVerticalAlignment;
  final bool scrollable;

  int _computeColumnCount() {
    var count = headers?.length ?? 0;
    for (final row in rows) {
      if (row.length > count) count = row.length;
    }
    return count;
  }

  TextAlign _alignForColumn(int col) {
    if (columnAlignments != null && col < columnAlignments!.length) {
      return columnAlignments![col];
    }
    return TextAlign.start;
  }

  @override
  Widget build(BuildContext context) {
    final columnCount = _computeColumnCount();
    if (columnCount == 0) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    final effectiveBorderColor = borderColor ?? theme.colors.border;
    final effectiveStripeColor = stripeColor ?? theme.colors.muted;
    final effectiveHeaderStyle = theme.typography
        .resolve(
          theme.typography.body.copyWith(fontWeight: FontWeight.w700),
          color: theme.colors.foreground,
        )
        .merge(headerStyle);
    final effectiveCellStyle = theme.typography
        .resolve(theme.typography.body, color: theme.colors.foreground)
        .merge(cellStyle);

    final tableRows = <TableRow>[];

    if (headers != null) {
      tableRows.add(
        TableRow(
          children: [
            for (var col = 0; col < columnCount; col++)
              _buildCell(
                child: col < headers!.length
                    ? headers![col]
                    : const SizedBox.shrink(),
                style: effectiveHeaderStyle,
                textAlign: _alignForColumn(col),
                isHeader: true,
              ),
          ],
        ),
      );
    }

    for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) {
      final row = rows[rowIndex];
      final isEvenRow = rowIndex.isOdd; // 1-based CSS even:bg-muted
      tableRows.add(
        TableRow(
          decoration: (striped && isEvenRow)
              ? BoxDecoration(color: effectiveStripeColor)
              : null,
          children: [
            for (var col = 0; col < columnCount; col++)
              _buildCell(
                child: col < row.length ? row[col] : const SizedBox.shrink(),
                style: effectiveCellStyle,
                textAlign: _alignForColumn(col),
                isHeader: false,
              ),
          ],
        ),
      );
    }

    final table = Table(
      border: TableBorder.all(color: effectiveBorderColor),
      columnWidths: columnWidths,
      defaultColumnWidth:
          scrollable ? const IntrinsicColumnWidth() : defaultColumnWidth,
      defaultVerticalAlignment: defaultVerticalAlignment,
      children: tableRows,
    );

    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: table,
      );
    }

    return table;
  }

  Widget _buildCell({
    required Widget child,
    required TextStyle style,
    required TextAlign textAlign,
    required bool isHeader,
  }) {
    Widget cell = Padding(
      padding: cellPadding,
      child: Align(
        alignment: _alignmentForTextAlign(textAlign),
        child: DefaultTextStyle.merge(
          style: style,
          textAlign: textAlign,
          child: child,
        ),
      ),
    );
    if (isHeader) {
      cell = Semantics(header: true, child: cell);
    }
    return cell;
  }
}
