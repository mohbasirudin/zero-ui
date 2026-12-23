import 'package:flutter/widgets.dart';

import '../foundations/uui_svg.dart';
import '../theme/uui_color_scheme.dart';
import '../theme/uui_palettes.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';

part 'rating.g.dart';

/// How much of the star at [position] (0-based) is filled for [rating], in
/// percent.
int uuiStarProgress(int position, double rating, {int maxRating = 5}) {
  final clamped = rating.clamp(0, maxRating);
  final diff = clamped - position;
  if (diff >= 1) return 100;
  if (diff <= 0) return 0;
  return (diff * 100).round();
}

/// A single rating star, filled to [progress] percent (left to right).
class UuiStarIcon extends StatelessWidget {
  const UuiStarIcon({
    super.key,
    this.progress = 100,
    this.size = 20,
    this.color,
  });

  final int progress;
  final double size;

  /// Fill color; defaults to yellow-400.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final layers = _ratingStar(c, false);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          UuiSvg(
            layers: [layers[0]],
            viewBox: _ratingStarViewBox,
            width: size,
            height: size,
          ),
          ClipRect(
            clipper: _ProgressClipper(progress / 100),
            child: UuiSvg(
              layers: [layers[1]],
              viewBox: _ratingStarViewBox,
              width: size,
              height: size,
              color: color ?? UuiPalettes.yellow[400],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressClipper extends CustomClipper<Rect> {
  _ProgressClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction.clamp(0, 1), size.height);

  @override
  bool shouldReclip(_ProgressClipper old) => old.fraction != fraction;
}

/// Untitled UI `RatingStars`: a row of partially fillable stars.
class UuiRatingStars extends StatelessWidget {
  const UuiRatingStars({
    super.key,
    this.rating = 5,
    this.stars = 5,
    this.starSize = 20,
    this.spacing = 0,
    this.color,
  });

  final double rating;
  final int stars;
  final double starSize;
  final double spacing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$rating out of $stars stars',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: spacing,
        children: [
          for (var i = 0; i < stars; i++)
            UuiStarIcon(
              progress: uuiStarProgress(i, rating, maxRating: stars),
              size: starSize,
              color: color,
            ),
        ],
      ),
    );
  }
}

/// Untitled UI `RatingBadge`: stars, a title, and a subtitle between two
/// laurel wreaths.
class UuiRatingBadge extends StatelessWidget {
  const UuiRatingBadge({
    super.key,
    this.title = 'Best Design Tool',
    this.subtitle = '2,000+ reviews',
    this.rating = 5,
    this.light = false,
  });

  final String title;
  final String subtitle;
  final double rating;

  /// Light-on-brand styling for dark or brand backgrounds.
  final bool light;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final wreathColor = light ? c.fgWhite : c.fgPrimary;
    Widget wreath({bool flip = false}) {
      final w = UuiSvg(
        layers: _ratingWreath(c, false),
        viewBox: _ratingWreathViewBox,
        width: 36,
        height: 81,
        color: wreathColor,
      );
      return flip ? Transform.flip(flipX: true, child: w) : w;
    }

    // Scale down rather than overflow on very narrow screens.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          wreath(),
          Transform.translate(
            offset: const Offset(-2, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                UuiRatingStars(rating: rating, starSize: 16, spacing: 2),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.typography.sm.semibold.withColor(
                    light ? c.textPrimaryOnBrand : c.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: theme.typography.xs.medium.withColor(
                    light ? c.textSecondaryOnBrand : c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(-4, 0),
            child: wreath(flip: true),
          ),
        ],
      ),
    );
  }
}
