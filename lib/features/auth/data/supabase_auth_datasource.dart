import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/connectivity_service.dart';
import '../../../shared/data/user_profile_local_datasource.dart';

class SupabaseAuthDatasource {
  final SupabaseClient _client;
  final _profileLocal = UserProfileLocalDatasource();

  SupabaseAuthDatasource(this._client);

  // Students log in with username + classCode + PIN.
  // Email convention: username.classcode@hariyavidyalaya.edu.np
  // On first login the account doesn't exist yet → auto-register, then sign in.
  Future<Map<String, dynamic>?> signInStudent({
    required String classCode,
    required String username,
    required String pin,
  }) async {
    final email =
        '${username.toLowerCase()}.${classCode.toLowerCase()}@hariyavidyalaya.edu.np';

    try {
      await _client.auth.signInWithPassword(email: email, password: pin);
    } on AuthException catch (e) {
      // "Invalid login credentials" = account doesn't exist yet → register first
      if (e.message.toLowerCase().contains('invalid login') ||
          e.statusCode == '400') {
        await _registerStudent(
          email: email,
          pin: pin,
          username: username,
          classCode: classCode,
        );
        // Sign in with the newly created account
        await _client.auth.signInWithPassword(email: email, password: pin);
      } else {
        rethrow;
      }
    }

    return _fetchAndCacheProfile();
  }

  // Teachers and principals log in with username + PIN.
  // Email convention: username@hariyavidyalaya.edu.np
  Future<Map<String, dynamic>?> signInStaff({
    required String username,
    required String pin,
  }) async {
    final email = username.contains('@')
        ? username
        : '${username.toLowerCase()}@hariyavidyalaya.edu.np';
    await _client.auth.signInWithPassword(email: email, password: pin);
    return _fetchAndCacheProfile();
  }

  Future<void> _registerStudent({
    required String email,
    required String pin,
    required String username,
    required String classCode,
  }) async {
    // Sign up creates the auth.users row
    await _client.auth.signUp(email: email, password: pin);

    // Sign in to get a session so we can write to user_profiles (RLS requires auth)
    await _client.auth.signInWithPassword(email: email, password: pin);

    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    // Look up class_id and school_id from the class_code
    final classRow = await _client
        .from('classes')
        .select('id, school_id')
        .eq('class_code', classCode.toUpperCase())
        .maybeSingle();

    // Insert the user_profiles row — onboarding_complete = false so the app
    // routes to the onboarding screen next.
    await _client.from('user_profiles').insert({
      'id': userId,
      'username': username.toLowerCase(),
      'role': 'student',
      'class_id': classRow?['id'],
      'school_id': classRow?['school_id'],
      'onboarding_complete': false,
      'climate_level': 'New Warrior',
    });
  }

  Future<Map<String, dynamic>?> _fetchAndCacheProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    try {
      final profile = await _client
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .single();
      // Write to Isar so all subsequent reads are offline-first
      await _profileLocal.upsertFromRemote(profile);
      return Map<String, dynamic>.from(profile);
    } catch (_) {
      // Network failed or profile row doesn't exist yet —
      // fall back to whatever is cached in Isar from a prior login
      final cached = await _profileLocal.getProfile(userId);
      if (cached != null) return _profileLocal.toMap(cached);
      return null;
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<String?> fetchRole(String userId) async {
    final data = await _client
        .from('user_profiles')
        .select('role')
        .eq('id', userId)
        .single();
    return data['role'] as String?;
  }

  // Save onboarding answers to Supabase and mark onboarding_complete = true
  Future<void> completeOnboarding({
    required String userId,
    required Map<String, dynamic> profileData,
  }) async {
    final payload = {
      ...profileData,
      'onboarding_complete': true,
      'climate_level': 'New Warrior',
    };

    if (await ConnectivityService.isOnline()) {
      await _client
          .from('user_profiles')
          .update(payload)
          .eq('id', userId);
    }

    // Also update Isar cache
    final cached = await _profileLocal.getProfile(userId);
    if (cached != null) {
      cached.climateIdentity = 'New Warrior';
      cached.onboardingComplete = true;
      await _profileLocal.saveProfile(cached);
    }
  }
}
