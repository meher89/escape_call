import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/navigation/app_navigator.dart';
import 'core/theme/app_theme.dart';
import 'features/call_setup/call_setup_screen.dart';
import 'features/fake_call_screen/fake_call_screen.dart';
import 'features/home/home_screen.dart';
import 'features/settings/app_settings.dart';
import 'features/settings/settings_screen.dart';
import 'services/notification_service.dart';

class EscapeCallApp extends ConsumerStatefulWidget {
  const EscapeCallApp({super.key});

  @override
  ConsumerState<EscapeCallApp> createState() => _EscapeCallAppState();
}

class _EscapeCallAppState extends ConsumerState<EscapeCallApp> {
  StreamSubscription<FakeCallLaunchRequest>? _launchSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _listenForFakeCallLaunches();
    });
  }

  void _listenForFakeCallLaunches() {
    final notifications = ref.read(notificationServiceProvider);

    final pending = notifications.pendingLaunchRequest;
    if (pending != null) {
      notifications.pendingLaunchRequest = null;
      openFakeCallScreen(pending);
    }

    _launchSub = notifications.onOpenFakeCall.listen(openFakeCallScreen);
  }

  @override
  void dispose() {
    _launchSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(appSettingsProvider).themeMode;

    return MaterialApp(
      title: 'Escape Call',
      debugShowCheckedModeBanner: false,
      navigatorKey: appNavigatorKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const HomeScreen(),
      onGenerateRoute: (settings) {
        if (settings.name == FakeCallScreen.routeName) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => FakeCallScreen.fromRouteArgs(settings.arguments),
          );
        }
        if (settings.name == CallSetupScreen.routeName) {
          final profileId = settings.arguments as String?;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => CallSetupScreen(profileId: profileId),
          );
        }
        if (settings.name == SettingsScreen.routeName) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const SettingsScreen(),
          );
        }
        return null;
      },
    );
  }
}
