import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository_impl.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repo;

  LoginUseCase(this._repo);

  Future<Map<String, dynamic>?> call({
    required String classCode,
    required String username,
    required String pin,
    required String role,
  }) =>
      _repo.login(classCode: classCode, username: username, pin: pin, role: role);
}

final loginUseCaseProvider = Provider<LoginUseCase>(
  (ref) => LoginUseCase(ref.watch(authRepositoryProvider)),
);
