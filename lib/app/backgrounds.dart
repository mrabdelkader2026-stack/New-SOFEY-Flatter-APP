import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'package:sofey/app/backgrounds_data.dart';

/// One embedded background still. Sameh's supplied photos, used as-is
/// (resized only); no generated faces.
class SofeyBackground {
  const SofeyBackground({
    required this.id,
    required this.label,
    this.base64Webp = '',
    this.assetPath,
    this.figureTint = const Color(0xFFFFFFFF),
    this.figureOpacity = 1.0,
  });

  final String id;
  final String label;
  final String base64Webp;

  /// A bundled plate (the Dec 31 art set) when the still is not embedded.
  final String? assetPath;

  /// Each scene grades the figure to its own light. The tint is a multiply,
  /// so white leaves her untouched and a warm tint pulls her into firelight.
  final Color figureTint;
  final double figureOpacity;

  bool get isAsset => assetPath != null;

  Uint8List get bytes => _cache.putIfAbsent(id, () => base64Decode(base64Webp));

  /// The still itself, whichever way it ships.
  Widget image({
    BoxFit fit = BoxFit.cover,
    Alignment alignment = Alignment.center,
    int? cacheWidth,
    Key? key,
  }) {
    if (isAsset) {
      return Image.asset(assetPath!,
          key: key,
          fit: fit,
          alignment: alignment,
          cacheWidth: cacheWidth,
          gaplessPlayback: true);
    }
    return Image.memory(bytes,
        key: key,
        fit: fit,
        alignment: alignment,
        cacheWidth: cacheWidth,
        gaplessPlayback: true);
  }

  static final Map<String, Uint8List> _cache = {};
}

/// The eight stills shipped with this build. Rome Balcony is the default;
/// Sameh can change it in Background & Ambience and the choice persists.
abstract final class SofeyBackgrounds {
  static const String defaultId = 'cafe';

  /// The figure that stands in the scenes, on a transparent matte.
  static const String figureAsset = 'assets/scenes/figure.png';

  static const List<SofeyBackground> all = [
    SofeyBackground(
        id: 'cafe',
        label: 'Café',
        assetPath: 'assets/scenes/cafe.jpg',
        figureTint: Color(0xFFFFF4E8),
        figureOpacity: 0.96),
    SofeyBackground(
        id: 'sunset-coast',
        label: 'Sunset Coast',
        assetPath: 'assets/scenes/sunset-coast.jpg',
        figureTint: Color(0xFFFFC489),
        figureOpacity: 0.84),
    SofeyBackground(
        id: 'rainy-loft',
        label: 'Rainy Loft',
        assetPath: 'assets/scenes/rainy-loft.jpg',
        figureTint: Color(0xFFB4BCE6),
        figureOpacity: 0.78),
    SofeyBackground(
        id: 'pine-cabin',
        label: 'Pine Cabin',
        assetPath: 'assets/scenes/pine-cabin.jpg',
        figureTint: Color(0xFFFFD2A6),
        figureOpacity: 0.86),
    SofeyBackground(
        id: 'rome-balcony', label: 'Rome Balcony', base64Webp: bg_rome_balcony),
    SofeyBackground(
        id: 'rome-balcony-evening',
        label: 'Rome Balcony Evening',
        base64Webp: bg_rome_balcony_evening),
    SofeyBackground(
        id: 'balcony-embrace',
        label: 'Balcony Embrace',
        base64Webp: bg_balcony_embrace),
    SofeyBackground(
        id: 'venice-umbrella',
        label: 'Venice Umbrella',
        base64Webp: bg_venice_umbrella),
    SofeyBackground(
        id: 'snow-mountains',
        label: 'Snow Mountains',
        base64Webp: bg_snow_mountains),
    SofeyBackground(
        id: 'cafe-together',
        label: 'Cafe Together',
        base64Webp: bg_cafe_together),
    SofeyBackground(
        id: 'night-stairs', label: 'Night Stairs', base64Webp: bg_night_stairs),
    SofeyBackground(
        id: 'night-city', label: 'Night City', base64Webp: bg_night_city),
  ];

  static SofeyBackground byId(String? id) => all.firstWhere(
        (b) => b.id == id,
        orElse: () => all.first,
      );
}
