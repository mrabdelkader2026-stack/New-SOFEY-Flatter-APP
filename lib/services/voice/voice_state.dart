import 'dart:async';

enum VoiceState { idle, listening, thinking, speaking, error }

sealed class VoiceEvent {
  const VoiceEvent();
}

final class TapMic extends VoiceEvent {
  const TapMic();
}

final class SpeechStart extends VoiceEvent {
  const SpeechStart();
}

final class SpeechEnd extends VoiceEvent {
  const SpeechEnd();
}

final class FirstToken extends VoiceEvent {
  const FirstToken();
}

final class ReplyComplete extends VoiceEvent {
  const ReplyComplete();
}

final class Interrupt extends VoiceEvent {
  const Interrupt();
}

final class EndSession extends VoiceEvent {
  const EndSession();
}

final class Fail extends VoiceEvent {
  const Fail(this.reason);
  final String reason;
}

class VoiceSnapshot {
  const VoiceSnapshot({required this.state, this.errorReason});
  final VoiceState state;
  final String? errorReason;
}

class VoiceMachine {
  VoiceSnapshot _snapshot = const VoiceSnapshot(state: VoiceState.idle);
  VoiceState get state => _snapshot.state;
  String? get errorReason => _snapshot.errorReason;

  final _ctrl = StreamController<VoiceSnapshot>.broadcast();
  Stream<VoiceSnapshot> get stream => _ctrl.stream;

  bool dispatch(VoiceEvent event) {
    final next = _reduce(_snapshot.state, event);
    if (next == null) return false;
    _snapshot = next;
    _ctrl.add(next);
    return true;
  }

  VoiceSnapshot? _reduce(VoiceState current, VoiceEvent event) {
    switch (event) {
      case TapMic():
        if (current == VoiceState.idle ||
            current == VoiceState.speaking ||
            current == VoiceState.error) {
          return const VoiceSnapshot(state: VoiceState.listening);
        }
        return null;
      case SpeechStart():
        return current == VoiceState.listening
            ? const VoiceSnapshot(state: VoiceState.listening)
            : null;
      case SpeechEnd():
        return current == VoiceState.listening
            ? const VoiceSnapshot(state: VoiceState.thinking)
            : null;
      case FirstToken():
        return current == VoiceState.thinking
            ? const VoiceSnapshot(state: VoiceState.speaking)
            : null;
      case ReplyComplete():
        return current == VoiceState.speaking
            ? const VoiceSnapshot(state: VoiceState.listening)
            : null;
      case Interrupt():
        return current == VoiceState.speaking
            ? const VoiceSnapshot(state: VoiceState.listening)
            : null;
      case EndSession():
        return const VoiceSnapshot(state: VoiceState.idle);
      case Fail(:final reason):
        return VoiceSnapshot(state: VoiceState.error, errorReason: reason);
    }
  }

  void dispose() => _ctrl.close();
}
