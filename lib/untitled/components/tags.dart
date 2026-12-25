import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import 'badges.dart';
import 'checkbox.dart';

/// Tag sizes.
enum UuiTagSize { sm, md, lg }

/// Tag group selection modes.
enum UuiTagSelectionMode { none, single, multiple }

/// Untitled UI `Tag`: a compact label with an optional avatar, dot, count,
/// selection checkbox, and close button.
class UuiTag extends StatelessWidget {
  const UuiTag({
    super.key,
    required this.label,
    this.size = UuiTagSize.sm,
    this.avatar,
    this.avatarContrastBorder = true,
    this.dot = false,
    this.dotColor,
    this.count,
    this.onClose,
    this.isDisabled = false,
    this.selectable = false,
    this.isSelected = false,
    this.onSelectedChange,
  });

  final String label;
  final UuiTagSize size;

  /// Leading 16px avatar image; shows a user icon when it fails to load.
  final ImageProvider? avatar;
  final bool avatarContrastBorder;

  /// Shows a leading status dot (green by default).
  final bool dot;
  final Color? dotColor;

  /// Trailing count chip.
  final int? count;

  /// Shows the close "X" button.
  final VoidCallback? onClose;
  final bool isDisabled;

  /// Shows the leading selection checkbox.
  final bool selectable;
  final bool isSelected;
  final ValueChanged<bool>? onSelectedChange;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final hasClose = onClose != null;
    final hasCount = count != null;

    final (
      double base,
      double vertical,
      double withCheckbox,
      double withAvatar,
      double withDot,
      double withCount,
      double gap,
      double countPad,
    ) = switch (size) {
      UuiTagSize.sm => (8, 3, 5, 4, 6, 4, 4, 4),
      UuiTagSize.md => (9, 2, 4, 5, 7, 3, 5, 5),
      UuiTagSize.lg => (10, 4, 5, 7, 9, 4, 6, 6),
    };
    var left = base;
    if (avatar != null) left = withAvatar;
    if (dot) left = withDot;
    if (selectable) left = withCheckbox;
    var right = base;
    if (hasClose) right = 4;
    if (hasCount) right = withCount;

    final textStyle = (size == UuiTagSize.sm ? t.xs : t.sm).medium.withColor(
      c.textSecondary,
    );

    return ShadInteractive(
      enabled: selectable && !isDisabled,
      onTap: () => onSelectedChange?.call(!isSelected),
      semanticSelected: selectable ? isSelected : null,
      semanticLabel: label,
      cursor: isDisabled
          ? SystemMouseCursors.forbidden
          : selectable
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      builder: (context, state) {
        final radius = BorderRadius.circular(6);
        final content = Row(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            if (selectable)
              UuiCheckboxBase(
                isSelected: isSelected,
                isDisabled: isDisabled,
                boxSize: switch (size) {
                  UuiTagSize.sm => 14,
                  UuiTagSize.md => 16,
                  UuiTagSize.lg => 18,
                },
                iconSize: switch (size) {
                  UuiTagSize.sm => 10,
                  UuiTagSize.md => 12,
                  UuiTagSize.lg => 14,
                },
              ),
            if (avatar != null)
              _TagAvatar(image: avatar!, contrastBorder: avatarContrastBorder)
            else if (dot)
              UuiDot(color: dotColor ?? c.fgSuccessSecondary, small: true),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle,
              ),
            ),
            if (hasCount)
              Container(
                padding: EdgeInsets.symmetric(horizontal: countPad),
                decoration: BoxDecoration(
                  color: c.bgTertiary,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  '$count',
                  style: (size == UuiTagSize.lg ? t.sm : t.xs).medium.withColor(
                    c.textSecondary,
                  ),
                ),
              ),
          ],
        );
        Widget tag = Container(
          padding: EdgeInsets.fromLTRB(left, vertical, right, vertical),
          decoration: BoxDecoration(color: c.bgPrimary, borderRadius: radius),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: c.borderPrimary),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              Flexible(child: content),
              if (hasClose)
                _TagClose(size: size, onPressed: isDisabled ? null : onClose),
            ],
          ),
        );
        tag = UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: radius,
          color: c.focusRing,
          child: tag,
        );
        return tag;
      },
    );
  }
}

class _TagAvatar extends StatelessWidget {
  const _TagAvatar({required this.image, required this.contrastBorder});

  final ImageProvider image;
  final bool contrastBorder;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(color: c.bgTertiary, shape: BoxShape.circle),
      foregroundDecoration: contrastBorder
          ? BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x29000000), width: 0.5),
            )
          : null,
      clipBehavior: Clip.antiAlias,
      child: Image(
        image: image,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => Center(
          child: UuiIcon(
            UuiIcons.user01,
            size: 12,
            strokeWidth: 2.25,
            color: c.fgQuaternary,
          ),
        ),
      ),
    );
  }
}

class _TagClose extends StatelessWidget {
  const _TagClose({required this.size, required this.onPressed});

  final UuiTagSize size;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final (double pad, double icon, double stroke) = switch (size) {
      UuiTagSize.sm => (2, 10, 3.6),
      UuiTagSize.md => (2, 12, 2.86),
      UuiTagSize.lg => (3, 14, 3),
    };
    return ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      semanticButton: true,
      semanticLabel: 'Remove this tag',
      builder: (context, state) {
        final r = BorderRadius.circular(3);
        return UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: r,
          color: c.focusRing,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            padding: EdgeInsets.all(pad),
            decoration: BoxDecoration(
              color: state.hovered ? c.bgPrimaryHover : const Color(0x00000000),
              borderRadius: r,
            ),
            child: UuiIcon(
              UuiIcons.xClose,
              size: icon,
              strokeWidth: stroke,
              color: state.hovered ? c.fgQuaternaryHover : c.fgQuaternary,
            ),
          ),
        );
      },
    );
  }
}

/// A tag item for [UuiTagGroup].
@immutable
class UuiTagItem {
  const UuiTagItem({
    required this.id,
    required this.label,
    this.count,
    this.avatar,
    this.dot = false,
    this.isDisabled = false,
  });

  final String id;
  final String label;
  final int? count;
  final ImageProvider? avatar;
  final bool dot;
  final bool isDisabled;
}

/// Untitled UI `TagGroup`: a wrapping list of [UuiTag]s with optional
/// single/multiple selection and removal.
class UuiTagGroup extends StatelessWidget {
  const UuiTagGroup({
    super.key,
    required this.label,
    required this.items,
    this.size = UuiTagSize.sm,
    this.selectionMode = UuiTagSelectionMode.none,
    this.selectedKeys = const {},
    this.onSelectionChange,
    this.onRemove,
    this.spacing = 8,
  });

  /// Accessibility label for the group.
  final String label;
  final List<UuiTagItem> items;
  final UuiTagSize size;
  final UuiTagSelectionMode selectionMode;
  final Set<String> selectedKeys;
  final ValueChanged<Set<String>>? onSelectionChange;

  /// Shows a close button on each tag.
  final ValueChanged<String>? onRemove;
  final double spacing;

  void _toggle(String id, bool selected) {
    final next = switch (selectionMode) {
      UuiTagSelectionMode.none => selectedKeys,
      // Single selection disallows an empty selection.
      UuiTagSelectionMode.single => selected ? {id} : selectedKeys,
      UuiTagSelectionMode.multiple =>
        selected ? {...selectedKeys, id} : ({...selectedKeys}..remove(id)),
    };
    onSelectionChange?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      child: Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [
          for (final item in items)
            UuiTag(
              key: ValueKey(item.id),
              label: item.label,
              size: size,
              count: item.count,
              avatar: item.avatar,
              dot: item.dot,
              isDisabled: item.isDisabled,
              selectable: selectionMode != UuiTagSelectionMode.none,
              isSelected: selectedKeys.contains(item.id),
              onSelectedChange: (v) => _toggle(item.id, v),
              onClose: onRemove == null ? null : () => onRemove!(item.id),
            ),
        ],
      ),
    );
  }
}
