import 'package:flutter_test/flutter_test.dart';
import 'package:mirildan/features/auth/data/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthService (Firebase yapılandırılmamış)', () {
    final service = AuthService();

    test('isConfigured false ve kullanıcı yok', () {
      expect(service.isConfigured, isFalse);
      expect(service.currentUser, isNull);
    });

    test('authStateChanges misafir (null) yayar', () async {
      expect(await service.authStateChanges.first, isNull);
    });

    test('Google girişi not-configured hatası verir', () async {
      await expectLater(
        service.signInWithGoogle(),
        throwsA(
          isA<AuthException>().having((e) => e.code, 'code', 'not-configured'),
        ),
      );
    });

    test('çıkış hata fırlatmaz', () async {
      await service.signOut();
    });
  });
}
