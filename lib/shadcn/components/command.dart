import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import 'dialog.dart';
import 'input.dart';
import 'separator.dart';

/// Filter function signature for [ShadCommand], matching cmdk's filter API.
///
/// Returns a score `> 0.0` when [value] (or [keywords]) matches [search], or
/// `0.0` when the item should be hidden.
typedef ShadCommandFilter = double Function(
  String value,
  String search,
  List<String> keywords,
);

/// Default built-in case-insensitive substring and fuzzy subsequence filter for
/// [ShadCommand].
double shadDefaultCommandFilter(
  String value,
  String search,
  List<String> keywords,
) {
  final query = search.trim().toLowerCase();
  if (query.isEmpty) return 1.0;

  final candidates = <String>[
    value.toLowerCase(),
    for (final k in keywords) k.toLowerCase(),
    if (keywords.isNotEmpty)
      '${value.toLowerCase()} ${keywords.map((k) => k.toLowerCase()).join(' ')}',
  ];

  var bestScore = 0.0;
  for (final candidate in candidates) {
    if (candidate.isEmpty) continue;
    final score = _scoreCandidate(candidate, query);
    if (score > bestScore) {
      bestScore = score;
    }
  }
  return bestScore;
}

double _scoreCandidate(String candidate, String query) {
  if (candidate == query) return 1.0;
  if (candidate.startsWith(query)) return 0.92;

  final substringIndex = candidate.indexOf(query);
  if (substringIndex >= 0) {
    final isWordStart = substringIndex == 0 ||
        candidate[substringIndex - 1] == ' ' ||
        candidate[substringIndex - 1] == '-' ||
        candidate[substringIndex - 1] == '_';
    return isWordStart ? 0.85 : 0.75;
  }

  // Multi-word token matching.
  final tokens = query.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
  if (tokens.length > 1) {
    var tokenScoreSum = 0.0;
    var allMatched = true;
    for (final token in tokens) {
      final ts = _fuzzySubsequenceScore(candidate, token);
      if (ts <= 0.0) {
        allMatched = false;
        break;
      }
      tokenScoreSum += ts;
    }
    if (allMatched) {
      return (tokenScoreSum / tokens.length) * 0.7;
    }
  }

  return _fuzzySubsequenceScore(candidate, query);
}

double _fuzzySubsequenceScore(String candidate, String query) {
  if (query.isEmpty) return 1.0;
  var qi = 0;
  var consecutive = 0;
  var maxConsecutive = 0;
  var wordBoundaryHits = 0;
  var firstMatch = -1;
  var lastMatch = -1;

  for (var ci = 0; ci < candidate.length && qi < query.length; ci++) {
    if (candidate.codeUnitAt(ci) == query.codeUnitAt(qi)) {
      if (firstMatch == -1) firstMatch = ci;
      lastMatch = ci;
      consecutive++;
      if (consecutive > maxConsecutive) maxConsecutive = consecutive;
      if (ci == 0 ||
          candidate[ci - 1] == ' ' ||
          candidate[ci - 1] == '-' ||
          candidate[ci - 1] == '_') {
        wordBoundaryHits++;
      }
      qi++;
    } else {
      consecutive = 0;
    }
  }

  if (qi < query.length) return 0.0;

  final span = math.max(1, lastMatch - firstMatch + 1);
  final tightness = query.length / span;
  final contiguousBonus = maxConsecutive / query.length;
  final boundaryBonus = wordBoundaryHits / query.length;
  return (0.2 + 0.2 * tightness + 0.15 * contiguousBonus + 0.1 * boundaryBonus)
      .clamp(0.1, 0.65);
}

class _ShadCommandEntry {
  const _ShadCommandEntry({
    required this.value,
    required this.disabled,
    required this.onSelect,
  });

  final String value;
  final bool disabled;
  final ValueChanged<String>? onSelect;
}

class _ShadCommandController {
  List<_ShadCommandEntry> visibleEnabledEntries = const [];
  final Map<String, BuildContext> itemContexts = <String, BuildContext>{};

  void registerContext(String value, BuildContext context) {
    itemContexts[value] = context;
  }

  void unregisterContext(String value, BuildContext context) {
    if (identical(itemContexts[value], context)) {
      itemContexts.remove(value);
    }
  }

  void ensureVisible(String value) {
    final ctx = itemContexts[value];
    if (ctx == null || !ctx.mounted) return;
    Scrollable.ensureVisible(
      ctx,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      duration: Duration.zero,
    );
  }
}

class _ShadCommandScope extends InheritedWidget {
  const _ShadCommandScope({
    required this.search,
    required this.activeValue,
    required this.shouldFilter,
    required this.filter,
    required this.loop,
    required this.controller,
    required this.onSearchChanged,
    required this.onActiveValueChanged,
    required this.onMoveSelection,
    required this.onJumpToEdge,
    required this.onSelectActive,
    required super.child,
  });

  final String search;
  final String? activeValue;
  final bool shouldFilter;
  final ShadCommandFilter filter;
  final bool loop;
  final _ShadCommandController controller;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onActiveValueChanged;
  final void Function(int delta) onMoveSelection;
  final void Function({required bool first}) onJumpToEdge;
  final VoidCallback onSelectActive;

  static _ShadCommandScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadCommandScope>();
  }

  double scoreItem(ShadCommandItem item) {
    if (!shouldFilter || search.trim().isEmpty) return 1.0;
    return filter(item.resolvedValue, search, item.keywords);
  }

  bool matchesItem(ShadCommandItem item) {
    if (item.forceMount) return true;
    return scoreItem(item) > 0.0;
  }

  String? get effectiveActiveValue {
    final entries = controller.visibleEnabledEntries;
    if (entries.isEmpty) return null;
    if (activeValue != null &&
        entries.any((entry) => entry.value == activeValue)) {
      return activeValue;
    }
    return entries.first.value;
  }

  @override
  bool updateShouldNotify(_ShadCommandScope oldWidget) {
    return search != oldWidget.search ||
        activeValue != oldWidget.activeValue ||
        shouldFilter != oldWidget.shouldFilter ||
        filter != oldWidget.filter ||
        loop != oldWidget.loop;
  }
}

class _ShadCommandListScope extends InheritedWidget {
  const _ShadCommandListScope({
    required this.visibleItemCount,
    required this.visibleSeparatorKeys,
    required super.child,
  });

  final int visibleItemCount;
  final Set<int> visibleSeparatorKeys;

  static _ShadCommandListScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadCommandListScope>();
  }

  @override
  bool updateShouldNotify(_ShadCommandListScope oldWidget) {
    return visibleItemCount != oldWidget.visibleItemCount ||
        visibleSeparatorKeys.length != oldWidget.visibleSeparatorKeys.length ||
        !visibleSeparatorKeys.containsAll(oldWidget.visibleSeparatorKeys);
  }
}

class _ShadCommandDialogScope extends InheritedWidget {
  const _ShadCommandDialogScope({
    required this.inDialog,
    required super.child,
  });

  final bool inDialog;

  static bool isInDialog(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_ShadCommandDialogScope>()
            ?.inDialog ??
        false;
  }

  @override
  bool updateShouldNotify(_ShadCommandDialogScope oldWidget) =>
      inDialog != oldWidget.inDialog;
}

String _extractPlainText(Widget? widget) {
  if (widget == null) return '';
  if (widget is ShadCommandShortcut) return '';
  if (widget is Text) {
    return widget.data ?? widget.textSpan?.toPlainText() ?? '';
  }
  if (widget is RichText) {
    return widget.text.toPlainText();
  }
  if (widget is SingleChildRenderObjectWidget) {
    return _extractPlainText(widget.child);
  }
  if (widget is MultiChildRenderObjectWidget) {
    return widget.children
        .map(_extractPlainText)
        .where((s) => s.isNotEmpty)
        .join(' ');
  }
  if (widget is ProxyWidget) {
    return _extractPlainText(widget.child);
  }
  return '';
}

void _collectCommandItems(
  Widget? widget,
  List<ShadCommandItem> out,
) {
  if (widget == null) return;
  if (widget is ShadCommandItem) {
    out.add(widget);
    return;
  }
  if (widget is ShadCommandGroup) {
    for (final child in widget.children) {
      _collectCommandItems(child, out);
    }
    return;
  }
  if (widget is ShadCommandList) {
    for (final child in widget.children) {
      _collectCommandItems(child, out);
    }
    return;
  }
  if (widget is ShadCommandEmpty || widget is ShadCommandSeparator) {
    return;
  }
  if (widget is SingleChildRenderObjectWidget) {
    _collectCommandItems(widget.child, out);
  } else if (widget is MultiChildRenderObjectWidget) {
    for (final child in widget.children) {
      _collectCommandItems(child, out);
    }
  } else if (widget is ProxyWidget) {
    _collectCommandItems(widget.child, out);
  }
}

/// Fast, composable, accessible command menu for search and quick actions,
/// matching the shadcn/ui `Command` (`cmdk`) component.
///
/// Features built-in instant substring and fuzzy filtering, custom [filter]
/// support, [shouldFilter] toggle, keyboard ArrowUp/ArrowDown/Home/End/Enter
/// navigation, automatic group hiding when no items match, RTL support, and
/// dialog presentation via [ShadCommandDialog] or [showShadCommandDialog].
class ShadCommand extends StatefulWidget {
  const ShadCommand({
    super.key,
    this.child,
    this.children,
    this.search,
    this.defaultSearch = '',
    this.onSearchChange,
    this.value,
    this.defaultValue,
    this.onValueChange,
    this.shouldFilter = true,
    this.filter = shadDefaultCommandFilter,
    this.loop = false,
    this.width,
    this.maxWidth,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.border,
    this.shadows,
    this.textDirection,
    this.semanticLabel,
  }) : assert(
          child != null || children != null,
          'Either child or children must be provided.',
        );

  /// Single child subtree (alternative to [children]).
  final Widget? child;

  /// Composable children such as `[ShadCommandInput(), ShadCommandList(...)]`.
  final List<Widget>? children;

  /// Controlled search query.
  final String? search;

  /// Initial search query in uncontrolled mode.
  final String defaultSearch;

  /// Called whenever the search input value changes.
  final ValueChanged<String>? onSearchChange;

  /// Controlled active/highlighted item value.
  final String? value;

  /// Initial active/highlighted item value in uncontrolled mode.
  final String? defaultValue;

  /// Called whenever the active/highlighted item changes.
  final ValueChanged<String?>? onValueChange;

  /// Whether built-in filtering is applied to [ShadCommandItem]s. Defaults to
  /// `true`.
  final bool shouldFilter;

  /// Custom filter scoring callback returning `> 0` for matches and `0` to
  /// hide. Defaults to [shadDefaultCommandFilter].
  final ShadCommandFilter filter;

  /// Whether ArrowUp/ArrowDown navigation wraps around at the list edges.
  final bool loop;

  /// Optional fixed width of the command surface.
  final double? width;

  /// Optional maximum width of the command surface.
  final double? maxWidth;

  /// Background surface color override (defaults to `colors.popover`).
  final Color? backgroundColor;

  /// Border color override (defaults to `colors.border`).
  final Color? borderColor;

  /// Corner radius override (defaults to `theme.radii.borderRadiusLg`).
  final BorderRadiusGeometry? borderRadius;

  /// Explicit border override.
  final BoxBorder? border;

  /// Optional elevation shadows.
  final List<BoxShadow>? shadows;

  /// Optional text direction override for RTL/LTR rendering.
  final TextDirection? textDirection;

  /// Accessible label for the command menu container.
  final String? semanticLabel;

  @override
  State<ShadCommand> createState() => _ShadCommandState();
}

class _ShadCommandState extends State<ShadCommand> {
  final _ShadCommandController _controller = _ShadCommandController();
  late String _uncontrolledSearch;
  String? _uncontrolledValue;

  String get _effectiveSearch => widget.search ?? _uncontrolledSearch;
  String? get _effectiveValue => widget.value ?? _uncontrolledValue;

  @override
  void initState() {
    super.initState();
    _uncontrolledSearch = widget.defaultSearch;
    _uncontrolledValue = widget.defaultValue;
  }

  void _handleSearchChanged(String next) {
    if (_effectiveSearch == next) return;
    if (widget.search == null) {
      setState(() => _uncontrolledSearch = next);
    }
    widget.onSearchChange?.call(next);
  }

  void _handleActiveValueChanged(String? next) {
    if (_effectiveValue == next) return;
    if (widget.value == null) {
      setState(() => _uncontrolledValue = next);
    }
    widget.onValueChange?.call(next);
  }

  void _handleMoveSelection(int delta) {
    final entries = _controller.visibleEnabledEntries;
    if (entries.isEmpty) return;

    final currentVal = _effectiveValue;
    var currentIndex = entries.indexWhere((e) => e.value == currentVal);
    if (currentIndex < 0) {
      currentIndex = 0;
    }

    int nextIndex;
    if (widget.loop) {
      nextIndex = (currentIndex + delta) % entries.length;
      if (nextIndex < 0) nextIndex += entries.length;
    } else {
      nextIndex = (currentIndex + delta).clamp(0, entries.length - 1);
    }

    final nextValue = entries[nextIndex].value;
    _handleActiveValueChanged(nextValue);
    _controller.ensureVisible(nextValue);
  }

  void _handleJumpToEdge({required bool first}) {
    final entries = _controller.visibleEnabledEntries;
    if (entries.isEmpty) return;
    final nextValue = first ? entries.first.value : entries.last.value;
    _handleActiveValueChanged(nextValue);
    _controller.ensureVisible(nextValue);
  }

  void _handleSelectActive() {
    final entries = _controller.visibleEnabledEntries;
    if (entries.isEmpty) return;
    final currentVal = _effectiveValue;
    final target = entries.firstWhere(
      (e) => e.value == currentVal,
      orElse: () => entries.first,
    );
    if (target.disabled) return;
    _handleActiveValueChanged(target.value);
    target.onSelect?.call(target.value);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _handleMoveSelection(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _handleMoveSelection(-1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _handleJumpToEdge(first: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _handleJumpToEdge(first: false);
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter)) {
      _handleSelectActive();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final inDialog = _ShadCommandDialogScope.isInDialog(context);
    final effectiveRadius = widget.borderRadius ??
        (inDialog ? BorderRadius.zero : theme.radii.borderRadiusLg);

    // Synchronously compute fallback visible items if no ShadCommandList is
    // used; ShadCommandList will refine this list during its own build.
    final fallbackItems = <ShadCommandItem>[];
    if (widget.child != null) {
      _collectCommandItems(widget.child, fallbackItems);
    }
    if (widget.children != null) {
      for (final c in widget.children!) {
        _collectCommandItems(c, fallbackItems);
      }
    }
    final visibleEnabled = <_ShadCommandEntry>[];
    for (final item in fallbackItems) {
      final matches = item.forceMount ||
          !widget.shouldFilter ||
          _effectiveSearch.trim().isEmpty ||
          widget.filter(item.resolvedValue, _effectiveSearch, item.keywords) >
              0.0;
      if (matches && !item.disabled) {
        visibleEnabled.add(
          _ShadCommandEntry(
            value: item.resolvedValue,
            disabled: item.disabled,
            onSelect: item.onSelect,
          ),
        );
      }
    }
    _controller.visibleEnabledEntries = visibleEnabled;

    Widget content = widget.child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.children!,
        );

    final effectiveBorder = widget.border ??
        (inDialog
            ? null
            : Border.all(
                color: widget.borderColor ?? colors.border,
                width: 1.0,
              ));

    content = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? colors.popover,
        borderRadius: effectiveRadius,
        border: effectiveBorder,
        boxShadow: widget.shadows ?? (inDialog ? null : theme.shadows.sm),
      ),
      child: ClipRRect(
        borderRadius: effectiveRadius,
        child: DefaultTextStyle.merge(
          style: theme.typography.resolve(
            theme.typography.body,
            color: colors.popoverForeground,
          ),
          child: content,
        ),
      ),
    );

    if (widget.width != null || widget.maxWidth != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.width ?? 0.0,
          maxWidth: widget.width ?? widget.maxWidth ?? double.infinity,
        ),
        child: content,
      );
    }

    content = Focus(
      skipTraversal: true,
      onKeyEvent: _handleKeyEvent,
      child: _ShadCommandScope(
        search: _effectiveSearch,
        activeValue: _effectiveValue,
        shouldFilter: widget.shouldFilter,
        filter: widget.filter,
        loop: widget.loop,
        controller: _controller,
        onSearchChanged: _handleSearchChanged,
        onActiveValueChanged: _handleActiveValueChanged,
        onMoveSelection: _handleMoveSelection,
        onJumpToEdge: _handleJumpToEdge,
        onSelectActive: _handleSelectActive,
        child: content,
      ),
    );

    if (widget.textDirection != null) {
      content = Directionality(
        textDirection: widget.textDirection!,
        child: content,
      );
    }

    return Semantics(
      container: true,
      label: widget.semanticLabel ?? 'Command menu',
      child: content,
    );
  }
}

/// Presents a [ShadCommand] inside a modal [ShadDialog], matching shadcn/ui's
/// `CommandDialog`.
class ShadCommandDialog extends StatelessWidget {
  const ShadCommandDialog({
    super.key,
    this.open,
    this.defaultOpen = false,
    this.onOpenChange,
    this.trigger,
    this.child,
    this.children,
    this.title = 'Command Palette',
    this.description = 'Search for a command to run...',
    this.showCloseButton = true,
    this.maxWidth = 512.0,
    this.barrierDismissible = true,
    this.dismissOnEscape = true,
    this.barrierColor,
    this.backgroundColor,
    this.borderRadius,
  }) : assert(
          child != null || children != null,
          'Either child or children must be provided.',
        );

  /// Controlled open state.
  final bool? open;

  /// Initial open state when uncontrolled.
  final bool defaultOpen;

  /// Callback invoked when the dialog opens or closes.
  final ValueChanged<bool>? onOpenChange;

  /// Optional trigger widget that opens the command dialog when activated.
  final Widget? trigger;

  /// Command widget (typically [ShadCommand]).
  final Widget? child;

  /// Convenience children automatically wrapped in a [ShadCommand].
  final List<Widget>? children;

  /// Accessible title for screen readers.
  final String title;

  /// Accessible description for screen readers.
  final String description;

  /// Whether to render the top-end close (`X`) button. Defaults to `true`.
  final bool showCloseButton;

  /// Maximum dialog width (defaults to `512.0`).
  final double maxWidth;

  /// Whether tapping the backdrop dismisses the dialog.
  final bool barrierDismissible;

  /// Whether pressing Escape dismisses the dialog.
  final bool dismissOnEscape;

  /// Optional backdrop scrim color override.
  final Color? barrierColor;

  /// Optional dialog background color override.
  final Color? backgroundColor;

  /// Optional dialog border radius override.
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final body = child ?? ShadCommand(children: children!);

    return ShadDialog(
      open: open,
      defaultOpen: defaultOpen,
      onOpenChange: onOpenChange,
      trigger: trigger,
      barrierDismissible: barrierDismissible,
      dismissOnEscape: dismissOnEscape,
      barrierColor: barrierColor,
      content: ShadDialogContent(
        padding: EdgeInsets.zero,
        maxWidth: maxWidth,
        showCloseButton: showCloseButton,
        backgroundColor: backgroundColor,
        borderRadius: borderRadius,
        semanticLabel: '$title. $description',
        child: _ShadCommandDialogScope(
          inDialog: true,
          child: body,
        ),
      ),
    );
  }
}

/// Imperatively presents a [ShadCommand] inside a modal dialog using
/// [showShadDialog].
Future<T?> showShadCommandDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String title = 'Command Palette',
  String description = 'Search for a command to run...',
  bool showCloseButton = true,
  double maxWidth = 512.0,
  bool barrierDismissible = true,
  bool dismissOnEscape = true,
  Color? barrierColor,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  return showShadDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    dismissOnEscape: dismissOnEscape,
    barrierColor: barrierColor,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    builder: (dialogContext) {
      return ShadDialogContent(
        padding: EdgeInsets.zero,
        maxWidth: maxWidth,
        showCloseButton: showCloseButton,
        semanticLabel: '$title. $description',
        child: _ShadCommandDialogScope(
          inDialog: true,
          child: builder(dialogContext),
        ),
      );
    },
  );
}

/// Search input bar for [ShadCommand], matching shadcn/ui `CommandInput`.
class ShadCommandInput extends StatefulWidget {
  const ShadCommandInput({
    super.key,
    this.placeholder = 'Type a command or search...',
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.onChanged,
    this.leading,
    this.trailing,
    this.height = 44.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 12.0),
    this.textDirection,
    this.semanticLabel,
  });

  final String? placeholder;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final Widget? leading;
  final Widget? trailing;
  final double height;
  final EdgeInsetsGeometry padding;
  final TextDirection? textDirection;
  final String? semanticLabel;

  @override
  State<ShadCommandInput> createState() => _ShadCommandInputState();
}

class _ShadCommandInputState extends State<ShadCommandInput> {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = _ShadCommandScope.maybeOf(context);
    if (scope != null && _effectiveController.text != scope.search) {
      _effectiveController.value = TextEditingValue(
        text: scope.search,
        selection: TextSelection.collapsed(offset: scope.search.length),
      );
    }
  }

  @override
  void didUpdateWidget(ShadCommandInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null && widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      } else if (oldWidget.controller != null && widget.controller == null) {
        _internalController = TextEditingController();
      }
    }
    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final scope = _ShadCommandScope.maybeOf(context);

    final leadingIcon = widget.leading ??
        ShadIcon(
          ShadIconData.search,
          size: 16.0,
          color: colors.mutedForeground.withValues(alpha: 0.7),
        );

    Widget input = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.border, width: 1.0),
        ),
      ),
      child: ShadInput(
        controller: _effectiveController,
        focusNode: _effectiveFocusNode,
        autofocus: widget.autofocus,
        enabled: widget.enabled,
        borderless: true,
        height: widget.height,
        padding: widget.padding,
        placeholder: widget.placeholder,
        leading: leadingIcon,
        trailing: widget.trailing,
        textDirection: widget.textDirection,
        semanticLabel: widget.semanticLabel ?? widget.placeholder ?? 'Search',
        onChanged: (value) {
          scope?.onSearchChanged(value);
          widget.onChanged?.call(value);
        },
        onSubmitted: (_) {
          scope?.onSelectActive();
        },
      ),
    );

    if (widget.textDirection != null) {
      input = Directionality(
        textDirection: widget.textDirection!,
        child: input,
      );
    }

    return input;
  }
}

/// Scrollable list container for [ShadCommand] items, groups, separators, and
/// empty state, matching shadcn/ui `CommandList`.
class ShadCommandList extends StatelessWidget {
  const ShadCommandList({
    super.key,
    required this.children,
    this.maxHeight = 300.0,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.semanticLabel,
  });

  final List<Widget> children;
  final double maxHeight;
  final EdgeInsetsGeometry padding;
  final ScrollController? controller;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scope = _ShadCommandScope.maybeOf(context);

    // Compute visible item count and which separators have visible items on
    // both sides synchronously so CommandEmpty & CommandSeparator never lag.
    final visiblePerChild = List<int>.filled(children.length, 0);
    final visibleEnabled = <_ShadCommandEntry>[];
    var totalVisible = 0;

    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      if (child is ShadCommandEmpty || child is ShadCommandSeparator) continue;
      final items = <ShadCommandItem>[];
      _collectCommandItems(child, items);
      var count = 0;
      for (final item in items) {
        final matches = scope == null || scope.matchesItem(item);
        if (matches) {
          count++;
          totalVisible++;
          if (!item.disabled) {
            visibleEnabled.add(
              _ShadCommandEntry(
                value: item.resolvedValue,
                disabled: item.disabled,
                onSelect: item.onSelect,
              ),
            );
          }
        }
      }
      visiblePerChild[i] = count;
    }

    if (scope != null) {
      scope.controller.visibleEnabledEntries = visibleEnabled;
    }

    final visibleSeparators = <int>{};
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      if (child is! ShadCommandSeparator) continue;
      if (child.alwaysRender) {
        visibleSeparators.add(i);
        continue;
      }
      var hasBefore = false;
      for (var b = i - 1; b >= 0; b--) {
        if (visiblePerChild[b] > 0) {
          hasBefore = true;
          break;
        }
      }
      var hasAfter = false;
      for (var a = i + 1; a < children.length; a++) {
        if (visiblePerChild[a] > 0) {
          hasAfter = true;
          break;
        }
      }
      if (hasBefore && hasAfter) {
        visibleSeparators.add(i);
      }
    }

    final renderedChildren = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      if (child is ShadCommandSeparator && !visibleSeparators.contains(i)) {
        continue;
      }
      renderedChildren.add(child);
    }

    return Semantics(
      container: true,
      label: semanticLabel ?? 'Command suggestions',
      child: _ShadCommandListScope(
        visibleItemCount: totalVisible,
        visibleSeparatorKeys: visibleSeparators,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            controller: controller,
            padding: padding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: renderedChildren,
            ),
          ),
        ),
      ),
    );
  }
}

/// Displayed automatically when no [ShadCommandItem] matches the active search
/// query, matching shadcn/ui `CommandEmpty`.
class ShadCommandEmpty extends StatelessWidget {
  const ShadCommandEmpty({
    super.key,
    this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
  });

  final Widget? child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final listScope = _ShadCommandListScope.maybeOf(context);
    final commandScope = _ShadCommandScope.maybeOf(context);
    final visibleCount = listScope?.visibleItemCount ??
        commandScope?.controller.visibleEnabledEntries.length ??
        0;

    if (visibleCount > 0) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    return Padding(
      padding: padding,
      child: Center(
        child: DefaultTextStyle.merge(
          style: theme.typography.resolve(
            theme.typography.body,
            color: theme.colors.mutedForeground,
          ),
          textAlign: TextAlign.center,
          child: child ?? const Text('No results found.'),
        ),
      ),
    );
  }
}

/// Groups related [ShadCommandItem] widgets under an optional [heading],
/// automatically hiding itself when no child items match the search query.
class ShadCommandGroup extends StatelessWidget {
  const ShadCommandGroup({
    super.key,
    this.heading,
    this.headingWidget,
    required this.children,
    this.forceMount = false,
    this.padding = const EdgeInsets.all(4.0),
  });

  /// Plain text heading displayed above the group's items.
  final String? heading;

  /// Optional custom heading widget (takes precedence over [heading]).
  final Widget? headingWidget;

  /// Items belonging to this group.
  final List<Widget> children;

  /// Keeps the group mounted even when no child items match the search query.
  final bool forceMount;

  /// Inner padding around the group. Defaults to `EdgeInsets.all(4.0)`.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scope = _ShadCommandScope.maybeOf(context);

    if (!forceMount && scope != null && scope.shouldFilter) {
      final items = <ShadCommandItem>[];
      for (final child in children) {
        _collectCommandItems(child, items);
      }
      if (items.isNotEmpty) {
        final hasMatch = items.any(scope.matchesItem);
        if (!hasMatch) {
          return const SizedBox.shrink();
        }
      }
    }

    final theme = ShadTheme.of(context);
    final effectiveHeading =
        headingWidget ?? (heading != null ? Text(heading!) : null);

    return Semantics(
      container: true,
      label: heading,
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (effectiveHeading != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 6.0,
                ),
                child: DefaultTextStyle.merge(
                  style: theme.typography.resolve(
                    const TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w500,
                      height: 1.33,
                    ),
                    color: theme.colors.mutedForeground,
                  ),
                  child: effectiveHeading,
                ),
              ),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Interactive selectable item inside a [ShadCommand] menu, matching shadcn/ui
/// `CommandItem`.
class ShadCommandItem extends StatefulWidget {
  const ShadCommandItem({
    super.key,
    this.value,
    this.keywords = const <String>[],
    this.disabled = false,
    this.forceMount = false,
    this.onSelect,
    this.leading,
    this.shortcut,
    this.trailing,
    this.child,
    this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
    this.borderRadius,
  }) : assert(
          child != null || children != null,
          'Either child or children must be provided.',
        );

  /// Explicit searchable value passed to [onSelect]. When omitted, plain text
  /// is automatically extracted from [child] or [children].
  final String? value;

  /// Extra keywords matched during search filtering.
  final List<String> keywords;

  /// Disables selection, hover highlight, and keyboard navigation when `true`.
  final bool disabled;

  /// Keeps the item visible regardless of the active search filter.
  final bool forceMount;

  /// Callback invoked when the item is tapped or activated with Enter.
  final ValueChanged<String>? onSelect;

  /// Optional leading icon or widget displayed at inline-start.
  final Widget? leading;

  /// Optional keyboard shortcut widget (typically [ShadCommandShortcut])
  /// displayed at inline-end.
  final Widget? shortcut;

  /// Optional trailing widget displayed at inline-end before [shortcut].
  final Widget? trailing;

  /// Primary label content of the item.
  final Widget? child;

  /// Alternative inline children list (for direct shadcn-style composition).
  final List<Widget>? children;

  /// Inner padding of the item row.
  final EdgeInsetsGeometry padding;

  /// Corner radius override (defaults to `theme.radii.borderRadiusSm`).
  final BorderRadiusGeometry? borderRadius;

  /// Resolved searchable value string.
  String get resolvedValue {
    if (value != null && value!.isNotEmpty) return value!;
    final extracted = child != null
        ? _extractPlainText(child)
        : (children ?? const <Widget>[])
            .map(_extractPlainText)
            .where((s) => s.isNotEmpty)
            .join(' ');
    return extracted;
  }

  @override
  State<ShadCommandItem> createState() => _ShadCommandItemState();
}

class _ShadCommandItemState extends State<ShadCommandItem> {
  _ShadCommandController? _registeredController;
  String? _registeredValue;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncRegistration();
  }

  @override
  void didUpdateWidget(ShadCommandItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncRegistration();
  }

  void _syncRegistration() {
    final scope = _ShadCommandScope.maybeOf(context);
    final nextController = scope?.controller;
    final nextValue = widget.resolvedValue;
    if (_registeredController != nextController ||
        _registeredValue != nextValue) {
      if (_registeredController != null && _registeredValue != null) {
        _registeredController!.unregisterContext(_registeredValue!, context);
      }
      _registeredController = nextController;
      _registeredValue = nextValue;
      if (nextController != null) {
        nextController.registerContext(nextValue, context);
      }
    }
  }

  @override
  void dispose() {
    if (_registeredController != null && _registeredValue != null) {
      _registeredController!.unregisterContext(_registeredValue!, context);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = _ShadCommandScope.maybeOf(context);
    if (scope != null && !scope.matchesItem(widget)) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    final colors = theme.colors;
    final itemValue = widget.resolvedValue;
    final isSelected =
        !widget.disabled && scope?.effectiveActiveValue == itemValue;
    final effectiveRadius = widget.borderRadius ?? theme.radii.borderRadiusSm;

    void handleSelect() {
      if (widget.disabled) return;
      scope?.onActiveValueChanged(itemValue);
      widget.onSelect?.call(itemValue);
    }

    final fgColor = isSelected ? colors.accentForeground : colors.foreground;
    final iconColor =
        isSelected ? colors.accentForeground : colors.mutedForeground;

    Widget rowContent;
    if (widget.children != null) {
      final mainItems = <Widget>[];
      final endItems = <Widget>[];
      for (final c in widget.children!) {
        if (c is ShadCommandShortcut) {
          endItems.add(c);
        } else {
          mainItems.add(c);
        }
      }
      final spacedMain = <Widget>[];
      for (var i = 0; i < mainItems.length; i++) {
        if (i > 0) spacedMain.add(const SizedBox(width: 8.0));
        spacedMain.add(mainItems[i]);
      }
      rowContent = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (widget.leading != null) ...[
            widget.leading!,
            const SizedBox(width: 8.0),
          ],
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: spacedMain,
            ),
          ),
          if (widget.trailing != null) ...[
            const SizedBox(width: 8.0),
            widget.trailing!,
          ],
          for (final s in endItems) ...[
            const SizedBox(width: 8.0),
            s,
          ],
          if (widget.shortcut != null) ...[
            const SizedBox(width: 8.0),
            widget.shortcut!,
          ],
        ],
      );
    } else {
      rowContent = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (widget.leading != null) ...[
            widget.leading!,
            const SizedBox(width: 8.0),
          ],
          Expanded(child: widget.child!),
          if (widget.trailing != null) ...[
            const SizedBox(width: 8.0),
            widget.trailing!,
          ],
          if (widget.shortcut != null) ...[
            const SizedBox(width: 8.0),
            widget.shortcut!,
          ],
        ],
      );
    }

    Widget itemBox = ShadInteractive(
      enabled: !widget.disabled,
      canRequestFocus: false,
      onTap: handleSelect,
      onHoverChange: (hovered) {
        if (hovered && !widget.disabled) {
          scope?.onActiveValueChanged(itemValue);
        }
      },
      semanticButton: true,
      semanticSelected: isSelected,
      semanticLabel: itemValue.isNotEmpty ? itemValue : null,
      builder: (context, state) {
        final highlight = isSelected || (!widget.disabled && state.hovered);
        Widget box = Container(
          constraints: const BoxConstraints(minHeight: 32.0),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: highlight ? colors.accent : const Color(0x00000000),
            borderRadius: effectiveRadius,
          ),
          child: DefaultTextStyle.merge(
            style: theme.typography.resolve(
              theme.typography.body,
              color: fgColor,
            ),
            child: IconTheme(
              data: IconThemeData(size: 16.0, color: iconColor),
              child: rowContent,
            ),
          ),
        );
        if (widget.disabled) {
          box = Opacity(opacity: 0.5, child: box);
        }
        return box;
      },
    );

    return itemBox;
  }
}

/// Horizontal divider separating [ShadCommandGroup] sections inside
/// [ShadCommandList], matching shadcn/ui `CommandSeparator`.
class ShadCommandSeparator extends StatelessWidget {
  const ShadCommandSeparator({
    super.key,
    this.alwaysRender = false,
    this.color,
    this.margin,
  });

  /// Keeps the separator visible even when filtering leaves fewer sections.
  final bool alwaysRender;

  /// Optional divider color override.
  final Color? color;

  /// Optional outer margin around the divider.
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return ShadSeparator.horizontal(
      color: color,
      margin: margin,
    );
  }
}

/// Inline keyboard shortcut hint displayed at the inline-end of a
/// [ShadCommandItem], matching shadcn/ui `CommandShortcut`.
class ShadCommandShortcut extends StatelessWidget {
  const ShadCommandShortcut({
    super.key,
    this.child,
    this.text,
    this.style,
  }) : assert(
          child != null || text != null,
          'Either child or text must be provided.',
        );

  final Widget? child;
  final String? text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w400,
            letterSpacing: 1.2,
            height: 1.33,
          ),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return DefaultTextStyle.merge(
      style: effectiveStyle,
      child: child ?? Text(text!),
    );
  }
}
