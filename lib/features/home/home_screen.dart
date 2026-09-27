import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/fake_call_profile.dart';
import '../../l10n/l10n.dart';
import '../../data/repositories/fake_call_repository.dart';
import '../../services/scheduling_service.dart';
import '../call_setup/call_setup_screen.dart';
import '../call_setup/widgets/call_type_logos.dart';
import '../fake_call_screen/fake_call_screen.dart';
import '../settings/settings_screen.dart';

/// Home: upcoming scheduled fake calls with edit / cancel.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingFakeCallsProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          IconButton(
            tooltip: l10n.settings,
            onPressed: () {
              Navigator.of(context).pushNamed(SettingsScreen.routeName);
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openSetup(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.newCall),
      ),
      body: upcoming.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.event_available_rounded,
                      size: 72,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.noUpcomingCalls,
                      style: theme.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.noUpcomingCallsHint,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                Text(
                  l10n.upcomingScheduledCalls,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                for (final profile in upcoming) ...[
                  _UpcomingCallTile(
                    profile: profile,
                    onEdit: () => _openSetup(context, ref, profile.id),
                    onPreview: () {
                      Navigator.of(context).pushNamed(
                        FakeCallScreen.routeName,
                        arguments: FakeCallRouteArgs(
                          profileId: profile.id,
                          callerName: profile.callerName,
                          callerNumber: profile.callerNumber,
                          callType: profile.callType,
                        ),
                      );
                    },
                    onCancel: () => _cancelCall(context, ref, profile),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
    );
  }

  Future<void> _openSetup(
    BuildContext context,
    WidgetRef ref, [
    String? profileId,
  ]) async {
    await Navigator.of(context).pushNamed(
      CallSetupScreen.routeName,
      arguments: profileId,
    );
    ref.invalidate(fakeCallProfilesListProvider);
  }

  Future<void> _cancelCall(
    BuildContext context,
    WidgetRef ref,
    FakeCallProfile profile,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogL10n = dialogContext.l10n;
        return AlertDialog(
          title: Text(dialogL10n.cancelScheduledCallTitle),
          content: Text(
            dialogL10n.cancelScheduledCallBody(profile.callerName),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogL10n.keep),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogL10n.cancelCall),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;

    await ref.read(schedulingServiceProvider).cancelScheduledCall(profile.id);
    await ref.read(fakeCallRepositoryProvider).deleteProfile(profile.id);
    ref.invalidate(fakeCallProfilesListProvider);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.cancelledCallFrom(profile.callerName))),
    );
  }
}

final fakeCallProfilesListProvider = Provider<List<FakeCallProfile>>((ref) {
  return ref.watch(fakeCallRepositoryProvider).getAllProfiles();
});

/// Profiles with a future [FakeCallProfile.scheduledTime], soonest first.
final upcomingFakeCallsProvider = Provider<List<FakeCallProfile>>((ref) {
  final now = DateTime.now();
  final all = ref.watch(fakeCallProfilesListProvider);
  return all.where((p) => p.scheduledTime.isAfter(now)).toList(growable: false);
});

class _UpcomingCallTile extends StatelessWidget {
  const _UpcomingCallTile({
    required this.profile,
    required this.onEdit,
    required this.onPreview,
    required this.onCancel,
  });

  final FakeCallProfile profile;
  final VoidCallback onEdit;
  final VoidCallback onPreview;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hasPhoto = profile.photoPath != null &&
        profile.photoPath!.isNotEmpty &&
        File(profile.photoPath!).existsSync();

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Color(profile.backgroundColor),
                backgroundImage:
                    hasPhoto ? FileImage(File(profile.photoPath!)) : null,
                child: hasPhoto
                    ? null
                    : Text(
                        profile.callerName.isNotEmpty
                            ? profile.callerName.characters.first.toUpperCase()
                            : '?',
                        style: const TextStyle(color: Colors.white),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.callerName,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        CallTypeLogo(type: profile.callType, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          profile.callType.shortLabel(l10n),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: profile.callType.accentColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (profile.callerNumber.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              profile.callerNumber,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatWhen(context, profile.scheduledTime),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.edit,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: l10n.cancel,
                onPressed: onCancel,
                icon: Icon(
                  Icons.cancel_outlined,
                  color: theme.colorScheme.error,
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'preview') onPreview();
                  if (value == 'edit') onEdit();
                  if (value == 'cancel') onCancel();
                },
                itemBuilder: (context) {
                  final menuL10n = context.l10n;
                  return [
                    PopupMenuItem(
                      value: 'preview',
                      child: Text(menuL10n.previewNow),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(menuL10n.edit),
                    ),
                    PopupMenuItem(
                      value: 'cancel',
                      child: Text(menuL10n.cancelCall),
                    ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatWhen(BuildContext context, DateTime dt) {
    final local = MaterialLocalizations.of(context);
    final date = local.formatMediumDate(dt);
    final time = local.formatTimeOfDay(TimeOfDay.fromDateTime(dt));
    return '$date · $time';
  }
}
