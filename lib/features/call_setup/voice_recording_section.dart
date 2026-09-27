import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/utils/permission_dialogs.dart';
import '../../l10n/l10n.dart';
import '../../services/audio_service.dart';

/// Record / preview / clear a custom voice clip for a fake-call profile.
class VoiceRecordingSection extends ConsumerStatefulWidget {
  const VoiceRecordingSection({
    super.key,
    required this.recordingPath,
    required this.onChanged,
  });

  final String? recordingPath;
  final ValueChanged<String?> onChanged;

  @override
  ConsumerState<VoiceRecordingSection> createState() =>
      _VoiceRecordingSectionState();
}

class _VoiceRecordingSectionState extends ConsumerState<VoiceRecordingSection> {
  bool _recording = false;
  bool _previewPlaying = false;
  bool _busy = false;
  Duration _elapsed = Duration.zero;
  Timer? _ticker;
  StreamSubscription<bool>? _previewSub;
  AudioService? _audio;

  bool get _hasRecording =>
      widget.recordingPath != null &&
      widget.recordingPath!.isNotEmpty &&
      File(widget.recordingPath!).existsSync();

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
    _previewSub = _audio!.onPreviewPlaying.listen((playing) {
      if (!mounted) return;
      setState(() => _previewPlaying = playing);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _previewSub?.cancel();
    // Use cached service — ref is unsafe once dispose starts.
    final audio = _audio;
    if (audio != null) {
      unawaited(audio.stopPreview());
      if (_recording) {
        unawaited(audio.cancelRecording());
      }
    }
    super.dispose();
  }

  Future<bool> _ensureMicrophonePermission() async {
    final status = await Permission.microphone.status;
    if (status.isGranted) return true;

    if (!mounted) return false;

    final l10n = context.l10n;
    final proceed = await showPermissionRationaleDialog(
      context: context,
      title: l10n.micAccessTitle,
      message: l10n.micAccessBody,
      confirmLabel: l10n.continueAction,
      cancelLabel: l10n.notNow,
    );
    if (!proceed) return false;

    final result = await Permission.microphone.request();
    if (result.isGranted) return true;

    if (!mounted) return false;

    if (result.isPermanentlyDenied || result.isRestricted) {
      final blockedL10n = context.l10n;
      final openSettings = await showPermissionRationaleDialog(
        context: context,
        title: blockedL10n.micBlockedTitle,
        message: blockedL10n.micBlockedBody,
        confirmLabel: blockedL10n.openSettings,
      );
      if (openSettings) {
        await openAppSettings();
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.micPermissionRequired)),
      );
    }
    return false;
  }

  Future<void> _toggleRecord() async {
    if (_busy) return;
    final audio = _audio;
    if (audio == null) return;

    if (_recording) {
      setState(() => _busy = true);
      try {
        final path = await audio.stopRecording();
        _ticker?.cancel();
        _ticker = null;
        setState(() {
          _recording = false;
          _elapsed = Duration.zero;
        });
        widget.onChanged(path);
        if (path == null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.recordingEmpty)),
          );
        }
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      return;
    }

    final allowed = await _ensureMicrophonePermission();
    if (!allowed || !mounted) return;

    setState(() => _busy = true);
    try {
      await audio.startRecording();
      _ticker?.cancel();
      _elapsed = Duration.zero;
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _elapsed += const Duration(seconds: 1));
      });
      setState(() => _recording = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.couldNotStartRecording('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _togglePreview() async {
    if (!_hasRecording || _recording) return;
    final audio = _audio;
    if (audio == null) return;

    if (_previewPlaying) {
      await audio.stopPreview();
      return;
    }

    await audio.playPreview(widget.recordingPath!);
  }

  Future<void> _clearRecording() async {
    await _audio?.stopPreview();
    final path = widget.recordingPath;
    widget.onChanged(null);
    // Only delete files we own under voice_recordings/.
    if (path != null && path.contains('voice_recordings')) {
      await _audio?.deleteRecordingFile(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final timerLabel = _formatDuration(_elapsed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.customVoice, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          l10n.customVoiceHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outlineVariant,
            ),
            color: theme.colorScheme.surfaceContainerLowest,
          ),
          child: Column(
            children: [
              if (_recording) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const _RecordingDot(),
                    const SizedBox(width: 8),
                    Text(
                      l10n.recording(timerLabel),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ] else if (_hasRecording) ...[
                Row(
                  children: [
                    Icon(
                      Icons.graphic_eq_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.voiceClipReady,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.removeRecording,
                      onPressed: _busy ? null : _clearRecording,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ] else ...[
                Text(
                  l10n.noCustomVoiceYet,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _toggleRecord,
                      icon: Icon(
                        _recording ? Icons.stop_rounded : Icons.mic_rounded,
                      ),
                      label: Text(
                        _recording ? l10n.stop : l10n.recordCustomVoice,
                      ),
                      style: _recording
                          ? FilledButton.styleFrom(
                              backgroundColor: theme.colorScheme.error,
                              foregroundColor: theme.colorScheme.onError,
                            )
                          : null,
                    ),
                  ),
                  if (_hasRecording && !_recording) ...[
                    const SizedBox(width: 10),
                    // Must not sit bare in a Row — buttons expand to max width,
                    // and Row gives non-flex children unbounded horizontal max.
                    Flexible(
                      child: FilledButton.tonalIcon(
                        onPressed: _busy ? null : _togglePreview,
                        icon: Icon(
                          _previewPlaying
                              ? Icons.stop_rounded
                              : Icons.play_arrow_rounded,
                        ),
                        label: Text(_previewPlaying ? l10n.stop : l10n.preview),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class _RecordingDot extends StatefulWidget {
  const _RecordingDot();

  @override
  State<_RecordingDot> createState() => _RecordingDotState();
}

class _RecordingDotState extends State<_RecordingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1).animate(_controller),
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: Color(0xFFE74C3C),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
