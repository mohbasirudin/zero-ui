import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../theme/uui_color_utils.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import 'badges.dart';

/// Visual style of a [UuiTabList].
///
/// [underline] is meant for horizontal lists and [line] for vertical ones.
enum UuiTabsType {
  buttonBrand,
  buttonGray,
  buttonBorder,
  buttonMinimal,
  underline,
  line,
}

/// Tab sizes.
enum UuiTabsSize { sm, md }

/// One tab in a [UuiTabList].
@immutable
class UuiTabItem {
  const UuiTabItem({
    required this.id,
    required this.label,
    this.icon,
    this.badge,
    this.isDisabled = false,
  });

  final Object id;
  final String label;

  /// Leading icon, usually a `UuiIcon`. Sized and colored by the tab.
  final Widget? icon;

  /// Count or short text shown in a badge after the label (hidden below the
  /// `md` breakpoint, as in Untitled UI).
  final String? badge;
  final bool isDisabled;
}

/// Untitled UI `Tabs.List`: a row (or column) of selectable tabs.
///
/// Arrow keys move focus between tabs; Enter or Space selects the focused tab
/// (manual activation). Horizontal lists scroll when they overflow, unless
/// [fullWidth] is set.
class UuiTabList extends StatefulWidget {
  const UuiTabList({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onChanged,
    this.type = UuiTabsType.buttonBrand,
    this.size = UuiTabsSize.sm,
    this.orientation = Axis.horizontal,
    this.fullWidth = false,
    this.showUnderlineTrack = true,
  });

  final List<UuiTabItem> items;
  final Object? selectedId;
  final ValueChanged<Object>? onChanged;
  final UuiTabsType type;
  final UuiTabsSize size;
  final Axis orientation;

  /// Stretch tabs to fill the available width (horizontal only).
  final bool fullWidth;

  /// Draw the 1px track under horizontal [UuiTabsType.underline] tabs.
  /// Disable it when the list sits on an existing border.
  final bool showUnderlineTrack;

  @override
  State<UuiTabList> createState() => _UuiTabListState();
}

class _UuiTabListState extends State<UuiTabList> {
  final List<FocusNode> _nodes = [];

  void _syncNodes() {
    while (_nodes.length < widget.items.length) {
      _nodes.add(FocusNode(debugLabel: 'UuiTab ${_nodes.length}'));
    }
    while (_nodes.length > widget.items.length) {
      _nodes.removeLast().dispose();
    }
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  KeyEventResult _onKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final horizontal = widget.orientation == Axis.horizontal;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    int? delta;
    if (key ==
        (horizontal
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowDown)) {
      delta = horizontal && rtl ? -1 : 1;
    } else if (key ==
        (horizontal
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowUp)) {
      delta = horizontal && rtl ? 1 : -1;
    }
    final n = widget.items.length;
    int? target;
    if (delta != null) {
      for (var step = 1; step <= n; step++) {
        final i = (index + delta * step) % n;
        if (!widget.items[i].isDisabled) {
          target = i;
          break;
        }
      }
    } else if (key == LogicalKeyboardKey.home) {
      target = widget.items.indexWhere((e) => !e.isDisabled);
    } else if (key == LogicalKeyboardKey.end) {
      target = widget.items.lastIndexWhere((e) => !e.isDisabled);
    }
    if (target == null || target < 0) return KeyEventResult.ignored;
    _nodes[target].requestFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    _syncNodes();
    final c = UuiTheme.of(context).colors;
    final type = widget.type;
    final horizontal = widget.orientation == Axis.horizontal;
    final fullWidth = widget.fullWidth && horizontal;
    final double gap = switch (type) {
      UuiTabsType.buttonBrand ||
      UuiTabsType.buttonGray ||
      UuiTabsType.buttonBorder => 4,
      UuiTabsType.buttonMinimal => 2,
      UuiTabsType.underline => fullWidth ? 16 : 12,
      UuiTabsType.line => 8,
    };

    final tabs = <Widget>[
      for (var i = 0; i < widget.items.length; i++)
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (_, e) => _onKey(i, e),
          child: _Tab(
            item: widget.items[i],
            type: type,
            size: widget.size,
            horizontal: horizontal,
            selected: widget.items[i].id == widget.selectedId,
            focusNode: _nodes[i],
            onPressed: widget.onChanged == null
                ? null
                : () => widget.onChanged!(widget.items[i].id),
          ),
        ),
    ];

    Widget list = Flex(
      direction: widget.orientation,
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: horizontal
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.stretch,
      spacing: gap,
      children: fullWidth ? [for (final t in tabs) Expanded(child: t)] : tabs,
    );
    if (!horizontal) list = IntrinsicWidth(child: list);

    final isBox =
        type == UuiTabsType.buttonBorder || type == UuiTabsType.buttonMinimal;
    if (isBox) {
      final md = widget.size == UuiTabsSize.md;
      final radius = BorderRadius.circular(
        type == UuiTabsType.buttonMinimal ? 8 : (md ? 12 : 10),
      );
      final double pad = type == UuiTabsType.buttonMinimal ? 0 : (md ? 6 : 4);
      list = Container(
        padding: EdgeInsets.all(pad),
        decoration: BoxDecoration(
          color: c.bgSecondaryAlt,
          borderRadius: radius,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: c.borderSecondary),
        ),
        child: list,
      );
    }

    if (horizontal && !fullWidth) {
      list = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: isBox ? Clip.hardEdge : Clip.none,
        child: list,
      );
    }

    if (horizontal &&
        type == UuiTabsType.underline &&
        widget.showUnderlineTrack) {
      list = Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 1,
            child: ColoredBox(color: c.borderSecondary),
          ),
          list,
        ],
      );
    }

    return Semantics(container: true, explicitChildNodes: true, child: list);
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.type,
    required this.size,
    required this.horizontal,
    required this.selected,
    required this.focusNode,
    required this.onPressed,
  });

  final UuiTabItem item;
  final UuiTabsType type;
  final UuiTabsSize size;
  final bool horizontal;
  final bool selected;
  final FocusNode focusNode;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final md = size == UuiTabsSize.md;
    final brand =
        type == UuiTabsType.buttonBrand ||
        type == UuiTabsType.underline ||
        type == UuiTabsType.line;
    final pillBadge = brand;
    final showBadge =
        item.badge != null && MediaQuery.sizeOf(context).width >= 768;

    final EdgeInsets padding = switch (type) {
      UuiTabsType.underline => const EdgeInsets.fromLTRB(2, 0, 2, 10),
      UuiTabsType.line =>
        md
            ? const EdgeInsets.fromLTRB(12, 4, 14, 4)
            : const EdgeInsets.fromLTRB(10, 2, 12, 2),
      _ => EdgeInsets.symmetric(horizontal: 10, vertical: md ? 10 : 8),
    };
    final radius = switch (type) {
      UuiTabsType.underline || UuiTabsType.line => BorderRadius.zero,
      UuiTabsType.buttonMinimal => BorderRadius.circular(8),
      _ => BorderRadius.circular(6),
    };
    final textStyle = (md ? theme.typography.md : theme.typography.sm).semibold;

    return ShadInteractive(
      focusNode: focusNode,
      enabled: !item.isDisabled && onPressed != null,
      onTap: onPressed,
      semanticLabel: item.label,
      semanticSelected: selected,
      cursor: SystemMouseCursors.click,
      builder: (context, state) {
        final active = selected || state.hovered;
        final textColor = active
            ? (brand ? c.textBrandSecondary : c.textSecondary)
            : c.textQuaternary;
        final iconColor = active
            ? (brand ? c.fgBrandSecondaryHover : c.fgSecondaryHover)
            : c.fgQuaternary;

        Color? bg;
        List<BoxShadow>? shadow;
        Border? ring;
        switch (type) {
          case UuiTabsType.buttonBrand:
            if (active) bg = c.bgBrandPrimaryAlt;
          case UuiTabsType.buttonGray:
            if (active) bg = c.bgPrimaryHover;
          case UuiTabsType.buttonBorder:
            if (active) {
              bg = c.bgPrimaryAlt;
              shadow = UuiShadows.sm;
            }
          case UuiTabsType.buttonMinimal:
            if (active) {
              bg = c.bgPrimaryAlt;
              shadow = UuiShadows.xs;
              ring = Border.all(color: c.borderPrimary);
            }
          case UuiTabsType.underline || UuiTabsType.line:
            break;
        }
        final indicator = active
            ? c.fgBrandPrimaryAlt
            : const Color(0x00000000);
        final Border? edge = switch (type) {
          UuiTabsType.underline => Border(
            bottom: BorderSide(color: indicator, width: 2),
          ),
          UuiTabsType.line => Border(
            left: BorderSide(color: indicator, width: 2),
          ),
          _ => null,
        };

        final label = Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Flexible(
              child: Text(
                item.label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: textStyle.copyWith(color: textColor),
              ),
            ),
            if (showBadge)
              UuiBadge(
                size: UuiBadgeSize.sm,
                type: pillBadge ? UuiBadgeType.pillColor : UuiBadgeType.modern,
                color: pillBadge && active ? UuiColor.brand : UuiColor.gray,
                child: Text(item.badge!),
              ),
          ],
        );

        Widget content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: horizontal
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          spacing: md ? 6 : 4,
          children: [
            if (item.icon != null)
              IconTheme.merge(
                data: IconThemeData(size: md ? 20 : 16, color: iconColor),
                child: item.icon!,
              ),
            Flexible(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: type == UuiTabsType.line ? 0 : 2,
                ),
                child: label,
              ),
            ),
          ],
        );

        content = AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          curve: Curves.linear,
          padding: padding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: edge == null ? radius : null,
            boxShadow: shadow,
            border: edge,
          ),
          foregroundDecoration: ring == null
              ? null
              : BoxDecoration(borderRadius: radius, border: ring),
          child: content,
        );

        return UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: radius,
          color: c.focusRing,
          offset: -2,
          child: content,
        );
      },
    );
  }
}

/// Untitled UI `Tabs`: a [UuiTabList] above (or beside, when vertical) the
/// panel of the selected tab.
///
/// Uncontrolled by default ([initialId]); pass [selectedId] and [onChanged]
/// to control it.
class UuiTabs extends StatefulWidget {
  const UuiTabs({
    super.key,
    required this.items,
    required this.panelBuilder,
    this.initialId,
    this.selectedId,
    this.onChanged,
    this.type = UuiTabsType.buttonBrand,
    this.size = UuiTabsSize.sm,
    this.orientation = Axis.horizontal,
    this.fullWidth = false,
    this.spacing = 24,
  });

  final List<UuiTabItem> items;

  /// Builds the panel for the selected tab id.
  final Widget Function(BuildContext context, Object id) panelBuilder;
  final Object? initialId;
  final Object? selectedId;
  final ValueChanged<Object>? onChanged;
  final UuiTabsType type;
  final UuiTabsSize size;
  final Axis orientation;
  final bool fullWidth;

  /// Gap between the tab list and the panel.
  final double spacing;

  @override
  State<UuiTabs> createState() => _UuiTabsState();
}

class _UuiTabsState extends State<UuiTabs> {
  Object? _selected;

  Object? get _current =>
      widget.selectedId ??
      _selected ??
      widget.initialId ??
      widget.items.where((e) => !e.isDisabled).firstOrNull?.id;

  @override
  Widget build(BuildContext context) {
    final current = _current;
    final list = UuiTabList(
      items: widget.items,
      selectedId: current,
      type: widget.type,
      size: widget.size,
      orientation: widget.orientation,
      fullWidth: widget.fullWidth,
      onChanged: (id) {
        if (widget.selectedId == null) setState(() => _selected = id);
        widget.onChanged?.call(id);
      },
    );
    final panel = current == null
        ? const SizedBox.shrink()
        : widget.panelBuilder(context, current);
    if (widget.orientation == Axis.vertical) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: widget.spacing,
        children: [
          list,
          Expanded(child: panel),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: widget.spacing,
      children: [list, panel],
    );
  }
}
