import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../../services/audio_service.dart';
import 'ringtone_option.dart';
import 'ringtone_service.dart';

/// Bundled ringtone list + device ringtone picker with preview.
class RingtonePickerSection extends ConsumerStatefulWidget {
  const RingtonePickerSection({
    super.key,
    required this.selectedPath,
    required this.onChanged,
  });

  final String? selectedPath;
  final ValueChanged<String> onChanged;

  @override
  ConsumerState<RingtonePickerSection> createState() =>
      _RingtonePickerSectionState();
}

class _RingtonePickerSectionState extends ConsumerState<RingtonePickerSection> {
  RingtoneOption? _selected;
  RingtoneOption? _deviceSelection;
  bool _previewing = false;

  @override
  void initState() {
    super.initState();
    _selected = RingtoneOption.matchStoredPath(widget.selectedPath);
    if (_selected != null && !_selected!.isBundled) {
      _deviceSelection = _selected;
    }
  }

  @override
  void didUpdateWidget(covariant RingtonePickerSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedPath != widget.selectedPath) {
      _selected = RingtoneOption.matchStoredPath(widget.selectedPath);
    }
  }

  Future<void> _preview(RingtoneOption option) async {
    final audio = ref.read(audioServiceProvider);
    if (_previewing && _selected?.id == option.id) {
      await audio.stopPreview();
      setState(() => _previewing = false);
      return;
    }

    setState(() {
      _selected = option;
      _previewing = true;
    });
    widget.onChanged(option.path);

    final playable =
        await ref.read(ringtoneServiceProvider).resolvePlayablePath(option.path);
    if (playable == null) return;
    await audio.playPreview(playable);
  }

  Future<void> _select(RingtoneOption option) async {
    await ref.read(audioServiceProvider).stopPreview();
    setState(() {
      _selected = option;
      _previewing = false;
    });
    widget.onChanged(option.path);
  }

  Future<void> _pickFromDevice() async {
    final picked =
        await ref.read(ringtoneServiceProvider).pickDeviceRingtone();
    if (picked == null || !mounted) return;
    setState(() => _deviceSelection = picked);
    await _select(picked);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final options = <RingtoneOption>[
      ...RingtoneOption.bundled,
      if (_deviceSelection != null) _deviceSelection!,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.ringtone, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          l10n.ringtoneHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ...options.map((option) {
          final selected = _selected?.id == option.id ||
              _selected?.path == option.path;
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? theme.colorScheme.primary : null,
            ),
            title: Text(_localizedTitle(l10n, option)),
            subtitle: Text(option.isBundled ? l10n.bundled : l10n.fromDevice),
            trailing: IconButton(
              tooltip: l10n.preview,
              onPressed: () => _preview(option),
              icon: Icon(
                selected && _previewing
                    ? Icons.stop_circle_outlined
                    : Icons.play_circle_outline,
              ),
            ),
            onTap: () => _select(option),
          );
        }),
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _pickFromDevice,
            icon: const Icon(Icons.library_music_outlined),
            label: Text(l10n.chooseDeviceRingtone),
          ),
        ),
      ],
    );
  }
}

String _localizedTitle(AppLocalizations l10n, RingtoneOption option) {
  if (!option.isBundled) {
    return option.title == 'Custom ringtone'
        ? l10n.ringtoneCustom
        : option.title;
  }
  return switch (option.id) {
    RingtoneOption.defaultId => l10n.ringtoneEscapeDefault,
    'bundled_classic' => l10n.ringtoneClassicPulse,
    'bundled_soft' => l10n.ringtoneSoftChime,
    'bundled_messenger' => l10n.ringtoneMessenger,
    _ => option.title,
  };
}
