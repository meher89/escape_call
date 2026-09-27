import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../data/models/call_type.dart';

/// Payload keys / helpers for opening [FakeCallScreen] from a notification.
abstract final class FakeCallNotificationPayload {
  static const separator = '|';

  static String encode({
    required String profileId,
    String? callerName,
    String? callerNumber,
    String? callType,
  }) {
    return [
      profileId,
      callerName ?? '',
      callerNumber ?? '',
      callType ?? '',
    ].join(separator);
  }

  static ({
    String profileId,
    String? callerName,
    String? callerNumber,
    String? callType,
  })? decode(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    final parts = payload.split(separator);
    if (parts.isEmpty || parts.first.isEmpty) return null;
    return (
      profileId: parts[0],
      callerName: parts.length > 1 && parts[1].isNotEmpty ? parts[1] : null,
      callerNumber: parts.length > 2 && parts[2].isNotEmpty ? parts[2] : null,
      callType: parts.length > 3 && parts[3].isNotEmpty ? parts[3] : null,
    );
  }
}

/// Stable positive int for [FlutterLocalNotificationsPlugin] from a profile id.
int notificationIdForProfile(String profileId) =>
    profileId.hashCode & 0x7fffffff;

/// Snapshot of Android scheduling / display permissions we need for fake calls.
class FakeCallPermissionStatus {
  const FakeCallPermissionStatus({
    required this.notificationsEnabled,
    required this.exactAlarmsAllowed,
    required this.fullScreenIntentAllowed,
  });

  final bool notificationsEnabled;
  final bool exactAlarmsAllowed;
  final bool fullScreenIntentAllowed;

  bool get allGranted =>
      notificationsEnabled && exactAlarmsAllowed && fullScreenIntentAllowed;

  List<FakeCallPermissionKind> get missing {
    return [
      if (!notificationsEnabled) FakeCallPermissionKind.notifications,
      if (!exactAlarmsAllowed) FakeCallPermissionKind.exactAlarms,
      if (!fullScreenIntentAllowed) FakeCallPermissionKind.fullScreenIntent,
    ];
  }
}

enum FakeCallPermissionKind {
  notifications,
  exactAlarms,
  fullScreenIntent,
}

/// Local notifications for incoming fake-call alerts.
///
/// Uses [FlutterLocalNotificationsPlugin.zonedSchedule] with
/// [AndroidScheduleMode.exactAllowWhileIdle] and a full-screen intent so the
/// call UI can open over the lock screen.
class NotificationService {
  NotificationService();

  static const _channelId = 'fake_incoming_calls';
  static const _channelName = 'Incoming fake calls';
  static const _channelDescription =
      'Full-screen alerts that open the fake call screen on schedule.';

  /// Native checks that the plugin does not expose as a pure query API.
  static const _permissionsChannel = MethodChannel(
    'com.escapecall.escape_call/permissions',
  );

  /// Android AlarmManager schedule + auto-launch of [MainActivity].
  static const _incomingCallChannel = MethodChannel(
    'com.escapecall.escape_call/incoming_call',
  );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  final StreamController<FakeCallLaunchRequest> _launchController =
      StreamController<FakeCallLaunchRequest>.broadcast();

  bool _initialized = false;

  /// Emits when a notification tap or full-screen intent should open the call UI.
  Stream<FakeCallLaunchRequest> get onOpenFakeCall => _launchController.stream;

  /// Set when the app was cold-started from a notification (consumed by the app).
  FakeCallLaunchRequest? pendingLaunchRequest;

  FlutterLocalNotificationsPlugin get plugin => _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> initialize() async {
    if (_initialized) return;

    await _configureLocalTimeZone();

    const androidInit = AndroidInitializationSettings('ic_notification');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    await _ensureAndroidCallChannel();
    _bindNativeIncomingCallChannel();

    // Prefer native pending launch (auto-opened activity) over plugin tap details.
    final nativePending = await _takeNativePendingLaunch();
    if (nativePending != null) {
      pendingLaunchRequest = nativePending;
    } else {
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp ?? false) {
        final decoded = FakeCallNotificationPayload.decode(
          launchDetails!.notificationResponse?.payload,
        );
        if (decoded != null) {
          pendingLaunchRequest = FakeCallLaunchRequest(
            profileId: decoded.profileId,
            callerName: decoded.callerName,
            callerNumber: decoded.callerNumber,
            callType: CallType.fromStorage(decoded.callType),
          );
        }
      }
    }

    _initialized = true;
  }

  void _bindNativeIncomingCallChannel() {
    if (kIsWeb || !Platform.isAndroid) return;

    _incomingCallChannel.setMethodCallHandler((call) async {
      if (call.method != 'onIncomingCall') return null;
      final args = call.arguments;
      if (args is! Map) return null;
      final profileId = args['profileId']?.toString();
      if (profileId == null || profileId.isEmpty) return null;
      final request = FakeCallLaunchRequest(
        profileId: profileId,
        callerName: args['callerName']?.toString(),
        callerNumber: args['callerNumber']?.toString(),
        callType: CallType.fromStorage(args['callType']?.toString()),
      );
      // Consume native pending so takePendingLaunch does not double-fire.
      try {
        await _incomingCallChannel.invokeMethod<void>('takePendingLaunch');
      } catch (_) {}
      _emitLaunch(request);
      return null;
    });
  }

  Future<FakeCallLaunchRequest?> _takeNativePendingLaunch() async {
    if (kIsWeb || !Platform.isAndroid) return null;
    try {
      final raw = await _incomingCallChannel.invokeMethod<dynamic>(
        'takePendingLaunch',
      );
      if (raw is! Map) return null;
      final profileId = raw['profileId']?.toString();
      if (profileId == null || profileId.isEmpty) return null;
      return FakeCallLaunchRequest(
        profileId: profileId,
        callerName: raw['callerName']?.toString(),
        callerNumber: raw['callerNumber']?.toString(),
        callType: CallType.fromStorage(raw['callType']?.toString()),
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  void _emitLaunch(FakeCallLaunchRequest request) {
    if (_launchController.hasListener) {
      _launchController.add(request);
    } else {
      pendingLaunchRequest = request;
    }
  }

  Future<void> _configureLocalTimeZone() async {
    if (kIsWeb) return;

    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      final name = info.identifier;
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      // Fall back to UTC — schedules still work, wall-clock may be off.
      tz.setLocalLocation(tz.UTC);
    }
  }

  Future<void> _ensureAndroidCallChannel() async {
    final android = _android;
    if (android == null) return;

    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      ),
    );
  }

  void _onNotificationResponse(NotificationResponse response) {
    final decoded = FakeCallNotificationPayload.decode(response.payload);
    if (decoded == null) return;

    _emitLaunch(
      FakeCallLaunchRequest(
        profileId: decoded.profileId,
        callerName: decoded.callerName,
        callerNumber: decoded.callerNumber,
        callType: CallType.fromStorage(decoded.callType),
      ),
    );
  }

  /// Current permission status without prompting the user.
  Future<FakeCallPermissionStatus> checkPermissions() async {
    if (kIsWeb || !Platform.isAndroid) {
      return const FakeCallPermissionStatus(
        notificationsEnabled: true,
        exactAlarmsAllowed: true,
        fullScreenIntentAllowed: true,
      );
    }

    final android = _android;
    final notificationsEnabled =
        await android?.areNotificationsEnabled() ?? true;
    final exactAlarmsAllowed =
        await android?.canScheduleExactNotifications() ?? true;
    final fullScreenIntentAllowed = await canUseFullScreenIntent();

    return FakeCallPermissionStatus(
      notificationsEnabled: notificationsEnabled,
      exactAlarmsAllowed: exactAlarmsAllowed,
      fullScreenIntentAllowed: fullScreenIntentAllowed,
    );
  }

  /// Android 14+ (`NotificationManager.canUseFullScreenIntent`). Older APIs: true.
  Future<bool> canUseFullScreenIntent() async {
    if (kIsWeb || !Platform.isAndroid) return true;
    try {
      final result = await _permissionsChannel.invokeMethod<bool>(
        'canUseFullScreenIntent',
      );
      return result ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return true;
    }
  }

  /// Android 13+ runtime prompt for [POST_NOTIFICATIONS]. No-op on older APIs.
  Future<bool> requestNotificationsPermission() async {
    final granted = await _android?.requestNotificationsPermission();
    return granted ?? true;
  }

  /// Opens the app-specific exact-alarm settings (Android 12+).
  ///
  /// Prefer showing an in-app rationale first — this may leave the app.
  Future<bool> requestExactAlarmsPermission() async {
    final granted = await _android?.requestExactAlarmsPermission();
    return granted ?? true;
  }

  /// Opens the app-specific full-screen intent settings (Android 14+).
  Future<bool> requestFullScreenIntentPermission() async {
    final granted = await _android?.requestFullScreenIntentPermission();
    return granted ?? true;
  }

  NotificationDetails _incomingCallDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.call,
        fullScreenIntent: true,
        visibility: NotificationVisibility.public,
        playSound: true,
        enableVibration: true,
        // Ongoing until the user interacts with the call UI.
        ongoing: true,
        autoCancel: false,
        // Call-style heads-up / lock-screen presentation.
        ticker: 'Incoming call',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }

  /// Schedules a one-shot exact alarm that opens the fake call automatically.
  ///
  /// On Android this uses AlarmManager → [FakeCallAlarmReceiver], which starts
  /// [MainActivity] and posts a full-screen-intent notification (so the call UI
  /// opens without requiring a notification tap when the OS allows it).
  Future<void> scheduleIncomingCall({
    required String profileId,
    required String callerName,
    required String callerNumber,
    required DateTime when,
    CallType callType = CallType.phone,
  }) async {
    await initialize();

    final scheduledDate = tz.TZDateTime.from(when, tz.local);
    final now = tz.TZDateTime.now(tz.local);
    if (!scheduledDate.isAfter(now)) {
      throw StateError('Scheduled time must be in the future.');
    }

    final id = notificationIdForProfile(profileId);
    final body = callerNumber.isEmpty
        ? callType.notificationIncomingLabel
        : '${callType.notificationShortLabel} · $callerNumber';

    if (!kIsWeb && Platform.isAndroid) {
      // Cancel any legacy plugin schedule for this id.
      await _plugin.cancel(id: id);
      await _incomingCallChannel.invokeMethod<void>('schedule', {
        'notificationId': id,
        'profileId': profileId,
        'callerName': callerName,
        'callerNumber': callerNumber,
        'callType': callType.storageValue,
        'whenMillis': when.millisecondsSinceEpoch,
      });
      return;
    }

    final payload = FakeCallNotificationPayload.encode(
      profileId: profileId,
      callerName: callerName,
      callerNumber: callerNumber,
      callType: callType.storageValue,
    );

    await _plugin.cancel(id: id);
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: scheduledDate,
      notificationDetails: _incomingCallDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      title: callerName,
      body: body,
      payload: payload,
    );
  }

  Future<void> showIncomingCall({
    required String profileId,
    required String callerName,
    required String callerNumber,
    CallType callType = CallType.phone,
  }) async {
    await initialize();
    final id = notificationIdForProfile(profileId);
    await _plugin.show(
      id: id,
      title: callerName,
      body: callerNumber.isEmpty
          ? callType.notificationIncomingLabel
          : '${callType.notificationShortLabel} · $callerNumber',
      notificationDetails: _incomingCallDetails(),
      payload: FakeCallNotificationPayload.encode(
        profileId: profileId,
        callerName: callerName,
        callerNumber: callerNumber,
        callType: callType.storageValue,
      ),
    );
  }

  Future<void> cancel(int id) async {
    await _plugin.cancel(id: id);
    if (!kIsWeb && Platform.isAndroid) {
      try {
        await _incomingCallChannel.invokeMethod<void>('cancel', {
          'notificationId': id,
        });
      } on MissingPluginException {
        // Tests / non-Android hosts.
      } on PlatformException {
        // Ignore — alarm may already be gone.
      }
    }
  }

  Future<void> cancelForProfile(String profileId) async {
    await cancel(notificationIdForProfile(profileId));
  }

  Future<void> dispose() async {
    await _launchController.close();
  }
}

class FakeCallLaunchRequest {
  const FakeCallLaunchRequest({
    required this.profileId,
    this.callerName,
    this.callerNumber,
    this.callType = CallType.phone,
  });

  final String profileId;
  final String? callerName;
  final String? callerNumber;
  final CallType callType;
}

/// Required top-level entry point for background notification responses.
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  // Navigation is handled when the UI isolate starts / resumes via
  // [getNotificationAppLaunchDetails] and [onDidReceiveNotificationResponse].
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  ref.onDispose(service.dispose);
  return service;
});
