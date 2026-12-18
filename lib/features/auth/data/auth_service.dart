import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  // Firebase yapılandırılmamışsa (google-services.json yok) FirebaseAuth.instance
  // hata fırlatır; bu yüzden örneğe yalnızca gerektiğinde erişilir.
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Firebase başlatıldı mı? google-services.json eklenmeden false döner.
  bool get isConfigured => Firebase.apps.isNotEmpty;

  User? get currentUser => isConfigured ? _auth.currentUser : null;

  Stream<User?> get authStateChanges =>
      isConfigured ? _auth.authStateChanges() : Stream.value(null);

  // google_sign_in v7: authenticate() öncesinde bir kez initialize() gerekir.
  // Android'de sunucu istemci kimliği google-services.json'dan üretilen
  // default_web_client_id kaynağından okunur.
  static Future<void>? _googleInit;

  Future<void> _ensureGoogleInitialized() {
    return _googleInit ??= GoogleSignIn.instance.initialize().catchError((
      Object e,
    ) {
      _googleInit = null;
      throw e;
    });
  }

  Future<UserCredential> signInWithGoogle() async {
    if (!isConfigured) throw const AuthException('not-configured');

    final GoogleSignInAccount googleUser;
    try {
      await _ensureGoogleInitialized();
      googleUser = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthException('google-sign-in-aborted');
      }
      throw const AuthException('google-failed');
    }

    final idToken = googleUser.authentication.idToken;
    if (idToken == null) throw const AuthException('google-no-id-token');

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return _auth.signInWithCredential(credential);
  }

  Future<UserCredential> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    if (!isConfigured) throw const AuthException('not-configured');
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> createAccountWithEmailPassword(
    String email,
    String password,
  ) async {
    if (!isConfigured) throw const AuthException('not-configured');
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    if (!isConfigured) throw const AuthException('not-configured');
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    if (!isConfigured) return;
    try {
      await _ensureGoogleInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Google oturumu yoksa ya da kapatılamazsa Firebase çıkışı yine yapılır.
    }
    await _auth.signOut();
  }
}

class AuthException implements Exception {
  const AuthException(this.code);
  final String code;

  @override
  String toString() => 'AuthException($code)';
}
