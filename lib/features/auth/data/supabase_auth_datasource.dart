import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/connectivity_service.dart';
import '../../../shared/data/user_profile_local_datasource.dart';

void _log(String msg) => debugPrint('[AUTH] $msg');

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

    _log('STUDENT LOGIN ATTEMPT');
    _log('  username  : $username');
    _log('  classCode : $classCode');
    _log('  email     : $email');
    _log('  pin length: ${pin.length}');

    try {
      _log('  → calling signInWithPassword...');
      await _client.auth.signInWithPassword(email: email, password: pin);
      _log('  ✓ signInWithPassword succeeded (existing account)');
    } on AuthException catch (e) {
      _log('  ✗ signInWithPassword failed');
      _log('    message   : ${e.message}');
      _log('    statusCode: ${e.statusCode}');

      if (e.message.toLowerCase().contains('invalid login') ||
          e.statusCode == '400') {
        _log('  → account not found, attempting auto-registration...');
        await _registerStudent(
          email: email,
          pin: pin,
          username: username,
          classCode: classCode,
        );
        _log('  → signing in with newly created account...');
        await _client.auth.signInWithPassword(email: email, password: pin);
        _log('  ✓ signed in after registration');
      } else {
        _log('  ✗ unhandled AuthException — rethrowing');
        rethrow;
      }
    } catch (e) {
      _log('  ✗ unexpected error during student sign-in: $e');
      rethrow;
    }

    return _fetchAndCacheProfile();
  }

  // Teachers and principals log in with username + PIN.
  // Email convention: username@hariyavidyalaya.edu.np
  Future<Map<String, dynamic>?> signInStaff({
    required String username,
    required String pin,
    required String role,
  }) async {
    final email = username.contains('@')
        ? username
        : '${username.toLowerCase()}@hariyavidyalaya.edu.np';

    _log('${role.toUpperCase()} LOGIN ATTEMPT');
    _log('  username  : $username');
    _log('  role      : $role');
    _log('  email     : $email');
    _log('  pin length: ${pin.length}');

    try {
      _log('  → calling signInWithPassword...');
      await _client.auth.signInWithPassword(email: email, password: pin);
      _log('  ✓ signInWithPassword succeeded');
    } on AuthException catch (e) {
      _log('  ✗ signInWithPassword failed');
      _log('    message   : ${e.message}');
      _log('    statusCode: ${e.statusCode}');
      rethrow;
    } catch (e) {
      _log('  ✗ unexpected error during $role sign-in: $e');
      rethrow;
    }

    return _fetchAndCacheProfile();
  }

  Future<void> _registerStudent({
    required String email,
    required String pin,
    required String username,
    required String classCode,
  }) async {
    _log('  [_registerStudent] calling signUp for email: $email');
    try {
      final res = await _client.auth.signUp(email: email, password: pin);
      _log('  [_registerStudent] signUp result — user: ${res.user?.id}, session: ${res.session != null}');
    } on AuthException catch (e) {
      _log('  [_registerStudent] signUp AuthException: ${e.message} (${e.statusCode})');
      // 422 means the account already exists — signInWithPassword failed
      // because the PIN was wrong, not because the account is missing.
      if (e.statusCode == '422' ||
          e.message.toLowerCase().contains('already registered') ||
          e.message.toLowerCase().contains('already exists')) {
        throw AuthException(
          'Incorrect PIN. Please check your PIN and try again.',
        );
      }
      rethrow;
    }

    _log('  [_registerStudent] calling signInWithPassword after signUp...');
    await _client.auth.signInWithPassword(email: email, password: pin);

    final userId = _client.auth.currentUser?.id;
    _log('  [_registerStudent] currentUser id: $userId');
    if (userId == null) return;

    // Try SECURITY DEFINER RPC first (bypasses RLS — requires the function to
    // exist in Supabase). Falls back to a direct query if the function hasn't
    // been deployed yet (works when a permissive SELECT policy is on classes).
    _log('  [_registerStudent] looking up class_code=$classCode...');
    Map<String, dynamic>? classRow;
    try {
      final rpcResult = await _client.rpc(
        'lookup_class_by_code',
        params: {'p_code': classCode.toUpperCase()},
      );
      final rows = (rpcResult as List?) ?? [];
      classRow = rows.isNotEmpty
          ? Map<String, dynamic>.from(rows.first as Map)
          : null;
      _log('  [_registerStudent] classRow via RPC: $classRow');
    } catch (rpcErr) {
      _log('  [_registerStudent] RPC unavailable ($rpcErr) — falling back to direct query');
      final raw = await _client
          .from('classes')
          .select('id, school_id')
          .eq('class_code', classCode.toUpperCase())
          .maybeSingle();
      if (raw != null) {
        classRow = {'class_id': raw['id'], 'school_id': raw['school_id']};
      }
      _log('  [_registerStudent] classRow via direct query: $classRow');
    }

    if (classRow == null) {
      _log('  [_registerStudent] ✗ class not found for code=$classCode — aborting');
      throw Exception(
          'Class code "$classCode" not found. Ask your teacher for the correct code.');
    }

    _log('  [_registerStudent] inserting user_profiles row...');
    await _client.from('user_profiles').insert({
      'id': userId,
      'username': username.toLowerCase(),
      'role': 'student',
      'class_id': classRow['class_id'],
      'school_id': classRow['school_id'],
      'onboarding_complete': false,
      'climate_level': 'New Warrior',
    });
    _log('  [_registerStudent] ✓ profile inserted — class_id=${classRow['class_id']} school_id=${classRow['school_id']}');
  }

  Future<Map<String, dynamic>?> _fetchAndCacheProfile() async {
    final userId = _client.auth.currentUser?.id;
    _log('[_fetchAndCacheProfile] userId: $userId');
    if (userId == null) {
      _log('[_fetchAndCacheProfile] ✗ no current user — returning null');
      return null;
    }

    try {
      _log('[_fetchAndCacheProfile] fetching user_profiles from Supabase...');
      final profile = await _client
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .single();
      _log('[_fetchAndCacheProfile] ✓ profile fetched: role=${profile['role']}, username=${profile['username']}, onboarding_complete=${profile['onboarding_complete']}');
      await _profileLocal.upsertFromRemote(profile);
      return Map<String, dynamic>.from(profile);
    } catch (e) {
      _log('[_fetchAndCacheProfile] ✗ Supabase fetch failed: $e');
      _log('[_fetchAndCacheProfile] → falling back to Isar cache...');
      final cached = await _profileLocal.getProfile(userId);
      if (cached != null) {
        _log('[_fetchAndCacheProfile] ✓ found cached profile');
        return _profileLocal.toMap(cached);
      }
      _log('[_fetchAndCacheProfile] ✗ no cached profile either — returning null');
      return null;
    }
  }

  Future<void> signOut() async {
    _log('SIGN OUT called');
    await _client.auth.signOut();
    _log('SIGN OUT ✓');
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

    final cached = await _profileLocal.getProfile(userId);
    if (cached != null) {
      cached.climateIdentity = 'New Warrior';
      cached.onboardingComplete = true;
      await _profileLocal.saveProfile(cached);
    }
  }
}
