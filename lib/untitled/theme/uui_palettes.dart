import 'package:flutter/widgets.dart';

/// A color scale (50..950) used to build Untitled UI color tokens.
@immutable
class UuiPalette {
  const UuiPalette(this.shades);

  /// Shade value (50, 100, 200 … 900, 950) to color.
  final Map<int, Color> shades;

  /// Returns the color for [shade], e.g. `palette[600]`.
  Color operator [](int shade) {
    final color = shades[shade];
    assert(color != null, 'UuiPalette has no shade $shade');
    return color ?? shades.values.first;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UuiPalette &&
          shades.length == other.shades.length &&
          shades.entries.every((e) => other.shades[e.key] == e.value);

  @override
  int get hashCode =>
      Object.hashAll(shades.entries.map((e) => Object.hash(e.key, e.value)));
}

/// Built-in Untitled UI palettes.
///
/// [brand] is Untitled UI's purple brand scale; the remaining scales are the
/// Tailwind CSS palettes the Untitled UI theme is built on.
abstract final class UuiPalettes {
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  /// Untitled UI brand (purple) palette.
  static const UuiPalette brand = UuiPalette({
    50: Color(0xFFF9F5FF),
    100: Color(0xFFF4EBFF),
    200: Color(0xFFE9D7FE),
    300: Color(0xFFD6BBFB),
    400: Color(0xFFB692F6),
    500: Color(0xFF9E77ED),
    600: Color(0xFF7F56D9),
    700: Color(0xFF6941C6),
    800: Color(0xFF53389E),
    900: Color(0xFF42307D),
    950: Color(0xFF2C1C5F),
  });

  static const UuiPalette slate = UuiPalette({
    50: Color(0xFFF8FAFC),
    100: Color(0xFFF1F5F9),
    200: Color(0xFFE2E8F0),
    300: Color(0xFFCBD5E1),
    400: Color(0xFF94A3B8),
    500: Color(0xFF64748B),
    600: Color(0xFF475569),
    700: Color(0xFF334155),
    800: Color(0xFF1E293B),
    900: Color(0xFF0F172A),
    950: Color(0xFF020617),
  });

  static const UuiPalette neutral = UuiPalette({
    50: Color(0xFFFAFAFA),
    100: Color(0xFFF5F5F5),
    200: Color(0xFFE5E5E5),
    300: Color(0xFFD4D4D4),
    400: Color(0xFFA3A3A3),
    500: Color(0xFF737373),
    600: Color(0xFF525252),
    700: Color(0xFF404040),
    800: Color(0xFF262626),
    900: Color(0xFF171717),
    950: Color(0xFF0A0A0A),
  });

  static const UuiPalette red = UuiPalette({
    50: Color(0xFFFEF2F2),
    100: Color(0xFFFEE2E2),
    200: Color(0xFFFECACA),
    300: Color(0xFFFCA5A5),
    400: Color(0xFFF87171),
    500: Color(0xFFEF4444),
    600: Color(0xFFDC2626),
    700: Color(0xFFB91C1C),
    800: Color(0xFF991B1B),
    900: Color(0xFF7F1D1D),
    950: Color(0xFF450A0A),
  });

  static const UuiPalette orange = UuiPalette({
    50: Color(0xFFFFF7ED),
    100: Color(0xFFFFEDD5),
    200: Color(0xFFFED7AA),
    300: Color(0xFFFDBA74),
    400: Color(0xFFFB923C),
    500: Color(0xFFF97316),
    600: Color(0xFFEA580C),
    700: Color(0xFFC2410C),
    800: Color(0xFF9A3412),
    900: Color(0xFF7C2D12),
    950: Color(0xFF431407),
  });

  static const UuiPalette amber = UuiPalette({
    50: Color(0xFFFFFBEB),
    100: Color(0xFFFEF3C7),
    200: Color(0xFFFDE68A),
    300: Color(0xFFFCD34D),
    400: Color(0xFFFBBF24),
    500: Color(0xFFF59E0B),
    600: Color(0xFFD97706),
    700: Color(0xFFB45309),
    800: Color(0xFF92400E),
    900: Color(0xFF78350F),
    950: Color(0xFF451A03),
  });

  static const UuiPalette yellow = UuiPalette({
    50: Color(0xFFFEFCE8),
    100: Color(0xFFFEF9C3),
    200: Color(0xFFFEF08A),
    300: Color(0xFFFDE047),
    400: Color(0xFFFACC15),
    500: Color(0xFFEAB308),
    600: Color(0xFFCA8A04),
    700: Color(0xFFA16207),
    800: Color(0xFF854D0E),
    900: Color(0xFF713F12),
    950: Color(0xFF422006),
  });

  static const UuiPalette green = UuiPalette({
    50: Color(0xFFF0FDF4),
    100: Color(0xFFDCFCE7),
    200: Color(0xFFBBF7D0),
    300: Color(0xFF86EFAC),
    400: Color(0xFF4ADE80),
    500: Color(0xFF22C55E),
    600: Color(0xFF16A34A),
    700: Color(0xFF15803D),
    800: Color(0xFF166534),
    900: Color(0xFF14532D),
    950: Color(0xFF052E16),
  });

  static const UuiPalette emerald = UuiPalette({
    50: Color(0xFFECFDF5),
    100: Color(0xFFD1FAE5),
    200: Color(0xFFA7F3D0),
    300: Color(0xFF6EE7B7),
    400: Color(0xFF34D399),
    500: Color(0xFF10B981),
    600: Color(0xFF059669),
    700: Color(0xFF047857),
    800: Color(0xFF065F46),
    900: Color(0xFF064E3B),
    950: Color(0xFF022C22),
  });

  static const UuiPalette sky = UuiPalette({
    50: Color(0xFFF0F9FF),
    100: Color(0xFFE0F2FE),
    200: Color(0xFFBAE6FD),
    300: Color(0xFF7DD3FC),
    400: Color(0xFF38BDF8),
    500: Color(0xFF0EA5E9),
    600: Color(0xFF0284C7),
    700: Color(0xFF0369A1),
    800: Color(0xFF075985),
    900: Color(0xFF0C4A6E),
    950: Color(0xFF082F49),
  });

  static const UuiPalette blue = UuiPalette({
    50: Color(0xFFEFF6FF),
    100: Color(0xFFDBEAFE),
    200: Color(0xFFBFDBFE),
    300: Color(0xFF93C5FD),
    400: Color(0xFF60A5FA),
    500: Color(0xFF3B82F6),
    600: Color(0xFF2563EB),
    700: Color(0xFF1D4ED8),
    800: Color(0xFF1E40AF),
    900: Color(0xFF1E3A8A),
    950: Color(0xFF172554),
  });

  static const UuiPalette indigo = UuiPalette({
    50: Color(0xFFEEF2FF),
    100: Color(0xFFE0E7FF),
    200: Color(0xFFC7D2FE),
    300: Color(0xFFA5B4FC),
    400: Color(0xFF818CF8),
    500: Color(0xFF6366F1),
    600: Color(0xFF4F46E5),
    700: Color(0xFF4338CA),
    800: Color(0xFF3730A3),
    900: Color(0xFF312E81),
    950: Color(0xFF1E1B4B),
  });

  static const UuiPalette purple = UuiPalette({
    50: Color(0xFFFAF5FF),
    100: Color(0xFFF3E8FF),
    200: Color(0xFFE9D5FF),
    300: Color(0xFFD8B4FE),
    400: Color(0xFFC084FC),
    500: Color(0xFFA855F7),
    600: Color(0xFF9333EA),
    700: Color(0xFF7E22CE),
    800: Color(0xFF6B21A8),
    900: Color(0xFF581C87),
    950: Color(0xFF3B0764),
  });

  static const UuiPalette fuchsia = UuiPalette({
    50: Color(0xFFFDF4FF),
    100: Color(0xFFFAE8FF),
    200: Color(0xFFF5D0FE),
    300: Color(0xFFF0ABFC),
    400: Color(0xFFE879F9),
    500: Color(0xFFD946EF),
    600: Color(0xFFC026D3),
    700: Color(0xFFA21CAF),
    800: Color(0xFF86198F),
    900: Color(0xFF701A75),
    950: Color(0xFF4A044E),
  });

  static const UuiPalette pink = UuiPalette({
    50: Color(0xFFFDF2F8),
    100: Color(0xFFFCE7F3),
    200: Color(0xFFFBCFE8),
    300: Color(0xFFF9A8D4),
    400: Color(0xFFF472B6),
    500: Color(0xFFEC4899),
    600: Color(0xFFDB2777),
    700: Color(0xFFBE185D),
    800: Color(0xFF9D174D),
    900: Color(0xFF831843),
    950: Color(0xFF500724),
  });
}
