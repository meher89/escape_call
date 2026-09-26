import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../services/audio_service.dart';
import '../call_setup/ringtone_option.dart';
import 'app_settings.dart';

/// Minimal local settings — theme, default ringtone, about.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  static const String routeName = '/settings';

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  PackageInfo? _packageInfo;
  String? _previewingPath;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _packageInfo = info);
    });
  }

  Future<void> _openPrivacyPolicy() async {
    final uri = Uri.parse(AppConstants.privacyPolicyUrl);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open privacy policy link.')),
      );
    }
  }

  Future<void> _previewRingtone(String path) async {
    final audio = ref.read(audioServiceProvider);
    if (_previewingPath == path) {
      await audio.stopPreview();
      setState(() => _previewingPath = null);
      return;
    }
    setState(() => _previewingPath = path);
    await audio.playPreview(path);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final theme = Theme.of(context);
    final versionLabel = _packageInfo == null
        ? '…'
        : '${_packageInfo!.version} (${_packageInfo!.buildNumber})';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('Appearance', style: theme.textTheme.titleSmall),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            subtitle: const Text('Use the dark theme across the app'),
            value: settings.darkMode,
            onChanged: (value) {
              ref.read(appSettingsProvider.notifier).setDarkMode(value);
            },
          ),
          const Divider(height: 32),
          Text('Default ringtone', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            'Used when creating a new fake call.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (final option in RingtoneOption.bundled)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                settings.defaultRingtonePath == option.path
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: settings.defaultRingtonePath == option.path
                    ? theme.colorScheme.primary
                    : null,
              ),
              title: Text(option.title),
              trailing: IconButton(
                tooltip: 'Preview',
                onPressed: () => _previewRingtone(option.path),
                icon: Icon(
                  _previewingPath == option.path
                      ? Icons.stop_circle_outlined
                      : Icons.play_circle_outline,
                ),
              ),
              onTap: () {
                ref
                    .read(appSettingsProvider.notifier)
                    .setDefaultRingtonePath(option.path);
              },
            ),
          const Divider(height: 32),
          Text('About', style: theme.textTheme.titleSmall),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: const Text(AppConstants.appName),
            subtitle: Text('Version $versionLabel'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy policy'),
            subtitle: const Text('Opens in your browser'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: _openPrivacyPolicy,
          ),
          const SizedBox(height: 8),
          Text(
            'Escape Call stores everything on this device. '
            'There is no account, login, or cloud sync.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
