import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/utils/permission_dialogs.dart';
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

  AudioService get _audio => ref.read(audioServiceProvider);

  bool get _hasRecording =>
      widget.recordingPath != null &&
      widget.recordingPath!.isNotEmpty &&
      File(widget.recordingPath!).existsSync();

  @override
  void initState() {
    super.initState();
    _previewSub = ref.read(audioServiceProvider).onPreviewPlaying.listen((playing) {
      if (!mounted) return;
      setState(() => _previewPlaying = playing);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _previewSub?.cancel();
    // Best-effort stop; avoid awaiting in dispose.
    unawaited(_audio.stopPreview());
    if (_recording) {
      unawaited(_audio.cancelRecording());
    }
    super.dispose();
  }

  Future<bool> _ensureMicrophonePermission() async {
    final status = await Permission.microphone.status;
    if (status.isGranted) return true;

    if (!mounted) return false;

    final proceed = await showPermissionRationaleDialog(
      context: context,
      title: 'Microphone access',
      message:
          'Escape Call needs the microphone so you can record a short custom '
          'voice clip that plays when you answer the fake call.\n\n'
          'Audio stays on this device — nothing is uploaded.',
      confirmLabel: 'Continue',
      cancelLabel: 'Not now',
    );
    if (!proceed) return false;

    final result = await Permission.microphone.request();
    if (result.isGranted) return true;

    if (!mounted) return false;

    if (result.isPermanentlyDenied || result.isRestricted) {
      final openSettings = await showPermissionRationaleDialog(
        context: context,
        title: 'Microphone blocked',
        message:
            'Microphone permission is turned off for Escape Call. '
            'You can enable it in system settings to record a custom voice.',
        confirmLabel: 'Open settings',
      );
      if (openSettings) {
        await openAppSettings();
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Microphone permission is required to record.'),
        ),
      );
    }
    return false;
  }

  Future<void> _toggleRecord() async {
    if (_busy) return;

    if (_recording) {
      setState(() => _busy = true);
      try {
        final path = await _audio.stopRecording();
        _ticker?.cancel();
        _ticker = null;
        setState(() {
          _recording = false;
          _elapsed = Duration.zero;
        });
        widget.onChanged(path);
        if (path == null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Recording was empty — try again.')),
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
      await _audio.startRecording();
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
          SnackBar(content: Text('Could not start recording: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _togglePreview() async {
    if (!_hasRecording || _recording) return;

    if (_previewPlaying) {
      await _audio.stopPreview();
      return;
    }

    await _audio.playPreview(widget.recordingPath!);
  }

  Future<void> _clearRecording() async {
    await _audio.stopPreview();
    final path = widget.recordingPath;
    widget.onChanged(null);
    // Only delete files we own under voice_recordings/.
    if (path != null && path.contains('voice_recordings')) {
      await _audio.deleteRecordingFile(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timerLabel = _formatDuration(_elapsed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Custom voice', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'Optional clip played after the fake call is answered.',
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
                      'Recording  $timerLabel',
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
                        'Voice clip ready',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove recording',
                      onPressed: _busy ? null : _clearRecording,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ] else ...[
                Text(
                  'No custom voice yet',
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
                        _recording ? 'Stop' : 'Record custom voice',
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
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : _togglePreview,
                      icon: Icon(
                        _previewPlaying
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(_previewPlaying ? 'Stop' : 'Preview'),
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
