import 'package:isar/isar.dart';

import '../../core/isar_client.dart';
import '../isar_collections/isar_user_profile.dart';

class UserProfileLocalDatasource {
  Isar get _db => IsarClient.instance;

  Future<IsarUserProfile?> getProfile(String userId) async {
    return _db.isarUserProfiles
        .filter()
        .idEqualTo(userId)
        .findFirst();
  }

  Future<void> saveProfile(IsarUserProfile profile) async {
    await _db.writeTxn(() => _db.isarUserProfiles.put(profile));
  }

  Future<void> updateXpAndStreak({
    required String userId,
    required int totalXp,
    required int currentStreak,
    required int longestStreak,
  }) async {
    final existing = await getProfile(userId);
    if (existing == null) return;

    existing.xp = totalXp;
    existing.streak = currentStreak;
    await _db.writeTxn(() => _db.isarUserProfiles.put(existing));
  }

  Future<void> upsertFromRemote(Map<String, dynamic> remote) async {
    final existing = await getProfile(remote['id'] as String);
    final profile = existing ?? IsarUserProfile();

    profile.id = remote['id'] as String? ?? '';
    profile.schoolId = remote['school_id'] as String? ?? '';
    profile.classId = remote['class_id'] as String? ?? '';
    profile.username = remote['username'] as String? ?? '';
    profile.role = remote['role'] as String? ?? 'student';
    profile.xp = remote['total_xp'] as int? ?? 0;
    profile.streak = remote['current_streak'] as int? ?? 0;
    profile.climateIdentity =
        remote['climate_level'] as String? ?? 'New Warrior';
    profile.onboardingComplete =
        remote['onboarding_complete'] as bool? ?? false;
    profile.lastSyncedAt = DateTime.now();

    await _db.writeTxn(() => _db.isarUserProfiles.put(profile));
  }

  Map<String, dynamic> toMap(IsarUserProfile p) => {
        'id': p.id,
        'school_id': p.schoolId,
        'class_id': p.classId,
        'username': p.username,
        'role': p.role,
        'total_xp': p.xp,
        'current_streak': p.streak,
        'climate_level': p.climateIdentity.isEmpty ? 'New Warrior' : p.climateIdentity,
        'onboarding_complete': p.onboardingComplete,
      };
}
