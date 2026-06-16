import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/repositories.dart';
import 'providers.dart';

final authStateProvider = StreamProvider<UserEntity?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

final currentUserProvider = FutureProvider<UserEntity?>((ref) async {
  final result = await ref.watch(authRepositoryProvider).getCurrentUser();
  return result.when(success: (user) => user, error: (_) => null);
});

class AuthNotifier extends StateNotifier<AsyncValue<UserEntity?>> {
  AuthNotifier(this._repo) : super(const AsyncValue.loading()) {
    _load();
  }

  final AuthRepository _repo;

  Future<void> _load() async {
    final result = await _repo.getCurrentUser();
    state = result.when(
      success: (user) => AsyncValue.data(user),
      error: (f) => AsyncValue.error(f.message, StackTrace.current),
    );
  }

  Future<String?> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    final result = await _repo.signInWithEmail(email, password);
    return result.when(
      success: (user) {
        state = AsyncValue.data(user);
        return null;
      },
      error: (f) {
        state = AsyncValue.error(f.message, StackTrace.current);
        return f.message;
      },
    );
  }

  Future<String?> signUp(
    String email,
    String password,
    String name,
    UserRole role,
  ) async {
    state = const AsyncValue.loading();
    final result = await _repo.signUpWithEmail(email, password, name, role);
    return result.when(
      success: (user) {
        state = AsyncValue.data(user);
        return null;
      },
      error: (f) {
        state = AsyncValue.error(f.message, StackTrace.current);
        return f.message;
      },
    );
  }

  Future<String?> updateRole(UserRole role) async {
    state = const AsyncValue.loading();
    final result = await _repo.updateUserRole(role);
    return result.when(
      success: (user) {
        state = AsyncValue.data(user);
        return null;
      },
      error: (f) {
        state = AsyncValue.error(f.message, StackTrace.current);
        return f.message;
      },
    );
  }

  Future<void> refresh() => _load();

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AsyncValue.data(null);
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserEntity?>>((ref) {
      return AuthNotifier(ref.watch(authRepositoryProvider));
    });
