import 'package:flutter/material.dart';
import 'package:sofey/app/theme/tokens.dart';

/// The colours the whole app paints with.
///
/// One palette object, chosen by the theme picker in Settings. The board look
/// is [boardViolet]; the other four come from his own themes in `tokens.dart`.
@immutable
class SofeyColors {
  const SofeyColors({
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.card,
    required this.cardAlt,
    required this.cardDeep,
    required this.border,
    required this.borderGold,
    required this.gold,
    required this.goldDeep,
    required this.text,
    required this.muted,
    required this.faint,
    required this.peach,
    required this.sky,
    required this.danger,
    required this.userBubble,
    required this.botBubble,
    required this.navPill,
  });

  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;
  final Color card;
  final Color cardAlt;
  final Color cardDeep;
  final Color border;
  final Color borderGold;
  final Color gold;
  final Color goldDeep;
  final Color text;
  final Color muted;
  final Color faint;
  final Color peach;
  final Color sky;
  final Color danger;
  final Color userBubble;
  final Color botBubble;
  final Color navPill;

  /// The Dec 31 board set: deep navy at the bottom, one violet wash at the top.
  static const boardViolet = SofeyColors(
    bgTop: Color(0xFF2A2352),
    bgMid: Color(0xFF16142F),
    bgBottom: Color(0xFF0C1024),
    card: Color(0xFF232044),
    cardAlt: Color(0xFF2B2A52),
    cardDeep: Color(0xFF1B1938),
    border: Color(0x1FFFFFFF),
    borderGold: Color(0x40F0C48A),
    gold: Color(0xFFF0C48A),
    goldDeep: Color(0xFFE2AE68),
    text: Color(0xFFF7F4FF),
    muted: Color(0xFFA9A6C6),
    faint: Color(0xFF6F6C8F),
    peach: Color(0xFFF6D9A8),
    sky: Color(0xFFBFD8F5),
    danger: Color(0xFFF08A8A),
    userBubble: Color(0xFF3D3A66),
    botBubble: Color(0xFF2B2F4D),
    navPill: Color(0xFF2C2856),
  );

  /// His Deep Navy + Gold, worn in the board layout: navy ground, navy cards,
  /// navy bubbles and a navy nav pill, with his gold on top.
  static const boardNavy = SofeyColors(
    bgTop: Color(0xFF16265C),
    bgMid: Color(0xFF101B3E),
    bgBottom: Color(0xFF0B1026),
    card: Color(0xFF1C264A),
    cardAlt: Color(0xFF16265C),
    cardDeep: Color(0xFF0E1734),
    border: Color(0x33E8B86A),
    borderGold: Color(0x40E8B86A),
    gold: Color(0xFFE8B86A),
    goldDeep: Color(0xFFF0CD96),
    text: Color(0xFFF5EFE8),
    muted: Color(0xB8F5EFE8),
    faint: Color(0x73F5EFE8),
    peach: Color(0xFFF0CD96),
    sky: Color(0xFFBFD8F5),
    danger: Color(0xFFDC2626),
    userBubble: Color(0xFF16265C),
    botBubble: Color(0xFF1C264A),
    navPill: Color(0xFF1C264A),
  );

  /// Builds a palette from one of his themes, so a theme he chose keeps its
  /// own ground, cards and accent instead of being a tint over the board look.
  factory SofeyColors.fromTokens(SofeyTokens t) {
    Color mix(Color a, Color b, double x) => Color.lerp(a, b, x)!;
    return SofeyColors(
      bgTop: t.bg,
      bgMid: mix(t.bg, t.surface, 0.55),
      bgBottom: mix(t.bg, const Color(0xFF000000), 0.35),
      card: t.surface,
      cardAlt: t.surfaceAlt,
      cardDeep: mix(t.bg, t.surface, 0.35),
      border: t.border,
      borderGold: t.accent.withValues(alpha: 0.28),
      gold: t.accent,
      goldDeep: t.accentText,
      text: t.text,
      muted: t.textMuted,
      faint: mix(t.textMuted, t.bg, 0.45),
      peach: t.accentText,
      sky: mix(t.accent, const Color(0xFFFFFFFF), 0.55),
      danger: t.danger,
      userBubble: t.surfaceAlt,
      botBubble: t.surface,
      navPill: mix(t.bg, t.accent, 0.16),
    );
  }

  static SofeyColors forTheme(SofeyThemeId id) {
    if (id == SofeyThemeId.navyBoard || id == SofeyThemeId.deepNavy) {
      return boardNavy;
    }
    if (id == SofeyThemeId.violetBoard) return boardViolet;
    return SofeyColors.fromTokens(SofeyThemes.byId(id).tokens);
  }
}

/// The app's one look: palette, gradients and type.
///
/// Every screen reads from here, so the five tabs cannot drift apart, and the
/// theme picker changes them all at once by swapping [palette].
abstract final class SofeyLook {
  static SofeyColors palette = SofeyColors.boardNavy;

  /// Swaps the palette. Called from `main.dart` when the theme choice changes.
  static void applyTheme(SofeyThemeId id) {
    palette = SofeyColors.forTheme(id);
  }

  static Color get bgTop => palette.bgTop;
  static Color get bgMid => palette.bgMid;
  static Color get bgBottom => palette.bgBottom;
  static Color get card => palette.card;
  static Color get cardAlt => palette.cardAlt;
  static Color get cardDeep => palette.cardDeep;
  static Color get border => palette.border;
  static Color get borderGold => palette.borderGold;
  static Color get gold => palette.gold;
  static Color get goldDeep => palette.goldDeep;
  static Color get text => palette.text;
  static Color get muted => palette.muted;
  static Color get faint => palette.faint;
  static Color get peach => palette.peach;
  static Color get sky => palette.sky;
  static Color get danger => palette.danger;
  static Color get userBubble => palette.userBubble;
  static Color get botBubble => palette.botBubble;
  static Color get navPill => palette.navPill;

  static LinearGradient get backdrop => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [bgTop, bgMid, bgBottom],
        stops: const [0.0, 0.42, 1.0],
      );

  static LinearGradient get pill => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [peach, sky],
      );

  static const LinearGradient tileFade = LinearGradient(
    begin: Alignment.center,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0xD90A0A18)],
    stops: [0.45, 1.0],
  );

  static TextStyle get display => TextStyle(
        fontSize: 34,
        height: 1.08,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: text,
      );

  static TextStyle get h2 => TextStyle(
        fontSize: 22,
        height: 1.15,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
        color: text,
      );

  static TextStyle get cardTitle => TextStyle(
        fontSize: 17.5,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: text,
      );

  static TextStyle get body => TextStyle(
        fontSize: 14.5,
        height: 1.35,
        color: text,
      );

  static TextStyle get caption => TextStyle(
        fontSize: 13,
        height: 1.35,
        color: muted,
      );

  static TextStyle get label => TextStyle(
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5,
        color: muted,
      );

  static TextStyle get goldLabel => TextStyle(
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5,
        color: gold,
      );
}
