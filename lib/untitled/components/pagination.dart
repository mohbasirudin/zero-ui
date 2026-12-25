import 'dart:ui' show ImageFilter;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import 'button_group.dart';
import 'buttons.dart';
import 'inputs.dart';
import 'select.dart';

/// Width below which paginations switch to their compact (mobile) layout.
const double _kCompactBreakpoint = 640;

/// Width needed by the full [UuiPaginationCardAdvanced] layout.
const double _kAdvancedBreakpoint = 960;

/// An entry produced by [uuiPaginationItems]: a page number, or an ellipsis
/// when [page] is null.
@immutable
class UuiPageEntry {
  const UuiPageEntry.page(int this.page, {required this.isCurrent});
  const UuiPageEntry.ellipsis() : page = null, isCurrent = false;

  final int? page;
  final bool isCurrent;

  bool get isEllipsis => page == null;

  @override
  bool operator ==(Object other) =>
      other is UuiPageEntry &&
      other.page == page &&
      other.isCurrent == isCurrent;

  @override
  int get hashCode => Object.hash(page, isCurrent);

  @override
  String toString() => isEllipsis ? '…' : (isCurrent ? '[$page]' : '$page');
}

/// The page list shown by Untitled UI paginations: first and last page,
/// [siblingCount] pages around [page], and ellipses for the gaps. The list
/// always has at most `siblingCount * 2 + 5` entries.
List<UuiPageEntry> uuiPaginationItems({
  required int page,
  required int total,
  int siblingCount = 1,
}) {
  UuiPageEntry p(int v) => UuiPageEntry.page(v, isCurrent: v == page);
  List<UuiPageEntry> range(int a, int b) => [for (var i = a; i <= b; i++) p(i)];

  if (siblingCount * 2 + 5 >= total) return range(1, total);
  final left = (page - siblingCount).clamp(1, total);
  final right = (page + siblingCount).clamp(1, total);
  final showLeft = left > 2;
  final showRight = right < total - 1;
  final edgeCount = siblingCount * 2 + 3;
  if (!showLeft && showRight) {
    return [...range(1, edgeCount), const UuiPageEntry.ellipsis(), p(total)];
  }
  if (showLeft && !showRight) {
    return [
      p(1),
      const UuiPageEntry.ellipsis(),
      ...range(total - edgeCount + 1, total),
    ];
  }
  return [
    p(1),
    const UuiPageEntry.ellipsis(),
    ...range(left, right),
    const UuiPageEntry.ellipsis(),
    p(total),
  ];
}

/// Layout of a [UuiPagination].
enum UuiPaginationStyle {
  /// Link-style Previous / Next at the edges, page numbers centered
  /// (`PaginationPageDefault`).
  pageDefault,

  /// Secondary Previous / Next buttons, page numbers centered
  /// (`PaginationPageMinimalCenter`).
  pageMinimalCenter,

  /// Like [pageMinimalCenter], padded for the bottom of a card
  /// (`PaginationCardDefault`).
  cardDefault,
}

/// Untitled UI page-number pagination.
///
/// On narrow widths (< 640px) the page numbers collapse into
/// "Page X of Y" and the Previous / Next buttons become icon-only.
class UuiPagination extends StatelessWidget {
  const UuiPagination({
    super.key,
    required this.page,
    required this.total,
    required this.onPageChange,
    this.style = UuiPaginationStyle.pageDefault,
    this.siblingCount = 1,
    this.rounded = false,
  });

  final int page;
  final int total;
  final ValueChanged<int>? onPageChange;
  final UuiPaginationStyle style;
  final int siblingCount;

  /// Circular instead of rounded-square page buttons.
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _kCompactBreakpoint;
        final card = style == UuiPaginationStyle.cardDefault;
        final link = style == UuiPaginationStyle.pageDefault && wide;
        final prev = UuiButton(
          size: UuiButtonSize.sm,
          color: link ? UuiButtonColor.linkGray : UuiButtonColor.secondary,
          iconLeading: const UuiIcon(UuiIcons.arrowLeft),
          semanticLabel: 'Previous page',
          isDisabled: page <= 1,
          onPressed: onPageChange == null
              ? null
              : () => onPageChange!(page - 1),
          child: wide ? const Text('Previous') : null,
        );
        final next = UuiButton(
          size: UuiButtonSize.sm,
          color: link ? UuiButtonColor.linkGray : UuiButtonColor.secondary,
          iconTrailing: const UuiIcon(UuiIcons.arrowRight),
          semanticLabel: 'Next page',
          isDisabled: page >= total,
          onPressed: onPageChange == null
              ? null
              : () => onPageChange!(page + 1),
          child: wide ? const Text('Next') : null,
        );
        return _Bordered(
          color: c.borderSecondary,
          padding: card
              ? (wide
                    ? const EdgeInsets.fromLTRB(24, 12, 24, 16)
                    : const EdgeInsets.symmetric(horizontal: 16, vertical: 12))
              : EdgeInsets.only(top: wide ? 20 : 16),
          child: Row(
            spacing: 12,
            children: wide
                ? [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: prev,
                      ),
                    ),
                    UuiPageNumbers(
                      page: page,
                      total: total,
                      siblingCount: siblingCount,
                      rounded: rounded,
                      onPageChange: onPageChange,
                    ),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: next,
                      ),
                    ),
                  ]
                // Icon-only arrows share a width, so the label can take the
                // middle and truncate on very narrow screens.
                : [
                    prev,
                    Expanded(
                      child: Center(
                        child: UuiPageOfTotal(page: page, total: total),
                      ),
                    ),
                    next,
                  ],
          ),
        );
      },
    );
  }
}

/// Paints the `border-t border-secondary` shared by every pagination layout.
class _Bordered extends StatelessWidget {
  const _Bordered({
    required this.color,
    required this.padding,
    required this.child,
  });

  final Color color;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: color)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// "Page **X** of **Y**" label used by the compact pagination layouts.
class UuiPageOfTotal extends StatelessWidget {
  const UuiPageOfTotal({
    super.key,
    required this.page,
    required this.total,
    this.allMedium = false,
  });

  final int page;
  final int total;

  /// Render the whole label in medium weight (`PaginationCardMinimal`).
  final bool allMedium;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final base = theme.typography.sm.copyWith(color: theme.colors.fgSecondary);
    final strong = base.medium;
    return Text.rich(
      TextSpan(
        style: allMedium ? strong : base,
        children: [
          const TextSpan(text: 'Page '),
          TextSpan(text: '$page', style: strong),
          const TextSpan(text: ' of '),
          TextSpan(text: '$total', style: strong),
        ],
      ),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// The row of 36px page-number buttons with ellipses.
class UuiPageNumbers extends StatelessWidget {
  const UuiPageNumbers({
    super.key,
    required this.page,
    required this.total,
    required this.onPageChange,
    this.siblingCount = 1,
    this.rounded = false,
  });

  final int page;
  final int total;
  final ValueChanged<int>? onPageChange;
  final int siblingCount;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final entries = uuiPaginationItems(
      page: page,
      total: total,
      siblingCount: siblingCount,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        for (final e in entries)
          if (e.isEllipsis)
            SizedBox.square(
              dimension: 36,
              child: Center(
                child: Text(
                  '…',
                  style: theme.typography.sm.copyWith(color: c.textTertiary),
                ),
              ),
            )
          else
            _PageButton(
              value: e.page!,
              isCurrent: e.isCurrent,
              rounded: rounded,
              onPressed: onPageChange == null
                  ? null
                  : () => onPageChange!(e.page!),
            ),
      ],
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.value,
    required this.isCurrent,
    required this.rounded,
    required this.onPressed,
  });

  final int value;
  final bool isCurrent;
  final bool rounded;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final radius = BorderRadius.circular(rounded ? 18 : 8);
    return ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      semanticButton: true,
      semanticSelected: isCurrent,
      semanticLabel: 'Page $value',
      cursor: SystemMouseCursors.click,
      builder: (context, state) {
        final focus = uuiFocusVisible(state.focused);
        final active = isCurrent || state.hovered || focus;
        return UuiFocusOutline(
          visible: focus,
          borderRadius: radius,
          color: c.focusRing,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            constraints: const BoxConstraints(minWidth: 36),
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? c.bgPrimaryHover : null,
              borderRadius: radius,
            ),
            child: Text(
              '$value',
              maxLines: 1,
              style: theme.typography.sm.medium.copyWith(
                color: active ? c.textSecondary : c.textQuaternary,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Horizontal alignment of [UuiPaginationCardMinimal] and
/// [UuiPaginationButtonGroup].
enum UuiPaginationAlign { left, center, right }

const _defaultPageSizes = [10, 25, 50, 100];

/// Untitled UI `PaginationCardMinimal`: Previous / Next buttons with a
/// "Page X of Y" label and a page-size select.
class UuiPaginationCardMinimal extends StatelessWidget {
  const UuiPaginationCardMinimal({
    super.key,
    required this.page,
    required this.total,
    required this.onPageChange,
    this.pageSize = 10,
    this.pageSizes = _defaultPageSizes,
    this.onPageSizeChange,
    this.align = UuiPaginationAlign.left,
  });

  final int page;
  final int total;
  final ValueChanged<int>? onPageChange;
  final int pageSize;
  final List<int> pageSizes;
  final ValueChanged<int>? onPageSizeChange;
  final UuiPaginationAlign align;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _kCompactBreakpoint;
        final padding = wide
            ? const EdgeInsets.fromLTRB(24, 12, 24, 16)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
        if (!wide) {
          return _Bordered(
            color: c.borderSecondary,
            padding: padding,
            child: _MobilePagination(
              page: page,
              total: total,
              onPageChange: onPageChange,
            ),
          );
        }
        final prev = UuiButton(
          size: UuiButtonSize.sm,
          color: UuiButtonColor.secondary,
          isDisabled: page <= 1,
          onPressed: onPageChange == null
              ? null
              : () => onPageChange!(page - 1),
          child: const Text('Previous'),
        );
        final next = UuiButton(
          size: UuiButtonSize.sm,
          color: UuiButtonColor.secondary,
          isDisabled: page >= total,
          onPressed: onPageChange == null
              ? null
              : () => onPageChange!(page + 1),
          child: const Text('Next'),
        );
        final label = UuiPageOfTotal(page: page, total: total, allMedium: true);
        final select = SizedBox(
          width: 92,
          child: UuiSelect<int>(
            size: UuiSelectSize.sm,
            value: pageSize,
            onChanged: onPageSizeChange,
            items: [
              for (final s in pageSizes) UuiSelectItem(value: s, label: '$s'),
            ],
          ),
        );
        final List<Widget> children = switch (align) {
          UuiPaginationAlign.left => [
            prev,
            next,
            const Spacer(),
            label,
            select,
          ],
          UuiPaginationAlign.right => [
            label,
            select,
            const Spacer(),
            prev,
            next,
          ],
          UuiPaginationAlign.center => [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: prev,
              ),
            ),
            label,
            select,
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: next,
              ),
            ),
          ],
        };
        return _Bordered(
          color: c.borderSecondary,
          padding: padding,
          child: Row(spacing: 12, children: children),
        );
      },
    );
  }
}

class _MobilePagination extends StatelessWidget {
  const _MobilePagination({
    required this.page,
    required this.total,
    required this.onPageChange,
  });

  final int page;
  final int total;
  final ValueChanged<int>? onPageChange;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        UuiButton(
          size: UuiButtonSize.sm,
          color: UuiButtonColor.secondary,
          iconLeading: const UuiIcon(UuiIcons.arrowLeft),
          semanticLabel: 'Go to previous page',
          isDisabled: page <= 1,
          onPressed: onPageChange == null
              ? null
              : () => onPageChange!(page - 1),
        ),
        UuiPageOfTotal(page: page, total: total),
        UuiButton(
          size: UuiButtonSize.sm,
          color: UuiButtonColor.secondary,
          iconLeading: const UuiIcon(UuiIcons.arrowRight),
          semanticLabel: 'Go to next page',
          isDisabled: page >= total,
          onPressed: onPageChange == null
              ? null
              : () => onPageChange!(page + 1),
        ),
      ],
    );
  }
}

/// Untitled UI `PaginationButtonGroup`: Previous, page numbers and Next as
/// one joined [UuiButtonGroup]. Scrolls horizontally if it does not fit.
class UuiPaginationButtonGroup extends StatelessWidget {
  const UuiPaginationButtonGroup({
    super.key,
    required this.page,
    required this.total,
    required this.onPageChange,
    this.siblingCount = 1,
    this.align = UuiPaginationAlign.left,
  });

  final int page;
  final int total;
  final ValueChanged<int>? onPageChange;
  final int siblingCount;
  final UuiPaginationAlign align;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _kCompactBreakpoint;
        final entries = uuiPaginationItems(
          page: page,
          total: total,
          siblingCount: siblingCount,
        );
        void go(int p) => onPageChange?.call(p);
        final group = UuiButtonGroup(
          size: UuiButtonGroupSize.sm,
          selectedKeys: {page},
          onSelectionChange: (_) {},
          items: [
            UuiButtonGroupItem(
              id: 'prev',
              label: wide ? const Text('Previous') : null,
              iconLeading: const UuiIcon(UuiIcons.arrowLeft),
              semanticLabel: 'Previous page',
              isDisabled: page <= 1 || onPageChange == null,
              onPressed: () => go(page - 1),
            ),
            for (final (i, e) in entries.indexed)
              if (e.isEllipsis)
                UuiButtonGroupItem(
                  id: 'ellipsis$i',
                  label: const Text('…'),
                  isDisabled: true,
                )
              else
                UuiButtonGroupItem(
                  id: e.page!,
                  label: Text('${e.page}'),
                  semanticLabel: 'Page ${e.page}',
                  isDisabled: onPageChange == null,
                  onPressed: () => go(e.page!),
                ),
            UuiButtonGroupItem(
              id: 'next',
              label: wide ? const Text('Next') : null,
              iconTrailing: const UuiIcon(UuiIcons.arrowRight),
              semanticLabel: 'Next page',
              isDisabled: page >= total || onPageChange == null,
              onPressed: () => go(page + 1),
            ),
          ],
        );
        return _Bordered(
          color: c.borderSecondary,
          padding: wide
              ? const EdgeInsets.fromLTRB(24, 12, 24, 16)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Align(
            alignment: switch (align) {
              UuiPaginationAlign.left => AlignmentDirectional.centerStart,
              UuiPaginationAlign.center => AlignmentDirectional.center,
              UuiPaginationAlign.right => AlignmentDirectional.centerEnd,
            },
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: group,
            ),
          ),
        );
      },
    );
  }
}

/// Alignment of [UuiPaginationCardAdvanced].
enum UuiPaginationAdvancedAlign { spaceBetween, center }

/// Untitled UI `PaginationCardAdvanced`: a "Page [input] of Y" jump field,
/// a rows-per-page select, and first / previous / numbers / next / last
/// buttons.
class UuiPaginationCardAdvanced extends StatelessWidget {
  const UuiPaginationCardAdvanced({
    super.key,
    required this.page,
    required this.total,
    required this.onPageChange,
    this.pageSize = 10,
    this.pageSizes = _defaultPageSizes,
    this.onPageSizeChange,
    this.align = UuiPaginationAdvancedAlign.spaceBetween,
    this.siblingCount = 1,
  });

  final int page;
  final int total;
  final ValueChanged<int>? onPageChange;
  final int pageSize;
  final List<int> pageSizes;
  final ValueChanged<int>? onPageSizeChange;
  final UuiPaginationAdvancedAlign align;
  final int siblingCount;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _kAdvancedBreakpoint;
        final enabled = onPageChange != null;
        UuiButton iconButton(
          UuiIcons icon,
          String label,
          bool disabled,
          int target,
        ) => UuiButton(
          size: UuiButtonSize.sm,
          color: UuiButtonColor.secondary,
          iconLeading: UuiIcon(icon),
          semanticLabel: label,
          isDisabled: disabled || !enabled,
          onPressed: () => onPageChange!(target),
        );
        final nav = Row(
          mainAxisSize: wide ? MainAxisSize.min : MainAxisSize.max,
          spacing: 16,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                iconButton(
                  UuiIcons.chevronLeftDouble,
                  'First page',
                  page <= 1,
                  1,
                ),
                iconButton(
                  UuiIcons.chevronLeft,
                  'Previous page',
                  page <= 1,
                  page - 1,
                ),
              ],
            ),
            if (wide)
              UuiPageNumbers(
                page: page,
                total: total,
                siblingCount: siblingCount,
                onPageChange: onPageChange,
              )
            else
              Expanded(
                child: Center(
                  child: UuiPageOfTotal(page: page, total: total),
                ),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                iconButton(
                  UuiIcons.chevronRightDouble,
                  'Last page',
                  page >= total,
                  total,
                ),
                iconButton(
                  UuiIcons.chevronRight,
                  'Next page',
                  page >= total,
                  page + 1,
                ),
              ],
            ),
          ],
        );

        final Widget content;
        if (!wide) {
          content = nav;
        } else {
          final text = theme.typography.sm.medium;
          final jump = Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text('Page', style: text.copyWith(color: c.fgSecondary)),
              SizedBox(
                width: 56,
                child: _PageJumpField(
                  page: page,
                  total: total,
                  onPageChange: onPageChange,
                ),
              ),
              Text('of $total', style: text.copyWith(color: c.fgSecondary)),
            ],
          );
          final rows = Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(
                'Rows per page',
                style: text.copyWith(color: c.textSecondary),
              ),
              SizedBox(
                width: 84,
                child: UuiSelect<int>(
                  size: UuiSelectSize.sm,
                  value: pageSize,
                  onChanged: onPageSizeChange,
                  indicator: UuiSelectionIndicator.none,
                  items: [
                    for (final s in pageSizes)
                      UuiSelectItem(value: s, label: '$s'),
                  ],
                ),
              ),
            ],
          );
          content = switch (align) {
            UuiPaginationAdvancedAlign.spaceBetween => Row(
              spacing: 12,
              children: [
                jump,
                Container(
                  width: 1,
                  height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  color: c.borderPrimary,
                ),
                rows,
                const Spacer(),
                nav,
              ],
            ),
            UuiPaginationAdvancedAlign.center => Row(
              spacing: 12,
              children: [
                jump,
                Expanded(child: Center(child: nav)),
                rows,
              ],
            ),
          };
        }
        return _Bordered(
          color: c.borderSecondary,
          padding: wide
              ? const EdgeInsets.fromLTRB(24, 12, 24, 16)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: content,
        );
      },
    );
  }
}

class _PageJumpField extends StatefulWidget {
  const _PageJumpField({
    required this.page,
    required this.total,
    required this.onPageChange,
  });

  final int page;
  final int total;
  final ValueChanged<int>? onPageChange;

  @override
  State<_PageJumpField> createState() => _PageJumpFieldState();
}

class _PageJumpFieldState extends State<_PageJumpField> {
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.page}',
  );

  @override
  void didUpdateWidget(_PageJumpField old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page && _controller.text != '${widget.page}') {
      _controller.text = '${widget.page}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _commit(String value) {
    final parsed = int.tryParse(value.trim());
    if (parsed == null) {
      _controller.text = '${widget.page}';
      return;
    }
    final target = parsed.clamp(1, widget.total);
    _controller.text = '$target';
    if (target != widget.page) widget.onPageChange?.call(target);
  }

  @override
  Widget build(BuildContext context) {
    return UuiInput(
      controller: _controller,
      size: UuiInputSize.sm,
      semanticLabel: 'Page',
      isDisabled: widget.onPageChange == null,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.go,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onSubmitted: _commit,
    );
  }
}

/// Size of [UuiPaginationDot] and [UuiPaginationLine].
enum UuiPaginationIndicatorSize { md, lg }

/// Untitled UI `PaginationDot`: one dot per page, as used under carousels.
class UuiPaginationDot extends StatelessWidget {
  const UuiPaginationDot({
    super.key,
    required this.page,
    required this.total,
    required this.onPageChange,
    this.size = UuiPaginationIndicatorSize.md,
    this.isBrand = false,
    this.framed = false,
  });

  final int page;
  final int total;
  final ValueChanged<int>? onPageChange;
  final UuiPaginationIndicatorSize size;

  /// Light dots for use on brand-colored backgrounds.
  final bool isBrand;

  /// Wrap the dots in a frosted pill.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final lg = size == UuiPaginationIndicatorSize.lg;
    final double dot = lg ? 10 : 8;
    return _IndicatorFrame(
      framed: framed,
      padding: lg ? 12 : 8,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: lg ? 16 : 12,
        children: [
          for (var i = 1; i <= total; i++)
            _IndicatorHit(
              page: i,
              total: total,
              isCurrent: i == page,
              onPressed: onPageChange == null ? null : () => onPageChange!(i),
              hitPadding: EdgeInsets.symmetric(
                horizontal: lg ? 8 : 6,
                vertical: lg ? 12 : 8,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: dot,
                height: dot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isBrand
                      ? (i == page ? c.fgWhite : c.fgBrandSecondary)
                      : (i == page ? c.fgBrandPrimaryAlt : c.bgQuaternary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Untitled UI `PaginationLine`: one bar per page, sharing [width] equally.
class UuiPaginationLine extends StatelessWidget {
  const UuiPaginationLine({
    super.key,
    required this.page,
    required this.total,
    required this.onPageChange,
    this.size = UuiPaginationIndicatorSize.md,
    this.framed = false,
    this.width = 144,
  });

  final int page;
  final int total;
  final ValueChanged<int>? onPageChange;
  final UuiPaginationIndicatorSize size;
  final bool framed;

  /// Total width of the indicator, including the frame padding.
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final lg = size == UuiPaginationIndicatorSize.lg;
    return SizedBox(
      width: width,
      child: _IndicatorFrame(
        framed: framed,
        padding: lg ? 12 : 8,
        child: Row(
          spacing: lg ? 12 : 8,
          children: [
            for (var i = 1; i <= total; i++)
              Expanded(
                child: _IndicatorHit(
                  page: i,
                  total: total,
                  isCurrent: i == page,
                  onPressed: onPageChange == null
                      ? null
                      : () => onPageChange!(i),
                  hitPadding: EdgeInsets.symmetric(
                    horizontal: lg ? 8 : 6,
                    vertical: lg ? 12 : 8,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: lg ? 8 : 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: i == page ? c.fgBrandPrimaryAlt : c.bgQuaternary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _IndicatorFrame extends StatelessWidget {
  const _IndicatorFrame({
    required this.framed,
    required this.padding,
    required this.child,
  });

  final bool framed;
  final double padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!framed) return child;
    final c = UuiTheme.of(context).colors;
    final radius = BorderRadius.circular(999);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.alphaWhite.withValues(alpha: c.alphaWhite.a * 0.9),
            borderRadius: radius,
          ),
          child: Padding(padding: EdgeInsets.all(padding), child: child),
        ),
      ),
    );
  }
}

/// A page indicator with an enlarged, invisible hit area (`after:-inset-*`).
class _IndicatorHit extends StatelessWidget {
  const _IndicatorHit({
    required this.page,
    required this.total,
    required this.isCurrent,
    required this.onPressed,
    required this.hitPadding,
    required this.child,
  });

  final int page;
  final int total;
  final bool isCurrent;
  final VoidCallback? onPressed;
  final EdgeInsets hitPadding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return _HitPadding(
      padding: hitPadding,
      child: ShadInteractive(
        enabled: onPressed != null,
        onTap: onPressed,
        semanticButton: true,
        semanticSelected: isCurrent,
        semanticLabel: 'Page $page of $total',
        cursor: SystemMouseCursors.click,
        builder: (context, state) => UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: BorderRadius.circular(999),
          color: c.focusRing,
          child: child,
        ),
      ),
    );
  }
}

/// Expands the pointer hit area of [child] by [padding] (within the parent's
/// bounds) without affecting layout, like CSS `after:-inset-*`.
class _HitPadding extends SingleChildRenderObjectWidget {
  const _HitPadding({required this.padding, super.child});

  final EdgeInsets padding;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHitPadding(padding);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHitPadding renderObject,
  ) {
    renderObject.padding = padding;
  }
}

class _RenderHitPadding extends RenderProxyBox {
  _RenderHitPadding(this.padding);

  EdgeInsets padding;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final area = padding.inflateRect(Offset.zero & size);
    if (!area.contains(position)) return false;
    final clamped = Offset(
      position.dx.clamp(0, size.width - 0.01),
      position.dy.clamp(0, size.height - 0.01),
    );
    // Forward to the child at the nearest point inside its bounds.
    return child?.hitTest(result, position: clamped) ?? false;
  }
}
