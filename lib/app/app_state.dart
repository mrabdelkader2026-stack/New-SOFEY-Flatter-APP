import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// Locked navy + gold palette extras that sit beside [SofeyTokens].
abstract final class SofeyPalette {
  static const deepNavy = Color(0xFF0B1026);
  static const navyGlass = Color(0xFF1C264A);
  static const navyMid = Color(0xFF16265C);
  static const gold = Color(0xFFE8B86A);
  static const goldLight = Color(0xFFF0CD96);
  static const indigo = Color(0xFF635BF6);
  static const engineSurface = Color(0xFFF8F7F4);
  static const cream = Color(0xFFF5EFE8);
}

/// Day/night for the Together header switch. Night is the locked navy look.
final ValueNotifier<ThemeMode> sofeyThemeMode =
    ValueNotifier<ThemeMode>(ThemeMode.dark);

/// Small local state for the base edition: personality sliders, routine
/// toggles, memories and ambience choice. Persisted as one JSON file in the
/// app support directory — on-device by default, nothing leaves the phone.
class SofeyLocalState extends ChangeNotifier {
  SofeyLocalState._();

  static final SofeyLocalState instance = SofeyLocalState._();

  double warmth = 0.85;
  double curiosity = 0.72;
  double encouragement = 0.8;
  double playfulness = 0.62;

  bool morningChat = true;
  bool eveningRelax = true;
  bool learnTogether = false;

  String ambience = 'Candlelit Loft';

  final List<String> memories = [];

  File? _file;
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final dir = await getApplicationSupportDirectory();
      _file = File('${dir.path}/sofey_local_state.json');
      if (await _file!.exists()) {
        final data = jsonDecode(await _file!.readAsString());
        if (data is Map<String, dynamic>) {
          warmth = _d(data['warmth'], warmth);
          curiosity = _d(data['curiosity'], curiosity);
          encouragement = _d(data['encouragement'], encouragement);
          playfulness = _d(data['playfulness'], playfulness);
          morningChat = data['morningChat'] as bool? ?? morningChat;
          eveningRelax = data['eveningRelax'] as bool? ?? eveningRelax;
          learnTogether = data['learnTogether'] as bool? ?? learnTogether;
          ambience = data['ambience'] as String? ?? ambience;
          final mem = data['memories'];
          if (mem is List) {
            memories
              ..clear()
              ..addAll(mem.whereType<String>());
          }
        }
      }
    } catch (_) {
      // A corrupt state file must never block boot; defaults stand.
    }
    notifyListeners();
  }

  static double _d(Object? v, double fallback) =>
      v is num ? v.toDouble().clamp(0.0, 1.0) : fallback;

  Future<void> _save() async {
    notifyListeners();
    try {
      final file = _file;
      if (file == null) return;
      await file.writeAsString(jsonEncode({
        'warmth': warmth,
        'curiosity': curiosity,
        'encouragement': encouragement,
        'playfulness': playfulness,
        'morningChat': morningChat,
        'eveningRelax': eveningRelax,
        'learnTogether': learnTogether,
        'ambience': ambience,
        'memories': memories,
      }));
    } catch (_) {
      // Persistence is best-effort in the base edition.
    }
  }

  void setSlider(String name, double value) {
    switch (name) {
      case 'warmth':
        warmth = value;
      case 'curiosity':
        curiosity = value;
      case 'encouragement':
        encouragement = value;
      case 'playfulness':
        playfulness = value;
    }
    _save();
  }

  void setRoutine(String name, bool value) {
    switch (name) {
      case 'morningChat':
        morningChat = value;
      case 'eveningRelax':
        eveningRelax = value;
      case 'learnTogether':
        learnTogether = value;
    }
    _save();
  }

  void setAmbience(String value) {
    ambience = value;
    _save();
  }

  void addMemory(String fact) {
    final text = fact.trim();
    if (text.isEmpty) return;
    memories.insert(0, text);
    _save();
  }

  void deleteMemoryAt(int index) {
    if (index < 0 || index >= memories.length) return;
    memories.removeAt(index);
    _save();
  }

  Future<void> clearAll() async {
    memories.clear();
    warmth = 0.85;
    curiosity = 0.72;
    encouragement = 0.8;
    playfulness = 0.62;
    morningChat = true;
    eveningRelax = true;
    learnTogether = false;
    ambience = 'Candlelit Loft';
    try {
      if (_file != null && await _file!.exists()) await _file!.delete();
    } catch (_) {}
    notifyListeners();
  }
}
