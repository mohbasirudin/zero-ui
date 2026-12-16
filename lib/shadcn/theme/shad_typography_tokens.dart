import 'package:flutter/widgets.dart';

/// Typography scale tokens matching shadcn/ui defaults.
@immutable
class ShadTypographyTokens {
  const ShadTypographyTokens({
    this.fontFamily,
    this.monoFontFamily = 'monospace',
    this.h1 = const TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.9,
      height: 1.15,
    ),
    this.h2 = const TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.75,
      height: 1.2,
    ),
    this.h3 = const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.6,
      height: 1.25,
    ),
    this.h4 = const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      height: 1.3,
    ),
    this.p = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.75,
    ),
    this.blockquote = const TextStyle(
      fontSize: 16,
      fontStyle: FontStyle.italic,
      height: 1.6,
    ),
    this.lead = const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      height: 1.5,
    ),
    this.large = const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.4,
    ),
    this.small = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    this.muted = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    this.inlineCode = const TextStyle(
      fontFamily: 'monospace',
      fontSize: 13,
      fontWeight: FontWeight.w600,
      height: 1.4,
    ),
    this.body = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.43,
    ),
    this.bodySm = const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.38,
    ),
    this.bodyXs = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.33,
    ),
    this.label = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.2,
    ),
  });

  final String? fontFamily;
  final String monoFontFamily;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle h3;
  final TextStyle h4;
  final TextStyle p;
  final TextStyle blockquote;
  final TextStyle lead;
  final TextStyle large;
  final TextStyle small;
  final TextStyle muted;
  final TextStyle inlineCode;
  final TextStyle body;
  final TextStyle bodySm;
  final TextStyle bodyXs;
  final TextStyle label;

  TextStyle resolve(TextStyle style, {Color? color}) {
    return style.copyWith(
      fontFamily: style.fontFamily ?? fontFamily,
      color: color ?? style.color,
    );
  }

  ShadTypographyTokens copyWith({
    String? fontFamily,
    String? monoFontFamily,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? h3,
    TextStyle? h4,
    TextStyle? p,
    TextStyle? blockquote,
    TextStyle? lead,
    TextStyle? large,
    TextStyle? small,
    TextStyle? muted,
    TextStyle? inlineCode,
    TextStyle? body,
    TextStyle? bodySm,
    TextStyle? bodyXs,
    TextStyle? label,
  }) {
    return ShadTypographyTokens(
      fontFamily: fontFamily ?? this.fontFamily,
      monoFontFamily: monoFontFamily ?? this.monoFontFamily,
      h1: h1 ?? this.h1,
      h2: h2 ?? this.h2,
      h3: h3 ?? this.h3,
      h4: h4 ?? this.h4,
      p: p ?? this.p,
      blockquote: blockquote ?? this.blockquote,
      lead: lead ?? this.lead,
      large: large ?? this.large,
      small: small ?? this.small,
      muted: muted ?? this.muted,
      inlineCode: inlineCode ?? this.inlineCode,
      body: body ?? this.body,
      bodySm: bodySm ?? this.bodySm,
      bodyXs: bodyXs ?? this.bodyXs,
      label: label ?? this.label,
    );
  }

  static ShadTypographyTokens lerp(
    ShadTypographyTokens a,
    ShadTypographyTokens b,
    double t,
  ) {
    return ShadTypographyTokens(
      fontFamily: t < 0.5 ? a.fontFamily : b.fontFamily,
      monoFontFamily: t < 0.5 ? a.monoFontFamily : b.monoFontFamily,
      h1: TextStyle.lerp(a.h1, b.h1, t)!,
      h2: TextStyle.lerp(a.h2, b.h2, t)!,
      h3: TextStyle.lerp(a.h3, b.h3, t)!,
      h4: TextStyle.lerp(a.h4, b.h4, t)!,
      p: TextStyle.lerp(a.p, b.p, t)!,
      blockquote: TextStyle.lerp(a.blockquote, b.blockquote, t)!,
      lead: TextStyle.lerp(a.lead, b.lead, t)!,
      large: TextStyle.lerp(a.large, b.large, t)!,
      small: TextStyle.lerp(a.small, b.small, t)!,
      muted: TextStyle.lerp(a.muted, b.muted, t)!,
      inlineCode: TextStyle.lerp(a.inlineCode, b.inlineCode, t)!,
      body: TextStyle.lerp(a.body, b.body, t)!,
      bodySm: TextStyle.lerp(a.bodySm, b.bodySm, t)!,
      bodyXs: TextStyle.lerp(a.bodyXs, b.bodyXs, t)!,
      label: TextStyle.lerp(a.label, b.label, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShadTypographyTokens &&
        other.fontFamily == fontFamily &&
        other.monoFontFamily == monoFontFamily &&
        other.h1 == h1 &&
        other.h2 == h2 &&
        other.h3 == h3 &&
        other.h4 == h4 &&
        other.p == p &&
        other.blockquote == blockquote &&
        other.lead == lead &&
        other.large == large &&
        other.small == small &&
        other.muted == muted &&
        other.inlineCode == inlineCode &&
        other.body == body &&
        other.bodySm == bodySm &&
        other.bodyXs == bodyXs &&
        other.label == label;
  }

  @override
  int get hashCode => Object.hashAll([
        fontFamily,
        monoFontFamily,
        h1,
        h2,
        h3,
        h4,
        p,
        blockquote,
        lead,
        large,
        small,
        muted,
        inlineCode,
        body,
        bodySm,
        bodyXs,
        label,
      ]);
}
