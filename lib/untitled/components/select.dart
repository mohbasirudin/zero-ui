import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../../shadcn/utils/shad_portal.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import '../utils/uui_text_field.dart';
import 'avatars.dart';
import 'buttons.dart';
import 'checkbox.dart';
import 'featured_icon.dart';
import 'inputs.dart';

/// Select sizes: `sm` (36px), `md` (40px), `lg` (44px).
enum UuiSelectSize { sm, md, lg }

/// How a selected option is marked in the list.
enum UuiSelectionIndicator { checkmark, checkbox, none }

/// An option of a [UuiSelect] or [UuiMultiSelect].
@immutable
class UuiSelectItem<T> {
  const UuiSelectItem({
    required this.value,
    required this.label,
    this.supportingText,
    this.icon,
    this.avatar,
    this.isDisabled = false,
  });

  final T value;
  final String label;

  /// Secondary text after the label, such as a username.
  final String? supportingText;
  final Widget? icon;
  final ImageProvider? avatar;
  final bool isDisabled;
}

double _popoverMaxHeight(UuiSelectSize size) => switch (size) {
  UuiSelectSize.sm => 224,
  UuiSelectSize.md => 256,
  UuiSelectSize.lg => 320,
};

/// One row of a select list (`SelectItem`).
class UuiSelectOption extends StatelessWidget {
  const UuiSelectOption({
    super.key,
    required this.label,
    this.supportingText,
    this.icon,
    this.avatar,
    this.size = UuiSelectSize.md,
    this.isSelected = false,
    this.isHighlighted = false,
    this.isDisabled = false,
    this.indicator = UuiSelectionIndicator.checkmark,
    this.indicatorLeft = false,
    this.onTap,
    this.onHover,
  });

  final String label;
  final String? supportingText;
  final Widget? icon;
  final ImageProvider? avatar;
  final UuiSelectSize size;
  final bool isSelected;

  /// Keyboard highlight (`isFocused`).
  final bool isHighlighted;
  final bool isDisabled;
  final UuiSelectionIndicator indicator;
  final bool indicatorLeft;
  final VoidCallback? onTap;
  final VoidCallback? onHover;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final sm = size == UuiSelectSize.sm;
    final lg = size == UuiSelectSize.lg;
    final text = sm ? theme.typography.sm : theme.typography.md;
    final iconSize = sm ? 16.0 : 20.0;

    Widget checkbox() => UuiCheckboxBase.sized(
      lg ? UuiCheckboxSize.md : UuiCheckboxSize.sm,
      isSelected: isSelected,
      isDisabled: isDisabled,
    );

    return MouseRegion(
      onEnter: (_) => onHover?.call(),
      cursor: isDisabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isDisabled ? null : onTap,
        child: Semantics(
          selected: isSelected,
          button: true,
          enabled: !isDisabled,
          label: label,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: sm ? 4 : 6, vertical: 1),
            child: Opacity(
              opacity: isDisabled ? 0.5 : 1,
              child: Container(
                padding: lg
                    ? const EdgeInsets.fromLTRB(8, 10, 10, 10)
                    : const EdgeInsets.fromLTRB(8, 8, 10, 8),
                decoration: BoxDecoration(
                  color:
                      isHighlighted ||
                          (isSelected &&
                              indicator != UuiSelectionIndicator.checkbox)
                      ? c.bgPrimaryHover
                      : null,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: IconTheme.merge(
                  data: IconThemeData(size: iconSize, color: c.fgQuaternary),
                  child: Row(
                    spacing: 8,
                    children: [
                      if (indicatorLeft &&
                          indicator == UuiSelectionIndicator.checkbox)
                        checkbox(),
                      if (avatar != null)
                        SizedBox.square(
                          dimension: sm ? 20 : 24,
                          child: FittedBox(
                            child: UuiAvatar(
                              image: avatar,
                              size: UuiAvatarSize.xs,
                            ),
                          ),
                        )
                      else
                        ?icon,
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: label,
                                style: text.medium.withColor(c.textPrimary),
                              ),
                              if (supportingText != null)
                                TextSpan(
                                  text: '${sm ? '  ' : '  '}$supportingText',
                                  style: text.withColor(c.textTertiary),
                                ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected &&
                          indicator == UuiSelectionIndicator.checkmark)
                        UuiIcon(
                          UuiIcons.check,
                          size: iconSize,
                          strokeWidth: sm ? 2.25 : 2,
                          color: c.fgBrandPrimary,
                        ),
                      if (!indicatorLeft &&
                          indicator == UuiSelectionIndicator.checkbox)
                        checkbox(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The trigger box shared by selects (`SelectValue`).
class _SelectTrigger extends StatelessWidget {
  const _SelectTrigger({
    required this.size,
    required this.open,
    required this.focused,
    required this.isInvalid,
    required this.isDisabled,
    required this.child,
    this.icon,
  });

  final UuiSelectSize size;
  final bool open;
  final bool focused;
  final bool isInvalid;
  final bool isDisabled;
  final Widget? icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final sm = size == UuiSelectSize.sm;
    final lg = size == UuiSelectSize.lg;
    final active = open || focused;
    final ring = isInvalid
        ? (active ? c.borderError : c.borderErrorSubtle)
        : (active ? c.borderBrand : c.borderPrimary);
    final radius = BorderRadius.circular(8);
    final padding = switch (size) {
      UuiSelectSize.sm => const EdgeInsets.fromLTRB(12, 8, 10, 8),
      UuiSelectSize.md => const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      UuiSelectSize.lg => const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
    };
    Widget box = AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      padding: padding,
      decoration: BoxDecoration(
        color: c.bgPrimary,
        borderRadius: radius,
        boxShadow: UuiShadows.xs,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: ring, width: active ? 2 : 1),
      ),
      child: IconTheme.merge(
        data: IconThemeData(size: sm ? 16 : 20, color: c.fgQuaternary),
        child: Row(
          spacing: 8,
          children: [
            ?icon,
            Expanded(child: child),
            UuiIcon(
              UuiIcons.chevronDown,
              size: lg ? 20 : 16,
              strokeWidth: lg ? 2 : 2.25,
              color: c.fgQuaternary,
            ),
          ],
        ),
      ),
    );
    if (isDisabled) box = Opacity(opacity: 0.5, child: box);
    return box;
  }
}

/// The popover surface of selects and dropdowns.
class UuiPopoverSurface extends StatelessWidget {
  const UuiPopoverSurface({
    super.key,
    required this.child,
    this.width,
    this.maxHeight,
    this.padding = const EdgeInsets.symmetric(vertical: 4),
  });

  final Widget child;
  final double? width;
  final double? maxHeight;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final radius = BorderRadius.circular(8);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * -2),
          child: child,
        ),
      ),
      child: Container(
        width: width,
        constraints: BoxConstraints(maxHeight: maxHeight ?? double.infinity),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.bgPrimary,
          borderRadius: radius,
          boxShadow: UuiShadows.lg,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: c.borderSecondaryAlt),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Shared keyboard-navigable list state for selects.
mixin _SelectListState<W extends StatefulWidget> on State<W> {
  bool open = false;
  int highlighted = -1;
  final FocusNode triggerFocus = FocusNode(debugLabel: 'UuiSelect trigger');
  final ScrollController scroll = ScrollController();
  double triggerWidth = 240;

  List<UuiSelectItem<Object?>> get visibleItems;
  void choose(int index);

  @override
  void dispose() {
    triggerFocus.dispose();
    scroll.dispose();
    super.dispose();
  }

  void setOpen(bool next) {
    if (open == next) return;
    setState(() {
      open = next;
      if (next) highlighted = initialHighlight();
    });
    if (!next) triggerFocus.requestFocus();
  }

  int initialHighlight() => -1;

  void move(int delta) {
    final items = visibleItems;
    if (items.isEmpty) return;
    var i = highlighted;
    for (var n = 0; n < items.length; n++) {
      i = (i + delta) % items.length;
      if (i < 0) i += items.length;
      if (!items[i].isDisabled) break;
    }
    setState(() => highlighted = i);
  }

  KeyEventResult onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (!open) {
      if (k == LogicalKeyboardKey.arrowDown ||
          k == LogicalKeyboardKey.arrowUp) {
        setOpen(true);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (k == LogicalKeyboardKey.arrowDown) {
      move(1);
    } else if (k == LogicalKeyboardKey.arrowUp) {
      move(-1);
    } else if (k == LogicalKeyboardKey.home) {
      setState(() => highlighted = -1);
      move(1);
    } else if (k == LogicalKeyboardKey.end) {
      setState(() => highlighted = 0);
      move(-1);
    } else if (k == LogicalKeyboardKey.enter ||
        k == LogicalKeyboardKey.numpadEnter) {
      if (highlighted >= 0) choose(highlighted);
    } else if (k == LogicalKeyboardKey.escape) {
      setOpen(false);
    } else if (k == LogicalKeyboardKey.tab) {
      setOpen(false);
      return KeyEventResult.ignored;
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }
}

/// Untitled UI `Select`: a single-choice dropdown with optional label, hint,
/// leading icon, avatars, and supporting text.
///
/// ```dart
/// UuiSelect<String>(
///   label: 'Team member',
///   placeholder: 'Select team member',
///   items: const [
///     UuiSelectItem(value: 'olivia', label: 'Olivia Rhye', supportingText: '@olivia'),
///     UuiSelectItem(value: 'phoenix', label: 'Phoenix Baker', supportingText: '@phoenix'),
///   ],
///   value: selected,
///   onChanged: (v) => setState(() => selected = v),
/// )
/// ```
class UuiSelect<T> extends StatefulWidget {
  const UuiSelect({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    this.placeholder = 'Select',
    this.icon,
    this.size = UuiSelectSize.md,
    this.label,
    this.hint,
    this.tooltip,
    this.isInvalid = false,
    this.isDisabled = false,
    this.isRequired = false,
    this.indicator = UuiSelectionIndicator.checkmark,
    this.footer,
  });

  final List<UuiSelectItem<T>> items;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String placeholder;

  /// Leading icon of the trigger, replaced by the selected item's icon.
  final Widget? icon;
  final UuiSelectSize size;
  final String? label;
  final String? hint;
  final String? tooltip;
  final bool isInvalid;
  final bool isDisabled;
  final bool isRequired;
  final UuiSelectionIndicator indicator;

  /// Action row pinned to the bottom of the popover.
  final Widget? footer;

  @override
  State<UuiSelect<T>> createState() => _UuiSelectState<T>();
}

class _UuiSelectState<T> extends State<UuiSelect<T>>
    with _SelectListState<UuiSelect<T>> {
  @override
  List<UuiSelectItem<Object?>> get visibleItems => widget.items;

  @override
  int initialHighlight() =>
      widget.items.indexWhere((i) => i.value == widget.value);

  @override
  void choose(int index) {
    final item = widget.items[index];
    if (item.isDisabled) return;
    widget.onChanged?.call(item.value);
    setOpen(false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final sm = widget.size == UuiSelectSize.sm;
    final text = sm ? theme.typography.sm : theme.typography.md;
    final selectedIndex = widget.items.indexWhere(
      (i) => i.value == widget.value,
    );
    final selected = selectedIndex >= 0 ? widget.items[selectedIndex] : null;
    final enabled = !widget.isDisabled && widget.onChanged != null;

    Widget? leading;
    if (selected?.avatar != null) {
      leading = SizedBox.square(
        dimension: sm ? 20 : 24,
        child: FittedBox(
          child: UuiAvatar(image: selected!.avatar, size: UuiAvatarSize.xs),
        ),
      );
    } else {
      leading = selected?.icon ?? widget.icon;
    }

    final value = selected == null
        ? Text(
            widget.placeholder,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.withColor(c.textPlaceholder),
          )
        : Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: selected.label,
                  style: text.medium.withColor(c.textPrimary),
                ),
                if (selected.supportingText != null)
                  TextSpan(
                    text: '  ${selected.supportingText}',
                    style: text.withColor(c.textTertiary),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );

    final trigger = LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedWidth) triggerWidth = constraints.maxWidth;
        return ShadInteractive(
          enabled: enabled,
          focusNode: triggerFocus,
          onTap: () => setOpen(!open),
          semanticButton: true,
          semanticLabel: widget.label ?? widget.placeholder,
          cursor: widget.isDisabled ? SystemMouseCursors.forbidden : null,
          builder: (context, state) => _SelectTrigger(
            size: widget.size,
            open: open,
            focused: uuiFocusVisible(state.focused),
            isInvalid: widget.isInvalid,
            isDisabled: widget.isDisabled,
            icon: leading,
            child: value,
          ),
        );
      },
    );

    final portal = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: onKey,
      child: ShadPortal(
        open: open,
        side: ShadSide.bottom,
        align: ShadAlign.start,
        sideOffset: 4,
        matchTargetWidth: true,
        onDismiss: () => setOpen(false),
        overlayBuilder: (context) => UuiTheme(
          data: theme,
          child: UuiPopoverSurface(
            width: triggerWidth,
            maxHeight: _popoverMaxHeight(widget.size),
            padding: widget.footer == null
                ? const EdgeInsets.symmetric(vertical: 4)
                : EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: ListView.builder(
                    controller: scroll,
                    shrinkWrap: true,
                    padding: widget.footer == null
                        ? EdgeInsets.zero
                        : const EdgeInsets.symmetric(vertical: 4),
                    itemCount: widget.items.length,
                    itemBuilder: (context, i) {
                      final item = widget.items[i];
                      return UuiSelectOption(
                        label: item.label,
                        supportingText: item.supportingText,
                        icon: item.icon,
                        avatar: item.avatar,
                        size: widget.size,
                        isDisabled: item.isDisabled,
                        isSelected: i == selectedIndex,
                        isHighlighted: i == highlighted,
                        indicator: widget.indicator,
                        onHover: () => setState(() => highlighted = i),
                        onTap: () => choose(i),
                      );
                    },
                  ),
                ),
                if (widget.footer != null)
                  UuiSelectFooter(child: widget.footer!),
              ],
            ),
          ),
        ),
        child: trigger,
      ),
    );

    return uuiBoundedWidth(
      UuiFormField(
        label: widget.label,
        hint: widget.hint,
        tooltip: widget.tooltip,
        isRequired: widget.isRequired,
        isInvalid: widget.isInvalid,
        smallHint: sm,
        child: portal,
      ),
    );
  }
}

/// A bordered action row pinned to the bottom of a select popover.
class UuiSelectFooter extends StatelessWidget {
  const UuiSelectFooter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.borderSecondary)),
      ),
      child: child,
    );
  }
}

/// Untitled UI `MultiSelect`: a dropdown with checkboxes, search, and a
/// reset / select-all footer. The trigger shows "N selected".
class UuiMultiSelect<T> extends StatefulWidget {
  const UuiMultiSelect({
    super.key,
    required this.items,
    required this.values,
    this.onChanged,
    this.placeholder = 'Select',
    this.icon,
    this.size = UuiSelectSize.md,
    this.label,
    this.hint,
    this.tooltip,
    this.supportingText,
    this.selectedCountFormatter,
    this.showSearch = true,
    this.showFooter = true,
    this.isInvalid = false,
    this.isDisabled = false,
    this.isRequired = false,
    this.indicatorLeft = true,
  });

  final List<UuiSelectItem<T>> items;
  final Set<T> values;
  final ValueChanged<Set<T>>? onChanged;
  final String placeholder;
  final Widget? icon;
  final UuiSelectSize size;
  final String? label;
  final String? hint;
  final String? tooltip;

  /// Text after the "N selected" summary.
  final String? supportingText;
  final String Function(int count)? selectedCountFormatter;
  final bool showSearch;
  final bool showFooter;
  final bool isInvalid;
  final bool isDisabled;
  final bool isRequired;

  /// Places the checkbox before the label (default) or after it.
  final bool indicatorLeft;

  @override
  State<UuiMultiSelect<T>> createState() => _UuiMultiSelectState<T>();
}

class _UuiMultiSelectState<T> extends State<UuiMultiSelect<T>>
    with _SelectListState<UuiMultiSelect<T>> {
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() => highlighted = -1));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<UuiSelectItem<T>> get _filtered {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return widget.items;
    return [
      for (final i in widget.items)
        if (i.label.toLowerCase().contains(q) ||
            (i.supportingText?.toLowerCase().contains(q) ?? false))
          i,
    ];
  }

  @override
  List<UuiSelectItem<Object?>> get visibleItems => _filtered;

  @override
  void choose(int index) {
    final item = _filtered[index];
    if (item.isDisabled) return;
    final next = {...widget.values};
    if (!next.remove(item.value)) next.add(item.value);
    widget.onChanged?.call(next);
  }

  @override
  void setOpen(bool next) {
    if (!next) _search.clear();
    super.setOpen(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final size = widget.size;
    final sm = size == UuiSelectSize.sm;
    final lg = size == UuiSelectSize.lg;
    final text = sm ? t.sm : t.md;
    final count = widget.values.length;
    final enabled = !widget.isDisabled && widget.onChanged != null;
    final buttonSize = switch (size) {
      UuiSelectSize.sm => UuiButtonSize.xs,
      UuiSelectSize.md => UuiButtonSize.sm,
      UuiSelectSize.lg => UuiButtonSize.md,
    };

    final summary = count > 0
        ? Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text:
                      widget.selectedCountFormatter?.call(count) ??
                      '$count selected',
                  style: text.medium.withColor(c.textPrimary),
                ),
                if (widget.supportingText != null)
                  TextSpan(
                    text: '  ${widget.supportingText}',
                    style: text.withColor(c.textTertiary),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )
        : Text(
            widget.placeholder,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.withColor(c.textPlaceholder),
          );

    final trigger = LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedWidth) triggerWidth = constraints.maxWidth;
        return ShadInteractive(
          enabled: enabled,
          focusNode: triggerFocus,
          onTap: () => setOpen(!open),
          semanticButton: true,
          semanticLabel: widget.label ?? widget.placeholder,
          builder: (context, state) => _SelectTrigger(
            size: size,
            open: open,
            focused: uuiFocusVisible(state.focused),
            isInvalid: widget.isInvalid,
            isDisabled: widget.isDisabled,
            icon: widget.icon,
            child: summary,
          ),
        );
      },
    );

    Widget popover(BuildContext context) {
      final items = _filtered;
      final list = items.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  const UuiFeaturedIcon(
                    icon: UuiIcon(UuiIcons.searchLg),
                    color: UuiFeaturedIconColor.gray,
                    theme: UuiFeaturedIconTheme.modern,
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      Text(
                        'No results found',
                        textAlign: TextAlign.center,
                        style: t.sm.semibold.withColor(c.textPrimary),
                      ),
                      Text(
                        'Please try a different search term.',
                        textAlign: TextAlign.center,
                        style: t.sm.withColor(c.textTertiary),
                      ),
                    ],
                  ),
                  UuiButton(
                    size: UuiButtonSize.sm,
                    color: UuiButtonColor.linkColor,
                    onPressed: _search.clear,
                    child: const Text('Clear search'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              controller: scroll,
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];
                return UuiSelectOption(
                  label: item.label,
                  supportingText: item.supportingText,
                  icon: item.icon,
                  avatar: item.avatar,
                  size: size,
                  isDisabled: item.isDisabled,
                  isSelected: widget.values.contains(item.value),
                  isHighlighted: i == highlighted,
                  indicator: UuiSelectionIndicator.checkbox,
                  indicatorLeft: widget.indicatorLeft,
                  onHover: () => setState(() => highlighted = i),
                  onTap: () => choose(i),
                );
              },
            );

      return UuiTheme(
        data: theme,
        child: UuiPopoverSurface(
          width: triggerWidth,
          padding: EdgeInsets.zero,
          maxHeight:
              _popoverMaxHeight(size) +
              (widget.showSearch ? 56 : 0) +
              (widget.showFooter ? 64 : 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showSearch)
                Container(
                  padding: EdgeInsets.symmetric(vertical: sm ? 4 : 2),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: c.borderSecondary),
                    ),
                  ),
                  child: UuiTextFieldCore(
                    controller: _search,
                    autofocus: true,
                    placeholder: 'Search',
                    style: text.withColor(c.textPrimary),
                    placeholderStyle: text.withColor(c.textPlaceholder),
                    cursorColor: c.textPrimary,
                    selectionColor: c.bgBrandSolid.withValues(alpha: 0.2),
                    semanticLabel: 'Search',
                    builder: (context, focused, field) => Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: lg ? 14 : 12,
                        vertical: lg ? 10 : 8,
                      ),
                      child: Row(
                        spacing: 8,
                        children: [
                          UuiIcon(
                            UuiIcons.searchLg,
                            size: sm ? 16 : 20,
                            strokeWidth: sm ? 2.25 : 2,
                            color: c.fgQuaternary,
                          ),
                          Expanded(child: field),
                        ],
                      ),
                    ),
                  ),
                ),
              Flexible(child: list),
              if (widget.showFooter)
                UuiSelectFooter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      UuiButton(
                        size: buttonSize,
                        color: UuiButtonColor.secondary,
                        onPressed: () => widget.onChanged?.call(<T>{}),
                        child: const Text('Reset'),
                      ),
                      UuiButton(
                        size: buttonSize,
                        color: UuiButtonColor.secondary,
                        onPressed: () => widget.onChanged?.call({
                          for (final i in widget.items)
                            if (!i.isDisabled) i.value,
                        }),
                        child: const Text('Select all'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    }

    final portal = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: onKey,
      child: ShadPortal(
        open: open,
        side: ShadSide.bottom,
        align: ShadAlign.start,
        sideOffset: 4,
        matchTargetWidth: true,
        onDismiss: () => setOpen(false),
        overlayBuilder: popover,
        child: trigger,
      ),
    );

    return uuiBoundedWidth(
      UuiFormField(
        label: widget.label,
        hint: widget.hint,
        tooltip: widget.tooltip,
        isRequired: widget.isRequired,
        isInvalid: widget.isInvalid,
        smallHint: sm,
        child: portal,
      ),
    );
  }
}
