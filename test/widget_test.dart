import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:escape_call/app.dart';
import 'package:escape_call/core/constants/app_constants.dart';
import 'package:escape_call/data/repositories/fake_call_repository.dart';
import 'package:escape_call/features/settings/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    Hive.init('test_hive');
  });

  testWidgets('Home scaffold renders empty state', (WidgetTester tester) async {
    final profilesFile = File(
      '${Directory.systemTemp.path}/escape_call_profiles_test.json',
    );
    if (await profilesFile.exists()) {
      await profilesFile.delete();
    }
    final profilesRepo = FakeCallRepository(profilesFile);
    await profilesRepo.load();

    final settingsBox = await Hive.openBox(
      '${AppConstants.settingsBox}_widget_test',
    );
    await settingsBox.clear();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fakeCallRepositoryProvider.overrideWithValue(profilesRepo),
          settingsBoxProvider.overrideWithValue(settingsBox),
        ],
        child: const EscapeCallApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Escape Call'), findsOneWidget);
    expect(find.text('No upcoming calls'), findsOneWidget);
  });
}
