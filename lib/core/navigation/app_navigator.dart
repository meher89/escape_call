import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/fake_call_screen/fake_call_screen.dart';
import '../../services/notification_service.dart';

/// Global navigator used when a notification / full-screen intent opens a call.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

String? _lastOpenedProfileId;
DateTime? _lastOpenedAt;

void openFakeCallScreen(FakeCallLaunchRequest request) {
  void tryOpen([int attempt = 0]) {
    final navigator = appNavigatorKey.currentState;
    if (navigator == null) {
      if (attempt < 30) {
        WidgetsBinding.instance.addPostFrameCallback((_) => tryOpen(attempt + 1));
      }
      return;
    }

    final now = DateTime.now();
    if (_lastOpenedProfileId == request.profileId &&
        _lastOpenedAt != null &&
        now.difference(_lastOpenedAt!) < const Duration(seconds: 3)) {
      return;
    }
    _lastOpenedProfileId = request.profileId;
    _lastOpenedAt = now;

    // Dismiss the ongoing call notification once the UI is up.
    final container = ProviderScope.containerOf(
      navigator.context,
      listen: false,
    );
    container
        .read(notificationServiceProvider)
        .cancelForProfile(request.profileId);

    navigator.pushNamedAndRemoveUntil(
      FakeCallScreen.routeName,
      (route) => route.isFirst,
      arguments: FakeCallRouteArgs(
        profileId: request.profileId,
        callerName: request.callerName,
        callerNumber: request.callerNumber,
        callType: request.callType,
      ),
    );
  }

  tryOpen();
}
