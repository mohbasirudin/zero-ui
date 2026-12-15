import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Built-in Lucide-inspired vector icons used across shadcn/ui widgets so the
/// package works with zero external icon font dependencies.
enum ShadIconData {
  check,
  minus,
  plus,
  x,
  chevronDown,
  chevronUp,
  chevronLeft,
  chevronRight,
  chevronsUpDown,
  arrowLeft,
  arrowRight,
  arrowUp,
  arrowDown,
  arrowUpRight,
  search,
  copy,
  calendar,
  clock,
  info,
  alertCircle,
  alertTriangle,
  checkCircle,
  loader,
  moreHorizontal,
  moreVertical,
  panelLeft,
  gripVertical,
  circle,
  circleDot,
  slash,
  file,
  image,
  upload,
  download,
  trash,
  paperclip,
  externalLink,
  globe,
  terminal,
  code,
  wrapText,
  eye,
  eyeOff,
  slidersHorizontal,
  arrowUpDown,
}

/// Crisp stroke-based vector icon matching shadcn/ui Lucide icons.
class ShadIcon extends StatelessWidget {
  const ShadIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth = 2.0,
    this.semanticLabel,
  });

  final ShadIconData icon;
  final double? size;
  final Color? color;
  final double strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final effectiveSize = size ?? iconTheme.size ?? 16.0;
    final effectiveColor =
        color ?? iconTheme.color ?? ShadTheme.of(context).colors.foreground;

    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel == null,
      child: SizedBox(
        width: effectiveSize,
        height: effectiveSize,
        child: CustomPaint(
          painter: _ShadIconPainter(
            icon: icon,
            color: effectiveColor,
            strokeWidth: strokeWidth,
          ),
        ),
      ),
    );
  }
}

class _ShadIconPainter extends CustomPainter {
  const _ShadIconPainter({
    required this.icon,
    required this.color,
    required this.strokeWidth,
  });

  final ShadIconData icon;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    Path p() => Path();

    switch (icon) {
      case ShadIconData.check:
        canvas.drawPath(
          p()
            ..moveTo(20, 6)
            ..lineTo(9, 17)
            ..lineTo(4, 12),
          paint,
        );
      case ShadIconData.minus:
        canvas.drawLine(const Offset(5, 12), const Offset(19, 12), paint);
      case ShadIconData.plus:
        canvas.drawLine(const Offset(5, 12), const Offset(19, 12), paint);
        canvas.drawLine(const Offset(12, 5), const Offset(12, 19), paint);
      case ShadIconData.x:
        canvas.drawLine(const Offset(18, 6), const Offset(6, 18), paint);
        canvas.drawLine(const Offset(6, 6), const Offset(18, 18), paint);
      case ShadIconData.chevronDown:
        canvas.drawPath(
          p()
            ..moveTo(6, 9)
            ..lineTo(12, 15)
            ..lineTo(18, 9),
          paint,
        );
      case ShadIconData.chevronUp:
        canvas.drawPath(
          p()
            ..moveTo(18, 15)
            ..lineTo(12, 9)
            ..lineTo(6, 15),
          paint,
        );
      case ShadIconData.chevronLeft:
        canvas.drawPath(
          p()
            ..moveTo(15, 18)
            ..lineTo(9, 12)
            ..lineTo(15, 6),
          paint,
        );
      case ShadIconData.chevronRight:
        canvas.drawPath(
          p()
            ..moveTo(9, 18)
            ..lineTo(15, 12)
            ..lineTo(9, 6),
          paint,
        );
      case ShadIconData.chevronsUpDown:
        canvas.drawPath(
          p()
            ..moveTo(7, 15)
            ..lineTo(12, 20)
            ..lineTo(17, 15),
          paint,
        );
        canvas.drawPath(
          p()
            ..moveTo(7, 9)
            ..lineTo(12, 4)
            ..lineTo(17, 9),
          paint,
        );
      case ShadIconData.arrowLeft:
        canvas.drawPath(
          p()
            ..moveTo(12, 19)
            ..lineTo(5, 12)
            ..lineTo(12, 5),
          paint,
        );
        canvas.drawLine(const Offset(19, 12), const Offset(5, 12), paint);
      case ShadIconData.arrowRight:
        canvas.drawLine(const Offset(5, 12), const Offset(19, 12), paint);
        canvas.drawPath(
          p()
            ..moveTo(12, 5)
            ..lineTo(19, 12)
            ..lineTo(12, 19),
          paint,
        );
      case ShadIconData.arrowUp:
        canvas.drawPath(
          p()
            ..moveTo(5, 12)
            ..lineTo(12, 5)
            ..lineTo(19, 12),
          paint,
        );
        canvas.drawLine(const Offset(12, 19), const Offset(12, 5), paint);
      case ShadIconData.arrowDown:
        canvas.drawLine(const Offset(12, 5), const Offset(12, 19), paint);
        canvas.drawPath(
          p()
            ..moveTo(19, 12)
            ..lineTo(12, 19)
            ..lineTo(5, 12),
          paint,
        );
      case ShadIconData.arrowUpRight:
        canvas.drawLine(const Offset(7, 17), const Offset(17, 7), paint);
        canvas.drawPath(
          p()
            ..moveTo(7, 7)
            ..lineTo(17, 7)
            ..lineTo(17, 17),
          paint,
        );
      case ShadIconData.search:
        canvas.drawCircle(const Offset(11, 11), 8, paint);
        canvas.drawLine(const Offset(21, 21), const Offset(16.65, 16.65), paint);
      case ShadIconData.copy:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, 8, 14, 14),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.drawPath(
          p()
            ..moveTo(4, 16)
            ..lineTo(4, 4)
            ..lineTo(16, 4),
          paint,
        );
      case ShadIconData.calendar:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 4, 18, 18),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.drawLine(const Offset(16, 2), const Offset(16, 6), paint);
        canvas.drawLine(const Offset(8, 2), const Offset(8, 6), paint);
        canvas.drawLine(const Offset(3, 10), const Offset(21, 10), paint);
      case ShadIconData.clock:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        canvas.drawPath(
          p()
            ..moveTo(12, 6)
            ..lineTo(12, 12)
            ..lineTo(16, 14),
          paint,
        );
      case ShadIconData.info:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        canvas.drawLine(const Offset(12, 16), const Offset(12, 12), paint);
        canvas.drawCircle(const Offset(12, 8), 0.75, fillPaint);
      case ShadIconData.alertCircle:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        canvas.drawLine(const Offset(12, 8), const Offset(12, 12), paint);
        canvas.drawCircle(const Offset(12, 16), 0.75, fillPaint);
      case ShadIconData.alertTriangle:
        canvas.drawPath(
          p()
            ..moveTo(12, 3)
            ..lineTo(22, 20)
            ..lineTo(2, 20)
            ..close(),
          paint,
        );
        canvas.drawLine(const Offset(12, 9), const Offset(12, 13), paint);
        canvas.drawCircle(const Offset(12, 17), 0.75, fillPaint);
      case ShadIconData.checkCircle:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        canvas.drawPath(
          p()
            ..moveTo(9, 12)
            ..lineTo(11, 14)
            ..lineTo(15, 10),
          paint,
        );
      case ShadIconData.loader:
        canvas.drawArc(
          const Rect.fromLTWH(3, 3, 18, 18),
          -1.57,
          4.71,
          false,
          paint,
        );
      case ShadIconData.moreHorizontal:
        canvas.drawCircle(const Offset(5, 12), 1.5, fillPaint);
        canvas.drawCircle(const Offset(12, 12), 1.5, fillPaint);
        canvas.drawCircle(const Offset(19, 12), 1.5, fillPaint);
      case ShadIconData.moreVertical:
        canvas.drawCircle(const Offset(12, 5), 1.5, fillPaint);
        canvas.drawCircle(const Offset(12, 12), 1.5, fillPaint);
        canvas.drawCircle(const Offset(12, 19), 1.5, fillPaint);
      case ShadIconData.panelLeft:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 3, 18, 18),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.drawLine(const Offset(9, 3), const Offset(9, 21), paint);
      case ShadIconData.gripVertical:
        for (final y in [6.0, 12.0, 18.0]) {
          canvas.drawCircle(Offset(9, y), 1.2, fillPaint);
          canvas.drawCircle(Offset(15, y), 1.2, fillPaint);
        }
      case ShadIconData.circle:
        canvas.drawCircle(const Offset(12, 12), 9, paint);
      case ShadIconData.circleDot:
        canvas.drawCircle(const Offset(12, 12), 9, paint);
        canvas.drawCircle(const Offset(12, 12), 3.5, fillPaint);
      case ShadIconData.slash:
        canvas.drawLine(const Offset(16, 4), const Offset(8, 20), paint);
      case ShadIconData.file:
        canvas.drawPath(
          p()
            ..moveTo(14, 2)
            ..lineTo(6, 2)
            ..lineTo(6, 22)
            ..lineTo(18, 22)
            ..lineTo(18, 8)
            ..close(),
          paint,
        );
        canvas.drawPath(
          p()
            ..moveTo(14, 2)
            ..lineTo(14, 8)
            ..lineTo(18, 8),
          paint,
        );
      case ShadIconData.image:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 3, 18, 18),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.drawCircle(const Offset(8.5, 8.5), 1.5, fillPaint);
        canvas.drawPath(
          p()
            ..moveTo(21, 15)
            ..lineTo(16, 10)
            ..lineTo(5, 21),
          paint,
        );
      case ShadIconData.upload:
        canvas.drawPath(
          p()
            ..moveTo(21, 15)
            ..lineTo(21, 19)
            ..lineTo(3, 19)
            ..lineTo(3, 15),
          paint,
        );
        canvas.drawPath(
          p()
            ..moveTo(17, 8)
            ..lineTo(12, 3)
            ..lineTo(7, 8),
          paint,
        );
        canvas.drawLine(const Offset(12, 3), const Offset(12, 15), paint);
      case ShadIconData.download:
        canvas.drawPath(
          p()
            ..moveTo(21, 15)
            ..lineTo(21, 19)
            ..lineTo(3, 19)
            ..lineTo(3, 15),
          paint,
        );
        canvas.drawPath(
          p()
            ..moveTo(7, 10)
            ..lineTo(12, 15)
            ..lineTo(17, 10),
          paint,
        );
        canvas.drawLine(const Offset(12, 15), const Offset(12, 3), paint);
      case ShadIconData.trash:
        canvas.drawLine(const Offset(3, 6), const Offset(21, 6), paint);
        canvas.drawPath(
          p()
            ..moveTo(8, 6)
            ..lineTo(8, 4)
            ..lineTo(16, 4)
            ..lineTo(16, 6),
          paint,
        );
        canvas.drawPath(
          p()
            ..moveTo(19, 6)
            ..lineTo(18, 20)
            ..lineTo(6, 20)
            ..lineTo(5, 6),
          paint,
        );
      case ShadIconData.paperclip:
        canvas.drawPath(
          p()
            ..moveTo(21.44, 11.05)
            ..lineTo(12.25, 20.24)
            ..arcToPoint(
              const Offset(3.76, 11.75),
              radius: const Radius.circular(6),
            )
            ..lineTo(12.95, 2.56)
            ..arcToPoint(
              const Offset(18.61, 8.22),
              radius: const Radius.circular(4),
            )
            ..lineTo(9.41, 17.41),
          paint,
        );
      case ShadIconData.externalLink:
        canvas.drawPath(
          p()
            ..moveTo(15, 3)
            ..lineTo(21, 3)
            ..lineTo(21, 9),
          paint,
        );
        canvas.drawLine(const Offset(10, 14), const Offset(21, 3), paint);
        canvas.drawPath(
          p()
            ..moveTo(18, 13)
            ..lineTo(18, 19)
            ..lineTo(5, 19)
            ..lineTo(5, 6)
            ..lineTo(11, 6),
          paint,
        );
      case ShadIconData.globe:
        canvas.drawCircle(const Offset(12, 12), 10, paint);
        canvas.drawLine(const Offset(2, 12), const Offset(22, 12), paint);
        canvas.drawOval(const Rect.fromLTWH(8, 2, 8, 20), paint);
      case ShadIconData.terminal:
        canvas.drawPath(
          p()
            ..moveTo(4, 17)
            ..lineTo(10, 11)
            ..lineTo(4, 5),
          paint,
        );
        canvas.drawLine(const Offset(12, 19), const Offset(20, 19), paint);
      case ShadIconData.code:
        canvas.drawPath(
          p()
            ..moveTo(16, 18)
            ..lineTo(22, 12)
            ..lineTo(16, 6),
          paint,
        );
        canvas.drawPath(
          p()
            ..moveTo(8, 6)
            ..lineTo(2, 12)
            ..lineTo(8, 18),
          paint,
        );
      case ShadIconData.wrapText:
        canvas.drawLine(const Offset(3, 6), const Offset(21, 6), paint);
        canvas.drawPath(
          p()
            ..moveTo(3, 12)
            ..lineTo(18, 12)
            ..arcToPoint(
              const Offset(18, 18),
              radius: const Radius.circular(3),
            )
            ..lineTo(13, 18),
          paint,
        );
        canvas.drawLine(const Offset(3, 18), const Offset(9, 18), paint);
      case ShadIconData.eye:
        canvas.drawOval(const Rect.fromLTWH(2, 6, 20, 12), paint);
        canvas.drawCircle(const Offset(12, 12), 3, paint);
      case ShadIconData.eyeOff:
        canvas.drawOval(const Rect.fromLTWH(2, 6, 20, 12), paint);
        canvas.drawLine(const Offset(3, 3), const Offset(21, 21), paint);
      case ShadIconData.slidersHorizontal:
        canvas.drawLine(const Offset(4, 7), const Offset(20, 7), paint);
        canvas.drawCircle(const Offset(9, 7), 2, fillPaint);
        canvas.drawLine(const Offset(4, 17), const Offset(20, 17), paint);
        canvas.drawCircle(const Offset(15, 17), 2, fillPaint);
      case ShadIconData.arrowUpDown:
        canvas.drawPath(
          p()
            ..moveTo(7, 15)
            ..lineTo(12, 20)
            ..lineTo(17, 15),
          paint,
        );
        canvas.drawPath(
          p()
            ..moveTo(7, 9)
            ..lineTo(12, 4)
            ..lineTo(17, 9),
          paint,
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShadIconPainter oldDelegate) {
    return oldDelegate.icon != icon ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
