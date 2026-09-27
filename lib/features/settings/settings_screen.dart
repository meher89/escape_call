import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../l10n/l10n.dart';
import '../../services/audio_service.dart';
import '../call_setup/ringtone_option.dart';
import 'app_settings.dart';

/// Minimal local settings — theme, language, default ringtone, about.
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
        SnackBar(content: Text(context.l10n.couldNotOpenPrivacyLink)),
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

  String _ringtoneTitle(RingtoneOption option, AppLocalizations l10n) {
    return switch (option.id) {
      RingtoneOption.defaultId => l10n.ringtoneEscapeDefault,
      'bundled_classic' => l10n.ringtoneClassicPulse,
      'bundled_soft' => l10n.ringtoneSoftChime,
      'bundled_messenger' => l10n.ringtoneMessenger,
      _ => option.isBundled ? option.title : l10n.ringtoneCustom,
    };
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final versionLabel = _packageInfo == null
        ? '…'
        : '${_packageInfo!.version} (${_packageInfo!.buildNumber})';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.appearance, style: theme.textTheme.titleSmall),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.dark_mode_outlined),
            title: Text(l10n.darkMode),
            subtitle: Text(l10n.darkModeSubtitle),
            value: settings.darkMode,
            onChanged: (value) {
              ref.read(appSettingsProvider.notifier).setDarkMode(value);
            },
          ),
          const Divider(height: 32),
          Text(l10n.language, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            l10n.languageSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (final option in _languageOptions(l10n))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                settings.localeCode == option.code
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: settings.localeCode == option.code
                    ? theme.colorScheme.primary
                    : null,
              ),
              title: Text(option.label),
              onTap: () {
                ref
                    .read(appSettingsProvider.notifier)
                    .setLocaleCode(option.code);
              },
            ),
          const Divider(height: 32),
          Text(l10n.defaultRingtone, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            l10n.defaultRingtoneHint,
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
              title: Text(_ringtoneTitle(option, l10n)),
              trailing: IconButton(
                tooltip: l10n.preview,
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
          Text(l10n.about, style: theme.textTheme.titleSmall),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.appName),
            subtitle: Text(l10n.versionLabel(versionLabel)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyPolicy),
            subtitle: Text(l10n.opensInBrowser),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: _openPrivacyPolicy,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.aboutPrivacyBlurb,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption {
  const _LanguageOption(this.code, this.label);
  final String? code;
  final String label;
}

List<_LanguageOption> _languageOptions(AppLocalizations l10n) => [
      _LanguageOption(null, l10n.languageSystem),
      _LanguageOption('en', l10n.languageEnglish),
      _LanguageOption('fr', l10n.languageFrench),
      _LanguageOption('ar', l10n.languageArabic),
    ];
