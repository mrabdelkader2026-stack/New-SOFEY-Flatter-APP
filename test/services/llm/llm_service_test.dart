import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/services/llm/llm_service.dart';

void main() {
  test('includes system prompt, recalled memories, and user message', () {
    final prompt = buildGemmaPrompt(
      system: 'إنتي صوفي، بتتكلمي مصري طبيعي.',
      memories: const [
        'بيشرب قهوة سادة الصبح',
        'شغال مطور في القاهرة',
      ],
      userMessage: 'طويل يا صوفي، مش قادر أركز خالص',
    );

    expect(prompt, startsWith('<start_of_turn>user\n'));
    expect(prompt, contains('إنتي صوفي، بتتكلمي مصري طبيعي.'));
    expect(prompt, contains('Things you remember:'));
    expect(prompt, contains('- بيشرب قهوة سادة الصبح'));
    expect(prompt, contains('- شغال مطور في القاهرة'));
    expect(prompt, contains('طويل يا صوفي، مش قادر أركز خالص'));
    expect(prompt, endsWith('<end_of_turn>\n<start_of_turn>model\n'));
  });

  test('omits memory header when memory list is empty', () {
    final prompt = buildGemmaPrompt(
      system: 'System rules',
      memories: const [],
      userMessage: 'Remind me at 10:00 صباحاً',
    );

    expect(prompt, isNot(contains('Things you remember:')));
    expect(prompt, contains('Remind me at 10:00 صباحاً'));
  });

  test('shouldPlayAvatarVideo falls back to Orb below 1400 MB free RAM', () {
    expect(LlmService.shouldPlayAvatarVideo(availableRamMb: 1399), isFalse);
    expect(LlmService.shouldPlayAvatarVideo(availableRamMb: 1400), isTrue);
    expect(LlmService.shouldPlayAvatarVideo(availableRamMb: 2100), isTrue);
  });
}
