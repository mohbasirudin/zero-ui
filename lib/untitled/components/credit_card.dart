import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../foundations/uui_svg.dart';
import '../theme/uui_color_scheme.dart';
import '../theme/uui_palettes.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';

part 'credit_card_icons.g.dart';

/// Visual styles of [UuiCreditCard].
enum UuiCreditCardType {
  transparent,
  transparentGradient,
  brandDark,
  brandLight,
  grayDark,
  grayLight,
  transparentStrip,
  grayStrip,
  gradientStrip,
  salmonStrip,
  grayStripVertical,
  gradientStripVertical,
  salmonStripVertical;

  bool get _strip =>
      this == transparentStrip ||
      this == grayStrip ||
      this == gradientStrip ||
      this == salmonStrip;

  bool get _verticalStrip =>
      this == grayStripVertical ||
      this == gradientStripVertical ||
      this == salmonStripVertical;

  bool get _colorLogo =>
      this == brandDark ||
      this == brandLight ||
      this == grayDark ||
      this == grayLight;
}

/// Untitled UI `CreditCard`: a 316×190 payment card mockup that scales to
/// [width].
class UuiCreditCard extends StatelessWidget {
  const UuiCreditCard({
    super.key,
    this.company = 'Untitled.',
    this.cardNumber = '1234 1234 1234 1234',
    this.cardHolder = 'OLIVIA RHYE',
    this.cardExpiration = '06/28',
    this.type = UuiCreditCardType.brandDark,
    this.width,
  });

  final String company;
  final String cardNumber;

  /// Printed in uppercase.
  final String cardHolder;
  final String cardExpiration;
  final UuiCreditCardType type;

  /// Rendered width; the card keeps its 316:190 aspect ratio. Defaults to
  /// 316, shrinking to fit narrower parents.
  final double? width;

  static const double _w = 316;
  static const double _h = 190;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    const white = Color(0xFFFFFFFF);
    final n700 = UuiPalettes.neutral[700];
    final n400 = UuiPalettes.neutral[400];
    final n800 = UuiPalettes.neutral[800];
    final white10 = white.withValues(alpha: 0.1);
    final white30 = white.withValues(alpha: 0.3);

    Color? background;
    Gradient? gradient;
    var companyColor = white;
    var footer = white;
    var paypass = white;
    var logoBg = white10;
    var ring = white30;
    var blurred = false;

    final glass = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [white30, white.withValues(alpha: 0)],
    );
    switch (type) {
      case UuiCreditCardType.transparent:
      case UuiCreditCardType.transparentGradient:
        background = const Color(0x1A000000);
        gradient = glass;
        blurred = true;
      case UuiCreditCardType.brandDark:
        gradient = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [c.brand[900], c.brand[700]],
        );
      case UuiCreditCardType.brandLight:
        background = c.brand[100];
        companyColor = n700;
        footer = n700;
        logoBg = white;
        ring = const Color(0x1A000000);
      case UuiCreditCardType.grayDark:
        gradient = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [UuiPalettes.neutral[900], n700],
        );
      case UuiCreditCardType.grayLight:
        background = UuiPalettes.neutral[100];
        companyColor = n700;
        footer = n700;
        paypass = n400;
        logoBg = white;
        ring = const Color(0x1A000000);
      case UuiCreditCardType.transparentStrip:
        gradient = glass;
        blurred = true;
      case UuiCreditCardType.grayStrip:
        background = UuiPalettes.neutral[100];
        companyColor = n700;
        paypass = n400;
      case UuiCreditCardType.gradientStrip:
        gradient = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFA5C0EE), Color(0xFFFBC5EC)],
        );
      case UuiCreditCardType.salmonStrip:
        background = const Color(0xFFF4D9D0);
        companyColor = n700;
      case UuiCreditCardType.grayStripVertical:
        gradient = glass;
        paypass = n400;
      case UuiCreditCardType.gradientStripVertical:
        gradient = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFBC2EB), Color(0xFFA18CD1)],
        );
      case UuiCreditCardType.salmonStripVertical:
        background = const Color(0xFFF4D9D0);
    }

    final radius = BorderRadius.circular(16);
    final textBase = t.md.semibold.copyWith(height: 1.21);
    final cardType = type;

    Widget card = Container(
      width: _w,
      height: _h,
      decoration: BoxDecoration(
        color: background,
        gradient: background == null ? gradient : null,
        borderRadius: radius,
      ),
      foregroundDecoration: background != null && gradient != null
          ? BoxDecoration(gradient: gradient, borderRadius: radius)
          : null,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (cardType._strip)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _h / 2,
              child: ColoredBox(color: n800),
            ),
          if (cardType._verticalStrip)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              right: 88,
              child: ColoredBox(color: n800),
            ),
          if (cardType == UuiCreditCardType.transparentGradient)
            Positioned(
              left: -16,
              top: -16,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 32, sigmaY: 32),
                child: SizedBox(width: 160, height: 160, child: _CardBlobs()),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          company,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textBase.withColor(companyColor),
                        ),
                      ),
                      UuiSvg(
                        layers: _ccPaypassIcon(c, false),
                        viewBox: _ccPaypassIconViewBox,
                        width: 20,
                        height: 24,
                        color: paypass,
                      ),
                    ],
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            spacing: 4,
                            children: [
                              Expanded(
                                child: Text(
                                  cardHolder.toUpperCase(),
                                  style: t.xs.semibold
                                      .withColor(footer)
                                      .copyWith(
                                        height: 1.375,
                                        letterSpacing: 0.6,
                                      ),
                                ),
                              ),
                              Text(
                                cardExpiration,
                                textAlign: TextAlign.right,
                                style: t.xs.semibold
                                    .withColor(footer)
                                    .copyWith(
                                      height: 1.21,
                                      letterSpacing: 0.6,
                                      fontFeatures: const [
                                        ui.FontFeature.tabularFigures(),
                                      ],
                                    ),
                              ),
                            ],
                          ),
                          Text(
                            cardNumber.isEmpty ? ' ' : cardNumber,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textBase
                                .withColor(footer)
                                .copyWith(
                                  letterSpacing: 1,
                                  fontFeatures: const [
                                    ui.FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 46,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: logoBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: cardType._colorLogo
                          ? UuiSvg(
                              layers: _ccMastercardIcon(c, true),
                              viewBox: _ccMastercardIconViewBox,
                              width: 30,
                            )
                          : UuiSvg(
                              layers: _ccMastercardIconWhite(c, true),
                              viewBox: _ccMastercardIconWhiteViewBox,
                              width: 30,
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _CardRingPainter(ring, radius)),
            ),
          ),
        ],
      ),
    );

    if (blurred) {
      card = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: card,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        var w = width ?? _w;
        if (constraints.hasBoundedWidth && w > constraints.maxWidth) {
          w = constraints.maxWidth;
        }
        return SizedBox(
          width: w,
          height: w * _h / _w,
          child: FittedBox(fit: BoxFit.contain, child: card),
        );
      },
    );
  }
}

/// The four blurred color blobs behind the `transparent-gradient` card.
class _CardBlobs extends StatelessWidget {
  const _CardBlobs();

  @override
  Widget build(BuildContext context) {
    Widget blob(Color color, double opacity, BorderRadius radius) => Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacity),
        borderRadius: radius,
      ),
    );
    const r = Radius.circular(80);
    return Column(
      children: [
        Row(
          children: [
            blob(
              UuiPalettes.pink[500],
              0.3,
              const BorderRadius.only(topLeft: r),
            ),
            blob(
              UuiPalettes.orange[500],
              0.5,
              const BorderRadius.only(topRight: r),
            ),
          ],
        ),
        Row(
          children: [
            blob(
              UuiPalettes.blue[500],
              0.3,
              const BorderRadius.only(bottomLeft: r),
            ),
            blob(
              UuiPalettes.green[500],
              0.3,
              const BorderRadius.only(bottomRight: r),
            ),
          ],
        ),
      ],
    );
  }
}

/// Inset 1px ring that fades from full strength at the top-left corner to
/// 20% at the bottom-right (`mask-linear-135 mask-linear-to-white/20`).
class _CardRingPainter extends CustomPainter {
  _CardRingPainter(this.color, this.radius);

  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      radius.toRRect(rect).deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            color.withValues(alpha: color.a * 0.2),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_CardRingPainter old) =>
      old.color != color || old.radius != radius;
}
