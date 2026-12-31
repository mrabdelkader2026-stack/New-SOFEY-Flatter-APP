import 'package:flutter/material.dart';

/// One look for the whole app: the Dec 31 board set.
///
/// Deep navy, a single purple wash at the top, gold accents, one pill
/// language for every button, and Muse's five line icons. Every screen reads
/// from here so the five tabs cannot drift apart again.
abstract final class SofeyLook {
  static const bgTop = Color(0xFF2A2352);
  static const bgMid = Color(0xFF16142F);
  static const bgBottom = Color(0xFF0C1024);

  static const card = Color(0xFF232044);
  static const cardAlt = Color(0xFF2B2A52);
  static const cardDeep = Color(0xFF1B1938);
  static const border = Color(0x1FFFFFFF);
  static const borderGold = Color(0x40F0C48A);

  static const gold = Color(0xFFF0C48A);
  static const goldDeep = Color(0xFFE2AE68);
  static const text = Color(0xFFF7F4FF);
  static const muted = Color(0xFFA9A6C6);
  static const faint = Color(0xFF6F6C8F);

  static const peach = Color(0xFFF6D9A8);
  static const sky = Color(0xFFBFD8F5);
  static const violet = Color(0xFF8E7BE8);
  static const danger = Color(0xFFF08A8A);

  static const userBubble = Color(0xFF3D3A66);
  static const botBubble = Color(0xFF2B2F4D);
  static const navPill = Color(0xFF2C2856);

  static const LinearGradient backdrop = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [bgTop, bgMid, bgBottom],
    stops: [0.0, 0.42, 1.0],
  );

  static const LinearGradient pill = LinearGradient(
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

  static const TextStyle display = TextStyle(
    fontSize: 34,
    height: 1.08,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: text,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 22,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
    color: text,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 17.5,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: text,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14.5,
    height: 1.35,
    color: text,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 13,
    height: 1.35,
    color: muted,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.5,
    color: muted,
  );

  static const TextStyle goldLabel = TextStyle(
    fontSize: 11,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.5,
    color: gold,
  );
}
