import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/permission_dialogs.dart';
import '../l10n/l10n.dart';
import '../core/utils/result.dart';
import '../data/models/call_type.dart';
import '../data/models/fake_call_profile.dart';
import 'notification_service.dart';

/// Schedules fake calls using zoned notifications / exact alarms.
///
/// Always checks Android notification, exact-alarm, and full-screen-intent
/// permissions before scheduling, and shows an in-app rationale dialog before
/// opening system settings when something is missing.
class SchedulingService {
  SchedulingService(this._notifications);

  final NotificationService _notifications;

  Future<void> initialize() => _notifications.initialize();

  /// Ensures required permissions are granted, prompting the user as needed.
  ///
  /// Returns `false` if the user declines a required permission.
  Future<bool> ensurePermissions(BuildContext context) async {
    await _notifications.initialize();

    var status = await _notifications.checkPermissions();
    if (status.allGranted) return true;

    for (final missing in status.missing) {
      if (!context.mounted) return false;

      final proceeded = await _promptForPermission(context, missing);
      if (!proceeded) return false;

      // Re-check after returning from the OS prompt / settings screen.
      status = await _notifications.checkPermissions();
      if (status.allGranted) return true;
    }

    status = await _notifications.checkPermissions();
    if (!status.allGranted && context.mounted) {
      await _showStillMissingDialog(context, status);
    }
    return status.allGranted;
  }

  Future<bool> _promptForPermission(
    BuildContext context,
    FakeCallPermissionKind kind,
  ) async {
    final l10n = context.l10n;
    switch (kind) {
      case FakeCallPermissionKind.notifications:
        final ok = await showPermissionRationaleDialog(
          context: context,
          title: l10n.allowNotificationsTitle,
          message: l10n.allowNotificationsBody,
          confirmLabel: l10n.allow,
        );
        if (!ok) return false;
        return _notifications.requestNotificationsPermission();

      case FakeCallPermissionKind.exactAlarms:
        final ok = await showPermissionRationaleDialog(
          context: context,
          title: l10n.allowExactAlarmsTitle,
          message: l10n.allowExactAlarmsBody,
          confirmLabel: l10n.openSettings,
        );
        if (!ok) return false;
        await _notifications.requestExactAlarmsPermission();
        // Settings UI is async; re-check happens in ensurePermissions.
        return true;

      case FakeCallPermissionKind.fullScreenIntent:
        final ok = await showPermissionRationaleDialog(
          context: context,
          title: l10n.allowFullScreenTitle,
          message: l10n.allowFullScreenBody,
          confirmLabel: l10n.openSettings,
        );
        if (!ok) return false;
        await _notifications.requestFullScreenIntentPermission();
        return true;
    }
  }

  Future<void> _showStillMissingDialog(
    BuildContext context,
    FakeCallPermissionStatus status,
  ) async {
    final l10n = context.l10n;
    final labels = status.missing.map((k) {
      switch (k) {
        case FakeCallPermissionKind.notifications:
          return l10n.permNotifications;
        case FakeCallPermissionKind.exactAlarms:
          return l10n.permExactAlarms;
        case FakeCallPermissionKind.fullScreenIntent:
          return l10n.permFullScreen;
      }
    }).join('\n• ');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final dialogL10n = dialogContext.l10n;
        return AlertDialog(
          title: Text(dialogL10n.permissionStillRequiredTitle),
          content: Text(dialogL10n.permissionStillRequiredBody(labels)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(dialogL10n.ok),
            ),
          ],
        );
      },
    );
  }

  /// Schedules a fake call for [profile] at [profile.scheduledTime].
  ///
  /// Requires a [BuildContext] so missing permissions can be explained in-app.
  Future<Result<void>> scheduleCall(
    BuildContext context, {
    required FakeCallProfile profile,
  }) async {
    return scheduleCallAt(
      context,
      profileId: profile.id,
      callerName: profile.callerName,
      callerNumber: profile.callerNumber,
      when: profile.scheduledTime,
      callType: profile.callType,
    );
  }

  Future<Result<void>> scheduleCallAt(
    BuildContext context, {
    required String profileId,
    required String callerName,
    required String callerNumber,
    required DateTime when,
    CallType callType = CallType.phone,
  }) async {
    final permitted = await ensurePermissions(context);
    if (!permitted) {
      return const Failure('Required permissions were not granted.');
    }
    if (!context.mounted) {
      return const Failure('Unable to schedule — screen is no longer active.');
    }

    // Final guard — never schedule if exact alarms are still denied.
    final status = await _notifications.checkPermissions();
    if (!status.exactAlarmsAllowed) {
      return const Failure(
        'Exact alarms are not allowed. Enable Alarms & reminders in settings.',
      );
    }
    if (!status.notificationsEnabled) {
      return const Failure('Notifications are disabled for this app.');
    }
    if (!status.fullScreenIntentAllowed) {
      return const Failure(
        'Full-screen intent permission is required for lock-screen calls.',
      );
    }

    try {
      await _notifications.scheduleIncomingCall(
        profileId: profileId,
        callerName: callerName,
        callerNumber: callerNumber,
        when: when,
        callType: callType,
      );
      return const Success(null);
    } catch (e) {
      return Failure('Failed to schedule fake call.', e);
    }
  }

  /// Cancels a previously scheduled fake call notification.
  Future<void> cancelScheduledCall(String profileId) async {
    await _notifications.cancelForProfile(profileId);
  }

  /// Cancels any existing schedule for [profileId], then schedules again.
  Future<Result<void>> rescheduleCall(
    BuildContext context, {
    required String profileId,
    required String callerName,
    required String callerNumber,
    required DateTime when,
    CallType callType = CallType.phone,
  }) async {
    await cancelScheduledCall(profileId);
    if (!context.mounted) {
      return const Failure('Unable to reschedule — screen is no longer active.');
    }
    return scheduleCallAt(
      context,
      profileId: profileId,
      callerName: callerName,
      callerNumber: callerNumber,
      when: when,
      callType: callType,
    );
  }

  Future<Result<void>> rescheduleProfile(
    BuildContext context, {
    required FakeCallProfile profile,
  }) {
    return rescheduleCall(
      context,
      profileId: profile.id,
      callerName: profile.callerName,
      callerNumber: profile.callerNumber,
      when: profile.scheduledTime,
      callType: profile.callType,
    );
  }

  /// Re-applies exact alarms for every upcoming profile from JSON storage.
  ///
  /// Safe to call on cold start (no UI). Ensures schedules survive process death
  /// and stay in sync with the on-disk profile list. Does not prompt for
  /// permissions — skips silently if exact alarms / notifications are blocked.
  Future<void> restoreSchedulesFromProfiles(
    List<FakeCallProfile> profiles,
  ) async {
    await _notifications.initialize();

    final status = await _notifications.checkPermissions();
    if (!status.notificationsEnabled || !status.exactAlarmsAllowed) {
      return;
    }

    final now = DateTime.now();
    for (final profile in profiles) {
      if (!profile.scheduledTime.isAfter(now)) continue;
      try {
        await _notifications.scheduleIncomingCall(
          profileId: profile.id,
          callerName: profile.callerName,
          callerNumber: profile.callerNumber,
          when: profile.scheduledTime,
          callType: profile.callType,
        );
      } catch (_) {
        // Skip individual failures so one bad row does not block the rest.
      }
    }
  }
}

final schedulingServiceProvider = Provider<SchedulingService>((ref) {
  return SchedulingService(ref.watch(notificationServiceProvider));
});
