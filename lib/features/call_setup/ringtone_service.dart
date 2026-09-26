import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ringtone_option.dart';

/// Bundled ringtones + Android device ringtone listing / system picker.
class RingtoneService {
  RingtoneService({MethodChannel? channel})
      : _channel = channel ??
            const MethodChannel('com.escapecall.escape_call/ringtones');

  final MethodChannel _channel;

  List<RingtoneOption> get bundled => RingtoneOption.bundled;

  /// Lists device ringtones (Android). Empty on other platforms.
  Future<List<RingtoneOption>> listDeviceRingtones() async {
    if (kIsWeb || !Platform.isAndroid) return const [];
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>('listRingtones');
      if (raw == null) return const [];
      return raw.map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        final uri = map['uri'] as String? ?? '';
        final title = map['title'] as String? ?? 'Ringtone';
        return RingtoneOption(
          id: uri,
          title: title,
          path: uri,
        );
      }).toList(growable: false);
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  /// Opens the system ringtone picker and copies the selection into app storage.
  Future<RingtoneOption?> pickDeviceRingtone() async {
    if (kIsWeb || !Platform.isAndroid) return null;
    try {
      final raw = await _channel.invokeMethod<dynamic>('pickRingtone');
      if (raw == null) return null;
      final map = Map<String, dynamic>.from(raw as Map);
      final title = map['title'] as String? ?? 'Device ringtone';
      final path = map['path'] as String?;
      final uri = map['uri'] as String? ?? '';
      if (path == null || path.isEmpty) {
        // Fall back to copying explicitly.
        final copied = await copyUriToLocal(uri);
        if (copied == null) return null;
        return RingtoneOption(id: uri, title: title, path: copied);
      }
      return RingtoneOption(id: uri.isEmpty ? path : uri, title: title, path: path);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Ensures a device URI is copied to a local file path for [audioplayers].
  Future<String?> copyUriToLocal(String uri) async {
    if (uri.isEmpty || uri.startsWith('asset:')) return uri;
    if (!uri.startsWith('content:') && !uri.startsWith('file:')) {
      // Already a filesystem path.
      return uri;
    }
    if (kIsWeb || !Platform.isAndroid) return null;
    try {
      return await _channel.invokeMethod<String>(
        'copyRingtoneUri',
        {'uri': uri},
      );
    } on PlatformException {
      return null;
    }
  }

  /// Resolves a stored profile path into a playable local/asset path.
  Future<String?> resolvePlayablePath(String? stored) async {
    if (stored == null || stored.isEmpty) {
      return RingtoneOption.bundled.first.path;
    }
    if (stored.startsWith('asset:')) return stored;
    if (stored.startsWith('content:')) {
      return copyUriToLocal(stored);
    }
    if (await File(stored).exists()) return stored;
    return RingtoneOption.bundled.first.path;
  }
}

final ringtoneServiceProvider = Provider<RingtoneService>((ref) {
  return RingtoneService();
});
