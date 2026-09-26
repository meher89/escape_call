import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

/// Bundled fallback ringtone when a profile has no custom path.
const kDefaultRingtoneAsset = 'assets/audio/default_ringtone.wav';

/// Voice recording (`record`) and playback (`audioplayers`).
class AudioService {
  AudioService()
      : _ringtonePlayer = AudioPlayer(playerId: 'escape_ringtone'),
        _voicePlayer = AudioPlayer(playerId: 'escape_voice'),
        _previewPlayer = AudioPlayer(playerId: 'escape_preview'),
        _recorder = AudioRecorder();

  final AudioPlayer _ringtonePlayer;
  final AudioPlayer _voicePlayer;
  final AudioPlayer _previewPlayer;
  final AudioRecorder _recorder;

  String? _activeRecordingPath;
  bool _initialized = false;

  final _previewPlaying = StreamController<bool>.broadcast();

  /// Whether the editor preview player is currently playing.
  Stream<bool> get onPreviewPlaying => _previewPlaying.stream;

  Future<void> initialize() async {
    if (_initialized) return;
    _previewPlayer.onPlayerComplete.listen((_) {
      _previewPlaying.add(false);
    });
    _initialized = true;
  }

  /// Loops a ringtone through the speaker / notification stream.
  Future<void> playRingtone({String? path}) async {
    await initialize();
    await stopRingtone();

    await _ringtonePlayer.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.notificationRingtone,
          audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          audioMode: AndroidAudioMode.ringtone,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: const {AVAudioSessionOptions.mixWithOthers},
        ),
      ),
    );
    await _ringtonePlayer.setReleaseMode(ReleaseMode.loop);
    await _ringtonePlayer.setVolume(1);

    final source = await _resolveSource(path);
    await _ringtonePlayer.play(source);
  }

  Future<void> stopRingtone() async {
    if (_ringtonePlayer.state != PlayerState.stopped) {
      await _ringtonePlayer.stop();
    }
  }

  /// Plays a one-shot voice clip through the earpiece (in-call style).
  Future<void> playVoiceRecording(String path, {bool speaker = false}) async {
    await initialize();
    await stopVoice();
    await stopPreview();

    await _voicePlayer.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: speaker,
          stayAwake: true,
          contentType: AndroidContentType.speech,
          usageType: AndroidUsageType.voiceCommunication,
          audioFocus: AndroidAudioFocus.gain,
          audioMode: AndroidAudioMode.inCommunication,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playAndRecord,
          options: {
            if (speaker) AVAudioSessionOptions.defaultToSpeaker,
          },
        ),
      ),
    );
    await _voicePlayer.setReleaseMode(ReleaseMode.stop);
    await _voicePlayer.setVolume(1);

    final file = File(path);
    if (!await file.exists()) return;

    await _voicePlayer.play(DeviceFileSource(path));
  }

  Future<void> stopVoice() async {
    if (_voicePlayer.state != PlayerState.stopped) {
      await _voicePlayer.stop();
    }
  }

  /// Preview playback for the call-setup editor (speaker / media stream).
  ///
  /// [path] may be a filesystem path or an `asset:audio/...` identifier.
  Future<void> playPreview(String path) async {
    await initialize();
    await stopPreview();
    await stopVoice();

    final source = await _resolveSource(path);
    await _previewPlayer.setAudioContext(
      AudioContextConfig(
        route: AudioContextConfigRoute.speaker,
        focus: AudioContextConfigFocus.gain,
        stayAwake: false,
      ).build(),
    );
    await _previewPlayer.setReleaseMode(ReleaseMode.stop);
    await _previewPlayer.setVolume(1);
    await _previewPlayer.play(source);
    _previewPlaying.add(true);
  }

  Future<void> stopPreview() async {
    if (_previewPlayer.state != PlayerState.stopped) {
      await _previewPlayer.stop();
    }
    _previewPlaying.add(false);
  }

  Future<bool> isRecording() => _recorder.isRecording();

  /// Starts a new local recording under app documents. Returns the target path.
  Future<String> startRecording() async {
    await initialize();
    await stopPreview();

    if (await _recorder.isRecording()) {
      await stopRecording();
    }

    final dir = await getApplicationDocumentsDirectory();
    final recordingsDir = Directory('${dir.path}/voice_recordings');
    if (!await recordingsDir.exists()) {
      await recordingsDir.create(recursive: true);
    }

    final path = '${recordingsDir.path}/voice_${const Uuid().v4()}.m4a';
    _activeRecordingPath = path;

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
        numChannels: 1,
      ),
      path: path,
    );

    return path;
  }

  /// Stops recording and returns the saved file path, or null if empty/failed.
  Future<String?> stopRecording() async {
    if (!await _recorder.isRecording()) {
      return _activeRecordingPath;
    }

    final path = await _recorder.stop() ?? _activeRecordingPath;
    _activeRecordingPath = null;

    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!await file.exists() || await file.length() == 0) {
      if (await file.exists()) await file.delete();
      return null;
    }
    return path;
  }

  Future<void> cancelRecording() async {
    final path = _activeRecordingPath;
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
    _activeRecordingPath = null;
    if (path != null) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  }

  Future<void> deleteRecordingFile(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> stopAll() async {
    await stopRingtone();
    await stopVoice();
    await stopPreview();
    if (await _recorder.isRecording()) {
      await cancelRecording();
    }
  }

  Future<Source> _resolveSource(String? path) async {
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('asset:')) {
        // Stored as `asset:audio/foo.wav` → AssetSource(`audio/foo.wav`).
        return AssetSource(path.substring('asset:'.length));
      }
      if (path.startsWith('assets/')) {
        return AssetSource(path.replaceFirst('assets/', ''));
      }
      final file = File(path);
      if (await file.exists()) {
        return DeviceFileSource(path);
      }
    }
    return AssetSource(kDefaultRingtoneAsset.replaceFirst('assets/', ''));
  }

  Future<void> play(String path) => playVoiceRecording(path);

  Future<void> stop() => stopAll();

  Future<void> dispose() async {
    await stopAll();
    await _ringtonePlayer.dispose();
    await _voicePlayer.dispose();
    await _previewPlayer.dispose();
    await _recorder.dispose();
    await _previewPlaying.close();
  }
}

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(service.dispose);
  return service;
});
