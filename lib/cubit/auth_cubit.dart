import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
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
    service.userChanges.listen(_onUser, onError: _failure);
  }

  Future<void> _onUser(User? user) async {
    if (user == null || isClosed) return;
    try {
      await user.reload();
      final current = service.auth.currentUser;
      if (!isClosed) emit(AuthState(AuthStatus.signedIn, user: current));
    } on FirebaseAuthException catch (error) {
      _failure(error);
    }
  }

  Future<void> signIn(String email, String password) =>
      _run(() => service.signIn(email, password));

  Future<void> register(String email, String password) async {
    emit(AuthState(AuthStatus.loading, user: state.user));
    try {
      final result = await service.register(email, password);
      if (!isClosed) emit(AuthState(AuthStatus.signedIn, user: result.user));
    } catch (error) {
      _failure(error);
    }
  }

  Future<void> resendVerification() async {
    try {
      await service.resendVerificationEmail();
    } catch (error) {
      _failure(error);
    }
  }

  Future<void> resetPassword(String email) async {
    emit(AuthState(AuthStatus.loading, user: state.user));
    try {
      await service.sendPasswordReset(email);
      if (!isClosed) emit(const AuthState(AuthStatus.signedOut));
    } catch (error) {
      _failure(error);
    }
  }

  Future<void> signOut() async {
    try {
      await service.signOut();
    } catch (error) {
      _failure(error);
      return;
    }
    if (!isClosed) emit(const AuthState(AuthStatus.signedOut));
  }

  Future<void> _run(Future<UserCredential> Function() action) async {
    emit(AuthState(AuthStatus.loading, user: state.user));
    try {
      final result = await action();
      if (!isClosed) emit(AuthState(AuthStatus.signedIn, user: result.user));
    } catch (error) {
      _failure(error);
    }
  }

  void _failure(Object error) {
    final message = error is FirebaseAuthException
        ? (error.message ?? error.code)
        : error.toString();
    debugPrint('TechShop auth error: $message');
    if (!isClosed) emit(AuthState(AuthStatus.failure, error: message));
  }
}
