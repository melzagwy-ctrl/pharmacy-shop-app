import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial());

  final AuthRepository _repository;

  StreamSubscription<AppUser?>? _subscription;

  void watchAuthState() {
    emit(const AuthLoading());
    _subscription?.cancel();
    _subscription = _repository.watchAuthState().listen(
      (AppUser? user) {
        if (user == null) {
          emit(const AuthSignedOut());
        } else {
          emit(AuthSignedIn(user));
        }
      },
      onError: (Object error) {
        emit(
          AuthError(
            error is AppException
                ? error.message
                : 'حصل خطأ غير متوقع، جرب تاني.',
          ),
        );
      },
    );
  }

  Future<void> signIn({required String email, required String password}) async {
    emit(const AuthLoading());
    try {
      final AppUser user = await _repository.signIn(
        email: email,
        password: password,
      );
      emit(AuthSignedIn(user));
    } on AppException catch (error) {
      emit(AuthError(error.message));
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final AppUser user = await _repository.signUp(
        name: name,
        email: email,
        password: password,
      );
      emit(AuthSignedIn(user));
    } on AppException catch (error) {
      emit(AuthError(error.message));
    }
  }

  Future<void> reloadProfile() async {
    try {
      final AppUser user = await _repository.loadProfile();
      emit(AuthSignedIn(user));
    } on AppException catch (error) {
      emit(AuthError(error.message));
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
      emit(const AuthSignedOut());
    } on AppException catch (error) {
      emit(AuthError(error.message));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
