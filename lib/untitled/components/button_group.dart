import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';

/// Button group sizes.
enum UuiButtonGroupSize { sm, md, lg }

/// Selection behavior of a [UuiButtonGroup].
enum UuiButtonGroupSelectionMode { none, single, multiple }

/// One segment of a [UuiButtonGroup].
@immutable
class UuiButtonGroupItem {
  const UuiButtonGroupItem({
    required this.id,
    this.label,
    this.iconLeading,
    this.iconTrailing,
    this.isDisabled = false,
    this.onPressed,
    this.semanticLabel,
  });

  final Object id;

  /// Segment label; omit for an icon-only segment.
  final Widget? label;
  final Widget? iconLeading;
  final Widget? iconTrailing;
  final bool isDisabled;

  /// Called when the segment is pressed, in addition to selection changes.
  final VoidCallback? onPressed;
  final String? semanticLabel;
}

/// Untitled UI `ButtonGroup`: joined toggle buttons sharing one border,
/// with single (default), multiple, or no selection.
class UuiButtonGroup extends StatelessWidget {
  const UuiButtonGroup({
    super.key,
    required this.items,
    this.size = UuiButtonGroupSize.md,
    this.selectionMode = UuiButtonGroupSelectionMode.single,
    this.selectedKeys = const {},
    this.onSelectionChange,
  });

  final List<UuiButtonGroupItem> items;
  final UuiButtonGroupSize size;
  final UuiButtonGroupSelectionMode selectionMode;
  final Set<Object> selectedKeys;
  final ValueChanged<Set<Object>>? onSelectionChange;

  void _press(UuiButtonGroupItem item) {
    item.onPressed?.call();
    final selected = selectedKeys.contains(item.id);
    switch (selectionMode) {
      case UuiButtonGroupSelectionMode.none:
        return;
      case UuiButtonGroupSelectionMode.single:
        onSelectionChange?.call(selected ? <Object>{} : {item.id});
      case UuiButtonGroupSelectionMode.multiple:
        onSelectionChange?.call(
          selected
              ? ({...selectedKeys}..remove(item.id))
              : {...selectedKeys, item.id},
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final radius = BorderRadius.circular(8);
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) {
        children.add(
          SizedBox(width: 1, child: ColoredBox(color: c.borderPrimary)),
        );
      }
      children.add(
        _Segment(
          item: items[i],
          size: size,
          first: i == 0,
          last: i == items.length - 1,
          selected: selectedKeys.contains(items[i].id),
          toggle: selectionMode != UuiButtonGroupSelectionMode.none,
          onPressed: () => _press(items[i]),
        ),
      );
    }
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: UuiShadows.xs,
        ),
        child: CustomPaint(
          foregroundPainter: UuiSurfacePainter(
            borderRadius: radius,
            skeuomorphic: true,
            ringColor: c.borderPrimary,
          ),
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.item,
    required this.size,
    required this.first,
    required this.last,
    required this.selected,
    required this.toggle,
    required this.onPressed,
  });

  final UuiButtonGroupItem item;
  final UuiButtonGroupSize size;
  final bool first;
  final bool last;
  final bool selected;
  final bool toggle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final iconOnly =
        item.label == null &&
        (item.iconLeading != null || item.iconTrailing != null);
    final (
      double px,
      double py,
      double gap,
      double pl,
      double pxIcon,
    ) = switch (size) {
      UuiButtonGroupSize.sm => (14, 8, 6, 12, 10),
      UuiButtonGroupSize.md => (16, 10, 6, 14, 12),
      UuiButtonGroupSize.lg => (18, 10, 8, 16, 14),
    };
    final left = iconOnly
        ? pxIcon
        : item.iconLeading != null
        ? pl
        : px;
    final right = iconOnly ? pxIcon : px;
    final radius = BorderRadius.horizontal(
      left: first ? const Radius.circular(8) : Radius.zero,
      right: last ? const Radius.circular(8) : Radius.zero,
    );
    final text =
        (size == UuiButtonGroupSize.lg
                ? theme.typography.md
                : theme.typography.sm)
            .semibold;

    return ShadInteractive(
      enabled: !item.isDisabled,
      onTap: onPressed,
      semanticButton: true,
      semanticSelected: toggle ? selected : null,
      semanticLabel: item.semanticLabel,
      cursor: item.isDisabled ? SystemMouseCursors.forbidden : null,
      builder: (context, state) {
        final active = state.hovered || selected;
        Widget content = Row(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            ?item.iconLeading,
            if (item.label != null)
              Flexible(
                child: DefaultTextStyle.merge(
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  child: item.label!,
                ),
              ),
            ?item.iconTrailing,
          ],
        );
        content = IconTheme.merge(
          data: IconThemeData(
            size: 20,
            color: active ? c.fgQuaternaryHover : c.fgQuaternary,
          ),
          child: DefaultTextStyle.merge(
            style: text.withColor(
              active ? c.textSecondaryHover : c.textSecondary,
            ),
            child: content,
          ),
        );
        if (item.isDisabled) content = Opacity(opacity: 0.5, child: content);
        return UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: radius,
          color: c.borderBrand,
          child: AnimatedContainer(
            duration: theme.animationDuration,
            alignment: Alignment.center,
            padding: EdgeInsets.fromLTRB(left, py, right, py),
            decoration: BoxDecoration(
              color: active ? c.bgPrimaryHover : c.bgPrimary,
              borderRadius: radius,
            ),
            child: content,
          ),
        );
      },
    );
  }
}
