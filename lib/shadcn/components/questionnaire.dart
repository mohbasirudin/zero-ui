import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import 'button.dart';
import 'input.dart';
import 'kbd.dart';
import 'progress.dart';

/// Answer status for an individual [ShadQuestionnaireItem].
enum ShadQuestionnaireItemStatus {
  unanswered,
  answered,
  skipped,
}

/// Auto-assigned shortcut style for fixed choices in [ShadQuestionnaire].
enum ShadQuestionnaireShortcutMode {
  none,
  numbers,
  letters,
}

/// Validator callback returning an error message string when invalid, or `null`
/// when valid.
typedef ShadQuestionnaireValidator = String? Function(
  dynamic value,
  Map<String, dynamic> answers,
);

/// Conditional visibility predicate for a [ShadQuestionnaireItem].
typedef ShadQuestionnaireCondition = bool Function(
  Map<String, dynamic> answers,
);

/// Snapshot of progress state passed to [ShadQuestionnaireProgress.builder].
@immutable
class ShadQuestionnaireProgressState {
  const ShadQuestionnaireProgressState({
    required this.current,
    required this.total,
    required this.isFirst,
    required this.isLast,
  });

  /// 1-based position of the active step among enabled items.
  final int current;

  /// Total number of currently enabled items.
  final int total;

  /// Whether the active item is the first enabled item.
  final bool isFirst;

  /// Whether the active item is the last enabled item.
  final bool isLast;
}

class _ShadChoiceMeta {
  const _ShadChoiceMeta({
    required this.value,
    required this.disabled,
    required this.defaultChecked,
    this.explicitShortcut,
  });

  final String value;
  final bool disabled;
  final bool defaultChecked;
  final String? explicitShortcut;
}

class _ShadItemMeta {
  const _ShadItemMeta({
    required this.id,
    required this.multiple,
    required this.required,
    required this.skippable,
    required this.disabled,
    required this.invalid,
    required this.errorMessage,
    required this.when,
    required this.validate,
    required this.onStatusChange,
    required this.choices,
    required this.defaultInputValue,
  });

  final String id;
  final bool multiple;
  final bool required;
  final bool? skippable;
  final bool disabled;
  final bool invalid;
  final String? errorMessage;
  final ShadQuestionnaireCondition? when;
  final ShadQuestionnaireValidator? validate;
  final ValueChanged<ShadQuestionnaireItemStatus>? onStatusChange;
  final List<_ShadChoiceMeta> choices;
  final String? defaultInputValue;

  bool get isSkippable => skippable ?? !required;
}

/// Imperative controller for driving or inspecting a [ShadQuestionnaire].
class ShadQuestionnaireController extends ChangeNotifier {
  _ShadQuestionnaireState? _state;

  void _attach(_ShadQuestionnaireState state) {
    _state = state;
  }

  void _detach(_ShadQuestionnaireState state) {
    if (identical(_state, state)) {
      _state = null;
    }
  }

  void _notify() {
    notifyListeners();
  }

  /// Current 0-based active step index among enabled items.
  int get step => _state?._activeStepIndex ?? 0;

  /// Total number of currently enabled items.
  int get totalSteps => _state?._enabledItems.length ?? 0;

  /// ID of the currently active [ShadQuestionnaireItem], if any.
  String? get activeItemId => _state?._activeItem?.id;

  /// Unmodifiable snapshot of current answers.
  Map<String, dynamic> get answers =>
      Map<String, dynamic>.unmodifiable(_state?._currentAnswers ?? const {});

  /// Current status for [itemId].
  ShadQuestionnaireItemStatus statusOf(String itemId) =>
      _state?._statusFor(itemId) ?? ShadQuestionnaireItemStatus.unanswered;

  /// Current validation error for [itemId], if any.
  String? errorOf(String itemId) => _state?._errorFor(itemId);

  /// Validates the current item and moves to the next enabled item.
  bool next() => _state?._goNext() ?? false;

  /// Moves to the previous enabled item.
  bool previous() => _state?._goPrevious() ?? false;

  /// Explicitly skips the active item if it is skippable.
  bool skip() => _state?._skipActive() ?? false;

  /// Validates all enabled items and triggers `onSubmit` when valid.
  bool submit() => _state?._handleSubmit() ?? false;

  /// Resets answers, statuses, errors, and active step back to initial defaults.
  void reset() => _state?._handleReset();

  /// Navigates directly to 0-based enabled step index [index].
  void goToStep(int index) => _state?._goToStep(index);

  /// Navigates directly to the enabled item matching [itemId].
  void goToItem(String itemId) => _state?._goToItemId(itemId);
}

/// Public read/write scope exposed by [ShadQuestionnaire.of] and
/// [ShadQuestionnaire.maybeOf].
class ShadQuestionnaireScope {
  const ShadQuestionnaireScope._(this._state);

  final _ShadQuestionnaireState _state;

  int get step => _state._activeStepIndex;
  int get total => _state._enabledItems.length;
  int get current => total == 0 ? 0 : step + 1;
  bool get isFirst => step <= 0;
  bool get isLast => total == 0 || step >= total - 1;
  String? get activeItemId => _state._activeItem?.id;
  bool get activeIsSkippable => _state._activeItem?.isSkippable ?? false;
  ShadQuestionnaireItemStatus get activeStatus =>
      activeItemId == null
          ? ShadQuestionnaireItemStatus.unanswered
          : _state._statusFor(activeItemId!);
  bool get shortcutsEnabled => _state.widget.shortcuts;
  ShadQuestionnaireShortcutMode get shortcutMode =>
      _state.widget.shortcuts
          ? _state.widget.shortcutMode
          : ShadQuestionnaireShortcutMode.none;

  Map<String, dynamic> get answers =>
      Map<String, dynamic>.unmodifiable(_state._currentAnswers);

  ShadQuestionnaireItemStatus statusOf(String itemId) =>
      _state._statusFor(itemId);

  String? errorOf(String itemId) => _state._errorFor(itemId);

  bool isInvalid(String itemId) => _state._isItemInvalid(itemId);

  bool next() => _state._goNext();
  bool previous() => _state._goPrevious();
  bool skip() => _state._skipActive();
  bool submit() => _state._handleSubmit();
  void reset() => _state._handleReset();
  void goToStep(int index) => _state._goToStep(index);
  void goToItem(String id) => _state._goToItemId(id);
}

class _ShadQuestionnaireInherited extends InheritedWidget {
  const _ShadQuestionnaireInherited({
    required this.scope,
    required this.version,
    required super.child,
  });

  final ShadQuestionnaireScope scope;
  final int version;

  @override
  bool updateShouldNotify(_ShadQuestionnaireInherited oldWidget) {
    return version != oldWidget.version;
  }
}

class _ShadQuestionnaireItemScope extends InheritedWidget {
  const _ShadQuestionnaireItemScope({
    required this.itemId,
    required this.multiple,
    required this.required,
    required this.skippable,
    required this.disabled,
    required this.invalid,
    required this.errorMessage,
    required this.status,
    required this.shortcutMap,
    required super.child,
  });

  final String itemId;
  final bool multiple;
  final bool required;
  final bool skippable;
  final bool disabled;
  final bool invalid;
  final String? errorMessage;
  final ShadQuestionnaireItemStatus status;
  final Map<String, String> shortcutMap;

  static _ShadQuestionnaireItemScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadQuestionnaireItemScope>();
  }

  @override
  bool updateShouldNotify(_ShadQuestionnaireItemScope oldWidget) {
    return itemId != oldWidget.itemId ||
        multiple != oldWidget.multiple ||
        required != oldWidget.required ||
        skippable != oldWidget.skippable ||
        disabled != oldWidget.disabled ||
        invalid != oldWidget.invalid ||
        errorMessage != oldWidget.errorMessage ||
        status != oldWidget.status ||
        shortcutMap != oldWidget.shortcutMap;
  }
}

/// Multi-step questionnaire coordinator supporting single-choice,
/// multiple-choice, freeform answers, explicit skip, conditional steps
/// (`when` / `disabled`), validation, controlled/uncontrolled state, and
/// keyboard shortcuts (`1`-`9` / `A`-`Z`, `Enter`, `Ctrl/Cmd+Enter`, `Escape`),
/// matching the shadcn/ui `Questionnaire` component.
class ShadQuestionnaire extends StatefulWidget {
  const ShadQuestionnaire({
    super.key,
    this.onSubmit,
    this.onValueChange,
    this.value,
    this.defaultValue,
    this.step,
    this.defaultStep = 0,
    this.onStepChange,
    this.item,
    this.defaultItem,
    this.onItemChange,
    this.validators,
    this.shortcuts = true,
    this.shortcutMode = ShadQuestionnaireShortcutMode.numbers,
    this.onEscape,
    this.onReset,
    this.controller,
    this.children,
    this.child,
    this.gap = 16.0,
    this.padding,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
          (children != null) != (child != null),
          'Provide either children or child, but not both.',
        );

  /// Called when all enabled items pass validation upon submission.
  final ValueChanged<Map<String, dynamic>>? onSubmit;

  /// Called whenever any answer value changes.
  final ValueChanged<Map<String, dynamic>>? onValueChange;

  /// Controlled answer map keyed by [ShadQuestionnaireItem.id].
  final Map<String, dynamic>? value;

  /// Initial uncontrolled answers keyed by [ShadQuestionnaireItem.id].
  final Map<String, dynamic>? defaultValue;

  /// Controlled 0-based active step index among enabled items.
  final int? step;

  /// Initial 0-based step index when uncontrolled (defaults to `0`).
  final int defaultStep;

  /// Called whenever the active step index changes.
  final ValueChanged<int>? onStepChange;

  /// Controlled active item ID (alternative to [step]).
  final String? item;

  /// Initial active item ID when uncontrolled (alternative to [defaultStep]).
  final String? defaultItem;

  /// Called whenever the active item ID changes.
  final ValueChanged<String>? onItemChange;

  /// Optional map of custom validators keyed by [ShadQuestionnaireItem.id].
  final Map<String, ShadQuestionnaireValidator>? validators;

  /// Enables keyboard shortcuts (`1`-`9` or `A`-`Z`, `Enter`, `Escape`).
  final bool shortcuts;

  /// Shortcut badge & key mode when [shortcuts] is `true` (defaults to
  /// [ShadQuestionnaireShortcutMode.numbers]).
  final ShadQuestionnaireShortcutMode shortcutMode;

  /// Optional handler invoked when Escape is pressed. When omitted, Escape
  /// navigates to the previous step if available.
  final VoidCallback? onEscape;

  /// Called when the questionnaire is reset.
  final VoidCallback? onReset;

  /// Optional imperative controller.
  final ShadQuestionnaireController? controller;

  /// Compositional children (`ShadQuestionnaireProgress`,
  /// `ShadQuestionnaireItem`s, `ShadQuestionnaireActions`).
  final List<Widget>? children;

  /// Custom layout subtree containing questionnaire parts (e.g., inside a Card).
  final Widget? child;

  /// Vertical spacing between [children] (defaults to `16.0`).
  final double gap;

  /// Optional outer padding.
  final EdgeInsetsGeometry? padding;

  /// Optional root focus node for keyboard shortcut handling.
  final FocusNode? focusNode;

  /// Requests keyboard focus on mount when `true`.
  final bool autofocus;

  /// Returns the enclosing [ShadQuestionnaireScope], throwing if none exists.
  static ShadQuestionnaireScope of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope == null) {
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary(
          'ShadQuestionnaire.of() called with no ShadQuestionnaire ancestor.',
        ),
        ErrorDescription(
          'Ensure questionnaire subcomponents are placed inside a ShadQuestionnaire.',
        ),
      ]);
    }
    return scope;
  }

  /// Returns the enclosing [ShadQuestionnaireScope], or `null` if none exists.
  static ShadQuestionnaireScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadQuestionnaireInherited>()
        ?.scope;
  }

  @override
  State<ShadQuestionnaire> createState() => _ShadQuestionnaireState();
}

class _ShadQuestionnaireState extends State<ShadQuestionnaire> {
  final Map<String, dynamic> _internalAnswers = <String, dynamic>{};
  final Map<String, String> _freeformText = <String, String>{};
  final Map<String, List<String>> _multiChoices = <String, List<String>>{};
  final Set<String> _skippedItems = <String>{};
  final Map<String, String> _errors = <String, String>{};
  final Map<String, ShadQuestionnaireItemStatus> _lastReportedStatuses =
      <String, ShadQuestionnaireItemStatus>{};

  late int _internalStep;
  String? _internalItemId;
  int _version = 0;

  List<_ShadItemMeta> _allItems = const [];
  List<_ShadItemMeta> _enabledItems = const [];
  FocusNode? _internalFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  Map<String, dynamic> get _currentAnswers =>
      widget.value ?? _internalAnswers;

  @override
  void initState() {
    super.initState();
    _internalStep = widget.defaultStep;
    _internalItemId = widget.defaultItem;
    widget.controller?._attach(this);
    _allItems = _discoverItems();
    _seedInitialAnswers();
    _recomputeEnabledItems();
    _syncInitialActivePosition();
  }

  @override
  void didUpdateWidget(ShadQuestionnaire oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }
    _allItems = _discoverItems();
    _recomputeEnabledItems();
    _clampActivePosition();
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _bump() {
    _version++;
    widget.controller?._notify();
  }

  void _seedInitialAnswers() {
    _internalAnswers.clear();
    _freeformText.clear();
    _multiChoices.clear();
    _skippedItems.clear();
    _errors.clear();

    if (widget.defaultValue != null) {
      for (final entry in widget.defaultValue!.entries) {
        final v = entry.value;
        if (v is List) {
          final list = v.map((e) => e.toString()).toList();
          _internalAnswers[entry.key] = list;
          _multiChoices[entry.key] = List<String>.from(list);
        } else if (v != null) {
          _internalAnswers[entry.key] = v;
        }
      }
    }

    for (final meta in _allItems) {
      if (_internalAnswers.containsKey(meta.id)) continue;
      final checkedDefaults = meta.choices
          .where((c) => c.defaultChecked && !c.disabled)
          .map((c) => c.value)
          .toList();
      if (meta.multiple) {
        final combined = <String>[...checkedDefaults];
        _multiChoices[meta.id] = List<String>.from(checkedDefaults);
        if (meta.defaultInputValue != null &&
            meta.defaultInputValue!.trim().isNotEmpty) {
          _freeformText[meta.id] = meta.defaultInputValue!;
          combined.add(meta.defaultInputValue!.trim());
        }
        if (combined.isNotEmpty) {
          _internalAnswers[meta.id] = combined;
        }
      } else {
        if (checkedDefaults.isNotEmpty) {
          _internalAnswers[meta.id] = checkedDefaults.first;
        } else if (meta.defaultInputValue != null &&
            meta.defaultInputValue!.trim().isNotEmpty) {
          _freeformText[meta.id] = meta.defaultInputValue!;
          _internalAnswers[meta.id] = meta.defaultInputValue!;
        }
      }
    }
  }

  void _syncInitialActivePosition() {
    if (_enabledItems.isEmpty) {
      _internalStep = 0;
      _internalItemId = null;
      return;
    }
    if (widget.defaultItem != null) {
      final idx = _enabledItems.indexWhere((e) => e.id == widget.defaultItem);
      if (idx >= 0) {
        _internalStep = idx;
        _internalItemId = _enabledItems[idx].id;
        return;
      }
    }
    _internalStep = _internalStep.clamp(0, _enabledItems.length - 1);
    _internalItemId = _enabledItems[_internalStep].id;
  }

  void _clampActivePosition() {
    if (_enabledItems.isEmpty) {
      _internalStep = 0;
      _internalItemId = null;
      return;
    }
    if (_internalItemId != null) {
      final idx = _enabledItems.indexWhere((e) => e.id == _internalItemId);
      if (idx >= 0) {
        _internalStep = idx;
        return;
      }
    }
    _internalStep = _internalStep.clamp(0, _enabledItems.length - 1);
    _internalItemId = _enabledItems[_internalStep].id;
  }

  List<_ShadItemMeta> _discoverItems() {
    final result = <_ShadItemMeta>[];
    void walk(Widget? node) {
      if (node == null) return;
      if (node is ShadQuestionnaire && !identical(node, widget)) return;
      if (node is ShadQuestionnaireItem) {
        final choices = <_ShadChoiceMeta>[];
        String? defaultInput;
        void walkItem(Widget? inner) {
          if (inner == null) return;
          if (inner is ShadQuestionnaireChoice) {
            choices.add(
              _ShadChoiceMeta(
                value: inner.value,
                disabled: inner.disabled,
                defaultChecked: inner.defaultChecked,
                explicitShortcut: inner.shortcut,
              ),
            );
            return;
          }
          if (inner is ShadQuestionnaireInput) {
            defaultInput ??= inner.defaultValue;
            return;
          }
          if (inner is ShadQuestionnaireChoices) {
            for (final c in inner.children) {
              walkItem(c);
            }
            return;
          }
          _walkStandardChildren(inner, walkItem);
        }

        if (node.child != null) walkItem(node.child);
        if (node.children != null) {
          for (final c in node.children!) {
            walkItem(c);
          }
        }
        result.add(
          _ShadItemMeta(
            id: node.id,
            multiple: node.multiple,
            required: node.required,
            skippable: node.skippable,
            disabled: node.disabled,
            invalid: node.invalid,
            errorMessage: node.errorMessage,
            when: node.when,
            validate: node.validate,
            onStatusChange: node.onStatusChange,
            choices: choices,
            defaultInputValue: defaultInput,
          ),
        );
        return;
      }
      _walkStandardChildren(node, walk);
    }

    if (widget.child != null) walk(widget.child);
    if (widget.children != null) {
      for (final c in widget.children!) {
        walk(c);
      }
    }
    return result;
  }

  void _walkStandardChildren(Widget node, void Function(Widget?) visit) {
    if (node is MultiChildRenderObjectWidget) {
      for (final c in node.children) {
        visit(c);
      }
    } else if (node is SingleChildRenderObjectWidget) {
      visit(node.child);
    } else if (node is ProxyWidget) {
      visit(node.child);
    } else if (node is Container) {
      visit(node.child);
    } else if (node is SingleChildScrollView) {
      visit(node.child);
    } else if (node is KeyedSubtree) {
      visit(node.child);
    }
  }

  void _recomputeEnabledItems() {
    final answers = _currentAnswers;
    _enabledItems = _allItems.where((meta) {
      if (meta.disabled) return false;
      if (meta.when != null && !meta.when!(answers)) return false;
      return true;
    }).toList();
  }

  int get _activeStepIndex {
    if (_enabledItems.isEmpty) return 0;
    if (widget.item != null) {
      final idx = _enabledItems.indexWhere((e) => e.id == widget.item);
      if (idx >= 0) return idx;
    }
    if (widget.step != null) {
      return widget.step!.clamp(0, _enabledItems.length - 1);
    }
    return _internalStep.clamp(0, _enabledItems.length - 1);
  }

  _ShadItemMeta? get _activeItem {
    if (_enabledItems.isEmpty) return null;
    return _enabledItems[_activeStepIndex];
  }

  _ShadItemMeta? _metaFor(String id) {
    for (final m in _allItems) {
      if (m.id == id) return m;
    }
    return null;
  }

  bool _hasAnswerValue(String itemId) {
    final val = _currentAnswers[itemId];
    if (val == null) return false;
    if (val is String) return val.trim().isNotEmpty;
    if (val is Iterable) return val.isNotEmpty;
    return true;
  }

  ShadQuestionnaireItemStatus _statusFor(String itemId) {
    if (_skippedItems.contains(itemId)) {
      return ShadQuestionnaireItemStatus.skipped;
    }
    if (_hasAnswerValue(itemId)) {
      return ShadQuestionnaireItemStatus.answered;
    }
    return ShadQuestionnaireItemStatus.unanswered;
  }

  void _emitStatusIfChanged(String itemId) {
    final meta = _metaFor(itemId);
    if (meta?.onStatusChange == null) return;
    final status = _statusFor(itemId);
    if (_lastReportedStatuses[itemId] != status) {
      _lastReportedStatuses[itemId] = status;
      meta!.onStatusChange!(status);
    }
  }

  String? _errorFor(String itemId) {
    final internalErr = _errors[itemId];
    if (internalErr != null) return internalErr;
    final meta = _metaFor(itemId);
    if (meta != null && meta.invalid) {
      return meta.errorMessage;
    }
    return null;
  }

  bool _isItemInvalid(String itemId) {
    if (_errors.containsKey(itemId)) return true;
    final meta = _metaFor(itemId);
    return meta?.invalid ?? false;
  }

  Map<String, String> _computeShortcutsFor(_ShadItemMeta meta) {
    final map = <String, String>{};
    if (!widget.shortcuts ||
        widget.shortcutMode == ShadQuestionnaireShortcutMode.none) {
      for (final c in meta.choices) {
        if (!c.disabled &&
            c.explicitShortcut != null &&
            c.explicitShortcut!.isNotEmpty) {
          map[c.value] = c.explicitShortcut!;
        }
      }
      return map;
    }

    var autoIdx = 0;
    for (final c in meta.choices) {
      if (c.disabled) continue;
      if (c.explicitShortcut != null && c.explicitShortcut!.isNotEmpty) {
        map[c.value] = c.explicitShortcut!;
        autoIdx++;
        continue;
      }
      if (widget.shortcutMode == ShadQuestionnaireShortcutMode.numbers) {
        if (autoIdx < 9) {
          map[c.value] = '${autoIdx + 1}';
        }
      } else if (widget.shortcutMode == ShadQuestionnaireShortcutMode.letters) {
        if (autoIdx < 26) {
          map[c.value] = String.fromCharCode(65 + autoIdx);
        }
      }
      autoIdx++;
    }
    return map;
  }

  bool _isChoiceSelected(String itemId, String choiceValue, bool multiple) {
    final val = _currentAnswers[itemId];
    if (multiple) {
      if (val is List) {
        return val.map((e) => e.toString()).contains(choiceValue);
      }
      return _multiChoices[itemId]?.contains(choiceValue) ?? false;
    }
    return val?.toString() == choiceValue;
  }

  String _freeformValueFor(String itemId, bool multiple) {
    if (_freeformText.containsKey(itemId)) {
      return _freeformText[itemId]!;
    }
    if (!multiple) {
      final val = _currentAnswers[itemId];
      if (val is String && val.isNotEmpty) {
        final meta = _metaFor(itemId);
        final isFixed =
            meta?.choices.any((c) => c.value == val) ?? false;
        if (!isFixed) return val;
      }
    }
    return '';
  }

  void _updateAnswerMap(void Function(Map<String, dynamic> draft) mutator) {
    final next = Map<String, dynamic>.from(_currentAnswers);
    mutator(next);
    if (widget.value == null) {
      _internalAnswers
        ..clear()
        ..addAll(next);
    }
    _recomputeEnabledItems();
    _clampActivePosition();
    _bump();
    setState(() {});
    widget.onValueChange?.call(Map<String, dynamic>.unmodifiable(next));
  }

  void _selectChoice(String itemId, String choiceValue, bool multiple) {
    _skippedItems.remove(itemId);
    _errors.remove(itemId);

    if (multiple) {
      final currentList = <String>[
        if (_currentAnswers[itemId] is List)
          ...(_currentAnswers[itemId] as List).map((e) => e.toString()),
      ];
      final freeform = (_freeformText[itemId] ?? '').trim();
      final fixedSet = currentList
          .where((v) => freeform.isEmpty || v != freeform)
          .toList();

      if (fixedSet.contains(choiceValue)) {
        fixedSet.remove(choiceValue);
      } else {
        fixedSet.add(choiceValue);
      }
      _multiChoices[itemId] = List<String>.from(fixedSet);
      final combined = <String>[
        ...fixedSet,
        if (freeform.isNotEmpty) freeform,
      ];
      _updateAnswerMap((draft) {
        if (combined.isEmpty) {
          draft.remove(itemId);
        } else {
          draft[itemId] = combined;
        }
      });
    } else {
      _freeformText.remove(itemId);
      _updateAnswerMap((draft) {
        draft[itemId] = choiceValue;
      });
    }

    _emitStatusIfChanged(itemId);
  }

  void _setFreeformInput(String itemId, String text, bool multiple) {
    _skippedItems.remove(itemId);
    _errors.remove(itemId);
    _freeformText[itemId] = text;
    final trimmed = text.trim();

    if (multiple) {
      final meta = _metaFor(itemId);
      final fixedValues = meta?.choices.map((c) => c.value).toSet() ?? const {};
      final existingFixed = _multiChoices[itemId] ??
          (_currentAnswers[itemId] is List
              ? (_currentAnswers[itemId] as List)
                  .map((e) => e.toString())
                  .where(fixedValues.contains)
                  .toList()
              : <String>[]);
      _multiChoices[itemId] = List<String>.from(existingFixed);
      final combined = <String>[
        ...existingFixed,
        if (trimmed.isNotEmpty) trimmed,
      ];
      _updateAnswerMap((draft) {
        if (combined.isEmpty) {
          draft.remove(itemId);
        } else {
          draft[itemId] = combined;
        }
      });
    } else {
      _updateAnswerMap((draft) {
        if (trimmed.isEmpty) {
          final currentVal = draft[itemId]?.toString();
          final meta = _metaFor(itemId);
          final isFixed =
              meta?.choices.any((c) => c.value == currentVal) ?? false;
          if (!isFixed) {
            draft.remove(itemId);
          }
        } else {
          draft[itemId] = text;
        }
      });
    }

    _emitStatusIfChanged(itemId);
  }

  String? _validateItem(_ShadItemMeta meta) {
    final answers = _currentAnswers;
    final val = answers[meta.id];
    final hasValue = _hasAnswerValue(meta.id);
    final isSkipped = _skippedItems.contains(meta.id);

    if (meta.required && !hasValue) {
      return meta.errorMessage ?? 'Please select an answer to continue.';
    }

    if (!isSkipped) {
      if (meta.validate != null) {
        final err = meta.validate!(val, answers);
        if (err != null && err.isNotEmpty) return err;
      }
      final rootValidator = widget.validators?[meta.id];
      if (rootValidator != null) {
        final err = rootValidator(val, answers);
        if (err != null && err.isNotEmpty) return err;
      }
    }

    if (meta.invalid) {
      return meta.errorMessage ?? 'Please check your answer.';
    }

    return null;
  }

  void _setActiveStepIndex(int nextIndex) {
    if (_enabledItems.isEmpty) return;
    final clamped = nextIndex.clamp(0, _enabledItems.length - 1);
    final nextId = _enabledItems[clamped].id;

    if (widget.step == null && widget.item == null) {
      _internalStep = clamped;
      _internalItemId = nextId;
    }
    _bump();
    setState(() {});
    widget.onStepChange?.call(clamped);
    widget.onItemChange?.call(nextId);
  }

  void _goToStep(int index) {
    _setActiveStepIndex(index);
  }

  void _goToItemId(String id) {
    final idx = _enabledItems.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      _setActiveStepIndex(idx);
    }
  }

  bool _goPrevious() {
    if (_activeStepIndex <= 0) return false;
    _setActiveStepIndex(_activeStepIndex - 1);
    return true;
  }

  bool _goNext() {
    final active = _activeItem;
    if (active == null) return false;
    final err = _validateItem(active);
    if (err != null) {
      _errors[active.id] = err;
      _bump();
      setState(() {});
      return false;
    }
    _errors.remove(active.id);
    if (_activeStepIndex >= _enabledItems.length - 1) {
      return false;
    }
    _setActiveStepIndex(_activeStepIndex + 1);
    return true;
  }

  bool _skipActive() {
    final active = _activeItem;
    if (active == null || !active.isSkippable) return false;
    _skippedItems.add(active.id);
    _errors.remove(active.id);
    _freeformText.remove(active.id);
    _multiChoices.remove(active.id);

    _updateAnswerMap((draft) {
      draft.remove(active.id);
    });
    _emitStatusIfChanged(active.id);

    if (_activeStepIndex < _enabledItems.length - 1) {
      _setActiveStepIndex(_activeStepIndex + 1);
    }
    return true;
  }

  bool _handleSubmit() {
    String? firstInvalidId;
    final nextErrors = <String, String>{};
    for (final meta in _enabledItems) {
      final err = _validateItem(meta);
      if (err != null) {
        nextErrors[meta.id] = err;
        firstInvalidId ??= meta.id;
      }
    }

    if (firstInvalidId != null) {
      _errors
        ..clear()
        ..addAll(nextErrors);
      final invalidIdx =
          _enabledItems.indexWhere((e) => e.id == firstInvalidId);
      if (invalidIdx >= 0 && invalidIdx != _activeStepIndex) {
        _setActiveStepIndex(invalidIdx);
      } else {
        _bump();
        setState(() {});
      }
      return false;
    }

    _errors.clear();
    _bump();
    setState(() {});

    final enabledIds = _enabledItems.map((e) => e.id).toSet();
    final submitted = <String, dynamic>{};
    for (final entry in _currentAnswers.entries) {
      if (enabledIds.contains(entry.key) && !_skippedItems.contains(entry.key)) {
        submitted[entry.key] = entry.value;
      }
    }
    widget.onSubmit?.call(Map<String, dynamic>.unmodifiable(submitted));
    return true;
  }

  void _handleReset() {
    _seedInitialAnswers();
    _recomputeEnabledItems();
    _internalStep = widget.defaultStep;
    _internalItemId = widget.defaultItem;
    _syncInitialActivePosition();
    _bump();
    setState(() {});
    widget.onReset?.call();
  }

  bool _isPrimaryFocusInEditableText() {
    final primary = FocusManager.instance.primaryFocus;
    final ctx = primary?.context;
    if (ctx == null) return false;
    if (ctx.widget is EditableText) return true;
    return ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool _isPrimaryFocusOnButton() {
    final primary = FocusManager.instance.primaryFocus;
    final ctx = primary?.context;
    if (ctx == null) return false;
    return ctx.findAncestorWidgetOfExactType<ShadButton>() != null;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.shortcuts || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    final isControlOrMeta = HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    final inEditable = _isPrimaryFocusInEditableText();

    if (key == LogicalKeyboardKey.escape) {
      if (widget.onEscape != null) {
        widget.onEscape!();
        return KeyEventResult.handled;
      }
      if (inEditable) {
        FocusManager.instance.primaryFocus?.unfocus();
        return KeyEventResult.handled;
      }
      if (_activeStepIndex > 0) {
        _goPrevious();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if ((key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter) &&
        isControlOrMeta) {
      if (_activeStepIndex >= _enabledItems.length - 1) {
        _handleSubmit();
      } else {
        _goNext();
      }
      return KeyEventResult.handled;
    }

    if (inEditable) {
      return KeyEventResult.ignored;
    }

    if ((key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter) &&
        !_isPrimaryFocusOnButton()) {
      final active = _activeItem;
      if (active != null &&
          (_hasAnswerValue(active.id) || _skippedItems.contains(active.id))) {
        if (_activeStepIndex >= _enabledItems.length - 1) {
          _handleSubmit();
        } else {
          _goNext();
        }
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if (key == LogicalKeyboardKey.arrowLeft && !_isPrimaryFocusOnButton()) {
      if (_goPrevious()) return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowRight && !_isPrimaryFocusOnButton()) {
      final active = _activeItem;
      if (active != null &&
          (_hasAnswerValue(active.id) || _skippedItems.contains(active.id))) {
        if (_goNext()) return KeyEventResult.handled;
      }
    }

    // Choice shortcuts (1-9 or A-Z or explicit choice shortcut)
    final active = _activeItem;
    if (active != null && !isControlOrMeta && !HardwareKeyboard.instance.isAltPressed) {
      final keyLabel = _keyToShortcutChar(key, event.character);
      if (keyLabel != null) {
        final shortcuts = _computeShortcutsFor(active);
        for (final entry in shortcuts.entries) {
          if (entry.value.toUpperCase() == keyLabel.toUpperCase()) {
            _selectChoice(active.id, entry.key, active.multiple);
            return KeyEventResult.handled;
          }
        }
      }
    }

    return KeyEventResult.ignored;
  }

  String? _keyToShortcutChar(LogicalKeyboardKey key, String? character) {
    if (character != null && character.length == 1) {
      final code = character.codeUnitAt(0);
      if ((code >= 49 && code <= 57) ||
          (code >= 65 && code <= 90) ||
          (code >= 97 && code <= 122)) {
        return character.toUpperCase();
      }
    }
    if (key == LogicalKeyboardKey.digit1 || key == LogicalKeyboardKey.numpad1) {
      return '1';
    }
    if (key == LogicalKeyboardKey.digit2 || key == LogicalKeyboardKey.numpad2) {
      return '2';
    }
    if (key == LogicalKeyboardKey.digit3 || key == LogicalKeyboardKey.numpad3) {
      return '3';
    }
    if (key == LogicalKeyboardKey.digit4 || key == LogicalKeyboardKey.numpad4) {
      return '4';
    }
    if (key == LogicalKeyboardKey.digit5 || key == LogicalKeyboardKey.numpad5) {
      return '5';
    }
    if (key == LogicalKeyboardKey.digit6 || key == LogicalKeyboardKey.numpad6) {
      return '6';
    }
    if (key == LogicalKeyboardKey.digit7 || key == LogicalKeyboardKey.numpad7) {
      return '7';
    }
    if (key == LogicalKeyboardKey.digit8 || key == LogicalKeyboardKey.numpad8) {
      return '8';
    }
    if (key == LogicalKeyboardKey.digit9 || key == LogicalKeyboardKey.numpad9) {
      return '9';
    }
    final label = key.keyLabel;
    if (label.length == 1) {
      final code = label.codeUnitAt(0);
      if ((code >= 65 && code <= 90) || (code >= 97 && code <= 122)) {
        return label.toUpperCase();
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    _allItems = _discoverItems();
    _recomputeEnabledItems();
    _clampActivePosition();

    Widget body = widget.child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: widget.gap,
          children: widget.children!,
        );

    if (widget.padding != null) {
      body = Padding(padding: widget.padding!, child: body);
    }

    return _ShadQuestionnaireInherited(
      scope: ShadQuestionnaireScope._(this),
      version: _version,
      child: Focus(
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        onKeyEvent: _handleKeyEvent,
        child: body,
      ),
    );
  }
}

/// Displays current step progress inside [ShadQuestionnaire], combining
/// `"Question X of Y"` text and an optional [ShadProgress] track, or a custom
/// [builder], matching shadcn/ui `QuestionnaireProgress`.
class ShadQuestionnaireProgress extends StatelessWidget {
  const ShadQuestionnaireProgress({
    super.key,
    this.showBar = true,
    this.builder,
    this.labelBuilder,
    this.gap = 8.0,
    this.barHeight = 6.0,
    this.semanticLabel = 'Questionnaire progress',
    this.style,
  });

  /// Renders a [ShadProgress] bar below the step counter when `true`.
  final bool showBar;

  /// Optional custom progress builder receiving [ShadQuestionnaireProgressState].
  final Widget Function(
    BuildContext context,
    ShadQuestionnaireProgressState state,
  )? builder;

  /// Optional custom text formatter (defaults to `'Question $current of $total'`).
  final String Function(int current, int total)? labelBuilder;

  /// Spacing between progress label and bar.
  final double gap;

  /// Height of the [ShadProgress] track in logical pixels.
  final double barHeight;

  /// Accessible progressbar name.
  final String semanticLabel;

  /// Optional text style override for the step label.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = ShadQuestionnaire.of(context);
    final state = ShadQuestionnaireProgressState(
      current: scope.current,
      total: scope.total,
      isFirst: scope.isFirst,
      isLast: scope.isLast,
    );

    if (builder != null) {
      return Semantics(
        label: semanticLabel,
        value: '${state.current} of ${state.total}',
        child: builder!(context, state),
      );
    }

    final text = labelBuilder?.call(state.current, state.total) ??
        'Question ${state.current} of ${state.total}';
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.bodyXs.copyWith(fontWeight: FontWeight.w500),
          color: theme.colors.mutedForeground,
        )
        .merge(style);

    return Semantics(
      label: semanticLabel,
      value: text,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          Text(text, style: effectiveStyle),
          if (showBar && state.total > 0)
            ShadProgress(
              value: state.current.toDouble(),
              max: state.total.toDouble(),
              height: barHeight,
              semanticLabel: semanticLabel,
              semanticValue: text,
            ),
        ],
      ),
    );
  }
}

/// One step inside a [ShadQuestionnaire].
///
/// Only renders visible content when active; inactive or conditionally disabled
/// (`disabled: true` or `when(answers) == false`) items render empty and are
/// omitted from navigation, progress, validation, and submission.
class ShadQuestionnaireItem extends StatelessWidget {
  const ShadQuestionnaireItem({
    super.key,
    required this.id,
    this.multiple = false,
    this.skippable,
    this.required = false,
    this.disabled = false,
    this.when,
    this.validate,
    this.invalid = false,
    this.errorMessage,
    this.onStatusChange,
    this.children,
    this.child,
    this.gap = 12.0,
  }) : assert(
          (children != null) != (child != null),
          'Provide either children or child, but not both.',
        );

  /// Unique step identifier and key in the submitted answers map.
  final String id;

  /// Allows selecting multiple choices (`List<String>` answer) when `true`.
  final bool multiple;

  /// Explicitly controls whether [ShadQuestionnaireSkip] is shown for this step.
  /// Defaults to `!required`.
  final bool? skippable;

  /// Requires an answer before advancing or submitting.
  final bool required;

  /// Omits this step from progress, navigation, validation, and submission.
  final bool disabled;

  /// Conditional predicate evaluated against current answers. When returning
  /// `false`, this step is omitted from the flow.
  final ShadQuestionnaireCondition? when;

  /// Per-step validation callback returning an error string or `null`.
  final ShadQuestionnaireValidator? validate;

  /// Marks this step invalid from an external validator (e.g., schema check).
  final bool invalid;

  /// Optional external validation error message.
  final String? errorMessage;

  /// Observes transitions between `unanswered`, `answered`, and `skipped`.
  final ValueChanged<ShadQuestionnaireItemStatus>? onStatusChange;

  /// Step content (`ShadQuestionnaireTitle`, `ShadQuestionnaireDescription`,
  /// `ShadQuestionnaireChoices`, `ShadQuestionnaireError`).
  final List<Widget>? children;

  /// Custom single child layout for this step.
  final Widget? child;

  /// Vertical spacing between [children] (defaults to `12.0`).
  final double gap;

  @override
  Widget build(BuildContext context) {
    final scope = ShadQuestionnaire.of(context);
    final state = scope._state;
    final isActive = scope.activeItemId == id;

    if (!isActive) {
      return const SizedBox.shrink();
    }

    final meta = state._metaFor(id);
    final shortcutMap =
        meta != null ? state._computeShortcutsFor(meta) : const <String, String>{};
    final effectiveError = state._errorFor(id);
    final isInvalid = state._isItemInvalid(id);
    final status = state._statusFor(id);

    final Widget content = child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: children!,
        );

    return _ShadQuestionnaireItemScope(
      itemId: id,
      multiple: multiple,
      required: required,
      skippable: skippable ?? !required,
      disabled: disabled,
      invalid: isInvalid,
      errorMessage: effectiveError,
      status: status,
      shortcutMap: shortcutMap,
      child: Semantics(
        container: true,
        child: content,
      ),
    );
  }
}

/// Question heading inside a [ShadQuestionnaireItem].
class ShadQuestionnaireTitle extends StatelessWidget {
  const ShadQuestionnaireTitle({
    super.key,
    this.text,
    this.child,
    this.style,
  }) : assert(
          (text != null) != (child != null),
          'Provide either text or child, but not both.',
        );

  /// Plain text question prompt.
  final String? text;

  /// Custom title widget.
  final Widget? child;

  /// Optional text style override.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(
          theme.typography.large.copyWith(fontWeight: FontWeight.w600),
          color: theme.colors.foreground,
        )
        .merge(style);

    return Semantics(
      header: true,
      child: DefaultTextStyle(
        style: effectiveStyle,
        child: child ?? Text(text!),
      ),
    );
  }
}

/// Supporting description text inside a [ShadQuestionnaireItem].
class ShadQuestionnaireDescription extends StatelessWidget {
  const ShadQuestionnaireDescription({
    super.key,
    this.text,
    this.child,
    this.style,
  }) : assert(
          (text != null) != (child != null),
          'Provide either text or child, but not both.',
        );

  /// Plain text supporting description.
  final String? text;

  /// Custom description widget.
  final Widget? child;

  /// Optional text style override.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveStyle = theme.typography
        .resolve(theme.typography.body, color: theme.colors.mutedForeground)
        .merge(style);

    return DefaultTextStyle(
      style: effectiveStyle,
      child: child ?? Text(text!),
    );
  }
}

/// Vertical container for [ShadQuestionnaireChoice] and optional
/// [ShadQuestionnaireInput] answer controls inside a [ShadQuestionnaireItem].
class ShadQuestionnaireChoices extends StatelessWidget {
  const ShadQuestionnaireChoices({
    super.key,
    required this.children,
    this.gap = 8.0,
  });

  /// Choice cards and optional freeform input.
  final List<Widget> children;

  /// Vertical gap between options (defaults to `8.0`).
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: children,
    );
  }
}

/// Selectable answer option inside [ShadQuestionnaireChoices].
///
/// Renders as a radio option in single-choice items or a checkbox option when
/// the enclosing [ShadQuestionnaireItem] has `multiple: true`, along with an
/// optional [description] and [ShadKbd] keyboard shortcut badge.
class ShadQuestionnaireChoice extends StatelessWidget {
  const ShadQuestionnaireChoice({
    super.key,
    required this.value,
    this.label,
    this.description,
    this.shortcut,
    this.disabled = false,
    this.checked,
    this.defaultChecked = false,
    this.onChanged,
    this.child,
    this.focusNode,
  }) : assert(
          label != null || child != null,
          'Provide either label or child.',
        );

  /// Submitted value for this choice.
  final String value;

  /// Primary label text.
  final String? label;

  /// Optional secondary supporting description below [label].
  final String? description;

  /// Optional explicit shortcut badge override (e.g., `'1'` or `'A'`).
  final String? shortcut;

  /// Disables selection and skips automatic shortcut assignment.
  final bool disabled;

  /// Optional controlled checked override.
  final bool? checked;

  /// Initial checked state used when initializing uncontrolled answers.
  final bool defaultChecked;

  /// Optional callback invoked when this choice's selection changes.
  final ValueChanged<bool>? onChanged;

  /// Custom body widget replacing [label] / [description].
  final Widget? child;

  /// Optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final rootScope = ShadQuestionnaire.of(context);
    final itemScope = _ShadQuestionnaireItemScope.maybeOf(context);
    final itemId = itemScope?.itemId ?? '';
    final multiple = itemScope?.multiple ?? false;
    final itemInvalid = itemScope?.invalid ?? false;
    final effectiveDisabled = disabled || (itemScope?.disabled ?? false);

    final isSelected = checked ??
        rootScope._state._isChoiceSelected(itemId, value, multiple);
    final assignedShortcut = effectiveDisabled
        ? null
        : (shortcut ?? itemScope?.shortcutMap[value]);

    void handleTap() {
      if (effectiveDisabled) return;
      rootScope._state._selectChoice(itemId, value, multiple);
      onChanged?.call(multiple ? !isSelected : true);
    }

    return ShadInteractive(
      enabled: !effectiveDisabled,
      onTap: handleTap,
      focusNode: focusNode,
      activateOnEnter: false,
      semanticLabel: label,
      semanticChecked: isSelected,
      semanticSelected: isSelected,
      builder: (context, state) {
        final borderColor = itemInvalid
            ? theme.colors.destructive
            : isSelected
                ? theme.colors.primary
                : state.hovered
                    ? theme.colors.ring
                    : theme.colors.border;

        final bgColor = isSelected
            ? theme.colors.accent.withValues(alpha: 0.7)
            : state.hovered
                ? theme.colors.accent.withValues(alpha: 0.45)
                : theme.colors.background;

        Widget indicator;
        if (multiple) {
          indicator = AnimatedContainer(
            duration: theme.animationDuration,
            width: 16.0,
            height: 16.0,
            decoration: BoxDecoration(
              color: isSelected ? theme.colors.primary : theme.colors.background,
              borderRadius: theme.radii.borderRadiusXs,
              border: Border.all(
                color: isSelected
                    ? theme.colors.primary
                    : itemInvalid
                        ? theme.colors.destructive
                        : theme.colors.input,
                width: 1.25,
              ),
            ),
            child: isSelected
                ? Center(
                    child: ShadIcon(
                      ShadIconData.check,
                      size: 11.0,
                      strokeWidth: 2.6,
                      color: theme.colors.primaryForeground,
                    ),
                  )
                : null,
          );
        } else {
          indicator = AnimatedContainer(
            duration: theme.animationDuration,
            width: 16.0,
            height: 16.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colors.background,
              border: Border.all(
                color: isSelected
                    ? theme.colors.primary
                    : itemInvalid
                        ? theme.colors.destructive
                        : theme.colors.input,
                width: isSelected ? 1.5 : 1.25,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 8.0,
                      height: 8.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colors.primary,
                      ),
                    ),
                  )
                : null,
          );
        }

        final Widget body = child ??
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2.0,
              children: [
                Text(
                  label!,
                  style: theme.typography.resolve(
                    theme.typography.body.copyWith(fontWeight: FontWeight.w500),
                    color: theme.colors.foreground,
                  ),
                ),
                if (description != null)
                  Text(
                    description!,
                    style: theme.typography.resolve(
                      theme.typography.bodySm,
                      color: theme.colors.mutedForeground,
                    ),
                  ),
              ],
            );

        Widget card = AnimatedContainer(
          duration: theme.animationDuration,
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: theme.radii.borderRadiusMd,
            border: Border.all(color: borderColor),
            boxShadow: shadFocusRingShadows(
              theme,
              focused: state.focused,
              invalid: itemInvalid && state.focused,
            ),
          ),
          child: Row(
            crossAxisAlignment: description != null
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            spacing: 10.0,
            children: [
              Padding(
                padding: EdgeInsets.only(top: description != null ? 2.0 : 0.0),
                child: indicator,
              ),
              Expanded(child: body),
              if (assignedShortcut != null && assignedShortcut.isNotEmpty)
                ShadKbd(
                  text: assignedShortcut,
                  bordered: true,
                ),
            ],
          ),
        );

        if (state.disabled) {
          card = Opacity(opacity: 0.5, child: card);
        }

        return card;
      },
    );
  }
}

/// Freeform text answer input inside a [ShadQuestionnaireItem], wrapping
/// [ShadInput] and synchronizing directly with the enclosing step's answer
/// state.
class ShadQuestionnaireInput extends StatefulWidget {
  const ShadQuestionnaireInput({
    super.key,
    this.placeholder,
    this.label,
    this.semanticLabel,
    this.value,
    this.defaultValue,
    this.onChanged,
    this.disabled = false,
    this.keyboardType,
    this.controller,
    this.focusNode,
    this.autofocus = false,
  });

  /// Hint text displayed when empty.
  final String? placeholder;

  /// Optional visible label rendered above the input.
  final String? label;

  /// Accessible name for screen readers (recommended when [label] is omitted).
  final String? semanticLabel;

  /// Optional controlled text value.
  final String? value;

  /// Initial uncontrolled freeform text value.
  final String? defaultValue;

  /// Called whenever the user edits the freeform answer.
  final ValueChanged<String>? onChanged;

  /// Disables text input when `true`.
  final bool disabled;

  /// Soft keyboard type hint.
  final TextInputType? keyboardType;

  /// Optional external [TextEditingController].
  final TextEditingController? controller;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Requests focus on mount when `true`.
  final bool autofocus;

  @override
  State<ShadQuestionnaireInput> createState() => _ShadQuestionnaireInputState();
}

class _ShadQuestionnaireInputState extends State<ShadQuestionnaireInput> {
  TextEditingController? _internalController;
  bool _initializedFromScope = false;

  TextEditingController get _effectiveController =>
      widget.controller ?? (_internalController ??= TextEditingController());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncControllerFromScope();
  }

  @override
  void didUpdateWidget(ShadQuestionnaireInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != null && _effectiveController.text != widget.value) {
      _effectiveController.value = TextEditingValue(
        text: widget.value!,
        selection: TextSelection.collapsed(offset: widget.value!.length),
      );
    }
  }

  void _syncControllerFromScope() {
    final rootScope = ShadQuestionnaire.maybeOf(context);
    final itemScope = _ShadQuestionnaireItemScope.maybeOf(context);
    if (rootScope == null || itemScope == null) return;

    final expected = widget.value ??
        rootScope._state._freeformValueFor(itemScope.itemId, itemScope.multiple);
    if (!_initializedFromScope) {
      _initializedFromScope = true;
      final initial = expected.isNotEmpty ? expected : (widget.defaultValue ?? '');
      if (_effectiveController.text != initial) {
        _effectiveController.text = initial;
      }
    } else if (_effectiveController.text != expected) {
      // Sync when a fixed choice or reset clears freeform text.
      _effectiveController.value = TextEditingValue(
        text: expected,
        selection: TextSelection.collapsed(offset: expected.length),
      );
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final rootScope = ShadQuestionnaire.of(context);
    final itemScope = _ShadQuestionnaireItemScope.maybeOf(context);
    final itemId = itemScope?.itemId ?? '';
    final multiple = itemScope?.multiple ?? false;
    final invalid = itemScope?.invalid ?? false;
    final effectiveDisabled = widget.disabled || (itemScope?.disabled ?? false);

    final input = ShadInput(
      controller: _effectiveController,
      placeholder: widget.placeholder,
      enabled: !effectiveDisabled,
      invalid: invalid,
      keyboardType: widget.keyboardType,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      semanticLabel: widget.semanticLabel ?? widget.label,
      onChanged: (text) {
        rootScope._state._setFreeformInput(itemId, text, multiple);
        widget.onChanged?.call(text);
      },
      onSubmitted: (text) {
        if (text.trim().isNotEmpty) {
          if (rootScope.isLast) {
            rootScope.submit();
          } else {
            rootScope.next();
          }
        }
      },
    );

    if (widget.label == null) {
      return input;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6.0,
      children: [
        Text(
          widget.label!,
          style: theme.typography.resolve(
            theme.typography.label,
            color: theme.colors.foreground,
          ),
        ),
        input,
      ],
    );
  }
}

/// Displays validation error feedback inside a [ShadQuestionnaireItem].
///
/// Remains hidden until its item fails validation or is explicitly marked
/// `invalid: true`.
class ShadQuestionnaireError extends StatelessWidget {
  const ShadQuestionnaireError({
    super.key,
    this.text,
    this.child,
    this.style,
  }) : assert(
          text == null || child == null,
          'Provide either text or child, not both.',
        );

  /// Optional custom error message overriding the item's validation message.
  final String? text;

  /// Optional custom error widget.
  final Widget? child;

  /// Optional text style override.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final itemScope = _ShadQuestionnaireItemScope.maybeOf(context);
    if (itemScope == null || !itemScope.invalid) {
      return const SizedBox.shrink();
    }

    final resolvedText =
        text ?? itemScope.errorMessage ?? 'Please select an answer to continue.';
    final effectiveStyle = theme.typography
        .resolve(theme.typography.bodySm, color: theme.colors.destructive)
        .merge(style);

    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 6.0,
        children: [
          ShadIcon(
            ShadIconData.alertCircle,
            size: 14.0,
            color: theme.colors.destructive,
          ),
          Expanded(
            child: DefaultTextStyle(
              style: effectiveStyle,
              child: child ?? Text(resolvedText),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal action container for [ShadQuestionnairePrevious],
/// [ShadQuestionnaireSkip], [ShadQuestionnaireNext], and
/// [ShadQuestionnaireSubmit], matching shadcn/ui `QuestionnaireActions`.
class ShadQuestionnaireActions extends StatelessWidget {
  const ShadQuestionnaireActions({
    super.key,
    required this.children,
    this.gap = 8.0,
    this.mainAxisAlignment = MainAxisAlignment.end,
    this.alignPreviousToStart = true,
  });

  /// Navigation action buttons.
  final List<Widget> children;

  /// Spacing between buttons (defaults to `8.0`).
  final double gap;

  /// Main axis alignment for trailing buttons.
  final MainAxisAlignment mainAxisAlignment;

  /// Pushes [ShadQuestionnairePrevious] to inline-start and remaining actions
  /// to inline-end when `true`.
  final bool alignPreviousToStart;

  @override
  Widget build(BuildContext context) {
    final scope = ShadQuestionnaire.maybeOf(context);

    if (alignPreviousToStart) {
      final hasVisiblePrevious = scope != null &&
          !scope.isFirst &&
          children.any((w) => w is ShadQuestionnairePrevious);
      if (hasVisiblePrevious) {
        final prevWidgets =
            children.whereType<ShadQuestionnairePrevious>().toList();
        final otherWidgets =
            children.where((w) => w is! ShadQuestionnairePrevious).toList();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ...prevWidgets,
            const Spacer(),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: gap,
              children: otherWidgets,
            ),
          ],
        );
      }
    }

    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: gap,
      children: children,
    );
  }
}

/// Navigates to the previous enabled step in [ShadQuestionnaire].
/// Hidden on the first step.
class ShadQuestionnairePrevious extends StatelessWidget {
  const ShadQuestionnairePrevious({
    super.key,
    this.label = 'Previous',
    this.child,
    this.variant = ShadButtonVariant.outline,
    this.size = ShadButtonSize.defaultSize,
    this.disabled = false,
    this.onPressed,
  });

  final String label;
  final Widget? child;
  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final bool disabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scope = ShadQuestionnaire.of(context);
    if (scope.isFirst) {
      return const SizedBox.shrink();
    }

    return ShadButton(
      variant: variant,
      size: size,
      disabled: disabled,
      onPressed: disabled
          ? null
          : () {
              onPressed?.call();
              scope.previous();
            },
      child: child ?? Text(label),
    );
  }
}

/// Validates the active step and advances to the next enabled step in
/// [ShadQuestionnaire]. Hidden on the last step.
class ShadQuestionnaireNext extends StatelessWidget {
  const ShadQuestionnaireNext({
    super.key,
    this.label = 'Next',
    this.child,
    this.variant = ShadButtonVariant.defaultVariant,
    this.size = ShadButtonSize.defaultSize,
    this.disabled = false,
    this.onPressed,
  });

  final String label;
  final Widget? child;
  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final bool disabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scope = ShadQuestionnaire.of(context);
    if (scope.isLast) {
      return const SizedBox.shrink();
    }

    return ShadButton(
      variant: variant,
      size: size,
      disabled: disabled,
      onPressed: disabled
          ? null
          : () {
              onPressed?.call();
              scope.next();
            },
      child: child ?? Text(label),
    );
  }
}

/// Explicitly skips the active optional step in [ShadQuestionnaire], marking
/// its status as [ShadQuestionnaireItemStatus.skipped] and advancing when
/// applicable. Hidden when the active step is required or `skippable: false`.
class ShadQuestionnaireSkip extends StatelessWidget {
  const ShadQuestionnaireSkip({
    super.key,
    this.label = 'Skip',
    this.child,
    this.variant = ShadButtonVariant.ghost,
    this.size = ShadButtonSize.defaultSize,
    this.disabled = false,
    this.onPressed,
  });

  final String label;
  final Widget? child;
  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final bool disabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scope = ShadQuestionnaire.of(context);
    if (!scope.activeIsSkippable) {
      return const SizedBox.shrink();
    }

    return ShadButton(
      variant: variant,
      size: size,
      disabled: disabled,
      onPressed: disabled
          ? null
          : () {
              onPressed?.call();
              scope.skip();
            },
      child: child ?? Text(label),
    );
  }
}

/// Validates all enabled steps and submits the [ShadQuestionnaire].
/// Visible only on the last enabled step.
class ShadQuestionnaireSubmit extends StatelessWidget {
  const ShadQuestionnaireSubmit({
    super.key,
    this.label = 'Submit',
    this.child,
    this.variant = ShadButtonVariant.defaultVariant,
    this.size = ShadButtonSize.defaultSize,
    this.disabled = false,
    this.onPressed,
  });

  final String label;
  final Widget? child;
  final ShadButtonVariant variant;
  final ShadButtonSize size;
  final bool disabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scope = ShadQuestionnaire.of(context);
    if (!scope.isLast) {
      return const SizedBox.shrink();
    }

    return ShadButton(
      variant: variant,
      size: size,
      disabled: disabled,
      onPressed: disabled
          ? null
          : () {
              onPressed?.call();
              scope.submit();
            },
      child: child ?? Text(label),
    );
  }
}
