import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/uui_theme.dart';

/// Error-correction level of a [UuiQrCode].
enum UuiQrErrorCorrection {
  /// Recovers ~7% of data.
  low(1),

  /// Recovers ~15% of data.
  medium(0),

  /// Recovers ~25% of data.
  quartile(3),

  /// Recovers ~30% of data.
  high(2);

  const UuiQrErrorCorrection(this._formatBits);
  final int _formatBits;
}

/// Size of a [UuiQrCode].
enum UuiQrCodeSize {
  /// 96px code with 8px padding.
  md(96, 8),

  /// 128px code with 12px padding.
  lg(128, 12);

  const UuiQrCodeSize(this.dimension, this.padding);

  /// Width and height of the code itself.
  final double dimension;

  /// Padding between the code and the corner frame handles.
  final double padding;
}

/// A QR code with Untitled UI corner frame handles.
///
/// The code is generated in pure Dart (byte mode, UTF-8, versions 1–40).
/// When [scanning] is true a brand-tinted scan gradient is drawn over the
/// lower half, matching the `GradientScan` decoration.
class UuiQrCode extends StatelessWidget {
  /// Creates a QR code encoding [value].
  const UuiQrCode({
    super.key,
    required this.value,
    this.size = UuiQrCodeSize.md,
    this.errorCorrection = UuiQrErrorCorrection.medium,
    this.foregroundColor = const Color(0xFF000000),
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.showFrame = true,
    this.scanning = false,
    this.semanticLabel,
  });

  /// The text to encode.
  final String value;

  /// The size of the code.
  final UuiQrCodeSize size;

  /// The error-correction level.
  final UuiQrErrorCorrection errorCorrection;

  /// Color of dark modules.
  final Color foregroundColor;

  /// Color of light modules (including the quiet zone).
  final Color backgroundColor;

  /// Whether to draw the four corner frame handles.
  final bool showFrame;

  /// Whether to draw the scan gradient overlay.
  final bool scanning;

  /// Accessibility label. Defaults to "QR code".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = UuiTheme.of(context).colors;
    final matrix = UuiQrMatrix.encode(value, errorCorrection: errorCorrection);
    final code = SizedBox.square(
      dimension: size.dimension,
      child: CustomPaint(
        painter: _QrPainter(matrix, foregroundColor, backgroundColor),
      ),
    );
    final handle = _QrFrameHandle(color: colors.borderBrandAlt);
    return Semantics(
      label: semanticLabel ?? 'QR code',
      image: true,
      child: Stack(
        children: [
          Padding(padding: EdgeInsets.all(size.padding), child: code),
          if (scanning)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: (size.dimension + size.padding * 2) / 2,
              child: UuiGradientScan(
                color: colors.borderBrand,
                fill: colors.bgBrandSolid,
              ),
            ),
          if (showFrame) ...[
            Positioned(top: 0, left: 0, child: handle),
            Positioned(
              top: 0,
              right: 0,
              child: RotatedBox(quarterTurns: 1, child: handle),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: RotatedBox(quarterTurns: 2, child: handle),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              child: RotatedBox(quarterTurns: 3, child: handle),
            ),
          ],
        ],
      ),
    );
  }
}

/// Brand-tinted scan line with a radial fade, used over a [UuiQrCode].
class UuiGradientScan extends StatelessWidget {
  /// Creates a scan gradient. Colors default to the theme's brand colors.
  const UuiGradientScan({super.key, this.color, this.fill});

  /// Color of the top border line.
  final Color? color;

  /// Base fill color (drawn at 10% opacity).
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final colors = UuiTheme.of(context).colors;
    return IgnorePointer(
      child: CustomPaint(
        painter: _ScanPainter(
          color ?? colors.borderBrand,
          fill ?? colors.bgBrandSolid,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _ScanPainter extends CustomPainter {
  _ScanPainter(this.line, this.fill);

  final Color line;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // radial-gradient(52.19% 100% at 50% 0%, #000 0%, transparent 95.31%)
    canvas.saveLayer(rect, Paint());
    canvas.drawRect(
      rect,
      Paint()..color = fill.withValues(alpha: fill.a * 0.1),
    );
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 1), Paint()..color = line);
    final rx = size.width * 0.5219;
    final ry = size.height;
    final center = Offset(size.width / 2, 0);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1, ry / math.max(rx, 0.001));
    final maskRect = Rect.fromCircle(center: Offset.zero, radius: rx);
    canvas.drawRect(
      Rect.fromLTWH(-center.dx, 0, size.width, rx),
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = const RadialGradient(
          colors: [Color(0xFF000000), Color(0x00000000)],
          stops: [0, 0.9531],
        ).createShader(maskRect),
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScanPainter old) => old.line != line || old.fill != fill;
}

class _QrFrameHandle extends StatelessWidget {
  const _QrFrameHandle({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(4)),
        border: Border(
          top: BorderSide(color: color, width: 2),
          left: BorderSide(color: color, width: 2),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.matrix, this.foreground, this.background);

  final UuiQrMatrix matrix;
  final Color foreground;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final n = matrix.size;
    final cell = math.min(size.width, size.height) / n;
    final origin = Offset(
      (size.width - cell * n) / 2,
      (size.height - cell * n) / 2,
    );
    final path = Path();
    for (var y = 0; y < n; y++) {
      var x = 0;
      while (x < n) {
        if (!matrix.isDark(x, y)) {
          x++;
          continue;
        }
        final start = x;
        while (x < n && matrix.isDark(x, y)) {
          x++;
        }
        // Slight vertical overlap avoids hairline seams between rows.
        path.addRect(
          Rect.fromLTWH(
            origin.dx + start * cell,
            origin.dy + y * cell,
            (x - start) * cell,
            cell + 0.01,
          ),
        );
      }
    }
    canvas.drawPath(path, Paint()..color = foreground);
  }

  @override
  bool shouldRepaint(_QrPainter old) =>
      old.matrix != matrix ||
      old.foreground != foreground ||
      old.background != background;
}

/// An encoded QR code symbol (without quiet zone).
///
/// Port of Project Nayuki's QR Code generator (MIT), byte mode only.
@immutable
class UuiQrMatrix {
  const UuiQrMatrix._(
    this.version,
    this.size,
    this.mask,
    this._modules,
    this._text,
    this._ecl,
  );

  /// Encodes [text] as UTF-8 bytes, choosing the smallest version that fits.
  ///
  /// The error-correction level is raised when it fits in the same version.
  /// Throws an [ArgumentError] when the data is too long.
  factory UuiQrMatrix.encode(
    String text, {
    UuiQrErrorCorrection errorCorrection = UuiQrErrorCorrection.medium,
    bool boostErrorCorrection = true,
    int? mask,
  }) {
    final bytes = utf8.encode(text);
    int? version;
    for (var v = 1; v <= 40; v++) {
      if (_dataBits(bytes.length, v) <=
          _numDataCodewords(v, errorCorrection) * 8) {
        version = v;
        break;
      }
    }
    if (version == null) {
      throw ArgumentError.value(text, 'text', 'Data too long for a QR code');
    }
    var ecl = errorCorrection;
    if (boostErrorCorrection) {
      for (final candidate in [
        UuiQrErrorCorrection.medium,
        UuiQrErrorCorrection.quartile,
        UuiQrErrorCorrection.high,
      ]) {
        if (candidate.index > ecl.index &&
            _dataBits(bytes.length, version) <=
                _numDataCodewords(version, candidate) * 8) {
          ecl = candidate;
        }
      }
    }

    // Build the bit stream.
    final bits = <int>[];
    void append(int value, int length) {
      for (var i = length - 1; i >= 0; i--) {
        bits.add((value >> i) & 1);
      }
    }

    append(0x4, 4);
    append(bytes.length, version <= 9 ? 8 : 16);
    for (final b in bytes) {
      append(b, 8);
    }
    final capacity = _numDataCodewords(version, ecl) * 8;
    append(0, math.min(4, capacity - bits.length));
    append(0, (8 - bits.length % 8) % 8);
    for (var pad = 0xEC; bits.length < capacity; pad ^= 0xEC ^ 0x11) {
      append(pad, 8);
    }
    final data = List<int>.filled(bits.length ~/ 8, 0);
    for (var i = 0; i < bits.length; i++) {
      data[i >> 3] |= bits[i] << (7 - (i & 7));
    }

    final builder = _QrBuilder(version, ecl);
    builder.drawFunctionPatterns();
    builder.drawCodewords(builder.addEccAndInterleave(data));
    final chosen = builder.applyBestMask(mask);
    return UuiQrMatrix._(
      version,
      builder.size,
      chosen,
      builder.modules,
      text,
      ecl,
    );
  }

  /// QR version (1–40).
  final int version;

  /// Number of modules per side.
  final int size;

  /// Mask pattern (0–7).
  final int mask;

  final List<List<bool>> _modules;
  final String _text;
  final UuiQrErrorCorrection _ecl;

  /// Whether the module at column [x], row [y] is dark.
  bool isDark(int x, int y) => _modules[y][x];

  @override
  bool operator ==(Object other) =>
      other is UuiQrMatrix &&
      other._text == _text &&
      other._ecl == _ecl &&
      other.mask == mask;

  @override
  int get hashCode => Object.hash(_text, _ecl, mask);

  static int _dataBits(int length, int version) =>
      4 + (version <= 9 ? 8 : 16) + length * 8;
}

const _eccCodewordsPerBlock = <List<int>>[
  // medium
  [
    -1,
    10,
    16,
    26,
    18,
    24,
    16,
    18,
    22,
    22,
    26,
    30,
    22,
    22,
    24,
    24,
    28,
    28,
    26,
    26,
    26,
    26,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
    28,
  ],
  // low
  [
    -1,
    7,
    10,
    15,
    20,
    26,
    18,
    20,
    24,
    30,
    18,
    20,
    24,
    26,
    30,
    22,
    24,
    28,
    30,
    28,
    28,
    28,
    28,
    30,
    30,
    26,
    28,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
  ],
  // high
  [
    -1,
    17,
    28,
    22,
    16,
    22,
    28,
    26,
    26,
    24,
    28,
    24,
    28,
    22,
    24,
    24,
    30,
    28,
    28,
    26,
    28,
    30,
    24,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
  ],
  // quartile
  [
    -1,
    13,
    22,
    18,
    26,
    18,
    24,
    18,
    22,
    20,
    24,
    28,
    26,
    24,
    20,
    30,
    24,
    28,
    28,
    26,
    30,
    28,
    30,
    30,
    30,
    30,
    28,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
    30,
  ],
];

const _numErrorCorrectionBlocks = <List<int>>[
  // medium
  [
    -1,
    1,
    1,
    1,
    2,
    2,
    4,
    4,
    4,
    5,
    5,
    5,
    8,
    9,
    9,
    10,
    10,
    11,
    13,
    14,
    16,
    17,
    17,
    18,
    20,
    21,
    23,
    25,
    26,
    28,
    29,
    31,
    33,
    35,
    37,
    38,
    40,
    43,
    45,
    47,
    49,
  ],
  // low
  [
    -1,
    1,
    1,
    1,
    1,
    1,
    2,
    2,
    2,
    2,
    4,
    4,
    4,
    4,
    4,
    6,
    6,
    6,
    6,
    7,
    8,
    8,
    9,
    9,
    10,
    12,
    12,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    19,
    20,
    21,
    22,
    24,
    25,
  ],
  // high
  [
    -1,
    1,
    1,
    2,
    4,
    4,
    4,
    5,
    6,
    8,
    8,
    11,
    11,
    16,
    16,
    18,
    16,
    19,
    21,
    25,
    25,
    25,
    34,
    30,
    32,
    35,
    37,
    40,
    42,
    45,
    48,
    51,
    54,
    57,
    60,
    63,
    66,
    70,
    74,
    77,
    81,
  ],
  // quartile
  [
    -1,
    1,
    1,
    2,
    2,
    4,
    4,
    6,
    6,
    8,
    8,
    8,
    10,
    12,
    16,
    12,
    17,
    16,
    18,
    21,
    20,
    23,
    23,
    25,
    27,
    29,
    34,
    34,
    35,
    38,
    40,
    43,
    45,
    48,
    51,
    53,
    56,
    59,
    62,
    65,
    68,
  ],
];

int _tableRow(UuiQrErrorCorrection ecl) => ecl._formatBits;

int _numRawDataModules(int ver) {
  var result = (16 * ver + 128) * ver + 64;
  if (ver >= 2) {
    final numAlign = ver ~/ 7 + 2;
    result -= (25 * numAlign - 10) * numAlign - 55;
    if (ver >= 7) result -= 36;
  }
  return result;
}

int _numDataCodewords(int ver, UuiQrErrorCorrection ecl) =>
    _numRawDataModules(ver) ~/ 8 -
    _eccCodewordsPerBlock[_tableRow(ecl)][ver] *
        _numErrorCorrectionBlocks[_tableRow(ecl)][ver];

int _gfMultiply(int x, int y) {
  var z = 0;
  for (var i = 7; i >= 0; i--) {
    z = (z << 1) ^ ((z >> 7) * 0x11D);
    z ^= ((y >> i) & 1) * x;
  }
  return z & 0xFF;
}

bool _bit(int x, int i) => ((x >> i) & 1) != 0;

class _QrBuilder {
  _QrBuilder(this.version, this.ecl)
    : size = version * 4 + 17,
      modules = List.generate(
        version * 4 + 17,
        (_) => List.filled(version * 4 + 17, false),
      ),
      isFunction = List.generate(
        version * 4 + 17,
        (_) => List.filled(version * 4 + 17, false),
      );

  final int version;
  final UuiQrErrorCorrection ecl;
  final int size;
  final List<List<bool>> modules;
  final List<List<bool>> isFunction;

  void _setFunction(int x, int y, bool dark) {
    modules[y][x] = dark;
    isFunction[y][x] = true;
  }

  void drawFunctionPatterns() {
    for (var i = 0; i < size; i++) {
      _setFunction(6, i, i.isEven);
      _setFunction(i, 6, i.isEven);
    }
    _drawFinder(3, 3);
    _drawFinder(size - 4, 3);
    _drawFinder(3, size - 4);
    final align = _alignmentPositions();
    final n = align.length;
    for (var i = 0; i < n; i++) {
      for (var j = 0; j < n; j++) {
        if ((i == 0 && j == 0) ||
            (i == 0 && j == n - 1) ||
            (i == n - 1 && j == 0)) {
          continue;
        }
        _drawAlignment(align[i], align[j]);
      }
    }
    drawFormatBits(0);
    _drawVersion();
  }

  List<int> _alignmentPositions() {
    if (version == 1) return const [];
    final numAlign = version ~/ 7 + 2;
    final step = (version * 8 + numAlign * 3 + 5) ~/ (numAlign * 4 - 4) * 2;
    final result = <int>[6];
    for (var pos = size - 7; result.length < numAlign; pos -= step) {
      result.insert(1, pos);
    }
    return result;
  }

  void _drawFinder(int x, int y) {
    for (var dy = -4; dy <= 4; dy++) {
      for (var dx = -4; dx <= 4; dx++) {
        final dist = math.max(dx.abs(), dy.abs());
        final xx = x + dx, yy = y + dy;
        if (xx >= 0 && xx < size && yy >= 0 && yy < size) {
          _setFunction(xx, yy, dist != 2 && dist != 4);
        }
      }
    }
  }

  void _drawAlignment(int x, int y) {
    for (var dy = -2; dy <= 2; dy++) {
      for (var dx = -2; dx <= 2; dx++) {
        _setFunction(x + dx, y + dy, math.max(dx.abs(), dy.abs()) != 1);
      }
    }
  }

  void drawFormatBits(int mask) {
    final data = ecl._formatBits << 3 | mask;
    var rem = data;
    for (var i = 0; i < 10; i++) {
      rem = (rem << 1) ^ ((rem >> 9) * 0x537);
    }
    final bits = (data << 10 | rem) ^ 0x5412;
    for (var i = 0; i <= 5; i++) {
      _setFunction(8, i, _bit(bits, i));
    }
    _setFunction(8, 7, _bit(bits, 6));
    _setFunction(8, 8, _bit(bits, 7));
    _setFunction(7, 8, _bit(bits, 8));
    for (var i = 9; i < 15; i++) {
      _setFunction(14 - i, 8, _bit(bits, i));
    }
    for (var i = 0; i < 8; i++) {
      _setFunction(size - 1 - i, 8, _bit(bits, i));
    }
    for (var i = 8; i < 15; i++) {
      _setFunction(8, size - 15 + i, _bit(bits, i));
    }
    _setFunction(8, size - 8, true);
  }

  void _drawVersion() {
    if (version < 7) return;
    var rem = version;
    for (var i = 0; i < 12; i++) {
      rem = (rem << 1) ^ ((rem >> 11) * 0x1F25);
    }
    final bits = version << 12 | rem;
    for (var i = 0; i < 18; i++) {
      final bit = _bit(bits, i);
      final a = size - 11 + i % 3, b = i ~/ 3;
      _setFunction(a, b, bit);
      _setFunction(b, a, bit);
    }
  }

  List<int> addEccAndInterleave(List<int> data) {
    final row = _tableRow(ecl);
    final numBlocks = _numErrorCorrectionBlocks[row][version];
    final blockEccLen = _eccCodewordsPerBlock[row][version];
    final rawCodewords = _numRawDataModules(version) ~/ 8;
    final numShortBlocks = numBlocks - rawCodewords % numBlocks;
    final shortBlockLen = rawCodewords ~/ numBlocks;

    final divisor = _rsDivisor(blockEccLen);
    final blocks = <List<int>>[];
    var k = 0;
    for (var i = 0; i < numBlocks; i++) {
      final len = shortBlockLen - blockEccLen + (i < numShortBlocks ? 0 : 1);
      final dat = data.sublist(k, k + len);
      k += len;
      final ecc = _rsRemainder(dat, divisor);
      blocks.add([...dat, if (i < numShortBlocks) 0, ...ecc]);
    }
    final result = <int>[];
    for (var i = 0; i < blocks[0].length; i++) {
      for (var j = 0; j < blocks.length; j++) {
        if (i != shortBlockLen - blockEccLen || j >= numShortBlocks) {
          result.add(blocks[j][i]);
        }
      }
    }
    return result;
  }

  static List<int> _rsDivisor(int degree) {
    final result = List<int>.filled(degree, 0);
    result[degree - 1] = 1;
    var root = 1;
    for (var i = 0; i < degree; i++) {
      for (var j = 0; j < degree; j++) {
        result[j] = _gfMultiply(result[j], root);
        if (j + 1 < degree) result[j] ^= result[j + 1];
      }
      root = _gfMultiply(root, 0x02);
    }
    return result;
  }

  static List<int> _rsRemainder(List<int> data, List<int> divisor) {
    final result = List<int>.filled(divisor.length, 0, growable: true);
    for (final b in data) {
      final factor = b ^ result[0];
      result.removeAt(0);
      result.add(0);
      for (var i = 0; i < result.length; i++) {
        result[i] ^= _gfMultiply(divisor[i], factor);
      }
    }
    return result;
  }

  void drawCodewords(List<int> data) {
    var i = 0;
    for (var right = size - 1; right >= 1; right -= 2) {
      if (right == 6) right = 5;
      for (var vert = 0; vert < size; vert++) {
        for (var j = 0; j < 2; j++) {
          final x = right - j;
          final upward = ((right + 1) & 2) == 0;
          final y = upward ? size - 1 - vert : vert;
          if (!isFunction[y][x] && i < data.length * 8) {
            modules[y][x] = _bit(data[i >> 3], 7 - (i & 7));
            i++;
          }
        }
      }
    }
  }

  void _applyMask(int mask) {
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final invert = switch (mask) {
          0 => (x + y) % 2 == 0,
          1 => y % 2 == 0,
          2 => x % 3 == 0,
          3 => (x + y) % 3 == 0,
          4 => (x ~/ 3 + y ~/ 2) % 2 == 0,
          5 => x * y % 2 + x * y % 3 == 0,
          6 => (x * y % 2 + x * y % 3) % 2 == 0,
          _ => ((x + y) % 2 + x * y % 3) % 2 == 0,
        };
        if (invert && !isFunction[y][x]) modules[y][x] = !modules[y][x];
      }
    }
  }

  int applyBestMask(int? forced) {
    var best = forced ?? 0;
    if (forced == null) {
      var minPenalty = 1 << 30;
      for (var m = 0; m < 8; m++) {
        _applyMask(m);
        drawFormatBits(m);
        final penalty = _penaltyScore();
        if (penalty < minPenalty) {
          best = m;
          minPenalty = penalty;
        }
        _applyMask(m);
      }
    }
    _applyMask(best);
    drawFormatBits(best);
    return best;
  }

  int _penaltyScore() {
    var result = 0;
    for (var pass = 0; pass < 2; pass++) {
      for (var a = 0; a < size; a++) {
        var runColor = false;
        var runLen = 0;
        final history = List<int>.filled(7, 0);
        for (var b = 0; b < size; b++) {
          final dark = pass == 0 ? modules[a][b] : modules[b][a];
          if (dark == runColor) {
            runLen++;
            if (runLen == 5) {
              result += 3;
            } else if (runLen > 5) {
              result++;
            }
          } else {
            _addHistory(runLen, history);
            if (!runColor) result += _countFinderPatterns(history) * 40;
            runColor = dark;
            runLen = 1;
          }
        }
        if (runColor) {
          _addHistory(runLen, history);
          runLen = 0;
        }
        runLen += size;
        _addHistory(runLen, history);
        result += _countFinderPatterns(history) * 40;
      }
    }
    var dark = 0;
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final c = modules[y][x];
        if (c) dark++;
        if (y < size - 1 &&
            x < size - 1 &&
            c == modules[y][x + 1] &&
            c == modules[y + 1][x] &&
            c == modules[y + 1][x + 1]) {
          result += 3;
        }
      }
    }
    final total = size * size;
    final k = ((dark * 20 - total * 10).abs() + total - 1) ~/ total - 1;
    result += k * 10;
    return result;
  }

  void _addHistory(int runLen, List<int> history) {
    if (history[0] == 0) runLen += size;
    for (var i = history.length - 1; i > 0; i--) {
      history[i] = history[i - 1];
    }
    history[0] = runLen;
  }

  int _countFinderPatterns(List<int> h) {
    final n = h[1];
    final core = n > 0 && h[2] == n && h[3] == n * 3 && h[4] == n && h[5] == n;
    return (core && h[0] >= n * 4 && h[6] >= n ? 1 : 0) +
        (core && h[6] >= n * 4 && h[0] >= n ? 1 : 0);
  }
}
