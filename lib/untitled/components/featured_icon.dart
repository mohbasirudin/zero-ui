import 'package:flutter/widgets.dart';

import '../foundations/uui_icon.dart';
import '../theme/uui_color_scheme.dart';
import '../theme/uui_color_utils.dart';
import '../theme/uui_theme.dart';
import '../utils/uui_decorations.dart';

/// Featured icon treatments.
enum UuiFeaturedIconTheme { light, gradient, dark, outline, modern, modernNeue }

/// Featured icon sizes: 32, 40, 48, and 56px.
enum UuiFeaturedIconSize { sm, md, lg, xl }

/// Featured icon colors.
enum UuiFeaturedIconColor { brand, gray, success, warning, error }

/// Untitled UI `FeaturedIcon`: an icon inside a decorative container, used
/// in modals, empty states, and feature lists.
class UuiFeaturedIcon extends StatelessWidget {
  const UuiFeaturedIcon({
    super.key,
    required this.icon,
    this.size = UuiFeaturedIconSize.sm,
    this.color = UuiFeaturedIconColor.brand,
    this.theme = UuiFeaturedIconTheme.light,
    this.semanticLabel,
  });

  /// Usually a [UuiIcon]; it receives the size and color via [IconTheme].
  final Widget icon;
  final UuiFeaturedIconSize size;
  final UuiFeaturedIconColor color;
  final UuiFeaturedIconTheme theme;
  final String? semanticLabel;

  UuiColor get _palette => switch (color) {
    UuiFeaturedIconColor.brand => UuiColor.brand,
    UuiFeaturedIconColor.gray => UuiColor.gray,
    UuiFeaturedIconColor.success => UuiColor.success,
    UuiFeaturedIconColor.warning => UuiColor.warning,
    UuiFeaturedIconColor.error => UuiColor.error,
  };

  Color _solid(UuiColorScheme c) => switch (color) {
    UuiFeaturedIconColor.brand => c.bgBrandSolid,
    UuiFeaturedIconColor.gray => c.bgSecondarySolid,
    UuiFeaturedIconColor.success => c.bgSuccessSolid,
    UuiFeaturedIconColor.warning => c.bgWarningSolid,
    UuiFeaturedIconColor.error => c.bgErrorSolid,
  };

  Color _fg(UuiColorScheme c) => switch (color) {
    UuiFeaturedIconColor.brand => c.fgBrandPrimary,
    UuiFeaturedIconColor.gray => c.fgSecondary,
    UuiFeaturedIconColor.success => c.fgSuccessPrimary,
    UuiFeaturedIconColor.warning => c.fgWarningPrimary,
    UuiFeaturedIconColor.error => c.fgErrorPrimary,
  };

  Widget _icon(Widget child, double size, Color color, {double? stroke}) {
    final i = icon;
    Widget w = i;
    if (stroke != null && i is UuiIcon) {
      w = UuiIcon(i.icon, size: i.size, color: i.color, strokeWidth: stroke);
    }
    return IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: w,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final u = c.utility;
    final dim = switch (size) {
      UuiFeaturedIconSize.sm => 32.0,
      UuiFeaturedIconSize.md => 40.0,
      UuiFeaturedIconSize.lg => 48.0,
      UuiFeaturedIconSize.xl => 56.0,
    };
    final iconSize = switch (size) {
      UuiFeaturedIconSize.sm => 16.0,
      UuiFeaturedIconSize.md => 20.0,
      UuiFeaturedIconSize.lg => 24.0,
      UuiFeaturedIconSize.xl => 28.0,
    };
    final stroke = size == UuiFeaturedIconSize.sm ? 2.25 : null;
    final squareRadius = BorderRadius.circular(switch (size) {
      UuiFeaturedIconSize.sm => 6,
      UuiFeaturedIconSize.md => 8,
      UuiFeaturedIconSize.lg => 10,
      UuiFeaturedIconSize.xl => 12,
    });

    Widget result;
    switch (theme) {
      case UuiFeaturedIconTheme.light:
        final (bg, fg) = switch (color) {
          UuiFeaturedIconColor.brand => (
            c.bgBrandSecondary,
            c.featuredIconLightFgBrand,
          ),
          UuiFeaturedIconColor.gray => (
            c.bgTertiary,
            c.featuredIconLightFgGray,
          ),
          UuiFeaturedIconColor.error => (
            c.bgErrorSecondary,
            c.featuredIconLightFgError,
          ),
          UuiFeaturedIconColor.warning => (
            c.bgWarningSecondary,
            c.featuredIconLightFgWarning,
          ),
          UuiFeaturedIconColor.success => (
            c.bgSuccessSecondary,
            c.featuredIconLightFgSuccess,
          ),
        };
        result = Container(
          width: dim,
          height: dim,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: _icon(icon, iconSize, fg, stroke: stroke),
        );
      case UuiFeaturedIconTheme.gradient:
        final inner = switch (size) {
          UuiFeaturedIconSize.sm => 24.0,
          UuiFeaturedIconSize.md => 28.0,
          UuiFeaturedIconSize.lg => 32.0,
          UuiFeaturedIconSize.xl => 40.0,
        };
        final gIcon = size.index <= 1 ? 16.0 : 20.0;
        result = SizedBox.square(
          dimension: dim,
          child: CustomPaint(
            painter: _GradientRingPainter(
              fill: u.shade(_palette, 50),
              border: u.shade(_palette, 200),
            ),
            child: Center(
              child: Container(
                width: inner,
                height: inner,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _solid(c),
                  shape: BoxShape.circle,
                ),
                child: _icon(icon, gIcon, c.fgWhite),
              ),
            ),
          ),
        );
      case UuiFeaturedIconTheme.dark:
        result = CustomPaint(
          foregroundPainter: UuiSurfacePainter(
            borderRadius: squareRadius,
            skeuomorphic: true,
            highlight: true,
          ),
          child: Container(
            width: dim,
            height: dim,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _solid(c),
              borderRadius: squareRadius,
              boxShadow: UuiShadows.xs,
            ),
            child: _icon(icon, iconSize, c.fgWhite, stroke: stroke),
          ),
        );
      case UuiFeaturedIconTheme.modern:
        result = CustomPaint(
          foregroundPainter: UuiSurfacePainter(
            borderRadius: squareRadius,
            skeuomorphic: true,
            ringColor: c.borderPrimary,
          ),
          child: Container(
            width: dim,
            height: dim,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.bgPrimary,
              borderRadius: squareRadius,
              boxShadow: UuiShadows.xs,
            ),
            child: _icon(icon, iconSize, _fg(c), stroke: stroke),
          ),
        );
      case UuiFeaturedIconTheme.modernNeue:
        final outer = BorderRadius.circular(dim / 4);
        final inner = BorderRadius.circular(dim / 4 - 4);
        result = Container(
          width: dim,
          height: dim,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: c.bgPrimaryAlt, borderRadius: outer),
          foregroundDecoration: BoxDecoration(
            borderRadius: outer,
            border: Border.all(color: c.borderPrimary),
          ),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.bgPrimaryAlt,
              borderRadius: inner,
              border: Border.all(color: c.borderSecondaryAlt),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A000000),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
                BoxShadow(
                  color: Color(0x17000000),
                  offset: Offset(0, 3),
                  blurRadius: 3,
                ),
                BoxShadow(
                  color: Color(0x0D000000),
                  offset: Offset(1, 8),
                  blurRadius: 5,
                ),
              ],
            ),
            child: _icon(icon, iconSize, c.fgSecondary, stroke: stroke),
          ),
        );
      case UuiFeaturedIconTheme.outline:
        final fg = color == UuiFeaturedIconColor.gray ? c.fgTertiary : _fg(c);
        final s = iconSize;
        result = SizedBox.square(
          dimension: s,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              _ring(s + 8, fg.withValues(alpha: fg.a * 0.3)),
              _ring(s + 18, fg.withValues(alpha: fg.a * 0.1)),
              _icon(icon, s, fg, stroke: stroke),
            ],
          ),
        );
    }

    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      child: result,
    );
  }

  Widget _ring(double size, Color color) => OverflowBox(
    maxWidth: size,
    maxHeight: size,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
    ),
  );
}

/// Outer circle of the gradient featured icon: a tinted fill with a border
/// that fades out towards the bottom (`before:mask-b-from-0%`).
class _GradientRingPainter extends CustomPainter {
  _GradientRingPainter({required this.fill, required this.border});

  final Color fill;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [const Color(0xFF000000), const Color(0x00000000)],
    ).createShader(rect);
    canvas.saveLayer(rect, Paint());
    canvas.drawOval(rect, Paint()..color = fill);
    canvas.drawOval(
      rect.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = border,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = shader,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GradientRingPainter old) =>
      old.fill != fill || old.border != border;
}
