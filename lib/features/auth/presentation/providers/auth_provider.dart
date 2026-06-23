import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/demo_provider.dart';
import '../../domain/use_cases/login_use_case.dart';
import '../../domain/use_cases/logout_use_case.dart';

class AuthState {
  final bool isLoading;
  final String? error;
  // Set for demo logins — carries 'student' / 'teacher' / 'principal'
  final String? demoRole;
  // Set after a successful real login — the Supabase user_profiles row
  final Map<String, dynamic>? profile;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.demoRole,
    this.profile,
  });

  AuthState copyWith({bool? isLoading, String? error}) => AuthState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
        demoRole: demoRole,
        profile: profile,
      );
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  Future<void> login({
    required String classCode,
    required String username,
    required String pin,
    required String role,
  }) async {
    state = state.copyWith(isLoading: true);

    try {
      final profile = await ref.read(loginUseCaseProvider).call(
            classCode: classCode,
            username: username,
            pin: pin,
            role: role,
          );
      state = AuthState(profile: profile);
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      await ref.read(logoutUseCaseProvider).call();
      ref.read(demoModeProvider.notifier).state = false;
      state = const AuthState();
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
