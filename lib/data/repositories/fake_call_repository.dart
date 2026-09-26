import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';
import '../models/fake_call_profile.dart';

/// Local-only persistence for [FakeCallProfile] as a JSON file on disk.
///
/// File path: `<app documents>/fake_call_profiles.json`
class FakeCallRepository {
  FakeCallRepository(this._file);

  final File _file;
  final List<FakeCallProfile> _cache = [];

  static Future<FakeCallRepository> open() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/${AppConstants.profilesJsonFile}');
    final repo = FakeCallRepository(file);
    await repo.load();
    return repo;
  }

  Future<void> load() async {
    _cache.clear();
    if (!await _file.exists()) {
      await _persist();
      return;
    }

    try {
      final raw = await _file.readAsString();
      if (raw.trim().isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          _cache.add(FakeCallProfile.fromJson(item));
        } else if (item is Map) {
          _cache.add(FakeCallProfile.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      _sortCache();
    } catch (_) {
      // Corrupt file — start fresh rather than crash.
      _cache.clear();
      await _persist();
    }
  }

  Future<void> _persist() async {
    final parent = _file.parent;
    if (!await parent.exists()) {
      await parent.create(recursive: true);
    }
    final payload = _cache.map((p) => p.toJson()).toList(growable: false);
    await _file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
      flush: true,
    );
  }

  void _sortCache() {
    _cache.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
  }

  Future<void> saveProfile(FakeCallProfile profile) async {
    final index = _cache.indexWhere((p) => p.id == profile.id);
    if (index >= 0) {
      _cache[index] = profile;
    } else {
      _cache.add(profile);
    }
    _sortCache();
    await _persist();
  }

  List<FakeCallProfile> getAllProfiles() {
    return List<FakeCallProfile>.unmodifiable(_cache);
  }

  List<FakeCallProfile> getUpcomingProfiles({DateTime? now}) {
    final cutoff = now ?? DateTime.now();
    return _cache
        .where((p) => p.scheduledTime.isAfter(cutoff))
        .toList(growable: false);
  }

  Future<void> deleteProfile(String id) async {
    _cache.removeWhere((p) => p.id == id);
    await _persist();
  }

  FakeCallProfile? getProfileById(String id) {
    for (final profile in _cache) {
      if (profile.id == id) return profile;
    }
    return null;
  }

  /// Absolute path of the on-disk JSON file (useful for debugging).
  String get filePath => _file.path;
}

final fakeCallRepositoryProvider = Provider<FakeCallRepository>((ref) {
  throw UnimplementedError(
    'fakeCallRepositoryProvider must be overridden after FakeCallRepository.open()',
  );
});
