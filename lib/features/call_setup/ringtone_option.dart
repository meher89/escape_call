/// A selectable ringtone — either a bundled asset or a device ringtone copy.
class RingtoneOption {
  const RingtoneOption({
    required this.id,
    required this.title,
    required this.path,
    this.isBundled = false,
  });

  /// Stable id for UI selection (asset key or device uri).
  final String id;
  final String title;

  /// Playable path: `asset:audio/...` for bundled, absolute file path for device.
  final String path;
  final bool isBundled;

  static const defaultId = 'bundled_default';

  static const bundled = <RingtoneOption>[
    RingtoneOption(
      id: defaultId,
      title: 'Escape Default',
      path: 'asset:audio/default_ringtone.wav',
      isBundled: true,
    ),
    RingtoneOption(
      id: 'bundled_classic',
      title: 'Classic Pulse',
      path: 'asset:audio/ringtone_classic.wav',
      isBundled: true,
    ),
    RingtoneOption(
      id: 'bundled_soft',
      title: 'Soft Chime',
      path: 'asset:audio/ringtone_soft.wav',
      isBundled: true,
    ),
    RingtoneOption(
      id: 'bundled_messenger',
      title: 'Messenger',
      path: 'asset:audio/facebook_call.mp3',
      isBundled: true,
    ),
  ];

  static RingtoneOption? matchStoredPath(String? stored) {
    if (stored == null || stored.isEmpty) {
      return bundled.first;
    }
    for (final option in bundled) {
      if (option.path == stored || option.id == stored) return option;
    }
    return RingtoneOption(
      id: stored,
      title: 'Custom ringtone',
      path: stored,
    );
  }
}
