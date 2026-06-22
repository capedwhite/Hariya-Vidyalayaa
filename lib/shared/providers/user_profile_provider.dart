import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/connectivity_service.dart';
import '../../core/supabase_client.dart';
import '../../shared/data/user_profile_local_datasource.dart';
import 'auth_state_provider.dart';
import 'demo_provider.dart';

// Demo profile used when running without a real Supabase session
const _demoProfile = {
  'id': 'demo-student-001',
  'school_id': 'demo-school-001',
  'class_id': 'demo-class-001',
  'username': 'student1',
  'display_name': 'Student One',
  'role': 'student',
  'total_xp': 0,
  'current_streak': 0,
  'longest_streak': 0,
  'climate_level': 'New Warrior',
  'onboarding_complete': true,
  'is_rural': false,
  'home_distance_km': 3.0,
};

final _profileLocalDs = UserProfileLocalDatasource();

// Fetches the full user_profiles row for the signed-in user.
// Falls back to Isar cache when offline. Returns demo profile in demo mode.
final currentUserProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final isDemo = ref.watch(demoModeProvider);
  if (isDemo) return _demoProfile;

  final isAuth = ref.watch(isAuthenticatedProvider);
  if (!isAuth) return null;

  final userId = SupabaseClientService.instance.currentUserId;
  if (userId == null) return null;

  // Try remote first if online
  if (await ConnectivityService.isOnline()) {
    try {
      final remote = await SupabaseClientService.instance.client
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .single();
      // Cache in Isar for offline use
      await _profileLocalDs.upsertFromRemote(remote);
      return Map<String, dynamic>.from(remote);
    } catch (_) {
      // Fall through to Isar cache
    }
  }

  // Offline fallback: read from Isar
  final cached = await _profileLocalDs.getProfile(userId);
  if (cached != null) return _profileLocalDs.toMap(cached);

  return null;
});

// Optimistically update the in-memory profile XP/streak after a check-in
// without waiting for a full refetch.
final profileXpOverrideProvider =
    StateProvider<({int xp, int streak})?>((_) => null);
