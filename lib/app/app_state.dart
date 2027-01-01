import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sofey/app/backgrounds.dart';
import 'package:sofey/app/theme/tokens.dart';

/// Named palette constants kept for the Deep Navy + Gold theme values.
/// Screens should read the selected theme through [SofeyTokens] instead.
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

/// Day/night for the Together header switch. Night renders the selected
/// colour theme (Dark Olive by default); Day keeps the light look.
final ValueNotifier<ThemeMode> sofeyThemeMode =
    ValueNotifier<ThemeMode>(ThemeMode.dark);

/// True while the Engine tab is the visible branch. The shell is an
/// indexed stack, so Engine stays alive while hidden; it listens to this
/// to re-check which models are on the phone when it becomes visible
/// again (e.g. after a download finished in Talk).
final ValueNotifier<bool> sofeyEngineTabVisible = ValueNotifier<bool>(false);

/// Which tab the shell is showing right now (0 = Together).
final ValueNotifier<int> sofeyActiveTabIndex = ValueNotifier<int>(0);

/// The ambience scenes Sofey ships with today.
const List<String> sofeyAmbiences = [
  'Candlelit Loft',
  'Dancing Together',
  'Starlit Terrace',
];

/// Small local state for the base edition: personality sliders, routine
/// toggles, memories and ambience choice. Persisted as one JSON file in the
/// app support directory — on-device by default, nothing leaves the phone.
class SofeyLocalState extends ChangeNotifier {
  SofeyLocalState._();

  /// Test seam: a state backed by [file] instead of the app support dir.
  SofeyLocalState.forTest(File file) : _file = file;

  static final SofeyLocalState instance = SofeyLocalState._();

  double warmth = 0.85;
  double curiosity = 0.72;
  double encouragement = 0.8;
  double playfulness = 0.62;

  bool morningChat = true;
  bool eveningRelax = true;
  bool learnTogether = false;

  String ambience = 'Candlelit Loft';

  /// Selected embedded background still. Rome Balcony until Sameh picks
  /// another in Background & Ambience.
  String backgroundId = SofeyBackgrounds.defaultId;

  SofeyBackground get background => SofeyBackgrounds.byId(backgroundId);

  /// Selected colour theme. Dark Olive until Sameh picks another.
  SofeyThemeId themeId = SofeyThemes.defaultId;

  SofeyThemeOption get theme => SofeyThemes.byId(themeId);

  /// Whether Sofey keeps new memories on this phone (Engine → Privacy).
  bool memoriesEnabled = true;

  /// Whether this phone has been past the welcome screen once. The first
  /// open gets the first-open line; every open after it gets the other one.
  bool welcomeSeen = false;

  /// Flat backdrop, no motion (Engine → Reduced effects).
  bool reducedEffects = false;

  final List<String> memories = [];

  File? _file;
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      if (_file == null) {
        final dir = await getApplicationSupportDirectory();
        _file = File('${dir.path}/sofey_local_state.json');
      }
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
          backgroundId =
              SofeyBackgrounds.byId(data['background'] as String?).id;
          memoriesEnabled = data['memoriesEnabled'] as bool? ?? memoriesEnabled;
          welcomeSeen = data['welcomeSeen'] as bool? ?? welcomeSeen;
          reducedEffects = data['reducedEffects'] as bool? ?? reducedEffects;
          themeId = SofeyThemeId.fromStorage(data['theme']);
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
        'background': backgroundId,
        'memoriesEnabled': memoriesEnabled,
        'welcomeSeen': welcomeSeen,
        'reducedEffects': reducedEffects,
        'theme': themeId.storageKey,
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

  Future<void> setAmbience(String value) {
    ambience = value;
    return _save();
  }

  Future<void> setBackground(String id) {
    backgroundId = SofeyBackgrounds.byId(id).id;
    return _save();
  }

  /// Applies [id] immediately (the app listens to this state) and persists
  /// it. Selecting a colour theme also switches back to Night, since the
  /// four themes are the dark looks; Day remains the light look.
  Future<void> setTheme(SofeyThemeId id) {
    themeId = id;
    sofeyThemeMode.value = ThemeMode.dark;
    return _save();
  }

  /// Remembers that the welcome screen has been passed, so the next open
  /// greets him with the returning line instead of the first-open one.
  Future<void> markWelcomeSeen() {
    if (welcomeSeen) return Future<void>.value();
    welcomeSeen = true;
    return _save();
  }

  Future<void> setMemoriesEnabled(bool value) {
    memoriesEnabled = value;
    return _save();
  }

  Future<void> setReducedEffects(bool value) {
    reducedEffects = value;
    return _save();
  }

  void addMemory(String fact) {
    if (!memoriesEnabled) return;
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
    backgroundId = SofeyBackgrounds.defaultId;
    themeId = SofeyThemes.defaultId;
    memoriesEnabled = true;
    reducedEffects = false;
    try {
      if (_file != null && await _file!.exists()) await _file!.delete();
    } catch (_) {}
    notifyListeners();
  }
}
