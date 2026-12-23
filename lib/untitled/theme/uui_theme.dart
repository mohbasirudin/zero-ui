import 'package:flutter/widgets.dart';

import 'uui_color_scheme.dart';
import 'uui_palettes.dart';
import 'uui_typography.dart';

/// Untitled UI elevation tokens (`shadow-xs` … `shadow-3xl`).
abstract final class UuiShadows {
  static const List<BoxShadow> xs = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  static const List<BoxShadow> sm = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 3),
    BoxShadow(
      color: Color(0x1A000000),
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: -1,
    ),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x1A000000),
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -1,
    ),
    BoxShadow(
      color: Color(0x0F000000),
      offset: Offset(0, 2),
      blurRadius: 4,
      spreadRadius: -2,
    ),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x14000000),
      offset: Offset(0, 12),
      blurRadius: 16,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: Color(0x08000000),
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -2,
    ),
    BoxShadow(
      color: Color(0x0A000000),
      offset: Offset(0, 2),
      blurRadius: 2,
      spreadRadius: -1,
    ),
  ];

  static const List<BoxShadow> xl = [
    BoxShadow(
      color: Color(0x14000000),
      offset: Offset(0, 20),
      blurRadius: 24,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: Color(0x08000000),
      offset: Offset(0, 8),
      blurRadius: 8,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: Color(0x0A000000),
      offset: Offset(0, 3),
      blurRadius: 3,
      spreadRadius: -1.5,
    ),
  ];

  static const List<BoxShadow> xxl = [
    BoxShadow(
      color: Color(0x2E000000),
      offset: Offset(0, 24),
      blurRadius: 48,
      spreadRadius: -12,
    ),
    BoxShadow(
      color: Color(0x0A000000),
      offset: Offset(0, 4),
      blurRadius: 4,
      spreadRadius: -2,
    ),
  ];

  static const List<BoxShadow> xxxl = [
    BoxShadow(
      color: Color(0x24000000),
      offset: Offset(0, 32),
      blurRadius: 64,
      spreadRadius: -12,
    ),
    BoxShadow(
      color: Color(0x0A000000),
      offset: Offset(0, 5),
      blurRadius: 5,
      spreadRadius: -2.5,
    ),
  ];
}

/// Untitled UI theme data: colors, typography, and motion.
@immutable
class UuiThemeData {
  const UuiThemeData({
    required this.colors,
    this.typography = const UuiTypography(),
    this.animationDuration = const Duration(milliseconds: 100),
  });

  /// Light theme. Pass custom palettes to re-brand every component.
  factory UuiThemeData.light({
    UuiPalette brand = UuiPalettes.brand,
    UuiPalette gray = UuiPalettes.neutral,
    UuiPalette error = UuiPalettes.red,
    UuiPalette warning = UuiPalettes.yellow,
    UuiPalette success = UuiPalettes.green,
    UuiTypography typography = const UuiTypography(),
  }) {
    return UuiThemeData(
      colors: UuiColorScheme.light(
        brand: brand,
        gray: gray,
        error: error,
        warning: warning,
        success: success,
      ),
      typography: typography,
    );
  }

  /// Dark theme. Pass custom palettes to re-brand every component.
  factory UuiThemeData.dark({
    UuiPalette brand = UuiPalettes.brand,
    UuiPalette gray = UuiPalettes.neutral,
    UuiPalette error = UuiPalettes.red,
    UuiPalette warning = UuiPalettes.yellow,
    UuiPalette success = UuiPalettes.green,
    UuiTypography typography = const UuiTypography(),
  }) {
    return UuiThemeData(
      colors: UuiColorScheme.dark(
        brand: brand,
        gray: gray,
        error: error,
        warning: warning,
        success: success,
      ),
      typography: typography,
    );
  }

  final UuiColorScheme colors;
  final UuiTypography typography;

  /// Default transition duration (`duration-100 ease-linear`).
  final Duration animationDuration;

  Brightness get brightness => colors.brightness;
  bool get isDark => brightness == Brightness.dark;

  UuiThemeData copyWith({
    UuiColorScheme? colors,
    UuiTypography? typography,
    Duration? animationDuration,
  }) {
    return UuiThemeData(
      colors: colors ?? this.colors,
      typography: typography ?? this.typography,
      animationDuration: animationDuration ?? this.animationDuration,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UuiThemeData &&
          other.colors == colors &&
          other.typography == typography &&
          other.animationDuration == animationDuration;

  @override
  int get hashCode => Object.hash(colors, typography, animationDuration);
}

/// Provides [UuiThemeData] to Untitled UI widgets below it.
///
/// Without a [UuiTheme] ancestor, [UuiTheme.of] picks the light or dark
/// default from the platform brightness.
class UuiTheme extends InheritedWidget {
  const UuiTheme({super.key, required this.data, required super.child});

  final UuiThemeData data;

  static final UuiThemeData _defaultLight = UuiThemeData.light();
  static final UuiThemeData _defaultDark = UuiThemeData.dark();

  /// The nearest theme, or the platform-brightness default.
  static UuiThemeData of(BuildContext context) {
    final theme = context.dependOnInheritedWidgetOfExactType<UuiTheme>();
    if (theme != null) return theme.data;
    final brightness =
        MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light;
    return brightness == Brightness.dark ? _defaultDark : _defaultLight;
  }

  /// The nearest explicit theme, or `null`.
  static UuiThemeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<UuiTheme>()?.data;
  }

  @override
  bool updateShouldNotify(UuiTheme oldWidget) => data != oldWidget.data;
}
