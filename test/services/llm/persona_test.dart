import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/services/llm/persona.dart';

/// Formal-Arabic shapes the persona must not produce. Kept in the test so the
/// shipped bundle never carries them.
const List<String> formalArabicTraps = [
  'كيف يمكنني مساعدتك',
  'كيف يمكنني',
  'أنا بخير، شكراً',
  'شكراً لك',
  'هل تحتاج',
];

void main() {
  test('never quotes the formal phrasings it is steering away from', () {
    for (final trap in formalArabicTraps) {
      expect(
        sofeySystemPrompt.contains(trap),
        isFalse,
        reason:
            'the prompt must not contain "$trap": a small model copies what it reads',
      );
      expect(sofeyRetryNudge.contains(trap), isFalse);
    }
  });

  test('names the dialect and shows two Egyptian example turns', () {
    expect(sofeySystemPrompt, contains('العامية المصرية'));
    expect(sofeySystemPrompt, contains('أمثلة على أسلوبك'));
    expect(sofeySystemPrompt, contains('إزيك النهاردة؟'));
    expect(sofeySystemPrompt, contains('إنتي بتفهمي عربي؟'));
    expect(sofeySystemPrompt, contains('إنت عامل إيه'));
  });

  test('retry nudge says what to do and never describes the bad answer', () {
    expect(sofeyRetryNudge, contains('جملة كاملة'));
    expect(sofeyRetryNudge, contains('بنفس لغة كلامه'));
    expect(sofeyRetryNudge, contains('بالإنجليزي'));
    expect(sofeyRetryNudge.contains('مرفوض'), isFalse);
    expect(sofeyRetryNudge.contains('كلمة واحدة'), isFalse);
  });

  test('stays short enough to leave room for the conversation', () {
    expect(sofeySystemPrompt.length, lessThan(900));
  });

  test('answers in the language he writes in and never refuses one', () {
    expect(sofeySystemPrompt, contains('بنفس لغة كلامه'));
    expect(sofeySystemPrompt, contains('لو كتب إنجليزي ردي بالإنجليزي'));
    expect(sofeySystemPrompt, contains('عمرك ما ترفضي لغة'));
    expect(sofeySystemPrompt, contains('what are you up to?'));
    // The old rule that caused an Arabic refusal to an English message.
    expect(sofeySystemPrompt.contains('ردي بالمصري برضه'), isFalse);
  });
}
