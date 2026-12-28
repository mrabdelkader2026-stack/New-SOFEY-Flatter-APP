import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/services/llm/chat_template.dart';

void main() {
  group('ChatML template', () {
    test('wraps system, memories and user message in Qwen turn markers', () {
      final prompt = buildChatmlPrompt(
        system: 'إنتي صوفي، بتتكلمي مصري طبيعي.',
        memories: const ['بيشرب قهوة سادة الصبح'],
        userMessage: 'إزيك يا صوفي',
      );

      expect(prompt, startsWith('<|im_start|>system\n'));
      expect(prompt, contains('إنتي صوفي، بتتكلمي مصري طبيعي.'));
      expect(prompt, contains('- بيشرب قهوة سادة الصبح'));
      expect(prompt, contains('<|im_end|>\n<|im_start|>user\nإزيك يا صوفي<|im_end|>'));
      expect(prompt, endsWith('<|im_start|>assistant\n'));
    });

    test('omits the memory block when there is nothing to recall', () {
      final prompt = buildChatmlPrompt(
        system: 'System',
        memories: const [],
        userMessage: 'hi',
      );
      expect(prompt, isNot(contains('Things you remember')));
    });

    test('stops on the Qwen end-of-turn marker', () {
      expect(chatmlTemplate.stopStrings, contains('<|im_end|>'));
    });
  });

  group('Gemma template', () {
    test('keeps the turn format', () {
      final prompt = buildGemmaPrompt(
        system: 'System',
        memories: const [],
        userMessage: 'hi',
      );
      expect(prompt, startsWith('<start_of_turn>user\n'));
      expect(prompt, endsWith('<end_of_turn>\n<start_of_turn>model\n'));
    });
  });

  group('StopFilter', () {
    test('passes plain text straight through', () {
      final filter = StopFilter(const ['<|im_end|>']);
      expect(filter.feed('مرحبا'), 'مرحبا');
      expect(filter.feed(' يا صوفي'), ' يا صوفي');
      expect(filter.isStopped, isFalse);
      expect(filter.flush(), '');
    });

    test('holds a partial stop marker instead of showing it', () {
      final filter = StopFilter(const ['<|im_end|>']);
      expect(filter.feed('أهلاً<|im'), 'أهلاً');
      expect(filter.isStopped, isFalse);
      expect(filter.feed('_end|>'), '');
      expect(filter.isStopped, isTrue);
    });

    test('cuts everything after a stop marker in one chunk', () {
      final filter = StopFilter(const ['<|im_end|>']);
      expect(filter.feed('تمام<|im_end|>كلام زيادة'), 'تمام');
      expect(filter.isStopped, isTrue);
      expect(filter.feed('أي حاجة'), '');
    });

    test('flush releases text that was only a possible prefix', () {
      final filter = StopFilter(const ['<|im_end|>']);
      expect(filter.feed('آخر كلمة<|im'), 'آخر كلمة');
      expect(filter.flush(), '<|im');
    });
  });
}
