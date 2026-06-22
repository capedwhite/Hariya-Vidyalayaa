import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase_client.dart';

// Raw stream of Supabase auth state changes (login, logout, token refresh).
final authChangeProvider = StreamProvider<AuthState>((ref) {
  return SupabaseClientService.instance.authStateStream;
});

// True when a valid session exists. Falls back to the synchronous singleton
// check on the first frame before the stream has emitted.
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authChangeProvider).when(
    data: (state) => state.session != null,
    loading: () => SupabaseClientService.instance.isAuthenticated,
    error: (_, _) => false,
  );
});

// The role of the signed-in user ('student' | 'teacher' | 'principal').
// Returns null when not authenticated or when the profile hasn't loaded yet.
final userRoleProvider = FutureProvider<String?>((ref) async {
  final isAuth = ref.watch(isAuthenticatedProvider);
  if (!isAuth) return null;

  final userId = SupabaseClientService.instance.currentUserId;
  if (userId == null) return null;

  final data = await SupabaseClientService.instance.client
      .from('user_profiles')
      .select('role')
      .eq('id', userId)
      .single();

  return data['role'] as String?;
});
