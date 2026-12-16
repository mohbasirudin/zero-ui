import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';

/// Orientation axis for [ShadSlider].
enum ShadSliderOrientation { horizontal, vertical }

/// An input where the user selects one or more values from within a given range,
/// matching the shadcn/ui `Slider` component.
///
/// Supports single-thumb, range (2-thumb), and arbitrary multi-thumb
/// `List<double>` values, controlled ([values]) and uncontrolled
/// ([defaultValues]) modes, horizontal and vertical orientations, drag and
/// tap-on-track gestures, keyboard arrow/PageUp/PageDown/Home/End navigation,
/// [disabled] state, and RTL horizontal mirroring.
class ShadSlider extends StatefulWidget {
  const ShadSlider({
    super.key,
    this.values,
    this.defaultValues,
    this.min = 0.0,
    this.max = 100.0,
    this.step = 1.0,
    this.orientation = ShadSliderOrientation.horizontal,
    this.disabled = false,
    this.onChanged,
    this.onChangeEnd,
    this.focusNode,
    this.semanticLabel,
    this.activeColor,
    this.trackColor,
    this.thumbColor,
    this.thumbSize = 16.0,
    this.trackThickness = 6.0,
  }) : assert(max >= min, 'max must be greater than or equal to min'),
       assert(step >= 0, 'step must be non-negative');

  /// Controlled thumb values. When non-null, the slider renders these values
  /// and notifies changes via [onChanged] and [onChangeEnd].
  final List<double>? values;

  /// Initial thumb values when uncontrolled (defaults to `[min]`).
  final List<double>? defaultValues;

  /// Minimum selectable value (defaults to `0.0`).
  final double min;

  /// Maximum selectable value (defaults to `100.0`).
  final double max;

  /// Increment step used for snapping and keyboard stepping (defaults to `1.0`).
  /// Set to `0` for continuous values.
  final double step;

  /// Orientation of the slider track (`horizontal` or `vertical`).
  final ShadSliderOrientation orientation;

  /// Disables pointer and keyboard interaction and renders at 50% opacity.
  final bool disabled;

  /// Called continuously as thumb values change via drag, tap, or keyboard.
  final ValueChanged<List<double>>? onChanged;

  /// Called when the user finishes interacting (drag end, track tap, or key step).
  final ValueChanged<List<double>>? onChangeEnd;

  /// Optional focus node attached to the primary (first) thumb.
  final FocusNode? focusNode;

  /// Accessible label for screen readers.
  final String? semanticLabel;

  /// Optional fill color for the active track range.
  final Color? activeColor;

  /// Optional background color for the inactive track.
  final Color? trackColor;

  /// Optional fill color for slider thumbs.
  final Color? thumbColor;

  /// Diameter of each circular thumb (defaults to `16.0`).
  final double thumbSize;

  /// Thickness of the track bar (defaults to `6.0`).
  final double trackThickness;

  @override
  State<ShadSlider> createState() => _ShadSliderState();
}

class _ShadSliderState extends State<ShadSlider> {
  static const double _defaultHorizontalLength = 200.0;
  static const double _defaultVerticalLength = 176.0;
  static const double _hitTargetCrossExtent = 24.0;

  late List<double> _internalValues;
  final List<FocusNode> _ownedFocusNodes = [];
  int? _activeThumbIndex;
  int? _hoveredThumbIndex;
  int? _focusedThumbIndex;

  bool get _isControlled => widget.values != null;

  List<double> get _rawValues {
    final source = _isControlled ? widget.values! : _internalValues;
    if (source.isEmpty) {
      return <double>[widget.min];
    }
    return source;
  }

  @override
  void initState() {
    super.initState();
    final initial =
        widget.values ?? widget.defaultValues ?? <double>[widget.min];
    _internalValues = initial.map(_snapToStep).toList();
    if (_internalValues.isEmpty) {
      _internalValues = <double>[widget.min];
    }
    _syncFocusNodes(_rawValues.length);
  }

  @override
  void didUpdateWidget(ShadSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.values != null && oldWidget.values == null) {
      _internalValues = widget.values!.map(_snapToStep).toList();
    }
    _syncFocusNodes(_rawValues.length);
  }

  @override
  void dispose() {
    for (final node in _ownedFocusNodes) {
      node.dispose();
    }
    _ownedFocusNodes.clear();
    super.dispose();
  }

  void _syncFocusNodes(int count) {
    final neededOwned = widget.focusNode != null
        ? math.max(0, count - 1)
        : count;
    while (_ownedFocusNodes.length < neededOwned) {
      _ownedFocusNodes.add(FocusNode());
    }
    while (_ownedFocusNodes.length > neededOwned) {
      _ownedFocusNodes.removeLast().dispose();
    }
  }

  FocusNode _focusNodeForIndex(int index) {
    if (widget.focusNode != null) {
      if (index == 0) return widget.focusNode!;
      return _ownedFocusNodes[index - 1];
    }
    return _ownedFocusNodes[index];
  }

  int _stepDecimals(double step) {
    if (step <= 0 || step == step.roundToDouble()) return 0;
    final str = step.toString();
    final dotIndex = str.indexOf('.');
    if (dotIndex == -1) return 0;
    return math.min(6, str.length - dotIndex - 1);
  }

  double _snapToStep(double raw) {
    final clamped = raw.clamp(widget.min, widget.max).toDouble();
    if (widget.step <= 0 || widget.max == widget.min) return clamped;
    final steps = ((clamped - widget.min) / widget.step).round();
    var snapped = widget.min + steps * widget.step;
    final decimals = _stepDecimals(widget.step);
    if (decimals > 0) {
      final factor = math.pow(10, decimals);
      snapped = (snapped * factor).round() / factor;
    }
    return snapped.clamp(widget.min, widget.max).toDouble();
  }

  double _fractionForValue(double value) {
    final span = widget.max - widget.min;
    if (span <= 0) return 0.0;
    return ((value - widget.min) / span).clamp(0.0, 1.0).toDouble();
  }

  double _valueForLocalPosition(
    Offset localPosition,
    double totalLength,
    bool isRtl,
  ) {
    final usable = math.max(1.0, totalLength - widget.thumbSize);
    final halfThumb = widget.thumbSize / 2.0;
    double fraction;
    if (widget.orientation == ShadSliderOrientation.horizontal) {
      final raw = ((localPosition.dx - halfThumb) / usable).clamp(0.0, 1.0);
      fraction = isRtl ? 1.0 - raw : raw;
    } else {
      final raw = ((localPosition.dy - halfThumb) / usable).clamp(0.0, 1.0);
      fraction = 1.0 - raw;
    }
    final rawValue = widget.min + fraction * (widget.max - widget.min);
    return _snapToStep(rawValue);
  }

  int _nearestThumbIndex(double targetValue, List<double> current) {
    if (current.length <= 1) return 0;
    var bestIndex = 0;
    var bestDistance = (current[0] - targetValue).abs();
    for (var i = 1; i < current.length; i++) {
      final dist = (current[i] - targetValue).abs();
      if (dist < bestDistance ||
          (dist == bestDistance && targetValue >= current[i])) {
        bestDistance = dist;
        bestIndex = i;
      }
    }
    return bestIndex;
  }

  List<double>? _computeUpdatedValues(int index, double proposed) {
    final current = List<double>.from(_rawValues);
    if (index < 0 || index >= current.length) return null;
    final lowerBound = index > 0 ? current[index - 1] : widget.min;
    final upperBound = index < current.length - 1
        ? current[index + 1]
        : widget.max;
    final clamped = _snapToStep(proposed.clamp(lowerBound, upperBound));
    if (clamped == current[index]) return null;
    current[index] = clamped;
    return current;
  }

  void _emitChange(List<double> next, {bool isEnd = false}) {
    if (!_isControlled) {
      setState(() {
        _internalValues = List<double>.from(next);
      });
    }
    widget.onChanged?.call(List<double>.unmodifiable(next));
    if (isEnd) {
      widget.onChangeEnd?.call(List<double>.unmodifiable(next));
    }
  }

  void _handleTrackTap(Offset localPosition, double totalLength, bool isRtl) {
    if (widget.disabled) return;
    final targetValue = _valueForLocalPosition(
      localPosition,
      totalLength,
      isRtl,
    );
    final index = _nearestThumbIndex(targetValue, _rawValues);
    _focusNodeForIndex(index).requestFocus();
    final updated = _computeUpdatedValues(index, targetValue);
    if (updated != null) {
      _emitChange(updated, isEnd: true);
    } else {
      widget.onChangeEnd?.call(List<double>.unmodifiable(_rawValues));
    }
  }

  void _handleDragStart(Offset localPosition, double totalLength, bool isRtl) {
    if (widget.disabled) return;
    final targetValue = _valueForLocalPosition(
      localPosition,
      totalLength,
      isRtl,
    );
    final index = _nearestThumbIndex(targetValue, _rawValues);
    setState(() => _activeThumbIndex = index);
    _focusNodeForIndex(index).requestFocus();
    final updated = _computeUpdatedValues(index, targetValue);
    if (updated != null) {
      _emitChange(updated);
    }
  }

  void _handleDragUpdate(Offset localPosition, double totalLength, bool isRtl) {
    if (widget.disabled) return;
    final index = _activeThumbIndex ?? 0;
    final targetValue = _valueForLocalPosition(
      localPosition,
      totalLength,
      isRtl,
    );
    final updated = _computeUpdatedValues(index, targetValue);
    if (updated != null) {
      _emitChange(updated);
    }
  }

  void _handleDragEnd() {
    if (_activeThumbIndex == null) return;
    setState(() => _activeThumbIndex = null);
    if (!widget.disabled) {
      widget.onChangeEnd?.call(List<double>.unmodifiable(_rawValues));
    }
  }

  void _stepThumb(int index, double delta) {
    if (widget.disabled) return;
    final current = _rawValues;
    if (index < 0 || index >= current.length) return;
    final updated = _computeUpdatedValues(index, current[index] + delta);
    if (updated != null) {
      _emitChange(updated, isEnd: true);
    }
  }

  void _jumpThumb(int index, double target) {
    if (widget.disabled) return;
    final updated = _computeUpdatedValues(index, target);
    if (updated != null) {
      _emitChange(updated, isEnd: true);
    }
  }

  KeyEventResult _handleThumbKey(int index, KeyEvent event, bool isRtl) {
    if (widget.disabled) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    final stepSize = widget.step > 0
        ? widget.step
        : (widget.max - widget.min) / 100.0;
    final largeStep = stepSize * 10.0;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.arrowRight) {
      final delta =
          widget.orientation == ShadSliderOrientation.horizontal && isRtl
          ? -stepSize
          : stepSize;
      _stepThumb(index, delta);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      final delta =
          widget.orientation == ShadSliderOrientation.horizontal && isRtl
          ? stepSize
          : -stepSize;
      _stepThumb(index, delta);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _stepThumb(index, stepSize);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _stepThumb(index, -stepSize);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageUp) {
      _stepThumb(index, largeStep);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.pageDown) {
      _stepThumb(index, -largeStep);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      _jumpThumb(index, widget.min);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      _jumpThumb(index, widget.max);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final c = theme.colors;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final isHorizontal = widget.orientation == ShadSliderOrientation.horizontal;
    final values = _rawValues;
    _syncFocusNodes(values.length);

    final effectiveTrackColor = widget.trackColor ?? c.muted;
    final effectiveActiveColor = widget.activeColor ?? c.primary;
    final effectiveThumbColor = widget.thumbColor ?? c.background;
    final crossExtent = math.max(_hitTargetCrossExtent, widget.thumbSize);
    final stepSize = widget.step > 0
        ? widget.step
        : (widget.max - widget.min) / 100.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalLength = isHorizontal
            ? (constraints.hasBoundedWidth
                  ? constraints.maxWidth
                  : _defaultHorizontalLength)
            : (constraints.hasBoundedHeight
                  ? constraints.maxHeight
                  : _defaultVerticalLength);

        final usableLength = math.max(1.0, totalLength - widget.thumbSize);
        final halfThumb = widget.thumbSize / 2.0;

        final fractions = values.map(_fractionForValue).toList();
        final double startFrac;
        final double endFrac;
        if (fractions.length == 1) {
          startFrac = 0.0;
          endFrac = fractions[0];
        } else {
          startFrac = fractions.reduce(math.min);
          endFrac = fractions.reduce(math.max);
        }

        // Compute visual range positions in pixels.
        final double activeStartPx;
        final double activeEndPx;
        if (isHorizontal) {
          if (isRtl) {
            activeStartPx = halfThumb + (1.0 - endFrac) * usableLength;
            activeEndPx = halfThumb + (1.0 - startFrac) * usableLength;
          } else {
            activeStartPx = halfThumb + startFrac * usableLength;
            activeEndPx = halfThumb + endFrac * usableLength;
          }
        } else {
          activeStartPx = halfThumb + (1.0 - endFrac) * usableLength;
          activeEndPx = halfThumb + (1.0 - startFrac) * usableLength;
        }

        final trackOffset = (crossExtent - widget.trackThickness) / 2.0;
        final thumbCrossOffset = (crossExtent - widget.thumbSize) / 2.0;

        final stackChildren = <Widget>[
          // Inactive track
          Positioned(
            left: isHorizontal ? halfThumb : trackOffset,
            top: isHorizontal ? trackOffset : halfThumb,
            width: isHorizontal ? usableLength : widget.trackThickness,
            height: isHorizontal ? widget.trackThickness : usableLength,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: effectiveTrackColor,
                borderRadius: theme.radii.borderRadiusFull,
              ),
            ),
          ),
          // Active range bar
          Positioned(
            left: isHorizontal ? activeStartPx : trackOffset,
            top: isHorizontal ? trackOffset : activeStartPx,
            width: isHorizontal
                ? math.max(0.0, activeEndPx - activeStartPx)
                : widget.trackThickness,
            height: isHorizontal
                ? widget.trackThickness
                : math.max(0.0, activeEndPx - activeStartPx),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: effectiveActiveColor,
                borderRadius: theme.radii.borderRadiusFull,
              ),
            ),
          ),
        ];

        // Thumbs
        for (var i = 0; i < values.length; i++) {
          final frac = fractions[i];
          final centerMain = isHorizontal
              ? halfThumb + (isRtl ? (1.0 - frac) : frac) * usableLength
              : halfThumb + (1.0 - frac) * usableLength;
          final showRing =
              !widget.disabled &&
              (_activeThumbIndex == i ||
                  _focusedThumbIndex == i ||
                  _hoveredThumbIndex == i);

          final val = values[i];
          final increasedVal = _snapToStep(val + stepSize);
          final decreasedVal = _snapToStep(val - stepSize);

          stackChildren.add(
            Positioned(
              left: isHorizontal ? centerMain - halfThumb : thumbCrossOffset,
              top: isHorizontal ? thumbCrossOffset : centerMain - halfThumb,
              width: widget.thumbSize,
              height: widget.thumbSize,
              child: Semantics(
                slider: true,
                enabled: !widget.disabled,
                label: widget.semanticLabel,
                value: val.toString(),
                increasedValue: increasedVal.toString(),
                decreasedValue: decreasedVal.toString(),
                onIncrease: widget.disabled
                    ? null
                    : () => _stepThumb(i, stepSize),
                onDecrease: widget.disabled
                    ? null
                    : () => _stepThumb(i, -stepSize),
                child: Focus(
                  focusNode: _focusNodeForIndex(i),
                  canRequestFocus: !widget.disabled,
                  onFocusChange: (focused) {
                    if (focused) {
                      setState(() => _focusedThumbIndex = i);
                    } else if (_focusedThumbIndex == i) {
                      setState(() => _focusedThumbIndex = null);
                    }
                  },
                  onKeyEvent: (node, event) => _handleThumbKey(i, event, isRtl),
                  child: MouseRegion(
                    cursor: widget.disabled
                        ? SystemMouseCursors.basic
                        : (_activeThumbIndex == i
                              ? SystemMouseCursors.grabbing
                              : SystemMouseCursors.grab),
                    onEnter: (_) => setState(() => _hoveredThumbIndex = i),
                    onExit: (_) {
                      if (_hoveredThumbIndex == i) {
                        setState(() => _hoveredThumbIndex = null);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: effectiveThumbColor,
                        border: Border.all(
                          color: effectiveActiveColor,
                          width: 1.5,
                        ),
                        boxShadow: shadFocusRingShadows(
                          theme,
                          focused: showRing,
                          baseShadows: theme.shadows.sm,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        Widget sliderBody = SizedBox(
          width: isHorizontal ? totalLength : crossExtent,
          height: isHorizontal ? crossExtent : totalLength,
          child: Stack(clipBehavior: Clip.none, children: stackChildren),
        );

        if (widget.disabled) {
          sliderBody = Opacity(opacity: 0.5, child: sliderBody);
        }

        return MouseRegion(
          cursor: widget.disabled
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: widget.disabled
                ? null
                : (details) => _handleTrackTap(
                    details.localPosition,
                    totalLength,
                    isRtl,
                  ),
            onHorizontalDragStart: (!widget.disabled && isHorizontal)
                ? (details) => _handleDragStart(
                    details.localPosition,
                    totalLength,
                    isRtl,
                  )
                : null,
            onHorizontalDragUpdate: (!widget.disabled && isHorizontal)
                ? (details) => _handleDragUpdate(
                    details.localPosition,
                    totalLength,
                    isRtl,
                  )
                : null,
            onHorizontalDragEnd: (!widget.disabled && isHorizontal)
                ? (_) => _handleDragEnd()
                : null,
            onHorizontalDragCancel: (!widget.disabled && isHorizontal)
                ? _handleDragEnd
                : null,
            onVerticalDragStart: (!widget.disabled && !isHorizontal)
                ? (details) => _handleDragStart(
                    details.localPosition,
                    totalLength,
                    isRtl,
                  )
                : null,
            onVerticalDragUpdate: (!widget.disabled && !isHorizontal)
                ? (details) => _handleDragUpdate(
                    details.localPosition,
                    totalLength,
                    isRtl,
                  )
                : null,
            onVerticalDragEnd: (!widget.disabled && !isHorizontal)
                ? (_) => _handleDragEnd()
                : null,
            onVerticalDragCancel: (!widget.disabled && !isHorizontal)
                ? _handleDragEnd
                : null,
            child: sliderBody,
          ),
        );
      },
    );
  }
}
