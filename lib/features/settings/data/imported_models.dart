import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sofey/features/settings/data/model_manager.dart';

/// A GGUF he brought from his own storage.
///
/// Ported from the Capacitor app (`src/clara/lib/nativeModelFiles.ts` and the
/// pick/list/delete side of `SofeyModelFilesPlugin.java`): the file is copied
/// into the app's own models folder, so it survives the original being moved
/// or deleted, and it is listed with its size so it can be removed again.
class ImportedModel {
  const ImportedModel({
    required this.id,
    required this.name,
    required this.path,
    required this.bytes,
    required this.importedAt,
  });

  final String id;
  final String name;
  final String path;
  final int bytes;
  final int importedAt;

  String get sizeLabel {
    final mb = bytes / (1024 * 1024);
    return mb >= 1024
        ? '${(mb / 1024).toStringAsFixed(1)} GB'
        : '${mb.round()} MB';
  }

  ModelTier get tier => ModelTier(
        id: id,
        bytes: bytes,
        quant: 'GGUF',
        ctx: 4096,
        url: '',
        sha256Hex: '',
        label: name,
        localPath: path,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'path': path,
        'bytes': bytes,
        'importedAt': importedAt,
      };

  static ImportedModel fromJson(Map<String, Object?> json) => ImportedModel(
        id: json['id'] as String,
        name: json['name'] as String,
        path: json['path'] as String,
        bytes: (json['bytes'] as int?) ?? 0,
        importedAt: (json['importedAt'] as int?) ?? 0,
      );
}

/// The imported list, persisted next to the model files.
class ImportedModelStore extends ChangeNotifier {
  ImportedModelStore({File? file}) : _file = file;

  ImportedModelStore.forTest(File file) : _file = file;

  static final ImportedModelStore instance = ImportedModelStore();

  final File? _file;
  final List<ImportedModel> entries = [];
  bool _loaded = false;

  bool get isEmpty => entries.isEmpty;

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
            ..addAll(raw.whereType<Map>().map(
                (m) => ImportedModel.fromJson(m.cast<String, Object?>())));
        }
      }
    } catch (_) {
      // A corrupt list is an empty list.
    }
    // Drop entries whose file has gone.
    final alive = <ImportedModel>[];
    for (final e in entries) {
      if (await File(e.path).exists()) alive.add(e);
    }
    if (alive.length != entries.length) {
      entries
        ..clear()
        ..addAll(alive);
    }
    notifyListeners();
  }

  Future<File?> _resolve() async {
    if (_file != null) return _file;
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/sofey_imported_models.json');
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      final file = await _resolve();
      await file?.writeAsString(
          jsonEncode(entries.map((e) => e.toJson()).toList()));
    } catch (_) {
      // Best effort.
    }
  }

  Future<void> add(ImportedModel model) async {
    entries.removeWhere((e) => e.id == model.id);
    entries.add(model);
    await _save();
  }

  /// Removes the record and the copied file.
  Future<void> remove(String id) async {
    final i = entries.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final model = entries.removeAt(i);
    try {
      final f = File(model.path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // A file we cannot delete is still removed from the list.
    }
    await _save();
  }

  @visibleForTesting
  void resetForTest() {
    entries.clear();
    _loaded = true;
  }
}

/// Picks a `.gguf` from the phone and copies it into the app's models folder.
class SofeyModelImporter {
  SofeyModelImporter({
    ImportedModelStore? store,
    Future<Directory> Function()? modelsDir,
    Future<String?> Function()? pickPath,
  })  : _store = store ?? ImportedModelStore.instance,
        _modelsDir = modelsDir ?? _defaultModelsDir,
        _pickPath = pickPath ?? _defaultPickPath;

  final ImportedModelStore _store;
  final Future<Directory> Function() _modelsDir;
  final Future<String?> Function() _pickPath;

  static Future<Directory> _defaultModelsDir() async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/models');
  }

  static Future<String?> _defaultPickPath() async {
    // FileType.any on purpose: Android maps a custom extension to a MIME type
    // it does not know, and a .gguf filter would show him an empty picker.
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty) return null;
    return files.first.path;
  }

  /// Returns the imported model, or null when he backed out of the picker.
  /// Throws [ImportFailure] with words he can act on.
  Future<ImportedModel?> pickAndImport() async {
    final source = await _pickPath();
    if (source == null) return null;
    final file = File(source);
    if (!await file.exists()) {
      throw const ImportFailure('That file is not readable any more.');
    }
    if (!source.toLowerCase().endsWith('.gguf')) {
      throw const ImportFailure('Sofey needs a .gguf file.');
    }
    final bytes = await file.length();
    if (bytes < 1024 * 1024) {
      throw const ImportFailure('That file is too small to be a model.');
    }

    final dir = await _modelsDir();
    if (!await dir.exists()) await dir.create(recursive: true);
    final name = source.split(Platform.pathSeparator).last;
    final id = 'imported-${name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '-')}';
    final target = File('${dir.path}/$id');

    if (await target.exists() && await target.length() == bytes) {
      // Same file already imported: keep it, refresh the record.
      final existing = ImportedModel(
        id: id,
        name: name,
        path: target.path,
        bytes: bytes,
        importedAt: DateTime.now().millisecondsSinceEpoch,
      );
      await _store.add(existing);
      return existing;
    }

    await file.copy(target.path);
    final model = ImportedModel(
      id: id,
      name: name,
      path: target.path,
      bytes: bytes,
      importedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _store.add(model);
    return model;
  }
}

class ImportFailure implements Exception {
  const ImportFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Built-in tiers plus everything he imported, in one lookup so the engine,
/// the Engine tab and the settings screen cannot disagree.
abstract final class SofeyModelCatalog {
  /// The list the catalog reads. The app uses the singleton; tests point it at
  /// their own store so they never touch the phone's files.
  static ImportedModelStore store = ImportedModelStore.instance;

  static ModelTier? byId(String id) {
    final builtIn = ModelManager.tiers[id];
    if (builtIn != null) return builtIn;
    for (final m in store.entries) {
      if (m.id == id) return m.tier;
    }
    return null;
  }

  static bool contains(String id) => byId(id) != null;

  /// Built-in tiers in their own order, then imported models.
  static List<ModelTier> all() => [
        ...ModelManager.tiers.values,
        ...store.entries.map((e) => e.tier),
      ];
}
