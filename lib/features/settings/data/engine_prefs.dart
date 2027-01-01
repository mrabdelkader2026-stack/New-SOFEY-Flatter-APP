import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Who answers chat.
///
/// Ported from the Capacitor app (`src/clara/lib/engineRouting.ts` and
/// `src/clara/lib/cpuThreads.ts`). The routing choice and the CPU thread
/// preference both live here, on this phone.
enum EngineRouting { auto, onDevice, online }

extension EngineRoutingText on EngineRouting {
  String get label => switch (this) {
        EngineRouting.auto => 'Auto',
        EngineRouting.onDevice => 'On-device',
        EngineRouting.online => 'Online',
      };

  String get help => switch (this) {
        EngineRouting.auto =>
          'Chat runs on this phone once a model is ready; the cloud is used '
              'when you allow it and a provider has a key.',
        EngineRouting.onDevice => 'Everything stays on this phone. Never uses the cloud.',
        EngineRouting.online => 'Answers come from the cloud when you are connected.',
      };
}

/// What will really answer the next message.
enum AnswerSource { onDevice, online, none }

/// The routing rule, in one place so the screen and the chat cannot disagree.
AnswerSource decideAnswerSource({
  required EngineRouting routing,
  required bool engineReady,
  required bool hasOnlineProvider,
}) {
  switch (routing) {
    case EngineRouting.onDevice:
      return engineReady ? AnswerSource.onDevice : AnswerSource.none;
    case EngineRouting.online:
      return hasOnlineProvider ? AnswerSource.online : AnswerSource.none;
    case EngineRouting.auto:
      if (engineReady) return AnswerSource.onDevice;
      if (hasOnlineProvider) return AnswerSource.online;
      return AnswerSource.none;
  }
}

/// One-line label for the header engine pill.
String enginePillLabel({
  required EngineRouting routing,
  required bool engineReady,
  required String? modelLabel,
  required bool hasOnlineProvider,
}) {
  switch (routing) {
    case EngineRouting.online:
      return hasOnlineProvider ? 'Cloud · online' : 'Cloud · no key yet';
    case EngineRouting.onDevice:
      return engineReady ? '${modelLabel ?? 'Local model'} · on-device' : 'No model yet';
    case EngineRouting.auto:
      if (engineReady) return '${modelLabel ?? 'Local model'} · on-device';
      if (hasOnlineProvider) return 'Auto · cloud assist';
      return 'No model yet';
  }
}

/// Routing, the CPU thread preference and the online-fallback switch, saved as
/// one small JSON file in the app's private storage.
class EnginePrefs extends ChangeNotifier {
  EnginePrefs({File? file}) : _file = file;

  /// Test seam.
  EnginePrefs.forTest(File file) : _file = file;

  static final EnginePrefs instance = EnginePrefs();

  final File? _file;

  EngineRouting routing = EngineRouting.auto;

  /// 0 means automatic, which is the old app's rule: 4 to 6 threads by core
  /// count. A value from 2 to 8 overrides it.
  int cpuThreads = 0;

  /// The online fallback switch that the old app carried next to the budget.
  bool onlineFallback = true;

  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final file = await _resolve();
      if (file != null && await file.exists()) {
        final raw = jsonDecode(await file.readAsString());
        if (raw is Map) {
          final name = raw['routing'];
          routing = EngineRouting.values.firstWhere(
            (r) => r.name == name,
            orElse: () => EngineRouting.auto,
          );
          final threads = raw['cpuThreads'];
          if (threads is int && threads >= 2 && threads <= 8) {
            cpuThreads = threads;
          }
          onlineFallback = raw['onlineFallback'] as bool? ?? onlineFallback;
        }
      }
    } catch (_) {
      // Defaults stand.
    }
    notifyListeners();
  }

  Future<File?> _resolve() async {
    if (_file != null) return _file;
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/sofey_engine_prefs.json');
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      final file = await _resolve();
      await file?.writeAsString(jsonEncode({
        'routing': routing.name,
        'cpuThreads': cpuThreads,
        'onlineFallback': onlineFallback,
      }));
    } catch (_) {
      // Best effort.
    }
  }

  Future<void> setRouting(EngineRouting value) async {
    routing = value;
    await _save();
  }

  /// 0 = automatic, otherwise 2 to 8.
  Future<void> setCpuThreads(int value) async {
    cpuThreads = value == 0 ? 0 : value.clamp(2, 8);
    await _save();
  }

  Future<void> setOnlineFallback(bool value) async {
    onlineFallback = value;
    await _save();
  }

  /// The thread count handed to the engine: the preference when set, otherwise
  /// the old automatic rule of 4 to 6 by core count.
  int resolveThreads({int? cores}) {
    if (cpuThreads >= 2) return cpuThreads;
    final n = cores ?? 8;
    return n >= 8 ? 6 : (n >= 4 ? 4 : 2);
  }

  @visibleForTesting
  void resetForTest() {
    routing = EngineRouting.auto;
    cpuThreads = 0;
    onlineFallback = true;
    _loaded = true;
  }
}
