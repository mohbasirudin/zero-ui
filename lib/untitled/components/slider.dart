import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';

/// Where a [UuiSlider] shows the thumb value.
enum UuiSliderLabelPosition {
  /// Hidden.
  none,

  /// Below the thumb.
  bottom,

  /// In a floating bubble above the thumb.
  topFloating,
}

/// Untitled UI `Slider`. Pass one value for a single thumb or two for a
/// range.
///
/// Supports dragging, tapping the track, and keyboard control (arrow keys,
/// Page Up/Down, Home, End) on the focused thumb.
class UuiSlider extends StatefulWidget {
  const UuiSlider({
    super.key,
    required this.values,
    this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.labelPosition = UuiSliderLabelPosition.none,
    this.labelFormatter,
    this.isDisabled = false,
    this.semanticLabel,
  }) : assert(values.length == 1 || values.length == 2);

  /// One value (single thumb) or two values (range).
  final List<double> values;
  final ValueChanged<List<double>>? onChanged;
  final ValueChanged<List<double>>? onChangeEnd;
  final double min;
  final double max;
  final double step;
  final UuiSliderLabelPosition labelPosition;

  /// Formats the thumb label. Defaults to a percentage of the range.
  final String Function(double value)? labelFormatter;
  final bool isDisabled;
  final String? semanticLabel;

  @override
  State<UuiSlider> createState() => _UuiSliderState();
}

class _UuiSliderState extends State<UuiSlider> {
  late final List<FocusNode> _nodes = [
    FocusNode(debugLabel: 'UuiSlider thumb 0'),
    FocusNode(debugLabel: 'UuiSlider thumb 1'),
  ];
  int? _active;
  final List<bool> _focused = [false, false];

  bool get _enabled => !widget.isDisabled && widget.onChanged != null;

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  double _fraction(double v) {
    final span = widget.max - widget.min;
    return span <= 0 ? 0 : ((v - widget.min) / span).clamp(0.0, 1.0);
  }

  double _snap(double v) {
    final s = widget.step;
    var r = s > 0 ? widget.min + ((v - widget.min) / s).round() * s : v;
    r = r.clamp(widget.min, widget.max);
    return r;
  }

  String _label(double v) =>
      widget.labelFormatter?.call(v) ?? '${(_fraction(v) * 100).round()}%';

  void _update(int index, double value) {
    final next = [...widget.values];
    value = _snap(value);
    if (next.length == 2) {
      value = index == 0
          ? value.clamp(widget.min, next[1])
          : value.clamp(next[0], widget.max);
    }
    if (next[index] == value) return;
    next[index] = value;
    widget.onChanged?.call(next);
  }

  int _nearest(double value) {
    if (widget.values.length == 1) return 0;
    final d0 = (widget.values[0] - value).abs();
    final d1 = (widget.values[1] - value).abs();
    if (d0 == d1) return value < widget.values[0] ? 0 : 1;
    return d0 < d1 ? 0 : 1;
  }

  double _valueAt(double dx, double width) =>
      widget.min + (dx / width).clamp(0.0, 1.0) * (widget.max - widget.min);

  KeyEventResult _onKey(int index, KeyEvent event) {
    if (!_enabled || event is KeyUpEvent) return KeyEventResult.ignored;
    final v = widget.values[index];
    final big = (widget.max - widget.min) / 10;
    final step = widget.step > 0
        ? widget.step
        : (widget.max - widget.min) / 100;
    final k = event.logicalKey;
    double? next;
    if (k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowUp) {
      next = v + step;
    } else if (k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowDown) {
      next = v - step;
    } else if (k == LogicalKeyboardKey.pageUp) {
      next = v + big;
    } else if (k == LogicalKeyboardKey.pageDown) {
      next = v - big;
    } else if (k == LogicalKeyboardKey.home) {
      next = widget.min;
    } else if (k == LogicalKeyboardKey.end) {
      next = widget.max;
    }
    if (next == null) return KeyEventResult.ignored;
    _update(index, next);
    widget.onChangeEnd?.call(widget.values);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final values = widget.values;

    Widget slider = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 320.0;
        final f0 = values.length == 1 ? 0.0 : _fraction(values[0]);
        final f1 = values.length == 1
            ? _fraction(values[0])
            : _fraction(values[1]);

        Widget thumb(int index) {
          final v = values[index];
          final x = _fraction(v) * width;
          final focusVisible = uuiFocusVisible(_focused[index]);
          Widget label = const SizedBox.shrink();
          switch (widget.labelPosition) {
            case UuiSliderLabelPosition.none:
              break;
            case UuiSliderLabelPosition.bottom:
              label = Positioned(
                top: 32,
                left: 12,
                child: FractionalTranslation(
                  translation: const Offset(-0.5, 0),
                  child: Text(
                    _label(v),
                    softWrap: false,
                    style: t.md.medium.withColor(c.textPrimary),
                  ),
                ),
              );
            case UuiSliderLabelPosition.topFloating:
              label = Positioned(
                bottom: 32,
                left: 12,
                child: FractionalTranslation(
                  translation: const Offset(-0.5, 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.bgPrimary,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: c.borderSecondaryAlt),
                      boxShadow: UuiShadows.lg,
                    ),
                    child: Text(
                      _label(v),
                      softWrap: false,
                      style: t.xs.semibold.withColor(c.textSecondary),
                    ),
                  ),
                ),
              );
          }
          return Positioned(
            left: x - 12,
            top: 0,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Semantics(
                  slider: true,
                  label: widget.semanticLabel,
                  value: _label(v),
                  enabled: _enabled,
                  child: Focus(
                    focusNode: _nodes[index],
                    canRequestFocus: _enabled,
                    onFocusChange: (f) => setState(() => _focused[index] = f),
                    onKeyEvent: (node, event) => _onKey(index, event),
                    child: MouseRegion(
                      cursor: !_enabled
                          ? SystemMouseCursors.forbidden
                          : _active == index
                          ? SystemMouseCursors.grabbing
                          : SystemMouseCursors.grab,
                      child: UuiFocusOutline(
                        visible: focusVisible,
                        borderRadius: BorderRadius.circular(999),
                        color: c.focusRing,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: c.sliderHandleBg,
                            shape: BoxShape.circle,
                            boxShadow: UuiShadows.md,
                          ),
                          foregroundDecoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: c.sliderHandleBorder,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                label,
              ],
            ),
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: _enabled
              ? (d) {
                  final value = _valueAt(d.localPosition.dx, width);
                  final i = _nearest(value);
                  setState(() => _active = i);
                  _nodes[i].requestFocus();
                  _update(i, value);
                }
              : null,
          onHorizontalDragUpdate: _enabled
              ? (d) {
                  final i = _active;
                  if (i != null) {
                    _update(i, _valueAt(d.localPosition.dx, width));
                  }
                }
              : null,
          onHorizontalDragEnd: _enabled
              ? (_) {
                  setState(() => _active = null);
                  widget.onChangeEnd?.call(widget.values);
                }
              : null,
          onTapUp: _enabled
              ? (d) {
                  final value = _valueAt(d.localPosition.dx, width);
                  final i = _nearest(value);
                  _update(i, value);
                  widget.onChangeEnd?.call(widget.values);
                }
              : null,
          child: SizedBox(
            width: width,
            height: 24,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 8,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.bgQuaternary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Positioned(
                  left: f0 * width,
                  width: (f1 - f0) * width,
                  top: 8,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.bgBrandSolid,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                for (var i = 0; i < values.length; i++) thumb(i),
              ],
            ),
          ),
        );
      },
    );
    if (widget.isDisabled) slider = Opacity(opacity: 0.5, child: slider);
    return slider;
  }
}
