import 'package:flutter_test/flutter_test.dart';
import 'package:mono_fx/core/auth/auth.dart';
import 'package:mono_fx/core/models/auth_user.dart';

void main() {
  group('auth', () {
    test('sha256 hash is stable', () {
      expect(hashPassword('demo1234'), hashPassword('demo1234'));
      expect(hashPassword('demo1234').length, 64);
      expect(hashPassword('a'), isNot(hashPassword('b')));
    });

    test('sign up, sign in, legacy migration', () {
      final store = AuthStore();
      final up = store.signUp('Kachi', 'kachi@example.com', 'secret1');
      expect(up.error, isNull);
      expect(store.sessionId, isNotNull);

      store.signOut();
      final bad = store.signIn('kachi@example.com', 'wrong');
      expect(bad.error, isNotNull);

      final ok = store.signIn('kachi@example.com', 'secret1');
      expect(ok.user?.email, 'kachi@example.com');

      // legacy djb2 migration
      final old = store.users[0];
      store.users[0] = StoredUser(
        id: old.id,
        name: old.name,
        email: old.email,
        createdAt: old.createdAt,
        passHash: legacyDjb2('secret1'),
      );
      final migrated = store.signIn('kachi@example.com', 'secret1');
      expect(migrated.error, isNull);
      expect(store.users[0].passHash, hashPassword('secret1'));
    });

    test('demo and guest', () {
      final store = AuthStore();
      final demo = store.signInDemo();
      expect(demo.email, demoEmail);
      expect(store.users.any((u) => u.email == demoEmail), isTrue);
    });
  });
}
