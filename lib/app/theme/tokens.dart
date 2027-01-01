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
    bg: Color(0xFF0B1026),
    surface: Color(0xFF1C264A),
    surfaceAlt: Color(0xFF16265C),
    text: Color(0xFFF5EFE8),
    textMuted: Color(0xB8F5EFE8),
    accent: Color(0xFFE8B86A),
    accentText: Color(0xFFF0CD96),
    accentSoft: Color(0x26635BF6),
    danger: Color(0xFFDC2626),
    success: Color(0xFF16A34A),
    border: Color(0x33E8B86A),
    screenPad: 16,
    cardPad: 16,
    radiusCard: 20,
    radiusInput: 15,
    title:
        TextStyle(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700),
    section: TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.08,
    ),
    body: TextStyle(fontSize: 14, height: 20 / 14),
    arabicBody: TextStyle(fontSize: 15, height: 1.6, letterSpacing: 0),
    caption: TextStyle(fontSize: 12, height: 16 / 12),
    label:
        TextStyle(fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w700),
  );

  static const light = SofeyTokens(
    bg: Color(0xFFF8F7F4),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEEF0FA),
    text: Color(0xFF181C30),
    textMuted: Color(0xFF646C87),
    accent: Color(0xFFE8B86A),
    accentText: Color(0xFF635BF6),
    accentSoft: Color(0x1F635BF6),
    danger: Color(0xFFB91C1C),
    success: Color(0xFF1B7A2E),
    border: Color(0xFFE3E1F2),
    screenPad: 16,
    cardPad: 16,
    radiusCard: 20,
    radiusInput: 15,
    title:
        TextStyle(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700),
    section: TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.08,
    ),
    body: TextStyle(fontSize: 14, height: 20 / 14),
    arabicBody: TextStyle(fontSize: 15, height: 1.6, letterSpacing: 0),
    caption: TextStyle(fontSize: 12, height: 16 / 12),
    label:
        TextStyle(fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w700),
  );

  /// Deep Navy + Gold: the previously locked palette, kept as a choice.
  static const deepNavy = dark;

  static const darkOlive = SofeyTokens(
    bg: Color(0xFF1E2517),
    surface: Color(0xFF2A3320),
    surfaceAlt: Color(0xFF36422A),
    text: Color(0xFFF5EFE8),
    textMuted: Color(0xB8F5EFE8),
    accent: Color(0xFFC6B15C),
    accentText: Color(0xFFDCC98C),
    accentSoft: Color(0x338A9A5B),
    danger: Color(0xFFDC2626),
    success: Color(0xFF4CAF6D),
    border: Color(0x33C6B15C),
    screenPad: 16,
    cardPad: 16,
    radiusCard: 20,
    radiusInput: 15,
    title:
        TextStyle(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700),
    section: TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.08,
    ),
    body: TextStyle(fontSize: 14, height: 20 / 14),
    arabicBody: TextStyle(fontSize: 15, height: 1.6, letterSpacing: 0),
    caption: TextStyle(fontSize: 12, height: 16 / 12),
    label:
        TextStyle(fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w700),
  );

  static const velvetGlass = SofeyTokens(
    bg: Color(0xFF26162C),
    surface: Color(0xFF35203F),
    surfaceAlt: Color(0xFF432A52),
    text: Color(0xFFF5EFE8),
    textMuted: Color(0xB8F5EFE8),
    accent: Color(0xFFC484D8),
    accentText: Color(0xFFE8C4F0),
    accentSoft: Color(0x339254B0),
    danger: Color(0xFFDC2626),
    success: Color(0xFF4CAF6D),
    border: Color(0x33C484D8),
    screenPad: 16,
    cardPad: 16,
    radiusCard: 20,
    radiusInput: 15,
    title:
        TextStyle(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700),
    section: TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.08,
    ),
    body: TextStyle(fontSize: 14, height: 20 / 14),
    arabicBody: TextStyle(fontSize: 15, height: 1.6, letterSpacing: 0),
    caption: TextStyle(fontSize: 12, height: 16 / 12),
    label:
        TextStyle(fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w700),
  );

  static const warmBrown = SofeyTokens(
    bg: Color(0xFF2B1A12),
    surface: Color(0xFF3A2418),
    surfaceAlt: Color(0xFF4A2E1E),
    text: Color(0xFFF5EFE8),
    textMuted: Color(0xB8F5EFE8),
    accent: Color(0xFFE8B86A),
    accentText: Color(0xFFF0CD96),
    accentSoft: Color(0x33E8B86A),
    danger: Color(0xFFDC2626),
    success: Color(0xFF4CAF6D),
    border: Color(0x33E8B86A),
    screenPad: 16,
    cardPad: 16,
    radiusCard: 20,
    radiusInput: 15,
    title:
        TextStyle(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700),
    section: TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.08,
    ),
    body: TextStyle(fontSize: 14, height: 20 / 14),
    arabicBody: TextStyle(fontSize: 15, height: 1.6, letterSpacing: 0),
    caption: TextStyle(fontSize: 12, height: 16 / 12),
    label:
        TextStyle(fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w700),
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

/// The selectable colour themes offered in Background & Ambience.
/// The board look is the default for fresh installs; his four themes are the
/// choices he made, kept as they were.
enum SofeyThemeId {
  navyBoard('navy-board'),
  // The key moved so a phone that stored the old violet default (it was
  // ours, not his choice) falls back to navy once, then remembers violet
  // properly if he picks it again.
  violetBoard('violet-board-2'),
  darkOlive('dark-olive'),
  deepNavy('deep-navy'),
  velvetGlass('velvet-glass'),
  warmBrown('warm-brown');

  const SofeyThemeId(this.storageKey);

  /// Value persisted in the local-state JSON.
  final String storageKey;

  static SofeyThemeId fromStorage(Object? value) {
    for (final id in values) {
      if (id.storageKey == value) return id;
    }
    return SofeyThemes.defaultId;
  }
}

@immutable
class SofeyThemeOption {
  const SofeyThemeOption({
    required this.id,
    required this.label,
    required this.description,
    required this.tokens,
  });

  final SofeyThemeId id;
  final String label;
  final String description;
  final SofeyTokens tokens;
}

abstract final class SofeyThemes {
  static const SofeyThemeId defaultId = SofeyThemeId.navyBoard;

  static const List<SofeyThemeOption> all = [
    SofeyThemeOption(
      id: SofeyThemeId.navyBoard,
      label: 'Deep Navy + Gold',
      description: 'His navy ground, navy cards and bubbles, gold accents',
      tokens: SofeyTokens.deepNavy,
    ),
    SofeyThemeOption(
      id: SofeyThemeId.violetBoard,
      label: 'Board violet',
      description: 'The Dec 31 board set: navy ground, violet wash, gold',
      tokens: SofeyTokens.deepNavy,
    ),
    SofeyThemeOption(
      id: SofeyThemeId.darkOlive,
      label: 'Dark Olive',
      description: 'Deep olive, sage-gold and cream',
      tokens: SofeyTokens.darkOlive,
    ),
    SofeyThemeOption(
      id: SofeyThemeId.velvetGlass,
      label: 'Velvet Glass',
      description: 'Plum velvet with lilac light',
      tokens: SofeyTokens.velvetGlass,
    ),
    SofeyThemeOption(
      id: SofeyThemeId.warmBrown,
      label: 'Warm Brown + Gold',
      description: 'Warm brown with candlelit gold',
      tokens: SofeyTokens.warmBrown,
    ),
  ];

  static SofeyThemeOption byId(SofeyThemeId id) =>
      all.firstWhere((o) => o.id == id, orElse: () => all.first);
}
