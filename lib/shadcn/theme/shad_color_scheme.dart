import 'package:flutter/widgets.dart';

/// Color tokens matching the shadcn/ui design system (light & dark themes).
@immutable
class ShadColorScheme {
  const ShadColorScheme({
    required this.brightness,
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.destructive,
    required this.destructiveForeground,
    required this.border,
    required this.input,
    required this.ring,
    required this.chart1,
    required this.chart2,
    required this.chart3,
    required this.chart4,
    required this.chart5,
    required this.sidebar,
    required this.sidebarForeground,
    required this.sidebarPrimary,
    required this.sidebarPrimaryForeground,
    required this.sidebarAccent,
    required this.sidebarAccentForeground,
    required this.sidebarBorder,
    required this.sidebarRing,
    required this.success,
    required this.successForeground,
    required this.warning,
    required this.warningForeground,
    required this.info,
    required this.infoForeground,
  });

  /// Default shadcn/ui light color scheme (Neutral palette).
  const ShadColorScheme.light({
    this.brightness = Brightness.light,
    this.background = const Color(0xFFFFFFFF),
    this.foreground = const Color(0xFF0A0A0A),
    this.card = const Color(0xFFFFFFFF),
    this.cardForeground = const Color(0xFF0A0A0A),
    this.popover = const Color(0xFFFFFFFF),
    this.popoverForeground = const Color(0xFF0A0A0A),
    this.primary = const Color(0xFF171717),
    this.primaryForeground = const Color(0xFFFAFAFA),
    this.secondary = const Color(0xFFF5F5F5),
    this.secondaryForeground = const Color(0xFF171717),
    this.muted = const Color(0xFFF5F5F5),
    this.mutedForeground = const Color(0xFF737373),
    this.accent = const Color(0xFFF5F5F5),
    this.accentForeground = const Color(0xFF171717),
    this.destructive = const Color(0xFFE7000B),
    this.destructiveForeground = const Color(0xFFFAFAFA),
    this.border = const Color(0xFFE5E5E5),
    this.input = const Color(0xFFE5E5E5),
    this.ring = const Color(0xFFA1A1A1),
    this.chart1 = const Color(0xFFF54A00),
    this.chart2 = const Color(0xFF009689),
    this.chart3 = const Color(0xFF104E64),
    this.chart4 = const Color(0xFFFFB900),
    this.chart5 = const Color(0xFFFE9A00),
    this.sidebar = const Color(0xFFFAFAFA),
    this.sidebarForeground = const Color(0xFF0A0A0A),
    this.sidebarPrimary = const Color(0xFF171717),
    this.sidebarPrimaryForeground = const Color(0xFFFAFAFA),
    this.sidebarAccent = const Color(0xFFF5F5F5),
    this.sidebarAccentForeground = const Color(0xFF171717),
    this.sidebarBorder = const Color(0xFFE5E5E5),
    this.sidebarRing = const Color(0xFFA1A1A1),
    this.success = const Color(0xFF16A34A),
    this.successForeground = const Color(0xFFFAFAFA),
    this.warning = const Color(0xFFD97706),
    this.warningForeground = const Color(0xFFFAFAFA),
    this.info = const Color(0xFF2563EB),
    this.infoForeground = const Color(0xFFFAFAFA),
  });

  /// Default shadcn/ui dark color scheme (Neutral palette).
  const ShadColorScheme.dark({
    this.brightness = Brightness.dark,
    this.background = const Color(0xFF0A0A0A),
    this.foreground = const Color(0xFFFAFAFA),
    this.card = const Color(0xFF171717),
    this.cardForeground = const Color(0xFFFAFAFA),
    this.popover = const Color(0xFF171717),
    this.popoverForeground = const Color(0xFFFAFAFA),
    this.primary = const Color(0xFFE5E5E5),
    this.primaryForeground = const Color(0xFF171717),
    this.secondary = const Color(0xFF262626),
    this.secondaryForeground = const Color(0xFFFAFAFA),
    this.muted = const Color(0xFF262626),
    this.mutedForeground = const Color(0xFFA1A1A1),
    this.accent = const Color(0xFF262626),
    this.accentForeground = const Color(0xFFFAFAFA),
    this.destructive = const Color(0xFFFF6467),
    this.destructiveForeground = const Color(0xFFFAFAFA),
    this.border = const Color(0x1AFFFFFF),
    this.input = const Color(0x26FFFFFF),
    this.ring = const Color(0xFF737373),
    this.chart1 = const Color(0xFF1447E6),
    this.chart2 = const Color(0xFF00BC7D),
    this.chart3 = const Color(0xFFFE9A00),
    this.chart4 = const Color(0xFFAD46FF),
    this.chart5 = const Color(0xFFFF2056),
    this.sidebar = const Color(0xFF171717),
    this.sidebarForeground = const Color(0xFFFAFAFA),
    this.sidebarPrimary = const Color(0xFF1447E6),
    this.sidebarPrimaryForeground = const Color(0xFFFAFAFA),
    this.sidebarAccent = const Color(0xFF262626),
    this.sidebarAccentForeground = const Color(0xFFFAFAFA),
    this.sidebarBorder = const Color(0x1AFFFFFF),
    this.sidebarRing = const Color(0xFF737373),
    this.success = const Color(0xFF22C55E),
    this.successForeground = const Color(0xFF052E16),
    this.warning = const Color(0xFFF59E0B),
    this.warningForeground = const Color(0xFF451A03),
    this.info = const Color(0xFF60A5FA),
    this.infoForeground = const Color(0xFF172554),
  });

  final Brightness brightness;
  final Color background;
  final Color foreground;
  final Color card;
  final Color cardForeground;
  final Color popover;
  final Color popoverForeground;
  final Color primary;
  final Color primaryForeground;
  final Color secondary;
  final Color secondaryForeground;
  final Color muted;
  final Color mutedForeground;
  final Color accent;
  final Color accentForeground;
  final Color destructive;
  final Color destructiveForeground;
  final Color border;
  final Color input;
  final Color ring;
  final Color chart1;
  final Color chart2;
  final Color chart3;
  final Color chart4;
  final Color chart5;
  final Color sidebar;
  final Color sidebarForeground;
  final Color sidebarPrimary;
  final Color sidebarPrimaryForeground;
  final Color sidebarAccent;
  final Color sidebarAccentForeground;
  final Color sidebarBorder;
  final Color sidebarRing;
  final Color success;
  final Color successForeground;
  final Color warning;
  final Color warningForeground;
  final Color info;
  final Color infoForeground;

  /// Returns chart colors in order `[chart1..chart5]`.
  List<Color> get chartColors => [chart1, chart2, chart3, chart4, chart5];

  ShadColorScheme copyWith({
    Brightness? brightness,
    Color? background,
    Color? foreground,
    Color? card,
    Color? cardForeground,
    Color? popover,
    Color? popoverForeground,
    Color? primary,
    Color? primaryForeground,
    Color? secondary,
    Color? secondaryForeground,
    Color? muted,
    Color? mutedForeground,
    Color? accent,
    Color? accentForeground,
    Color? destructive,
    Color? destructiveForeground,
    Color? border,
    Color? input,
    Color? ring,
    Color? chart1,
    Color? chart2,
    Color? chart3,
    Color? chart4,
    Color? chart5,
    Color? sidebar,
    Color? sidebarForeground,
    Color? sidebarPrimary,
    Color? sidebarPrimaryForeground,
    Color? sidebarAccent,
    Color? sidebarAccentForeground,
    Color? sidebarBorder,
    Color? sidebarRing,
    Color? success,
    Color? successForeground,
    Color? warning,
    Color? warningForeground,
    Color? info,
    Color? infoForeground,
  }) {
    return ShadColorScheme(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      card: card ?? this.card,
      cardForeground: cardForeground ?? this.cardForeground,
      popover: popover ?? this.popover,
      popoverForeground: popoverForeground ?? this.popoverForeground,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      secondary: secondary ?? this.secondary,
      secondaryForeground: secondaryForeground ?? this.secondaryForeground,
      muted: muted ?? this.muted,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      destructive: destructive ?? this.destructive,
      destructiveForeground:
          destructiveForeground ?? this.destructiveForeground,
      border: border ?? this.border,
      input: input ?? this.input,
      ring: ring ?? this.ring,
      chart1: chart1 ?? this.chart1,
      chart2: chart2 ?? this.chart2,
      chart3: chart3 ?? this.chart3,
      chart4: chart4 ?? this.chart4,
      chart5: chart5 ?? this.chart5,
      sidebar: sidebar ?? this.sidebar,
      sidebarForeground: sidebarForeground ?? this.sidebarForeground,
      sidebarPrimary: sidebarPrimary ?? this.sidebarPrimary,
      sidebarPrimaryForeground:
          sidebarPrimaryForeground ?? this.sidebarPrimaryForeground,
      sidebarAccent: sidebarAccent ?? this.sidebarAccent,
      sidebarAccentForeground:
          sidebarAccentForeground ?? this.sidebarAccentForeground,
      sidebarBorder: sidebarBorder ?? this.sidebarBorder,
      sidebarRing: sidebarRing ?? this.sidebarRing,
      success: success ?? this.success,
      successForeground: successForeground ?? this.successForeground,
      warning: warning ?? this.warning,
      warningForeground: warningForeground ?? this.warningForeground,
      info: info ?? this.info,
      infoForeground: infoForeground ?? this.infoForeground,
    );
  }

  static ShadColorScheme lerp(ShadColorScheme a, ShadColorScheme b, double t) {
    return ShadColorScheme(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      background: Color.lerp(a.background, b.background, t)!,
      foreground: Color.lerp(a.foreground, b.foreground, t)!,
      card: Color.lerp(a.card, b.card, t)!,
      cardForeground: Color.lerp(a.cardForeground, b.cardForeground, t)!,
      popover: Color.lerp(a.popover, b.popover, t)!,
      popoverForeground: Color.lerp(
        a.popoverForeground,
        b.popoverForeground,
        t,
      )!,
      primary: Color.lerp(a.primary, b.primary, t)!,
      primaryForeground: Color.lerp(
        a.primaryForeground,
        b.primaryForeground,
        t,
      )!,
      secondary: Color.lerp(a.secondary, b.secondary, t)!,
      secondaryForeground: Color.lerp(
        a.secondaryForeground,
        b.secondaryForeground,
        t,
      )!,
      muted: Color.lerp(a.muted, b.muted, t)!,
      mutedForeground: Color.lerp(a.mutedForeground, b.mutedForeground, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
      accentForeground: Color.lerp(a.accentForeground, b.accentForeground, t)!,
      destructive: Color.lerp(a.destructive, b.destructive, t)!,
      destructiveForeground: Color.lerp(
        a.destructiveForeground,
        b.destructiveForeground,
        t,
      )!,
      border: Color.lerp(a.border, b.border, t)!,
      input: Color.lerp(a.input, b.input, t)!,
      ring: Color.lerp(a.ring, b.ring, t)!,
      chart1: Color.lerp(a.chart1, b.chart1, t)!,
      chart2: Color.lerp(a.chart2, b.chart2, t)!,
      chart3: Color.lerp(a.chart3, b.chart3, t)!,
      chart4: Color.lerp(a.chart4, b.chart4, t)!,
      chart5: Color.lerp(a.chart5, b.chart5, t)!,
      sidebar: Color.lerp(a.sidebar, b.sidebar, t)!,
      sidebarForeground: Color.lerp(
        a.sidebarForeground,
        b.sidebarForeground,
        t,
      )!,
      sidebarPrimary: Color.lerp(a.sidebarPrimary, b.sidebarPrimary, t)!,
      sidebarPrimaryForeground: Color.lerp(
        a.sidebarPrimaryForeground,
        b.sidebarPrimaryForeground,
        t,
      )!,
      sidebarAccent: Color.lerp(a.sidebarAccent, b.sidebarAccent, t)!,
      sidebarAccentForeground: Color.lerp(
        a.sidebarAccentForeground,
        b.sidebarAccentForeground,
        t,
      )!,
      sidebarBorder: Color.lerp(a.sidebarBorder, b.sidebarBorder, t)!,
      sidebarRing: Color.lerp(a.sidebarRing, b.sidebarRing, t)!,
      success: Color.lerp(a.success, b.success, t)!,
      successForeground: Color.lerp(
        a.successForeground,
        b.successForeground,
        t,
      )!,
      warning: Color.lerp(a.warning, b.warning, t)!,
      warningForeground: Color.lerp(
        a.warningForeground,
        b.warningForeground,
        t,
      )!,
      info: Color.lerp(a.info, b.info, t)!,
      infoForeground: Color.lerp(a.infoForeground, b.infoForeground, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShadColorScheme &&
        other.brightness == brightness &&
        other.background == background &&
        other.foreground == foreground &&
        other.card == card &&
        other.cardForeground == cardForeground &&
        other.popover == popover &&
        other.popoverForeground == popoverForeground &&
        other.primary == primary &&
        other.primaryForeground == primaryForeground &&
        other.secondary == secondary &&
        other.secondaryForeground == secondaryForeground &&
        other.muted == muted &&
        other.mutedForeground == mutedForeground &&
        other.accent == accent &&
        other.accentForeground == accentForeground &&
        other.destructive == destructive &&
        other.destructiveForeground == destructiveForeground &&
        other.border == border &&
        other.input == input &&
        other.ring == ring &&
        other.chart1 == chart1 &&
        other.chart2 == chart2 &&
        other.chart3 == chart3 &&
        other.chart4 == chart4 &&
        other.chart5 == chart5 &&
        other.sidebar == sidebar &&
        other.sidebarForeground == sidebarForeground &&
        other.sidebarPrimary == sidebarPrimary &&
        other.sidebarPrimaryForeground == sidebarPrimaryForeground &&
        other.sidebarAccent == sidebarAccent &&
        other.sidebarAccentForeground == sidebarAccentForeground &&
        other.sidebarBorder == sidebarBorder &&
        other.sidebarRing == sidebarRing &&
        other.success == success &&
        other.successForeground == successForeground &&
        other.warning == warning &&
        other.warningForeground == warningForeground &&
        other.info == info &&
        other.infoForeground == infoForeground;
  }

  @override
  int get hashCode => Object.hashAll([
    brightness,
    background,
    foreground,
    card,
    cardForeground,
    popover,
    popoverForeground,
    primary,
    primaryForeground,
    secondary,
    secondaryForeground,
    muted,
    mutedForeground,
    accent,
    accentForeground,
    destructive,
    destructiveForeground,
    border,
    input,
    ring,
    chart1,
    chart2,
    chart3,
    chart4,
    chart5,
    sidebar,
    sidebarForeground,
    sidebarPrimary,
    sidebarPrimaryForeground,
    sidebarAccent,
    sidebarAccentForeground,
    sidebarBorder,
    sidebarRing,
    success,
    successForeground,
    warning,
    warningForeground,
    info,
    infoForeground,
  ]);
}
