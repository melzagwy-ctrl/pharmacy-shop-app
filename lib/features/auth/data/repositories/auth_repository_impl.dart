import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Stream<AppUser?> watchAuthState() {
    return _remoteDataSource.watchAuthState().handleError((
      Object error,
      StackTrace stackTrace,
    ) {
      throw _mapError(error);
    });
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _remoteDataSource.signIn(email: email, password: password);
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      return await _remoteDataSource.signUp(
        name: name,
        email: email,
        password: password,
      );
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<AppUser> loadProfile() async {
    try {
      return await _remoteDataSource.loadProfile();
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _remoteDataSource.signOut();
    } catch (error) {
      throw _mapError(error);
    }
  }

  AppException _mapError(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return const AppException('الإيميل مش صحيح.');
        case 'user-disabled':
          return const AppException('الحساب ده متوقف.');
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return const AppException('الإيميل أو كلمة السر غلط.');
        case 'email-already-in-use':
          return const AppException('الإيميل ده متسجل قبل كده.');
        case 'weak-password':
          return const AppException('كلمة السر ضعيفة، خليها 6 حروف على الأقل.');
        case 'network-request-failed':
          return const NetworkException();
        default:
          return const AppException('مش قادر أكمل العملية، جرب تاني.');
      }
    }
    return const AppException('حصل خطأ غير متوقع، جرب تاني.');
  }
}
