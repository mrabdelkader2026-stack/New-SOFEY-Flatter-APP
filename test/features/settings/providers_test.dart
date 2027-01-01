import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/features/settings/data/engine_prefs.dart';
import 'package:sofey/features/settings/data/providers.dart';

void main() {
  group('provider presets', () {
    test('eight providers, each with a starting model', () {
      expect(providerPresets.length, 8);
      for (final p in providerPresets) {
        expect(p.label, isNotEmpty, reason: p.kind.name);
      }
      expect(presetFor(ProviderKind.groq).baseUrl,
          'https://api.groq.com/openai/v1');
      expect(presetFor(ProviderKind.google).baseUrl, isEmpty);
    });

    test('a key is masked to its ends', () {
      expect(maskProviderKey(''), '');
      expect(maskProviderKey('short'), '••••');
      expect(maskProviderKey('AIzaSyD-1234567890x9Q2'), 'AIza…x9Q2');
    });
  });

  group('provider store', () {
    late Directory dir;
    late File file;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('sofey_providers');
      file = File('${dir.path}/providers.json');
    });

    tearDown(() => dir.delete(recursive: true));

    test('add, edit, reorder and reload', () async {
      final store = ProviderStore.forTest(file);
      await store.load();
      expect(store.isEmpty, isTrue);

      final groq = store.add(ProviderKind.groq);
      final openai = store.add(ProviderKind.openai);
      expect(store.entries.length, 2);
      expect(store.hasConfiguredProvider, isFalse);

      await store.update(groq.id, key: 'gsk-123456789');
      expect(store.firstConfigured?.id, groq.id);

      await store.update(openai.id, key: 'sk-abcdefgh', model: 'gpt-4.1');
      await store.move(openai.id, -1);
      expect(store.firstConfigured?.id, openai.id);
      expect(store.byId(openai.id)?.model, 'gpt-4.1');

      final reloaded = ProviderStore.forTest(file);
      await reloaded.load();
      expect(reloaded.entries.map((e) => e.id), [openai.id, groq.id]);
      expect(reloaded.byId(groq.id)?.key, 'gsk-123456789');

      await reloaded.remove(groq.id);
      final raw = jsonDecode(await file.readAsString()) as List;
      expect(raw.length, 1);
    });

    test('a corrupt file is an empty list, not a crash', () async {
      await file.writeAsString('{not json');
      final store = ProviderStore.forTest(file);
      await store.load();
      expect(store.isEmpty, isTrue);
    });
  });

  group('who answers', () {
    test('on-device wins when a model is ready under auto', () {
      expect(
        decideAnswerSource(
            routing: EngineRouting.auto,
            engineReady: true,
            hasOnlineProvider: true),
        AnswerSource.onDevice,
      );
    });

    test('auto falls to the cloud only when no model is ready', () {
      expect(
        decideAnswerSource(
            routing: EngineRouting.auto,
            engineReady: false,
            hasOnlineProvider: true),
        AnswerSource.online,
      );
      expect(
        decideAnswerSource(
            routing: EngineRouting.auto,
            engineReady: false,
            hasOnlineProvider: false),
        AnswerSource.none,
      );
    });

    test('on-device never uses the cloud', () {
      expect(
        decideAnswerSource(
            routing: EngineRouting.onDevice,
            engineReady: false,
            hasOnlineProvider: true),
        AnswerSource.none,
      );
    });

    test('online needs a key', () {
      expect(
        decideAnswerSource(
            routing: EngineRouting.online,
            engineReady: true,
            hasOnlineProvider: false),
        AnswerSource.none,
      );
      expect(
        decideAnswerSource(
            routing: EngineRouting.online,
            engineReady: true,
            hasOnlineProvider: true),
        AnswerSource.online,
      );
    });

    test('the pill says what will answer', () {
      expect(
        enginePillLabel(
            routing: EngineRouting.online,
            engineReady: false,
            modelLabel: null,
            hasOnlineProvider: false),
        'Cloud · no key yet',
      );
      expect(
        enginePillLabel(
            routing: EngineRouting.auto,
            engineReady: true,
            modelLabel: 'Balanced',
            hasOnlineProvider: false),
        'Balanced · on-device',
      );
    });
  });

  group('engine preferences', () {
    late Directory dir;
    late File file;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('sofey_prefs');
      file = File('${dir.path}/prefs.json');
    });

    tearDown(() => dir.delete(recursive: true));

    test('routing, threads and the fallback switch persist', () async {
      final prefs = EnginePrefs.forTest(file);
      await prefs.load();
      expect(prefs.routing, EngineRouting.auto);
      expect(prefs.cpuThreads, 0);

      await prefs.setRouting(EngineRouting.online);
      await prefs.setCpuThreads(6);
      await prefs.setOnlineFallback(false);

      final reloaded = EnginePrefs.forTest(file);
      await reloaded.load();
      expect(reloaded.routing, EngineRouting.online);
      expect(reloaded.cpuThreads, 6);
      expect(reloaded.onlineFallback, isFalse);
    });

    test('threads: auto follows the core count, a choice wins', () {
      final prefs = EnginePrefs.forTest(file)..resetForTest();
      expect(prefs.resolveThreads(cores: 8), 6);
      expect(prefs.resolveThreads(cores: 4), 4);
      expect(prefs.resolveThreads(cores: 2), 2);
      prefs.cpuThreads = 3;
      expect(prefs.resolveThreads(cores: 8), 3);
    });

    test('an out-of-range stored thread count is ignored', () async {
      await file.writeAsString('{"routing":"online","cpuThreads":99}');
      final prefs = EnginePrefs.forTest(file);
      await prefs.load();
      expect(prefs.cpuThreads, 0);
      expect(prefs.routing, EngineRouting.online);
    });
  });
}
