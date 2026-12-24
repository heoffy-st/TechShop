import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/firebase_service.dart';

enum AuthStatus { signedOut, loading, signedIn, failure }
class AuthState { final AuthStatus status; final User? user; final String? error; const AuthState(this.status, {this.user, this.error}); }
class AuthCubit extends Cubit<AuthState> {
  final FirebaseService service;
  AuthCubit(this.service) : super(const AuthState(AuthStatus.signedOut)) { service.userChanges.listen(_onUser); }
  Future<void> _onUser(User? user) async { if (user == null) { if (!isClosed) emit(const AuthState(AuthStatus.signedOut)); return; } await user.reload(); final current = service.auth.currentUser; if (!isClosed) emit(AuthState(current?.emailVerified == true ? AuthStatus.signedIn : AuthStatus.signedOut, user: current)); }
  Future<void> signIn(String email, String password) => _run(() => service.signIn(email, password));
  Future<void> register(String email, String password) async { emit(AuthState(AuthStatus.loading, user: state.user)); try { final result = await service.register(email, password); await result.user?.sendEmailVerification(); await service.signOut(); emit(const AuthState(AuthStatus.failure, error: 'Аккаунт создан. Подтвердите email по ссылке в письме, затем войдите.')); } catch (e) { _failure(e); } }
  Future<void> resendVerification() async { try { await service.resendVerificationEmail(); } catch (e) { _failure(e); } }
  Future<void> resetPassword(String email) async { emit(AuthState(AuthStatus.loading, user: state.user)); try { await service.sendPasswordReset(email); emit(const AuthState(AuthStatus.signedOut)); } catch (e) { _failure(e); } }
  Future<void> signOut() async { await service.signOut(); if (!isClosed) emit(const AuthState(AuthStatus.signedOut)); }
  Future<void> _run(Future<UserCredential> Function() action) async { emit(AuthState(AuthStatus.loading, user: state.user)); try { final result = await action(); await result.user?.reload(); final user = service.auth.currentUser; if (user?.emailVerified != true) { await service.signOut(); throw FirebaseAuthException(code: 'email-not-verified', message: 'Подтвердите email по ссылке в письме.'); } if (!isClosed) emit(AuthState(AuthStatus.signedIn, user: user)); } catch (e) { _failure(e); } }
  void _failure(Object error) { final message = error is FirebaseAuthException ? (error.message ?? error.code) : error.toString(); debugPrint('TechShop auth error: $message'); if (!isClosed) emit(AuthState(AuthStatus.failure, error: message)); }
}
