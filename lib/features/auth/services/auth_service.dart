import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';

class AppUser {
  final String name;
  final String email;
  final Uint8List? photoBytes;

  const AppUser({
    required this.name,
    required this.email,
    this.photoBytes,
  });
}

abstract class AppAuthService {
  AppUser? get currentUser;

  bool get supportsGoogleSignIn;

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    Uint8List? photoBytes,
  });

  Future<String?> login({
    required String email,
    required String password,
  });

  Future<String?> signInWithGoogle();

  Future<void> updateProfile({
    required String name,
    Uint8List? photoBytes,
    bool removePhoto = false,
  });

  Future<void> logout();
}

class AuthService implements AppAuthService {
  static const boxName = 'auth';
  static const _accountsKey = 'accounts';
  static const _sessionKey = 'session_email';

  final Box box;

  AuthService(this.box);

  @override
  bool get supportsGoogleSignIn => false;

  @override
  AppUser? get currentUser {
    final email = box.get(_sessionKey)?.toString();
    if (email == null || email.isEmpty) return null;
    return _userFromRecord(email, _account(email));
  }

  @override
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    Uint8List? photoBytes,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final trimmedName = name.trim();

    if (trimmedName.length < 2) return 'Informe seu nome.';
    if (!_looksLikeEmail(normalizedEmail)) return 'Informe um e-mail válido.';
    if (password.length < 6) {
      return 'Use uma senha com pelo menos 6 caracteres.';
    }

    final accounts = _accounts;
    if (accounts.containsKey(normalizedEmail)) {
      return 'Já existe uma conta com este e-mail.';
    }

    final salt = _createSalt();
    accounts[normalizedEmail] = <String, dynamic>{
      'name': trimmedName,
      'email': normalizedEmail,
      'passwordHash': _hashPassword(password, salt),
      'salt': salt,
      if (photoBytes != null) 'photo': photoBytes,
    };

    await box.put(_accountsKey, accounts);
    await box.put(_sessionKey, normalizedEmail);
    return null;
  }

  @override
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final account = _account(normalizedEmail);
    if (account == null) return 'E-mail ou senha incorretos.';

    final salt = account['salt']?.toString() ?? '';
    final savedHash = account['passwordHash']?.toString() ?? '';
    if (_hashPassword(password, salt) != savedHash) {
      return 'E-mail ou senha incorretos.';
    }

    await box.put(_sessionKey, normalizedEmail);
    return null;
  }

  @override
  Future<String?> signInWithGoogle() async {
    return 'O Login Google está disponível apenas na conta on-line.';
  }

  @override
  Future<void> updateProfile({
    required String name,
    Uint8List? photoBytes,
    bool removePhoto = false,
  }) async {
    final user = currentUser;
    if (user == null) return;

    final accounts = _accounts;
    final account = Map<String, dynamic>.from(accounts[user.email] as Map);
    account['name'] = name.trim();
    if (removePhoto) {
      account.remove('photo');
    } else if (photoBytes != null) {
      account['photo'] = photoBytes;
    }
    accounts[user.email] = account;
    await box.put(_accountsKey, accounts);
  }

  @override
  Future<void> logout() => box.delete(_sessionKey);

  Map<String, dynamic> get _accounts {
    final value = box.get(_accountsKey);
    if (value is! Map) return <String, dynamic>{};
    return Map<String, dynamic>.from(value);
  }

  Map<String, dynamic>? _account(String email) {
    final value = _accounts[email];
    if (value is! Map) return null;
    return Map<String, dynamic>.from(value);
  }

  AppUser? _userFromRecord(String email, Map<String, dynamic>? account) {
    if (account == null) return null;
    final photo = account['photo'];
    return AppUser(
      name: account['name']?.toString() ?? 'Leitor',
      email: email,
      photoBytes: photo is Uint8List
          ? photo
          : photo is List
              ? Uint8List.fromList(photo.cast<int>())
              : null,
    );
  }

  String _createSalt() {
    final random = Random.secure();
    return base64UrlEncode(List<int>.generate(24, (_) => random.nextInt(256)));
  }

  String _hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  bool _looksLikeEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }
}
