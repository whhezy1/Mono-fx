import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/auth_user.dart';

const demoEmail = 'demo@monofx.app';
const demoPass = 'demo1234';
const guestId = 'guest';

String hashPassword(String text) {
  return sha256.convert(utf8.encode(text)).toString();
}

String legacyDjb2(String text) {
  var h = 5381;
  for (final code in text.codeUnits) {
    h = ((h << 5) + h + code) & 0xffffffff;
    // Convert to signed 32-bit for JS parity where needed; but final mask handles it.
    if (h & 0x80000000 != 0) h = h - 0x100000000;
  }
  final unsigned = h & 0xffffffff;
  return 'djb2:${unsigned.toRadixString(16)}';
}

bool validEmail(String email) {
  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(email);
}

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '◐';
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}

AuthUser guestUser() => AuthUser(
      id: guestId,
      name: 'Guest',
      email: 'guest@this-device',
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

class AuthResult {
  const AuthResult({this.user, this.error});
  final AuthUser? user;
  final String? error;
}

class AuthStore {
  AuthStore({List<StoredUser>? users, this.sessionId})
      : users = List<StoredUser>.from(users ?? const []);

  final List<StoredUser> users;
  String? sessionId;

  AuthResult signUp(String name, String email, String pass) {
    final cleanEmail = email.trim().toLowerCase();
    if (name.trim().length < 2) return const AuthResult(error: 'NAME MUST BE AT LEAST 2 CHARACTERS');
    if (!validEmail(cleanEmail)) return const AuthResult(error: 'ENTER A VALID EMAIL ADDRESS');
    if (pass.length < 6) return const AuthResult(error: 'PASSWORD MUST BE AT LEAST 6 CHARACTERS');
    if (users.any((u) => u.email == cleanEmail)) {
      return const AuthResult(error: 'ACCOUNT ALREADY EXISTS — SIGN IN INSTEAD');
    }
    final stored = StoredUser(
      id: 'u_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}',
      name: name.trim(),
      email: cleanEmail,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      passHash: hashPassword(pass),
    );
    users.add(stored);
    sessionId = stored.id;
    return AuthResult(user: stored.toAuthUser());
  }

  AuthResult signIn(String email, String pass) {
    final cleanEmail = email.trim().toLowerCase();
    final idx = users.indexWhere((u) => u.email == cleanEmail);
    if (idx < 0) {
      return const AuthResult(
        error: 'NO ACCOUNT FOUND · ACCOUNTS LIVE IN THIS BROWSER ONLY — TRY DEMO',
      );
    }
    final found = users[idx];
    final hash = hashPassword(pass);
    if (hash != found.passHash) {
      if (found.passHash == legacyDjb2(pass)) {
        users[idx] = StoredUser(
          id: found.id,
          name: found.name,
          email: found.email,
          createdAt: found.createdAt,
          passHash: hash,
        );
      } else {
        return const AuthResult(
          error: 'INCORRECT PASSWORD · CHECK CAPS LOCK / AUTOFILL — USE THE 👁 BUTTON',
        );
      }
    }
    sessionId = users[idx].id;
    return AuthResult(user: users[idx].toAuthUser());
  }

  AuthUser signInDemo() {
    var idx = users.indexWhere((u) => u.email == demoEmail);
    if (idx < 0) {
      users.add(StoredUser(
        id: 'demo',
        name: 'Demo Trader',
        email: demoEmail,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        passHash: hashPassword(demoPass),
      ));
      idx = users.length - 1;
    }
    sessionId = users[idx].id;
    return users[idx].toAuthUser();
  }

  AuthUser? restoreSession() {
    final id = sessionId;
    if (id == null) return null;
    if (id == guestId) return guestUser();
    final idx = users.indexWhere((u) => u.id == id);
    if (idx < 0) return null;
    return users[idx].toAuthUser();
  }

  String? updateAccount(String userId, {String? name, String? email}) {
    if (userId == guestId) return null;
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx < 0) return 'ACCOUNT NOT FOUND';
    final me = users[idx];
    final nextName = (name ?? me.name).trim();
    final nextEmail = (email ?? me.email).trim().toLowerCase();
    if (nextName.length < 2) return 'NAME MUST BE AT LEAST 2 CHARACTERS';
    if (!validEmail(nextEmail)) return 'ENTER A VALID EMAIL ADDRESS';
    if (users.any((u) => u.email == nextEmail && u.id != userId)) return 'EMAIL ALREADY IN USE';
    users[idx] = StoredUser(
      id: me.id,
      name: nextName,
      email: nextEmail,
      createdAt: me.createdAt,
      passHash: me.passHash,
    );
    return null;
  }

  void removeAccount(String userId) {
    users.removeWhere((u) => u.id == userId);
    if (sessionId == userId) sessionId = null;
  }

  void signOut() {
    sessionId = null;
  }

  void reset() {
    users.clear();
    sessionId = null;
  }
}
