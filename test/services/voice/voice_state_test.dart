import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/services/voice/voice_state.dart';

void main() {
  late VoiceMachine machine;

  setUp(() {
    machine = VoiceMachine();
  });

  tearDown(() {
    machine.dispose();
  });

  test('starts in idle with no error reason', () {
    expect(machine.state, VoiceState.idle);
    expect(machine.errorReason, isNull);
  });

  test('walks full hands-free turn cycle', () async {
    final emitted = <VoiceState>[];
    final sub = machine.stream.listen((snap) => emitted.add(snap.state));

    expect(machine.dispatch(const TapMic()), isTrue);
    expect(machine.dispatch(const SpeechStart()), isTrue);
    expect(machine.dispatch(const SpeechEnd()), isTrue);
    expect(machine.dispatch(const FirstToken()), isTrue);
    expect(machine.dispatch(const ReplyComplete()), isTrue);

    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(emitted, [
      VoiceState.listening,
      VoiceState.listening,
      VoiceState.thinking,
      VoiceState.speaking,
      VoiceState.listening,
    ]);
  });

  test('rejects illegal state transitions without emitting', () async {
    final emitted = <VoiceSnapshot>[];
    final sub = machine.stream.listen(emitted.add);

    expect(machine.dispatch(const SpeechEnd()), isFalse);
    expect(machine.dispatch(const FirstToken()), isFalse);
    expect(machine.dispatch(const ReplyComplete()), isFalse);
    expect(machine.dispatch(const Interrupt()), isFalse);

    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(machine.state, VoiceState.idle);
    expect(emitted, isEmpty);
  });

  test('barge-in interrupts speaking immediately back to listening', () {
    machine.dispatch(const TapMic());
    machine.dispatch(const SpeechEnd());
    machine.dispatch(const FirstToken());
    expect(machine.state, VoiceState.speaking);

    expect(machine.dispatch(const Interrupt()), isTrue);
    expect(machine.state, VoiceState.listening);
  });

  test('error state preserves reason and recovers on TapMic', () {
    expect(machine.dispatch(const Fail('OOM')), isTrue);
    expect(machine.state, VoiceState.error);
    expect(machine.errorReason, 'OOM');

    expect(machine.dispatch(const TapMic()), isTrue);
    expect(machine.state, VoiceState.listening);
    expect(machine.errorReason, isNull);
  });

  test('EndSession resets any state back to idle', () {
    machine.dispatch(const TapMic());
    machine.dispatch(const SpeechEnd());
    expect(machine.state, VoiceState.thinking);

    expect(machine.dispatch(const EndSession()), isTrue);
    expect(machine.state, VoiceState.idle);
  });
}
