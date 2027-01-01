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
    ..write('<|im_start|>assistant\n')
    // Qwen3.5 renders this exact whitespace when thinking is off: an empty
    // think block the model then closes itself. Without it the model often
    // opens one and narrates its reasoning into the reply.
    ..write(' \n\n \n\n');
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

  /// Guards the start of a reply: a model that ignores the empty think block
  /// can still open one, or narrate a "Thinking Process:" list, before it
  /// answers. Everything before the answer is dropped here.
  bool _leadOpen = true;
  int _leadSeen = 0;

  bool get isStopped => _stopped;

  /// Returns true when the buffer is past any leading reasoning, false while
  /// the start is still ambiguous and must be held back.
  bool _stripLeading() {
    final text = _buffer.toString();
    _leadSeen = text.length;
    final trimmed = text.trimLeft();
    if (trimmed.isEmpty) return false;

    const close = '</think>';
    if (trimmed.startsWith('think')) {
      final at = text.indexOf(close);
      if (at < 0) return _leadSeen > 4096 ? _releaseLeading() : false;
      _buffer
        ..clear()
        ..write(text.substring(at + close.length));
      _leadOpen = false;
      return true;
    }

    for (final marker in const ['Thinking Process', 'Thinking:', 'Reasoning:']) {
      final lower = trimmed.toLowerCase();
      final m = marker.toLowerCase();
      if (lower.startsWith(m)) {
        final start = text.length - trimmed.length;
        var at = start + m.length;
        // The preamble usually ends with a blank line followed by a numbered
        // list, which is more reasoning. Keep dropping past those.
        while (true) {
          final blank = text.indexOf('\n\n', at);
          if (blank < 0) return _leadSeen > 4096 ? _releaseLeading() : false;
          var next = blank + 2;
          while (next < text.length && text[next] == '\n') {
            next++;
          }
          if (next >= text.length) return false;
          final line = text.substring(next).split('\n').first.trimLeft();
          final isList = RegExp(r'^(\d+[.)]|[-*\u2022])\s').hasMatch(line);
          if (!isList) {
            _buffer
              ..clear()
              ..write(text.substring(next));
            _leadOpen = false;
            return true;
          }
          at = next;
        }
      }
      if (m.startsWith(lower)) return false;
    }

    _leadOpen = false;
    return true;
  }

  bool _releaseLeading() {
    _leadOpen = false;
    return true;
  }

  String feed(String piece) {
    if (_stopped) return '';
    _buffer.write(piece);
    if (_leadOpen && !_stripLeading()) return '';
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

/// Bare acknowledgements a weak model falls back to instead of answering.
const Set<String> _bareAcknowledgements = {
  'أحسنت',
  'احسنت',
  'تمام',
  'حسنا',
  'حسناً',
  'طيب',
  'ماشي',
  'اوك',
  'أوك',
  'أوكي',
  'اوكي',
  'شكرا',
  'شكراً',
  'ok',
  'okay',
  'good',
  'thanks',
};

/// True when the reply is not an answer at all: empty, a single word, or a
/// bare acknowledgement. Those get one retry with a corrective instruction.
bool isDegenerateReply(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return true;
  final words = trimmed
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList(growable: false);
  final normalised =
      trimmed.replaceAll(RegExp(r'[.!,?؟،…]+'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
  if (_bareAcknowledgements.contains(normalised)) return true;
  return words.length <= 1;
}

/// Cuts a rambling reply back to its last finished sentence, so a turn that hit
/// the token cap does not end mid-thought. Leaves short text alone.
String trimToSentenceEnd(String text, {int minLength = 180}) {
  final trimmed = text.trimRight();
  if (trimmed.length < minLength) return trimmed;
  if (RegExp(r'[.!?؟…]$').hasMatch(trimmed)) return trimmed;
  final ends = RegExp(r'[.!?؟…]').allMatches(trimmed).toList(growable: false);
  if (ends.isEmpty) return trimmed;
  final cut = ends.last.end;
  if (cut < trimmed.length * 0.5) return trimmed;
  return trimmed.substring(0, cut).trimRight();
}
