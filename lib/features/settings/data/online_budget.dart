import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// The online guard, per provider.
///
/// Ported from the Capacitor app (`src/clara/lib/onlineBudget.ts`). Sofey does
/// not invent a quota: this is a local counter that stops his own phone from
/// hammering a free tier, plus the provider's own 429 cooldown when it answers
/// with one. It is not enforcement on the provider's side.
class OnlineBudget extends ChangeNotifier {
  OnlineBudget({File? file, DateTime Function()? now})
      : _file = file,
        _now = now ?? DateTime.now;

  /// Test seam.
  OnlineBudget.forTest(File file, {DateTime Function()? now})
      : this(file: file, now: now);

  static final OnlineBudget instance = OnlineBudget();

  /// A conservative default for providers that publish no number. It keeps the
  /// phone well inside any free tier; the provider's own 429 still wins.
  static const int defaultDailyLimit = 200;

  final File? _file;
  final DateTime Function() _now;

  final Map<String, int> _counts = {};
  final Map<String, int> _cooldownUntilMs = {};
  String _day = '';

  bool _loaded = false;

  static String dayKey(DateTime now) =>
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final file = await _resolve();
      if (file != null && await file.exists()) {
        final raw = jsonDecode(await file.readAsString());
        if (raw is Map) {
          _day = (raw['day'] as String?) ?? '';
          final counts = raw['counts'];
          if (counts is Map) {
            counts.forEach((k, v) {
              if (k is String && v is int) _counts[k] = v;
            });
          }
          final cooldowns = raw['cooldownUntil'];
          if (cooldowns is Map) {
            cooldowns.forEach((k, v) {
              if (k is String && v is int) _cooldownUntilMs[k] = v;
            });
          }
        }
      }
    } catch (_) {
      // A corrupt counter just means a fresh day.
    }
    _rollDayIfNeeded();
    notifyListeners();
  }

  Future<File?> _resolve() async {
    if (_file != null) return _file;
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/sofey_provider_usage.json');
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      final file = await _resolve();
      await file?.writeAsString(jsonEncode({
        'day': _day,
        'counts': _counts,
        'cooldownUntil': _cooldownUntilMs,
      }));
    } catch (_) {
      // Best effort.
    }
  }

  void _rollDayIfNeeded() {
    final today = dayKey(_now());
    if (_day == today) return;
    _day = today;
    _counts.clear();
  }

  int usedToday(String providerId) {
    _rollDayIfNeeded();
    return _counts[providerId] ?? 0;
  }

  Duration? cooldownRemaining(String providerId) {
    final until = _cooldownUntilMs[providerId];
    if (until == null) return null;
    final left = until - _now().millisecondsSinceEpoch;
    if (left <= 0) {
      _cooldownUntilMs.remove(providerId);
      return null;
    }
    return Duration(milliseconds: left);
  }

  bool canUse(String providerId, {int limit = defaultDailyLimit}) {
    if (cooldownRemaining(providerId) != null) return false;
    return usedToday(providerId) < limit;
  }

  Future<void> recordUse(String providerId) async {
    _rollDayIfNeeded();
    _counts[providerId] = (_counts[providerId] ?? 0) + 1;
    await _save();
  }

  /// The provider answered 429. Follow its own Retry-After when it sent one.
  Future<void> recordRateLimit(String providerId, {Duration? retryAfter}) async {
    final wait = retryAfter ?? const Duration(minutes: 15);
    _cooldownUntilMs[providerId] =
        _now().add(wait).millisecondsSinceEpoch;
    await _save();
  }

  Future<void> clearCooldown(String providerId) async {
    _cooldownUntilMs.remove(providerId);
    await _save();
  }

  @visibleForTesting
  void resetForTest() {
    _counts.clear();
    _cooldownUntilMs.clear();
    _day = dayKey(_now());
    _loaded = true;
  }
}
