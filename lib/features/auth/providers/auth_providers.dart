import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/preferences_repository.dart';
import '../data/auth_service.dart';

part 'auth_providers.g.dart';

// ── Auth servis singleton ──────────────────────────────────────────────────

@riverpod
AuthService authService(Ref ref) => AuthService();

// ── Mevcut kullanıcı stream'i ──────────────────────────────────────────────

@riverpod
Stream<User?> authState(Ref ref) async* {
  try {
    yield* ref.watch(authServiceProvider).authStateChanges;
  } catch (_) {
    // Firebase başlatılmamışsa misafir olarak devam et
    yield null;
  }
}

// ── Onboarding tamamlandı mı? ──────────────────────────────────────────────

@riverpod
Future<bool> onboardingCompleted(Ref ref) async {
  final prefs = await PreferencesRepository().get();
  return prefs.onboardingCompleted;
}

// ── Auth işlemleri notifier'ı ──────────────────────────────────────────────

sealed class AuthActionState {}

class AuthActionIdle extends AuthActionState {}

class AuthActionLoading extends AuthActionState {}

class AuthActionSuccess extends AuthActionState {}

/// Hata türü; metin arayüzde seçili dile göre seçilir.
enum AuthErrorKind {
  notConfigured,
  googleAborted,
  googleFailed,
  userNotFound,
  wrongPassword,
  emailInUse,
  invalidEmail,
  weakPassword,
  network,
  generic,
}

class AuthActionError extends AuthActionState {
  AuthActionError(this.kind);
  final AuthErrorKind kind;
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  AuthActionState build() => AuthActionIdle();

  Future<void> signInWithGoogle() =>
      _run(() => ref.read(authServiceProvider).signInWithGoogle());

  Future<void> signInWithEmail(String email, String password) => _run(
    () =>
        ref.read(authServiceProvider).signInWithEmailPassword(email, password),
  );

  Future<void> createAccount(String email, String password) => _run(
    () => ref
        .read(authServiceProvider)
        .createAccountWithEmailPassword(email, password),
  );

  Future<void> signOut() => _run(() => ref.read(authServiceProvider).signOut());

  Future<void> _run(Future<dynamic> Function() action) async {
    state = AuthActionLoading();
    try {
      await action();
      state = AuthActionSuccess();
    } on AuthException catch (e) {
      state = AuthActionError(_mapCode(e.code));
    } catch (e) {
      state = AuthActionError(_mapFirebaseError(e));
    }
  }

  AuthErrorKind _mapCode(String code) => switch (code) {
    'not-configured' => AuthErrorKind.notConfigured,
    'google-sign-in-aborted' => AuthErrorKind.googleAborted,
    'google-failed' || 'google-no-id-token' => AuthErrorKind.googleFailed,
    _ => AuthErrorKind.generic,
  };

  AuthErrorKind _mapFirebaseError(Object e) {
    if (e is! FirebaseAuthException) return AuthErrorKind.generic;
    return switch (e.code) {
      'user-not-found' => AuthErrorKind.userNotFound,
      'wrong-password' || 'invalid-credential' => AuthErrorKind.wrongPassword,
      'email-already-in-use' => AuthErrorKind.emailInUse,
      'invalid-email' => AuthErrorKind.invalidEmail,
      'weak-password' => AuthErrorKind.weakPassword,
      'network-request-failed' => AuthErrorKind.network,
      _ => AuthErrorKind.generic,
    };
  }
}
