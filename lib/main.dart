import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'data/repositories/fake_call_repository.dart';
import 'features/settings/app_settings.dart';
import 'services/notification_service.dart';
import 'services/scheduling_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Profiles → JSON file; settings stay in a small Hive box.
  final profilesRepo = await FakeCallRepository.open();
  final settingsBox = await Hive.openBox(AppConstants.settingsBox);

  final notificationService = NotificationService();
  await notificationService.initialize();

  // Re-apply exact alarms from JSON so calls still fire after force-stop /
  // process death (plugin also restores after reboot via BootReceiver).
  final scheduling = SchedulingService(notificationService);
  await scheduling.restoreSchedulesFromProfiles(
    profilesRepo.getUpcomingProfiles(),
  );

  runApp(
    ProviderScope(
      overrides: [
        fakeCallRepositoryProvider.overrideWithValue(profilesRepo),
        settingsBoxProvider.overrideWithValue(settingsBox),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const EscapeCallApp(),
    ),
  );
}
