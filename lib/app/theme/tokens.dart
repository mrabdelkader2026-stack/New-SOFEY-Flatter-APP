import 'package:flutter/material.dart';

@immutable
class SofeyTokens extends ThemeExtension<SofeyTokens> {
  const SofeyTokens({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.accentText,
    required this.accentSoft,
    required this.danger,
    required this.success,
    required this.border,
    required this.screenPad,
    required this.cardPad,
    required this.radiusCard,
    required this.radiusInput,
    required this.title,
    required this.section,
    required this.body,
    required this.arabicBody,
    required this.caption,
    required this.label,
  });

  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color text;
  final Color textMuted;
  final Color accent;
  final Color accentText;
  final Color accentSoft;
  final Color danger;
  final Color success;
  final Color border;
  final double screenPad;
  final double cardPad;
  final double radiusCard;
  final double radiusInput;
  final TextStyle title;
  final TextStyle section;
  final TextStyle body;
  final TextStyle arabicBody;
  final TextStyle caption;
  final TextStyle label;

  static const dark = SofeyTokens(
    bg: Color(0xFF120E08),
    surface: Color(0xFF1E1814),
    surfaceAlt: Color(0xFF2A1E14),
    text: Color(0xFFF5EFE8),
    textMuted: Color(0xB8F5EFE8),
    accent: Color(0xFFD9822B),
    accentText: Color(0xFFF0A654),
    accentSoft: Color(0x26D9822B),
    danger: Color(0xFFEF4444),
    success: Color(0xFF2FA347),
    border: Color(0xFF2E2620),
    screenPad: 20,
    cardPad: 14,
    radiusCard: 16,
    radiusInput: 12,
    title: TextStyle(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700),
    section: TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.08,
    ),
    body: TextStyle(fontSize: 14, height: 20 / 14),
    arabicBody: TextStyle(fontSize: 15, height: 1.6, letterSpacing: 0),
    caption: TextStyle(fontSize: 12, height: 16 / 12),
    label: TextStyle(fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w700),
  );

  static const light = SofeyTokens(
    bg: Color(0xFFFAF6F0),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFFFF7ED),
    text: Color(0xFF1E1815),
    textMuted: Color(0xB31E1815),
    accent: Color(0xFFD9822B),
    accentText: Color(0xFF9A4F0B),
    accentSoft: Color(0x1FD9822B),
    danger: Color(0xFFB91C1C),
    success: Color(0xFF1B7A2E),
    border: Color(0xFFE8DDD0),
    screenPad: 20,
    cardPad: 14,
    radiusCard: 16,
    radiusInput: 12,
    title: TextStyle(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700),
    section: TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.08,
    ),
    body: TextStyle(fontSize: 14, height: 20 / 14),
    arabicBody: TextStyle(fontSize: 15, height: 1.6, letterSpacing: 0),
    caption: TextStyle(fontSize: 12, height: 16 / 12),
    label: TextStyle(fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w700),
  );

  @override
  SofeyTokens copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? text,
    Color? textMuted,
    Color? accent,
    Color? accentText,
    Color? accentSoft,
    Color? danger,
    Color? success,
    Color? border,
  }) {
    return SofeyTokens(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentText: accentText ?? this.accentText,
      accentSoft: accentSoft ?? this.accentSoft,
      danger: danger ?? this.danger,
      success: success ?? this.success,
      border: border ?? this.border,
      screenPad: screenPad,
      cardPad: cardPad,
      radiusCard: radiusCard,
      radiusInput: radiusInput,
      title: title,
      section: section,
      body: body,
      arabicBody: arabicBody,
      caption: caption,
      label: label,
    );
  }

  @override
  SofeyTokens lerp(ThemeExtension<SofeyTokens>? other, double t) {
    if (other is! SofeyTokens) return this;
    return SofeyTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      success: Color.lerp(success, other.success, t)!,
      border: Color.lerp(border, other.border, t)!,
      screenPad: screenPad,
      cardPad: cardPad,
      radiusCard: radiusCard,
      radiusInput: radiusInput,
      title: title,
      section: section,
      body: body,
      arabicBody: arabicBody,
      caption: caption,
      label: label,
    );
  }
}
