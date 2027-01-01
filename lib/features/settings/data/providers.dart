import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// The online providers Sameh can add himself.
///
/// Ported from the Capacitor app (`src/clara/lib/aiProvider.ts`): nothing is
/// built in, the list starts empty, each row carries its own key, base URL and
/// model, and requests go to the first row that has a key. Every provider
/// except Google speaks the OpenAI chat-completions shape.
enum ProviderKind {
  google,
  groq,
  openai,
  openrouter,
  together,
  qwen,
  zai,
  custom,
}

/// Only fills in a base URL and a starting model. Both stay editable, so a
/// renamed model is a one-field fix instead of a new build.
class ProviderPreset {
  const ProviderPreset({
    required this.kind,
    required this.label,
    required this.baseUrl,
    required this.model,
    required this.keysUrl,
  });

  final ProviderKind kind;
  final String label;
  final String baseUrl;
  final String model;
  final String keysUrl;
}

const List<ProviderPreset> providerPresets = [
  ProviderPreset(
    kind: ProviderKind.google,
    label: 'Google Gemini',
    baseUrl: '',
    model: 'gemini-3.1-flash-lite',
    keysUrl: 'https://aistudio.google.com/apikey',
  ),
  ProviderPreset(
    kind: ProviderKind.groq,
    label: 'Groq',
    baseUrl: 'https://api.groq.com/openai/v1',
    model: 'openai/gpt-oss-120b',
    keysUrl: 'https://console.groq.com/keys',
  ),
  ProviderPreset(
    kind: ProviderKind.openai,
    label: 'OpenAI',
    baseUrl: 'https://api.openai.com/v1',
    model: 'gpt-4o-mini',
    keysUrl: 'https://platform.openai.com/api-keys',
  ),
  ProviderPreset(
    kind: ProviderKind.openrouter,
    label: 'OpenRouter',
    baseUrl: 'https://openrouter.ai/api/v1',
    model: 'openai/gpt-4o-mini',
    keysUrl: 'https://openrouter.ai/keys',
  ),
  ProviderPreset(
    kind: ProviderKind.together,
    label: 'Together',
    baseUrl: 'https://api.together.xyz/v1',
    model: 'meta-llama/Llama-3.3-70B-Instruct-Turbo',
    keysUrl: 'https://api.together.ai/settings/api-keys',
  ),
  ProviderPreset(
    kind: ProviderKind.qwen,
    label: 'Qwen (DashScope)',
    baseUrl: 'https://dashscope-intl.aliyuncs.com/compatible-mode/v1',
    model: 'qwen-plus',
    keysUrl: 'https://bailian.console.alibabacloud.com/',
  ),
  ProviderPreset(
    kind: ProviderKind.zai,
    label: 'Z.ai (GLM)',
    baseUrl: 'https://api.z.ai/api/paas/v4',
    model: 'glm-4.6',
    keysUrl: 'https://z.ai/manage-apikey/apikey-list',
  ),
  ProviderPreset(
    kind: ProviderKind.custom,
    label: 'Other (OpenAI-compatible)',
    baseUrl: '',
    model: '',
    keysUrl: '',
  ),
];

ProviderPreset presetFor(ProviderKind kind) =>
    providerPresets.firstWhere((p) => p.kind == kind);

/// One row in the provider list.
class ProviderEntry {
  ProviderEntry({
    required this.id,
    required this.kind,
    required this.label,
    this.key = '',
    String? baseUrl,
    String? model,
  })  : baseUrl = baseUrl ?? presetFor(kind).baseUrl,
        model = model ?? presetFor(kind).model;

  final String id;
  final ProviderKind kind;
  String label;
  String key;
  String baseUrl;
  String model;

  bool get configured => key.trim().isNotEmpty;
  bool get isGoogle => kind == ProviderKind.google;

  Map<String, Object?> toJson() => {
        'id': id,
        'kind': kind.name,
        'label': label,
        'key': key,
        'baseUrl': baseUrl,
        'model': model,
      };

  static ProviderEntry fromJson(Map<String, Object?> json) {
    final kind = ProviderKind.values.firstWhere(
      (k) => k.name == json['kind'],
      orElse: () => ProviderKind.custom,
    );
    return ProviderEntry(
      id: (json['id'] as String?) ?? 'prov-${kind.name}',
      kind: kind,
      label: (json['label'] as String?) ?? presetFor(kind).label,
      key: (json['key'] as String?) ?? '',
      baseUrl: (json['baseUrl'] as String?) ?? presetFor(kind).baseUrl,
      model: (json['model'] as String?) ?? presetFor(kind).model,
    );
  }
}

/// Shows only the end of a key, e.g. "AIza…x9Q2".
String maskProviderKey(String key) {
  final k = key.trim();
  if (k.isEmpty) return '';
  return k.length > 8 ? '${k.substring(0, 4)}…${k.substring(k.length - 4)}' : '••••';
}

/// The provider list, persisted as one JSON file in the app's private storage
/// (the Flutter equivalent of the old app's local storage).
class ProviderStore extends ChangeNotifier {
  ProviderStore({File? file}) : _file = file;

  /// Test seam: a store backed by [file] instead of the app support dir.
  ProviderStore.forTest(File file) : _file = file;

  static final ProviderStore instance = ProviderStore();

  final File? _file;
  final List<ProviderEntry> entries = [];
  bool _loaded = false;
  int _counter = 0;

  bool get isEmpty => entries.isEmpty;
  List<ProviderEntry> get configured =>
      entries.where((e) => e.configured).toList(growable: false);
  bool get hasConfiguredProvider => configured.isNotEmpty;

  /// The provider that answers next: the first configured row.
  ProviderEntry? get firstConfigured =>
      configured.isEmpty ? null : configured.first;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final file = await _resolve();
      if (file != null && await file.exists()) {
        final raw = jsonDecode(await file.readAsString());
        if (raw is List) {
          entries
            ..clear()
            ..addAll(raw
                .whereType<Map>()
                .map((m) => ProviderEntry.fromJson(m.cast<String, Object?>())));
        }
      }
    } catch (_) {
      // A corrupt list must never block the settings screen.
    }
    notifyListeners();
  }

  Future<File?> _resolve() async {
    if (_file != null) return _file;
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/sofey_providers.json');
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      final file = await _resolve();
      await file?.writeAsString(
        jsonEncode(entries.map((e) => e.toJson()).toList()),
      );
    } catch (_) {
      // Best effort, same as the rest of the local state.
    }
  }

  ProviderEntry add(ProviderKind kind) {
    final entry = ProviderEntry(
      id: 'prov-${kind.name}-${DateTime.now().microsecondsSinceEpoch}-${_counter++}',
      kind: kind,
      label: presetFor(kind).label,
    );
    entries.add(entry);
    _save();
    return entry;
  }

  ProviderEntry? byId(String id) {
    for (final e in entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  Future<void> update(
    String id, {
    String? key,
    String? baseUrl,
    String? model,
    String? label,
  }) async {
    final e = byId(id);
    if (e == null) return;
    if (key != null) e.key = key.trim();
    if (baseUrl != null) e.baseUrl = baseUrl.trim();
    if (model != null) e.model = model.trim();
    if (label != null) e.label = label.trim();
    await _save();
  }

  Future<void> remove(String id) async {
    entries.removeWhere((e) => e.id == id);
    await _save();
  }

  /// Moves a row up or down the failover order.
  Future<void> move(String id, int delta) async {
    final i = entries.indexWhere((e) => e.id == id);
    final j = i + delta;
    if (i < 0 || j < 0 || j >= entries.length) return;
    final e = entries.removeAt(i);
    entries.insert(j, e);
    await _save();
  }

  @visibleForTesting
  void resetForTest() {
    entries.clear();
    _loaded = true;
  }
}
