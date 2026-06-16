import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/local/local_datasource.dart';
import '../datasources/remote/firebase_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._local);

  final FirebaseAuthDataSource _remote;
  final LocalDataSource _local;

  @override
  Future<Result<UserEntity>> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      final user = await _remote.signInWithEmail(email, password);
      await _local.cacheUser(user);
      return Success(user.toEntity());
    } on AuthException catch (e) {
      return Error(AuthFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> signUpWithEmail(
    String email,
    String password,
    String name,
    UserRole role,
  ) async {
    try {
      final user = await _remote.signUpWithEmail(
        email,
        password,
        name,
        role.name,
      );
      await _local.cacheUser(user);
      return Success(user.toEntity());
    } on AuthException catch (e) {
      return Error(AuthFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> updateUserRole(UserRole role) async {
    try {
      final user = await _remote.updateCurrentUserRole(role.name);
      await _local.cacheUser(user);
      return Success(user.toEntity());
    } on AuthException catch (e) {
      return Error(AuthFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _remote.signOut();
      await _local.clearUser();
      return const Success(null);
    } catch (e) {
      return Error(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity?>> getCurrentUser() async {
    try {
      final remote = await _remote.getCurrentUser();
      if (remote != null) {
        await _local.cacheUser(remote);
        return Success(remote.toEntity());
      }
      final cached = _local.getCachedUser();
      return Success(cached?.toEntity());
    } catch (e) {
      final cached = _local.getCachedUser();
      if (cached != null) return Success(cached.toEntity());
      return Error(AuthFailure(e.toString()));
    }
  }

  @override
  Stream<UserEntity?> authStateChanges() {
    return _remote.authStateChanges.asyncMap((user) async {
      if (user == null) return null;
      try {
        final model = await _remote.getCurrentUser();
        return model?.toEntity();
      } catch (_) {
        return _local.getCachedUser()?.toEntity();
      }
    });
  }
}
