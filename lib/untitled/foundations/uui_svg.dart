import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Parses SVG path data (`d` attribute) into a Flutter [Path].
///
/// Supports every SVG path command (`M L H V C S Q T A Z`, absolute and
/// relative), implicit command repetition, and compact number syntax such as
/// `1.5.5` or `-3.5-3.5`. Results are cached because Untitled UI icons and
/// logos are drawn from constant path strings.
Path uuiParseSvgPath(String data) {
  final cached = _cache[data];
  if (cached != null) return cached;
  final path = _SvgPathParser(data).parse();
  if (_cache.length > 512) _cache.clear();
  _cache[data] = path;
  return path;
}

final Map<String, Path> _cache = <String, Path>{};

class _SvgPathParser {
  _SvgPathParser(this.src);

  final String src;
  int _i = 0;
  final Path _path = Path();
  double _x = 0, _y = 0;
  double _startX = 0, _startY = 0;
  double _ctrlX = 0, _ctrlY = 0;
  String _lastCommand = '';

  bool get _done => _i >= src.length;

  void _skipSeparators() {
    while (!_done) {
      final c = src.codeUnitAt(_i);
      if (c == 0x20 || c == 0x2C || c == 0x09 || c == 0x0A || c == 0x0D) {
        _i++;
      } else {
        break;
      }
    }
  }

  bool _isCommand(int c) {
    const commands = 'MmLlHhVvCcSsQqTtAaZz';
    return commands.codeUnits.contains(c);
  }

  bool _hasNumber() {
    _skipSeparators();
    if (_done) return false;
    final c = src.codeUnitAt(_i);
    return (c >= 0x30 && c <= 0x39) || c == 0x2D || c == 0x2B || c == 0x2E;
  }

  double _number() {
    _skipSeparators();
    final start = _i;
    if (!_done && (src[_i] == '-' || src[_i] == '+')) _i++;
    var sawDot = false;
    var sawExp = false;
    while (!_done) {
      final ch = src[_i];
      final c = ch.codeUnitAt(0);
      if (c >= 0x30 && c <= 0x39) {
        _i++;
      } else if (ch == '.' && !sawDot && !sawExp) {
        sawDot = true;
        _i++;
      } else if ((ch == 'e' || ch == 'E') && !sawExp) {
        sawExp = true;
        _i++;
        if (!_done && (src[_i] == '-' || src[_i] == '+')) _i++;
      } else {
        break;
      }
    }
    return double.parse(src.substring(start, _i));
  }

  /// Arc flags may be written without separators (e.g. `a1 1 0 01 2 2`).
  bool _flag() {
    _skipSeparators();
    final ch = src[_i];
    _i++;
    return ch == '1';
  }

  Path parse() {
    while (true) {
      _skipSeparators();
      if (_done) break;
      final c = src.codeUnitAt(_i);
      String command;
      if (_isCommand(c)) {
        command = src[_i];
        _i++;
      } else {
        // Implicit repetition; a repeated moveto becomes a lineto.
        command = _lastCommand == 'M'
            ? 'L'
            : _lastCommand == 'm'
            ? 'l'
            : _lastCommand;
        if (command.isEmpty) break;
      }
      _run(command);
      _lastCommand = command;
    }
    return _path;
  }

  void _run(String command) {
    final rel = command.toLowerCase() == command;
    switch (command.toUpperCase()) {
      case 'M':
        var x = _number(), y = _number();
        if (rel) {
          x += _x;
          y += _y;
        }
        _path.moveTo(x, y);
        _x = _startX = _ctrlX = x;
        _y = _startY = _ctrlY = y;
        while (_hasNumber()) {
          var lx = _number(), ly = _number();
          if (rel) {
            lx += _x;
            ly += _y;
          }
          _lineTo(lx, ly);
        }
      case 'L':
        do {
          var x = _number(), y = _number();
          if (rel) {
            x += _x;
            y += _y;
          }
          _lineTo(x, y);
        } while (_hasNumber());
      case 'H':
        do {
          var x = _number();
          if (rel) x += _x;
          _lineTo(x, _y);
        } while (_hasNumber());
      case 'V':
        do {
          var y = _number();
          if (rel) y += _y;
          _lineTo(_x, y);
        } while (_hasNumber());
      case 'C':
        do {
          var x1 = _number(), y1 = _number();
          var x2 = _number(), y2 = _number();
          var x = _number(), y = _number();
          if (rel) {
            x1 += _x;
            y1 += _y;
            x2 += _x;
            y2 += _y;
            x += _x;
            y += _y;
          }
          _path.cubicTo(x1, y1, x2, y2, x, y);
          _ctrlX = x2;
          _ctrlY = y2;
          _x = x;
          _y = y;
        } while (_hasNumber());
      case 'S':
        do {
          final reflect = 'CcSs'.contains(_lastCommand);
          final x1 = reflect ? 2 * _x - _ctrlX : _x;
          final y1 = reflect ? 2 * _y - _ctrlY : _y;
          var x2 = _number(), y2 = _number();
          var x = _number(), y = _number();
          if (rel) {
            x2 += _x;
            y2 += _y;
            x += _x;
            y += _y;
          }
          _path.cubicTo(x1, y1, x2, y2, x, y);
          _ctrlX = x2;
          _ctrlY = y2;
          _x = x;
          _y = y;
          _lastCommand = 'S';
        } while (_hasNumber());
      case 'Q':
        do {
          var x1 = _number(), y1 = _number();
          var x = _number(), y = _number();
          if (rel) {
            x1 += _x;
            y1 += _y;
            x += _x;
            y += _y;
          }
          _path.quadraticBezierTo(x1, y1, x, y);
          _ctrlX = x1;
          _ctrlY = y1;
          _x = x;
          _y = y;
        } while (_hasNumber());
      case 'T':
        do {
          final reflect = 'QqTt'.contains(_lastCommand);
          final x1 = reflect ? 2 * _x - _ctrlX : _x;
          final y1 = reflect ? 2 * _y - _ctrlY : _y;
          var x = _number(), y = _number();
          if (rel) {
            x += _x;
            y += _y;
          }
          _path.quadraticBezierTo(x1, y1, x, y);
          _ctrlX = x1;
          _ctrlY = y1;
          _x = x;
          _y = y;
          _lastCommand = 'T';
        } while (_hasNumber());
      case 'A':
        do {
          final rx = _number().abs(), ry = _number().abs();
          final rotation = _number();
          final largeArc = _flag();
          final sweep = _flag();
          var x = _number(), y = _number();
          if (rel) {
            x += _x;
            y += _y;
          }
          if (rx == 0 || ry == 0) {
            _path.lineTo(x, y);
          } else {
            _path.arcToPoint(
              Offset(x, y),
              radius: Radius.elliptical(rx, ry),
              rotation: rotation,
              largeArc: largeArc,
              clockwise: sweep,
            );
          }
          _x = _ctrlX = x;
          _y = _ctrlY = y;
        } while (_hasNumber());
      case 'Z':
        _path.close();
        _x = _ctrlX = _startX;
        _y = _ctrlY = _startY;
    }
  }

  void _lineTo(double x, double y) {
    _path.lineTo(x, y);
    _x = _ctrlX = x;
    _y = _ctrlY = y;
  }
}

/// A drop shadow drawn beneath a [UuiSvgLayer] (SVG `feOffset` +
/// `feGaussianBlur` filters).
@immutable
class UuiSvgShadow {
  const UuiSvgShadow({
    required this.color,
    this.offset = Offset.zero,
    this.sigma = 0,
  });

  final Color color;
  final Offset offset;

  /// Gaussian blur standard deviation (`stdDeviation`).
  final double sigma;
}

/// One drawing layer of a [UuiSvg].
@immutable
class UuiSvgLayer {
  const UuiSvgLayer(
    this.d, {
    this.fill,
    this.stroke,
    this.strokeWidth = 0,
    this.opacity = 1.0,
    this.useCurrentColor = false,
    this.fillCurrent = false,
    this.strokeCurrent = false,
    this.evenOdd = false,
    this.gradient,
    this.gradientOnBounds = false,
    this.shadows = const [],
    this.roundJoins = true,
  });

  /// SVG path data.
  final String d;

  /// Fill color, or `null` for no fill.
  final Color? fill;

  /// Stroke color, or `null` for no stroke.
  final Color? stroke;
  final double strokeWidth;
  final double opacity;

  /// Paints with the widget's `color` (CSS `currentColor`): the stroke when
  /// [stroke] is set, otherwise the fill.
  final bool useCurrentColor;

  /// Fills with the widget's `color`.
  final bool fillCurrent;

  /// Strokes with the widget's `color`.
  final bool strokeCurrent;

  /// Uses the even-odd fill rule (`fill-rule="evenodd"`).
  final bool evenOdd;

  /// Optional fill gradient.
  final Gradient? gradient;

  /// Resolves [gradient] against the path bounds (`objectBoundingBox`)
  /// instead of the viewBox (`userSpaceOnUse`).
  final bool gradientOnBounds;

  /// Drop shadows painted under the layer.
  final List<UuiSvgShadow> shadows;

  /// Round stroke caps and joins (icons) instead of butt/miter (logos).
  final bool roundJoins;
}

/// Draws vector artwork described as [UuiSvgLayer]s inside a viewBox,
/// scaled to the widget size. Used for logos, illustrations, and badges.
class UuiSvg extends StatelessWidget {
  const UuiSvg({
    super.key,
    required this.layers,
    required this.viewBox,
    this.width,
    this.height,
    this.color,
    this.semanticLabel,
    this.fit = BoxFit.contain,
  });

  final List<UuiSvgLayer> layers;

  /// The SVG viewBox (`Rect.fromLTWH(minX, minY, width, height)`).
  final Rect viewBox;
  final double? width;
  final double? height;

  /// Color used for `currentColor` layers. Defaults to the ambient
  /// [IconTheme] color, then the [DefaultTextStyle] color.
  final Color? color;
  final String? semanticLabel;

  /// How the viewBox is scaled into the widget (`contain` or `fill`).
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final w =
        width ??
        (height != null
            ? height! * viewBox.width / viewBox.height
            : viewBox.width);
    final h = height ?? w * viewBox.height / viewBox.width;
    final current =
        color ??
        context.dependOnInheritedWidgetOfExactType<IconTheme>()?.data.color ??
        DefaultTextStyle.of(context).style.color ??
        const Color(0xFF000000);
    Widget result = SizedBox(
      width: w,
      height: h,
      child: CustomPaint(
        painter: _UuiSvgPainter(layers, viewBox, current, fit),
      ),
    );
    if (semanticLabel != null) {
      result = Semantics(label: semanticLabel, image: true, child: result);
    } else {
      result = ExcludeSemantics(child: result);
    }
    return result;
  }
}

class _UuiSvgPainter extends CustomPainter {
  _UuiSvgPainter(this.layers, this.viewBox, this.current, this.fit);

  final List<UuiSvgLayer> layers;
  final Rect viewBox;
  final Color current;
  final BoxFit fit;

  Color _alpha(Color c, double opacity) =>
      opacity >= 1 ? c : c.withValues(alpha: c.a * opacity);

  @override
  void paint(Canvas canvas, Size size) {
    if (viewBox.isEmpty) return;
    canvas.save();
    if (fit == BoxFit.fill) {
      canvas.scale(size.width / viewBox.width, size.height / viewBox.height);
    } else {
      final scale = math.min(
        size.width / viewBox.width,
        size.height / viewBox.height,
      );
      canvas.translate(
        (size.width - viewBox.width * scale) / 2,
        (size.height - viewBox.height * scale) / 2,
      );
      canvas.scale(scale);
    }
    canvas.translate(-viewBox.left, -viewBox.top);
    for (final layer in layers) {
      final drawPath = Path.from(
        uuiParseSvgPath(layer.d),
      )..fillType = layer.evenOdd ? PathFillType.evenOdd : PathFillType.nonZero;
      final fillCurrent =
          layer.fillCurrent || (layer.useCurrentColor && layer.stroke == null);
      final strokeCurrent =
          layer.strokeCurrent ||
          (layer.useCurrentColor && layer.stroke != null);
      final fillColor = fillCurrent ? current : layer.fill;
      final hasFill = fillColor != null || layer.gradient != null;

      for (final shadow in layer.shadows) {
        canvas.drawPath(
          drawPath.shift(shadow.offset),
          Paint()
            ..color = shadow.color
            ..maskFilter = shadow.sigma > 0
                ? MaskFilter.blur(BlurStyle.normal, shadow.sigma)
                : null,
        );
      }

      if (hasFill) {
        final paint = Paint()
          ..isAntiAlias = true
          ..style = PaintingStyle.fill;
        if (layer.gradient != null) {
          paint
            ..shader = layer.gradient!.createShader(
              layer.gradientOnBounds ? drawPath.getBounds() : viewBox,
            )
            ..color = Color.fromRGBO(0, 0, 0, layer.opacity);
        } else {
          paint.color = _alpha(fillColor!, layer.opacity);
        }
        canvas.drawPath(drawPath, paint);
      }
      final strokeColor = strokeCurrent ? current : layer.stroke;
      if (strokeColor != null && layer.strokeWidth > 0) {
        canvas.drawPath(
          drawPath,
          Paint()
            ..isAntiAlias = true
            ..style = PaintingStyle.stroke
            ..strokeWidth = layer.strokeWidth
            ..strokeCap = layer.roundJoins ? StrokeCap.round : StrokeCap.butt
            ..strokeJoin = layer.roundJoins
                ? StrokeJoin.round
                : StrokeJoin.miter
            ..color = _alpha(strokeColor, layer.opacity),
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_UuiSvgPainter old) =>
      !identical(old.layers, layers) ||
      old.viewBox != viewBox ||
      old.current != current ||
      old.fit != fit;
}
