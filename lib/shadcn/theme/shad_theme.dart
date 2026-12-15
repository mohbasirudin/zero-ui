import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import 'shad_color_scheme.dart';
import 'shad_typography_tokens.dart';

/// Border radius tokens matching shadcn/ui defaults (`--radius: 0.625rem` / 10px).
@immutable
class ShadRadii {
  const ShadRadii({
    this.xs = 4.0,
    this.sm = 6.0,
    this.md = 8.0,
    this.lg = 10.0,
    this.xl = 14.0,
    this.full = 9999.0,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double full;

  BorderRadius get borderRadiusXs => BorderRadius.circular(xs);
  BorderRadius get borderRadiusSm => BorderRadius.circular(sm);
  BorderRadius get borderRadiusMd => BorderRadius.circular(md);
  BorderRadius get borderRadiusLg => BorderRadius.circular(lg);
  BorderRadius get borderRadiusXl => BorderRadius.circular(xl);
  BorderRadius get borderRadiusFull => BorderRadius.circular(full);

  ShadRadii copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? full,
  }) {
    return ShadRadii(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      full: full ?? this.full,
    );
  }

  static ShadRadii lerp(ShadRadii a, ShadRadii b, double t) {
    return ShadRadii(
      xs: lerpDouble(a.xs, b.xs, t)!,
      sm: lerpDouble(a.sm, b.sm, t)!,
      md: lerpDouble(a.md, b.md, t)!,
      lg: lerpDouble(a.lg, b.lg, t)!,
      xl: lerpDouble(a.xl, b.xl, t)!,
      full: lerpDouble(a.full, b.full, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShadRadii &&
        other.xs == xs &&
        other.sm == sm &&
        other.md == md &&
        other.lg == lg &&
        other.xl == xl &&
        other.full == full;
  }

  @override
  int get hashCode => Object.hash(xs, sm, md, lg, xl, full);
}

/// Shadow tokens matching Tailwind v4 / shadcn/ui elevation steps.
@immutable
class ShadShadows {
  const ShadShadows({
    this.xs = const [
      BoxShadow(
        color: Color(0x0D000000),
        blurRadius: 2,
        offset: Offset(0, 1),
      ),
    ],
    this.sm = const [
      BoxShadow(
        color: Color(0x14000000),
        blurRadius: 3,
        offset: Offset(0, 1),
      ),
      BoxShadow(
        color: Color(0x0A000000),
        blurRadius: 2,
        offset: Offset(0, 1),
      ),
    ],
    this.md = const [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 6,
        spreadRadius: -1,
        offset: Offset(0, 4),
      ),
      BoxShadow(
        color: Color(0x0F000000),
        blurRadius: 4,
        spreadRadius: -2,
        offset: Offset(0, 2),
      ),
    ],
    this.lg = const [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 15,
        spreadRadius: -3,
        offset: Offset(0, 10),
      ),
      BoxShadow(
        color: Color(0x0D000000),
        blurRadius: 6,
        spreadRadius: -4,
        offset: Offset(0, 4),
      ),
    ],
  });

  final List<BoxShadow> xs;
  final List<BoxShadow> sm;
  final List<BoxShadow> md;
  final List<BoxShadow> lg;

  static ShadShadows lerp(ShadShadows a, ShadShadows b, double t) {
    return ShadShadows(
      xs: BoxShadow.lerpList(a.xs, b.xs, t) ?? a.xs,
      sm: BoxShadow.lerpList(a.sm, b.sm, t) ?? a.sm,
      md: BoxShadow.lerpList(a.md, b.md, t) ?? a.md,
      lg: BoxShadow.lerpList(a.lg, b.lg, t) ?? a.lg,
    );
  }
}

/// Complete theme configuration for shadcn/ui Flutter widgets.
///
/// Provide via [ShadTheme]. When none is explicitly provided, [ShadTheme.of]
/// falls back automatically to [ShadThemeData.light] or [ShadThemeData.dark]
/// matching the surrounding platform brightness.
@immutable
class ShadThemeData {
  const ShadThemeData({
    required this.colors,
    this.typography = const ShadTypographyTokens(),
    this.radii = const ShadRadii(),
    this.shadows = const ShadShadows(),
    this.spacing = 4.0,
    this.animationDuration = const Duration(milliseconds: 150),
  });

  const ShadThemeData.light({
    this.colors = const ShadColorScheme.light(),
    this.typography = const ShadTypographyTokens(),
    this.radii = const ShadRadii(),
    this.shadows = const ShadShadows(),
    this.spacing = 4.0,
    this.animationDuration = const Duration(milliseconds: 150),
  });

  const ShadThemeData.dark({
    this.colors = const ShadColorScheme.dark(),
    this.typography = const ShadTypographyTokens(),
    this.radii = const ShadRadii(),
    this.shadows = const ShadShadows(),
    this.spacing = 4.0,
    this.animationDuration = const Duration(milliseconds: 150),
  });

  final ShadColorScheme colors;
  final ShadTypographyTokens typography;
  final ShadRadii radii;
  final ShadShadows shadows;
  final double spacing;
  final Duration animationDuration;

  Brightness get brightness => colors.brightness;

  ShadThemeData copyWith({
    ShadColorScheme? colors,
    ShadTypographyTokens? typography,
    ShadRadii? radii,
    ShadShadows? shadows,
    double? spacing,
    Duration? animationDuration,
  }) {
    return ShadThemeData(
      colors: colors ?? this.colors,
      typography: typography ?? this.typography,
      radii: radii ?? this.radii,
      shadows: shadows ?? this.shadows,
      spacing: spacing ?? this.spacing,
      animationDuration: animationDuration ?? this.animationDuration,
    );
  }

  static ShadThemeData lerp(ShadThemeData a, ShadThemeData b, double t) {
    return ShadThemeData(
      colors: ShadColorScheme.lerp(a.colors, b.colors, t),
      typography: ShadTypographyTokens.lerp(a.typography, b.typography, t),
      radii: ShadRadii.lerp(a.radii, b.radii, t),
      shadows: ShadShadows.lerp(a.shadows, b.shadows, t),
      spacing: lerpDouble(a.spacing, b.spacing, t)!,
      animationDuration: t < 0.5 ? a.animationDuration : b.animationDuration,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShadThemeData &&
        other.colors == colors &&
        other.typography == typography &&
        other.radii == radii &&
        other.spacing == spacing &&
        other.animationDuration == animationDuration;
  }

  @override
  int get hashCode =>
      Object.hash(colors, typography, radii, spacing, animationDuration);
}

/// Provides a [ShadThemeData] to descendant shadcn widgets.
class ShadTheme extends InheritedTheme {
  const ShadTheme({
    super.key,
    required this.data,
    required super.child,
  });

  final ShadThemeData data;

  /// Returns the closest [ShadThemeData] or null if none is explicitly set.
  static ShadThemeData? maybeOf(BuildContext context) {
    final inherited = context.dependOnInheritedWidgetOfExactType<ShadTheme>();
    return inherited?.data;
  }

  /// Returns the effective [ShadThemeData], automatically falling back to
  /// [ShadThemeData.dark] or [ShadThemeData.light] based on ambient brightness.
  static ShadThemeData of(BuildContext context) {
    final explicit = maybeOf(context);
    if (explicit != null) return explicit;
    final brightness =
        MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light;
    return brightness == Brightness.dark
        ? const ShadThemeData.dark()
        : const ShadThemeData.light();
  }

  @override
  bool updateShouldNotify(ShadTheme oldWidget) => data != oldWidget.data;

  @override
  Widget wrap(BuildContext context, Widget child) {
    return ShadTheme(data: data, child: child);
  }
}
