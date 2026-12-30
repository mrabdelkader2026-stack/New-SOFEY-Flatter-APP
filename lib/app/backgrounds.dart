import 'dart:convert';
import 'dart:typed_data';

import 'package:sofey/app/backgrounds_data.dart';

/// One embedded background still. Sameh's supplied photos, used as-is
/// (resized only); no generated faces.
class SofeyBackground {
  const SofeyBackground({
    required this.id,
    required this.label,
    required this.base64Webp,
  });

  final String id;
  final String label;
  final String base64Webp;

  Uint8List get bytes => _cache.putIfAbsent(id, () => base64Decode(base64Webp));

  static final Map<String, Uint8List> _cache = {};
}

/// The eight stills shipped with this build. Rome Balcony is the default;
/// Sameh can change it in Background & Ambience and the choice persists.
abstract final class SofeyBackgrounds {
  static const String defaultId = 'rome-balcony';

  static const List<SofeyBackground> all = [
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
