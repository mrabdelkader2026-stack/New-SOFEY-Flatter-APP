/// Chat prompt formats and stop-sequence handling for on-device GGUF models.
///
/// Pure Dart (no Flutter) so the same code is exercised by `flutter test`, by
/// `dart tool/engine_smoke.dart` and on the phone.
library;

/// A prompt format for one model family.
class ChatTemplate {
  const ChatTemplate({
    required this.id,
    required this.stopStrings,
    required this.render,
  });

  final String id;

  /// Sequences that end the model turn. Generation stops when one appears.
  final List<String> stopStrings;

  final String Function({
    required String system,
    required List<String> memories,
    required String userMessage,
  }) render;
}

/// Qwen2.5 / ChatML format.
String buildChatmlPrompt({
  required String system,
  required List<String> memories,
  required String userMessage,
}) {
  final sb = StringBuffer()
    ..write('<|im_start|>system\n')
    ..write(system);
  if (memories.isNotEmpty) {
    sb.write('\n\nThings you remember about him:');
    for (final fact in memories) {
      sb.write('\n- $fact');
    }
  }
  sb
    ..write('<|im_end|>\n')
    ..write('<|im_start|>user\n')
    ..write(userMessage)
    ..write('<|im_end|>\n')
    ..write('<|im_start|>assistant\n');
  return sb.toString();
}

/// Gemma 2 / Gemma 3 turn format.
String buildGemmaPrompt({
  required String system,
  required List<String> memories,
  required String userMessage,
}) {
  final sb = StringBuffer()
    ..writeln('<start_of_turn>user')
    ..writeln(system);
  if (memories.isNotEmpty) {
    sb.writeln('Things you remember:');
    for (final fact in memories) {
      sb.writeln('- $fact');
    }
  }
  sb
    ..writeln()
    ..writeln(userMessage)
    ..writeln('<end_of_turn>')
    ..writeln('<start_of_turn>model');
  return sb.toString();
}

const ChatTemplate chatmlTemplate = ChatTemplate(
  id: 'chatml',
  stopStrings: ['<|im_end|>', '<|im_start|>'],
  render: buildChatmlPrompt,
);

const ChatTemplate gemmaTemplate = ChatTemplate(
  id: 'gemma',
  stopStrings: ['<end_of_turn>', '<start_of_turn>'],
  render: buildGemmaPrompt,
);

const Map<String, ChatTemplate> chatTemplates = {
  'chatml': chatmlTemplate,
  'gemma': gemmaTemplate,
};

ChatTemplate templateById(String id) => chatTemplates[id] ?? chatmlTemplate;

/// Holds back text that might be the beginning of a stop sequence, so a stop
/// marker never reaches the screen even when it arrives split across tokens.
class StopFilter {
  StopFilter(List<String> stopStrings)
      : _stops = stopStrings.where((s) => s.isNotEmpty).toList(growable: false);

  final List<String> _stops;
  final StringBuffer _buffer = StringBuffer();
  bool _stopped = false;

  bool get isStopped => _stopped;

  /// Returns the text that is safe to show. Empty when everything seen so far
  /// is still a possible stop prefix.
  String feed(String piece) {
    if (_stopped) return '';
    _buffer.write(piece);
    var text = _buffer.toString();

    var cut = -1;
    for (final stop in _stops) {
      final at = text.indexOf(stop);
      if (at >= 0 && (cut < 0 || at < cut)) cut = at;
    }
    if (cut >= 0) {
      final emit = text.substring(0, cut);
      _buffer.clear();
      _stopped = true;
      return emit;
    }

    var hold = 0;
    for (final stop in _stops) {
      final max = stop.length - 1 < text.length ? stop.length - 1 : text.length;
      for (var k = max; k > hold; k--) {
        if (text.endsWith(stop.substring(0, k))) {
          hold = k;
          break;
        }
      }
    }
    if (hold == 0) {
      _buffer.clear();
      return text;
    }
    final emit = text.substring(0, text.length - hold);
    _buffer
      ..clear()
      ..write(text.substring(text.length - hold));
    return emit;
  }

  /// Whatever is still held back once generation ended on its own.
  String flush() {
    final rest = _buffer.toString();
    _buffer.clear();
    return rest;
  }
}
