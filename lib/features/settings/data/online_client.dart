import 'package:dio/dio.dart';
import 'package:sofey/features/settings/data/providers.dart';

/// A failed online call, with words Sameh can act on.
class OnlineFailure implements Exception {
  const OnlineFailure(
    this.message, {
    this.rateLimited = false,
    this.authFailed = false,
    this.retryAfter,
  });

  final String message;
  final bool rateLimited;
  final bool authFailed;
  final Duration? retryAfter;

  @override
  String toString() => message;
}

/// Talks to the user's own providers.
///
/// Ported from the Capacitor app (`src/clara/lib/groqClient.ts` and the Gemini
/// branch of `src/clara/lib/directApi.ts`): every provider except Google speaks
/// the OpenAI chat-completions shape, so one adapter covers them all, and
/// Google uses the Gemini REST shape.
class SofeyOnlineClient {
  SofeyOnlineClient({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const String geminiHost = 'https://generativelanguage.googleapis.com';

  Future<String> complete({
    required ProviderEntry provider,
    required String system,
    required String userMessage,
    int maxTokens = 400,
    double temperature = 0.8,
  }) async {
    if (!provider.configured) {
      throw OnlineFailure('${provider.label} has no key yet.');
    }
    final text = provider.isGoogle
        ? await _gemini(provider, system, userMessage, maxTokens, temperature)
        : await _openAiCompatible(
            provider, system, userMessage, maxTokens, temperature);
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw OnlineFailure('${provider.label} sent an empty answer.');
    }
    return trimmed;
  }

  Future<String> _openAiCompatible(
    ProviderEntry provider,
    String system,
    String userMessage,
    int maxTokens,
    double temperature,
  ) async {
    final base = provider.baseUrl.trim().isEmpty
        ? presetFor(provider.kind).baseUrl
        : provider.baseUrl.trim();
    final url = '${base.replaceAll(RegExp(r'/+$'), '')}/chat/completions';
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        url,
        options: Options(headers: {
          'Authorization': 'Bearer ${provider.key.trim()}',
          'Content-Type': 'application/json',
        }),
        data: {
          'model': provider.model,
          'messages': [
            {'role': 'system', 'content': system},
            {'role': 'user', 'content': userMessage},
          ],
          'max_tokens': maxTokens,
          'temperature': temperature,
        },
      );
      final choices = res.data?['choices'];
      if (choices is List && choices.isNotEmpty) {
        final message = choices.first['message'];
        if (message is Map && message['content'] is String) {
          return message['content'] as String;
        }
      }
      throw OnlineFailure('${provider.label} answered in a shape Sofey does not read.');
    } on DioException catch (e) {
      throw _explain(provider, e);
    }
  }

  Future<String> _gemini(
    ProviderEntry provider,
    String system,
    String userMessage,
    int maxTokens,
    double temperature,
  ) async {
    final model = provider.model.trim().isEmpty
        ? presetFor(ProviderKind.google).model
        : provider.model.trim();
    final url = '$geminiHost/v1beta/models/$model:generateContent';
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        url,
        queryParameters: {'key': provider.key.trim()},
        options: Options(headers: {'Content-Type': 'application/json'}),
        data: {
          'systemInstruction': {
            'parts': [
              {'text': system},
            ],
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': userMessage},
              ],
            },
          ],
          'generationConfig': {
            'maxOutputTokens': maxTokens,
            'temperature': temperature,
          },
        },
      );
      final candidates = res.data?['candidates'];
      if (candidates is List && candidates.isNotEmpty) {
        final parts = candidates.first['content']?['parts'];
        if (parts is List) {
          final text = parts
              .whereType<Map>()
              .map((p) => p['text'])
              .whereType<String>()
              .join();
          if (text.isNotEmpty) return text;
        }
      }
      throw OnlineFailure('${provider.label} answered in a shape Sofey does not read.');
    } on DioException catch (e) {
      throw _explain(provider, e);
    }
  }

  /// Turns the provider's own words into something he can act on.
  OnlineFailure _explain(ProviderEntry provider, DioException e) {
    final status = e.response?.statusCode;
    final detail = _detail(e.response?.data);
    final lower = detail.toLowerCase();
    final label = provider.label;

    if (status == 401) {
      return OnlineFailure(
        '$label did not accept this key. Copy it again from the provider dashboard.',
        authFailed: true,
      );
    }
    if (status == 403 &&
        RegExp(r'country|region|territory|not available|blocked|forbidden')
            .hasMatch(lower)) {
      return OnlineFailure(
        '$label refuses this region. Turn on a VPN and try again, or add '
        'another provider below it.',
        authFailed: true,
      );
    }
    if (status == 403) {
      return OnlineFailure('$label refused the key (HTTP 403). $detail',
          authFailed: true);
    }
    if (status == 404 ||
        RegExp(r'model_not_found|does not exist|no such model').hasMatch(lower)) {
      return OnlineFailure(
        '$label does not have this model. Open its model list and put the '
        'exact id in the Model field. $detail',
      );
    }
    if (status == 429) {
      return OnlineFailure(
        '$label is at its limit right now. Sofey will try the next provider.',
        rateLimited: true,
        retryAfter: _retryAfter(e.response?.headers),
      );
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return OnlineFailure('Could not reach $label. Check the connection.');
    }
    if (status != null) {
      return OnlineFailure('$label answered HTTP $status. $detail');
    }
    return OnlineFailure('$label failed: ${e.message ?? e.type.name}');
  }

  static Duration? _retryAfter(Headers? headers) {
    final raw = headers?.value('retry-after');
    if (raw == null) return null;
    final seconds = int.tryParse(raw.trim());
    if (seconds != null) return Duration(seconds: seconds.clamp(1, 3600));
    return null;
  }

  static String _detail(Object? data) {
    if (data is Map) {
      final error = data['error'];
      if (error is Map && error['message'] is String) {
        return error['message'] as String;
      }
      if (data['message'] is String) return data['message'] as String;
      return data.toString();
    }
    if (data is String) return data;
    return '';
  }
}
