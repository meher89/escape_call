import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../services/audio_service.dart';
import '../../services/notification_service.dart';
import 'fake_call_providers.dart';

enum FakeCallPhase { ringing, inCall, ended }

class FakeCallSessionState {
  const FakeCallSessionState({
    this.phase = FakeCallPhase.ringing,
    this.elapsed = Duration.zero,
    this.speakerOn = false,
  });

  final FakeCallPhase phase;
  final Duration elapsed;
  final bool speakerOn;

  FakeCallSessionState copyWith({
    FakeCallPhase? phase,
    Duration? elapsed,
    bool? speakerOn,
  }) {
    return FakeCallSessionState(
      phase: phase ?? this.phase,
      elapsed: elapsed ?? this.elapsed,
      speakerOn: speakerOn ?? this.speakerOn,
    );
  }
}

/// Controls ringtone, answer/decline, in-call timer, and voice playback.
class FakeCallSession extends Notifier<FakeCallSessionState> {
  Timer? _timer;
  bool _started = false;

  AudioService get _audio => ref.read(audioServiceProvider);

  @override
  FakeCallSessionState build() {
    ref.onDispose(_cleanup);
    return const FakeCallSessionState();
  }

  /// Begin ringing for the active profile (idempotent).
  Future<void> start() async {
    if (_started) return;
    _started = true;

    await WakelockPlus.enable();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    final profile = ref.read(activeFakeCallProfileProvider);
    final profileId = ref.read(activeFakeCallProfileIdProvider);
    if (profileId != null) {
      await ref.read(notificationServiceProvider).cancelForProfile(profileId);
    }

    final ringtone =
        profile?.callType.fixedRingtonePath ?? profile?.ringtonePath;
    await _audio.playRingtone(path: ringtone);
  }

  Future<void> answer() async {
    if (state.phase != FakeCallPhase.ringing) return;

    await _audio.stopRingtone();
    state = state.copyWith(phase: FakeCallPhase.inCall, elapsed: Duration.zero);

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(elapsed: state.elapsed + const Duration(seconds: 1));
    });

    final profile = ref.read(activeFakeCallProfileProvider);
    final voicePath = profile?.voiceRecordingPath;
    if (voicePath != null && voicePath.isNotEmpty) {
      await _audio.playVoiceRecording(voicePath, speaker: state.speakerOn);
    }
  }

  Future<void> toggleSpeaker() async {
    if (state.phase != FakeCallPhase.inCall) return;
    final next = !state.speakerOn;
    state = state.copyWith(speakerOn: next);

    final profile = ref.read(activeFakeCallProfileProvider);
    final voicePath = profile?.voiceRecordingPath;
    if (voicePath != null && voicePath.isNotEmpty) {
      await _audio.playVoiceRecording(voicePath, speaker: next);
    }
  }

  Future<void> decline() async {
    await _endCall();
  }

  Future<void> hangUp() async {
    await _endCall();
  }

  Future<void> _endCall() async {
    if (state.phase == FakeCallPhase.ended) return;
    _timer?.cancel();
    _timer = null;
    await _audio.stopAll();
    state = state.copyWith(phase: FakeCallPhase.ended);
    await _restoreSystemUi();
  }

  Future<void> _restoreSystemUi() async {
    await WakelockPlus.disable();
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
  }

  Future<void> _cleanup() async {
    _timer?.cancel();
    _timer = null;
    await _audio.stopAll();
    await WakelockPlus.disable();
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
  }
}

final fakeCallSessionProvider =
    NotifierProvider.autoDispose<FakeCallSession, FakeCallSessionState>(
  FakeCallSession.new,
);

String formatCallDuration(Duration d) {
  final hours = d.inHours;
  final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}
