import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/fake_call_profile.dart';
import '../../data/repositories/fake_call_repository.dart';

class FakeCallRouteFallback {
  const FakeCallRouteFallback({
    this.callerName,
    this.callerNumber,
  });

  final String? callerName;
  final String? callerNumber;
}

class ActiveFakeCallProfileId extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

class ActiveFakeCallRouteFallback extends Notifier<FakeCallRouteFallback?> {
  @override
  FakeCallRouteFallback? build() => null;

  void set(FakeCallRouteFallback? value) => state = value;
}

/// Currently ringing / active call profile id (set when opening FakeCallScreen).
final activeFakeCallProfileIdProvider =
    NotifierProvider<ActiveFakeCallProfileId, String?>(
  ActiveFakeCallProfileId.new,
);

/// Optional route fallbacks when Hive has no row yet (cold start from notification).
final activeFakeCallRouteFallbackProvider =
    NotifierProvider<ActiveFakeCallRouteFallback, FakeCallRouteFallback?>(
  ActiveFakeCallRouteFallback.new,
);

/// Resolved active [FakeCallProfile] for the fake-call UI.
final activeFakeCallProfileProvider = Provider<FakeCallProfile?>((ref) {
  final id = ref.watch(activeFakeCallProfileIdProvider);
  if (id == null || id.isEmpty) return null;

  final stored = ref.watch(fakeCallRepositoryProvider).getProfileById(id);
  if (stored != null) return stored;

  final fallback = ref.watch(activeFakeCallRouteFallbackProvider);
  return FakeCallProfile(
    id: id,
    callerName: fallback?.callerName?.isNotEmpty == true
        ? fallback!.callerName!
        : 'Unknown',
    callerNumber: fallback?.callerNumber ?? '',
    scheduledTime: DateTime.now(),
    backgroundColor: 0xFF1B4332,
  );
});
