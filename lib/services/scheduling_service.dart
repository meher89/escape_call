import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/permission_dialogs.dart';
import '../core/utils/result.dart';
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
    switch (kind) {
      case FakeCallPermissionKind.notifications:
        final ok = await showPermissionRationaleDialog(
          context: context,
          title: 'Allow notifications',
          message:
              'Escape Call needs notification permission so your scheduled '
              'fake call can alert you at the right time — including when the '
              'app is in the background.',
          confirmLabel: 'Allow',
        );
        if (!ok) return false;
        return _notifications.requestNotificationsPermission();

      case FakeCallPermissionKind.exactAlarms:
        final ok = await showPermissionRationaleDialog(
          context: context,
          title: 'Allow exact alarms',
          message:
              'On Android 12 and newer, Escape Call needs the "Alarms & '
              'reminders" permission so the fake call fires at the precise '
              'time you chose — even if the phone is in Doze / battery saver.\n\n'
              'You will be taken to system settings to turn this on for Escape Call.',
          confirmLabel: 'Open settings',
        );
        if (!ok) return false;
        await _notifications.requestExactAlarmsPermission();
        // Settings UI is async; re-check happens in ensurePermissions.
        return true;

      case FakeCallPermissionKind.fullScreenIntent:
        final ok = await showPermissionRationaleDialog(
          context: context,
          title: 'Allow full-screen calls',
          message:
              'To open the fake call over the lock screen like a real phone '
              'call, Android needs the full-screen intent permission '
              '(required on Android 14+).\n\n'
              'You will be taken to system settings to allow this for Escape Call.',
          confirmLabel: 'Open settings',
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
    final labels = status.missing.map((k) {
      switch (k) {
        case FakeCallPermissionKind.notifications:
          return 'Notifications';
        case FakeCallPermissionKind.exactAlarms:
          return 'Alarms & reminders (exact alarms)';
        case FakeCallPermissionKind.fullScreenIntent:
          return 'Full-screen notifications';
      }
    }).join('\n• ');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Permission still required'),
          content: Text(
            'These permissions are still off, so the fake call cannot be '
            'scheduled reliably:\n\n• $labels',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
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
    );
  }

  Future<Result<void>> scheduleCallAt(
    BuildContext context, {
    required String profileId,
    required String callerName,
    required String callerNumber,
    required DateTime when,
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
