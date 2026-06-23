abstract interface class AuthRepository {
  /// Returns the Supabase user_profiles row on success, or null if profile not yet created.
  Future<Map<String, dynamic>?> login({
    required String classCode,
    required String username,
    required String pin,
    required String role, // 'student', 'teacher', or 'principal'
  });

  Future<void> logout();

  Future<String?> fetchCurrentUserRole();
}
