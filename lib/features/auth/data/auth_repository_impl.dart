import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase_client.dart';
import '../domain/repositories/auth_repository.dart';
import 'supabase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseAuthDatasource _datasource;

  AuthRepositoryImpl(this._datasource);

  @override
  Future<Map<String, dynamic>?> login({
    required String classCode,
    required String username,
    required String pin,
    required String role,
  }) {
    // classCode is empty for teachers and principals — they use email+password.
    if (classCode.isEmpty) {
      return _datasource.signInStaff(username: username, pin: pin, role: role);
    }
    return _datasource.signInStudent(
      classCode: classCode,
      username: username,
      pin: pin,
    );
  }

  @override
  Future<void> logout() => _datasource.signOut();

  @override
  Future<String?> fetchCurrentUserRole() {
    final userId = SupabaseClientService.instance.currentUserId;
    if (userId == null) return Future.value(null);
    return _datasource.fetchRole(userId);
  }
}

final authDatasourceProvider = Provider<SupabaseAuthDatasource>(
  (ref) => SupabaseAuthDatasource(Supabase.instance.client),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(authDatasourceProvider)),
);
