import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserAccount {
  const UserAccount({
    required this.name,
    required this.email,
    required this.passwordHash,
  });

  final String name;
  final String email;
  final String passwordHash;

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
  };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
    name: json['name'] as String,
    email: json['email'] as String,
    passwordHash: json['passwordHash'] as String,
  );
}

/// Akun disimpan lokal di HP (SharedPreferences). Password hanya disimpan sebagai SHA-256.
class UserStore {
  UserStore._(this._prefs);

  static const adminEmail = 'admin@mail.com';
  static const _adminPassword = 'admin1234';
  static const _usersKey = 'users';
  static const _sessionKey = 'session_email';

  final SharedPreferences _prefs;

  static Future<UserStore> open() async {
    final store = UserStore._(await SharedPreferences.getInstance());
    await store._seedAdmin();
    return store;
  }

  static String hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  List<UserAccount> _readAll() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null) return [];
    return [
      for (final item in jsonDecode(raw) as List<dynamic>)
        UserAccount.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<void> _writeAll(List<UserAccount> users) async {
    await _prefs.setString(
      _usersKey,
      jsonEncode([for (final u in users) u.toJson()]),
    );
  }

  Future<void> _seedAdmin() async {
    final users = _readAll();
    if (users.any((u) => u.email == adminEmail)) return;
    users.add(
      UserAccount(
        name: 'Admin',
        email: adminEmail,
        passwordHash: hashPassword(_adminPassword),
      ),
    );
    await _writeAll(users);
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final mail = email.trim().toLowerCase();
    final users = _readAll();
    if (users.any((u) => u.email == mail)) return 'Email sudah terdaftar';
    users.add(
      UserAccount(
        name: name.trim(),
        email: mail,
        passwordHash: hashPassword(password),
      ),
    );
    await _writeAll(users);
    return null;
  }

  Future<UserAccount?> login(String email, String password) async {
    final mail = email.trim().toLowerCase();
    final hash = hashPassword(password);
    for (final u in _readAll()) {
      if (u.email == mail && u.passwordHash == hash) {
        await _prefs.setString(_sessionKey, u.email);
        return u;
      }
    }
    return null;
  }

  UserAccount? currentUser() {
    final mail = _prefs.getString(_sessionKey);
    if (mail == null) return null;
    for (final u in _readAll()) {
      if (u.email == mail) return u;
    }
    return null;
  }

  Future<void> logout() async {
    await _prefs.remove(_sessionKey);
  }
}
