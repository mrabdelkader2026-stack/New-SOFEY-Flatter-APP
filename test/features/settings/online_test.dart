import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/features/settings/data/imported_models.dart';
import 'package:sofey/features/settings/data/model_manager.dart';
import 'package:sofey/features/settings/data/online_budget.dart';
import 'package:sofey/features/settings/data/online_client.dart';
import 'package:sofey/features/settings/data/providers.dart';

/// A Dio adapter that answers from a function, so the client can be tested
/// without a network.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

Dio _dioAnswering(int status, Object body, {Map<String, String>? headers}) {
  // Default Dio behaviour: 4xx and 5xx raise a DioException, which is what the
  // client's error mapping is written against.
  final dio = Dio();
  dio.httpClientAdapter = _FakeAdapter((options) => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
          ...?headers?.map((k, v) => MapEntry(k, [v])),
        },
      ));
  return dio;
}

ProviderEntry _groq({String key = 'gsk-test-123456789'}) => ProviderEntry(
      id: 'prov-groq',
      kind: ProviderKind.groq,
      label: 'Groq',
      key: key,
    );

void main() {
  group('online budget', () {
    late Directory dir;
    late File file;
    var now = DateTime(2027, 1, 1, 10);

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('sofey_budget');
      file = File('${dir.path}/usage.json');
      now = DateTime(2027, 1, 1, 10);
    });

    tearDown(() => dir.delete(recursive: true));

    test('counts per provider, per day', () async {
      final budget = OnlineBudget.forTest(file, now: () => now);
      await budget.load();
      expect(budget.canUse('prov-groq'), isTrue);
      await budget.recordUse('prov-groq');
      await budget.recordUse('prov-groq');
      expect(budget.usedToday('prov-groq'), 2);
      expect(budget.usedToday('prov-openai'), 0);

      now = DateTime(2027, 1, 2, 9);
      expect(budget.usedToday('prov-groq'), 0);
    });

    test('stops at the daily limit', () async {
      final budget = OnlineBudget.forTest(file, now: () => now);
      await budget.load();
      for (var i = 0; i < 3; i++) {
        await budget.recordUse('prov-groq');
      }
      expect(budget.canUse('prov-groq', limit: 3), isFalse);
      expect(budget.canUse('prov-groq', limit: 4), isTrue);
    });

    test('a 429 sets a cooldown that ends on its own', () async {
      final budget = OnlineBudget.forTest(file, now: () => now);
      await budget.load();
      await budget.recordRateLimit('prov-groq',
          retryAfter: const Duration(minutes: 5));
      expect(budget.canUse('prov-groq'), isFalse);
      expect(budget.cooldownRemaining('prov-groq')?.inMinutes, 5);

      now = now.add(const Duration(minutes: 6));
      expect(budget.canUse('prov-groq'), isTrue);
      expect(budget.cooldownRemaining('prov-groq'), isNull);
    });

    test('usage survives a restart', () async {
      final budget = OnlineBudget.forTest(file, now: () => now);
      await budget.load();
      await budget.recordUse('prov-groq');
      final reloaded = OnlineBudget.forTest(file, now: () => now);
      await reloaded.load();
      expect(reloaded.usedToday('prov-groq'), 1);
    });
  });

  group('online client', () {
    test('an OpenAI-compatible provider returns the message content', () async {
      final client = SofeyOnlineClient(
        dio: _dioAnswering(200, {
          'choices': [
            {
              'message': {'content': 'أهلاً يا سامح'}
            }
          ]
        }),
      );
      final reply = await client.complete(
        provider: _groq(),
        system: 'system',
        userMessage: 'hello',
      );
      expect(reply, 'أهلاً يا سامح');
    });

    test('Gemini returns the joined parts', () async {
      final client = SofeyOnlineClient(
        dio: _dioAnswering(200, {
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'part one '},
                  {'text': 'part two'},
                ]
              }
            }
          ]
        }),
      );
      final reply = await client.complete(
        provider: ProviderEntry(
          id: 'prov-google',
          kind: ProviderKind.google,
          label: 'Google Gemini',
          key: 'AIza-test-key',
        ),
        system: 'system',
        userMessage: 'hello',
      );
      expect(reply, 'part one part two');
    });

    test('a rejected key says so in words he can act on', () async {
      final client = SofeyOnlineClient(
        dio: _dioAnswering(401, {
          'error': {'message': 'Invalid API Key'}
        }),
      );
      OnlineFailure? failure;
      try {
        await client.complete(provider: _groq(), system: 's', userMessage: 'u');
      } on OnlineFailure catch (e) {
        failure = e;
      }
      expect(failure, isNotNull);
      expect(failure!.authFailed, isTrue);
      expect(failure.message, contains('did not accept this key'));
    });

    test('a 429 is rate limited and carries the wait', () async {
      final client = SofeyOnlineClient(
        dio: _dioAnswering(429, {
          'error': {'message': 'rate limit'}
        }, headers: {'retry-after': '42'}),
      );
      OnlineFailure? failure;
      try {
        await client.complete(provider: _groq(), system: 's', userMessage: 'u');
      } on OnlineFailure catch (e) {
        failure = e;
      }
      expect(failure, isNotNull);
      expect(failure!.rateLimited, isTrue);
      expect(failure.retryAfter, const Duration(seconds: 42));
    });

    test('an unknown model names the model field', () async {
      final client = SofeyOnlineClient(
        dio: _dioAnswering(404, {
          'error': {'message': 'model_not_found'}
        }),
      );
      OnlineFailure? failure;
      try {
        await client.complete(provider: _groq(), system: 's', userMessage: 'u');
      } on OnlineFailure catch (e) {
        failure = e;
      }
      expect(failure?.message, contains('Model field'));
    });

    test('a provider without a key is refused before any request', () async {
      final client = SofeyOnlineClient(dio: _dioAnswering(200, {}));
      OnlineFailure? failure;
      try {
        await client.complete(
            provider: _groq(key: '  '), system: 's', userMessage: 'u');
      } on OnlineFailure catch (e) {
        failure = e;
      }
      expect(failure?.message, contains('no key yet'));
    });
  });

  group('importing a model', () {
    late Directory dir;
    late File store;
    late File source;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('sofey_import');
      store = File('${dir.path}/imported.json');
      source = File('${dir.path}/my-model.gguf');
      await source.writeAsBytes(List<int>.filled(2 * 1024 * 1024, 7));
    });

    tearDown(() => dir.delete(recursive: true));

    test('a .gguf is copied in, listed, and removable', () async {
      final models = Directory('${dir.path}/models');
      final imported = ImportedModelStore.forTest(store);
      await imported.load();
      SofeyModelCatalog.store = imported;

      final importer = SofeyModelImporter(
        store: imported,
        modelsDir: () async => models,
        pickPath: () async => source.path,
      );
      final model = await importer.pickAndImport();
      expect(model, isNotNull);
      expect(await File(model!.path).exists(), isTrue);
      expect(imported.entries.length, 1);
      expect(SofeyModelCatalog.contains(model.id), isTrue);
      expect(SofeyModelCatalog.byId(model.id)?.isImported, isTrue);

      await imported.remove(model.id);
      expect(await File(model.path).exists(), isFalse);
      expect(SofeyModelCatalog.contains(model.id), isFalse);
    });

    test('cancelling the picker imports nothing', () async {
      final imported = ImportedModelStore.forTest(store);
      await imported.load();
      final importer = SofeyModelImporter(
        store: imported,
        modelsDir: () async => Directory('${dir.path}/models'),
        pickPath: () async => null,
      );
      expect(await importer.pickAndImport(), isNull);
      expect(imported.isEmpty, isTrue);
    });

    test('a file that is not a .gguf is refused with a reason', () async {
      final wrong = File('${dir.path}/photo.png');
      await wrong.writeAsBytes(List<int>.filled(2 * 1024 * 1024, 1));
      final importer = SofeyModelImporter(
        store: ImportedModelStore.forTest(store),
        modelsDir: () async => Directory('${dir.path}/models'),
        pickPath: () async => wrong.path,
      );
      Object? failure;
      try {
        await importer.pickAndImport();
      } catch (e) {
        failure = e;
      }
      expect(failure, isA<ImportFailure>());
    });

    test('the built-in catalog still answers for its own tiers', () {
      expect(SofeyModelCatalog.byId('balanced')?.isImported, isFalse);
      expect(SofeyModelCatalog.byId('nope'), isNull);
      expect(SofeyModelCatalog.all().map((t) => t.id),
          containsAll(ModelManager.tiers.keys));
    });
  });
}
