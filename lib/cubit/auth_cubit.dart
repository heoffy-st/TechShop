import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/firebase_service.dart';

enum AuthStatus { signedOut, loading, signedIn, failure }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? error;
  const AuthState(this.status, {this.user, this.error});
}

class AuthCubit extends Cubit<AuthState> {
  final FirebaseService service;
  AuthCubit(this.service) : super(const AuthState(AuthStatus.signedOut)) {
    service.userChanges.listen((user) => emit(AuthState(
        user == null ? AuthStatus.signedOut : AuthStatus.signedIn,
        user: user)));
  }
  Future<void> signIn(String email, String password) =>
      _run(() => service.signIn(email, password));
  Future<void> register(String email, String password) async {
    emit(AuthState(AuthStatus.loading, user: state.user));
    try {
      final result = await service.register(email, password);
      await result.user?.sendEmailVerification();
      await service.signOut();
      emit(const AuthState(AuthStatus.failure,
          error:
              'Аккаунт создан. Подтвердите email по ссылке в письме, затем войдите.'));
    } on FirebaseAuthException catch (e) {
      emit(AuthState(AuthStatus.failure, error: e.message));
    }
  }

  Future<void> resetPassword(String email) async {
    emit(AuthState(AuthStatus.loading, user: state.user));
    try {
      await service.sendPasswordReset(email);
      emit(const AuthState(AuthStatus.signedOut));
    } on FirebaseAuthException catch (e) {
      emit(AuthState(AuthStatus.failure, error: e.message));
    }
  }

  Future<void> signOut() async {
    await service.signOut();
    emit(const AuthState(AuthStatus.signedOut));
  }

  Future<void> _run(Future<UserCredential> Function() action) async {
    emit(AuthState(AuthStatus.loading, user: state.user));
    try {
      final result = await action();
      await result.user?.reload();
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        await service.signOut();
        emit(const AuthState(AuthStatus.failure,
            error: 'Подтвердите email по ссылке в письме.'));
        return;
      }
      emit(AuthState(AuthStatus.signedIn, user: user));
    } on FirebaseAuthException catch (e) {
      emit(AuthState(AuthStatus.failure, error: e.message));
    } catch (e) {
      emit(AuthState(AuthStatus.failure, error: e.toString()));
    }
  }
}
