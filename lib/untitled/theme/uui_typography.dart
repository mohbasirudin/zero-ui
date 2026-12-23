import 'package:flutter/widgets.dart';

/// Untitled UI type scale (`text-xs` … `text-xl`, `display-xs` …
/// `display-2xl`) with Inter as the preferred font family.
///
/// Inter is not bundled (zero dependencies). Add it to your app's assets to
/// match Untitled UI exactly; otherwise the platform sans-serif is used.
@immutable
class UuiTypography {
  const UuiTypography({
    this.fontFamily = 'Inter',
    this.fontFamilyFallback = const [
      '-apple-system',
      'Segoe UI',
      'Roboto',
      'Arial',
      'sans-serif',
    ],
    this.monoFontFamily = 'Roboto Mono',
    this.monoFontFamilyFallback = const [
      'SFMono-Regular',
      'Menlo',
      'Monaco',
      'Consolas',
      'Liberation Mono',
      'Courier New',
      'monospace',
    ],
  });

  final String? fontFamily;
  final List<String> fontFamilyFallback;
  final String? monoFontFamily;
  final List<String> monoFontFamilyFallback;

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  TextStyle _style(double size, double lineHeight, [double? letterSpacing]) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      fontSize: size,
      height: lineHeight / size,
      letterSpacing: letterSpacing,
      fontWeight: regular,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  /// `text-xs`: 12 / 18.
  TextStyle get xs => _style(12, 18);

  /// `text-sm`: 14 / 20.
  TextStyle get sm => _style(14, 20);

  /// `text-md`: 16 / 24.
  TextStyle get md => _style(16, 24);

  /// `text-lg`: 18 / 28.
  TextStyle get lg => _style(18, 28);

  /// `text-xl`: 20 / 30.
  TextStyle get xl => _style(20, 30);

  /// `text-display-xs`: 24 / 32.
  TextStyle get displayXs => _style(24, 32);

  /// `text-display-sm`: 30 / 38.
  TextStyle get displaySm => _style(30, 38);

  /// `text-display-md`: 36 / 44, -0.72 tracking.
  TextStyle get displayMd => _style(36, 44, -0.72);

  /// `text-display-lg`: 48 / 60, -0.96 tracking.
  TextStyle get displayLg => _style(48, 60, -0.96);

  /// `text-display-xl`: 60 / 72, -1.2 tracking.
  TextStyle get displayXl => _style(60, 72, -1.2);

  /// `text-display-2xl`: 72 / 90, -1.44 tracking.
  TextStyle get display2xl => _style(72, 90, -1.44);

  /// Monospace style for code, sized like [sm].
  TextStyle get mono => TextStyle(
    fontFamily: monoFontFamily,
    fontFamilyFallback: monoFontFamilyFallback,
    fontSize: 14,
    height: 20 / 14,
  );

  UuiTypography copyWith({
    String? fontFamily,
    List<String>? fontFamilyFallback,
    String? monoFontFamily,
    List<String>? monoFontFamilyFallback,
  }) {
    return UuiTypography(
      fontFamily: fontFamily ?? this.fontFamily,
      fontFamilyFallback: fontFamilyFallback ?? this.fontFamilyFallback,
      monoFontFamily: monoFontFamily ?? this.monoFontFamily,
      monoFontFamilyFallback:
          monoFontFamilyFallback ?? this.monoFontFamilyFallback,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UuiTypography &&
          other.fontFamily == fontFamily &&
          other.monoFontFamily == monoFontFamily;

  @override
  int get hashCode => Object.hash(fontFamily, monoFontFamily);
}

/// Convenience weight modifiers mirroring Tailwind's `font-*` classes.
extension UuiTextStyleX on TextStyle {
  TextStyle get regular => copyWith(fontWeight: UuiTypography.regular);
  TextStyle get medium => copyWith(fontWeight: UuiTypography.medium);
  TextStyle get semibold => copyWith(fontWeight: UuiTypography.semibold);
  TextStyle get bold => copyWith(fontWeight: UuiTypography.bold);

  /// Shorthand for `copyWith(color: color)`.
  TextStyle withColor(Color color) => copyWith(color: color);
}
