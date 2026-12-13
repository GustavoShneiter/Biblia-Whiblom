import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive/hive.dart';

import 'auth_service.dart';

class FirebaseAuthService implements AppAuthService {
  static const _webClientId =
      '877658150237-k76cp7fe3f0uh1dq8t1bp7lnj95elqsc.apps.googleusercontent.com';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;
  final Box _cache;
  Future<void>? _googleInitialization;

  FirebaseAuthService(
    this._cache, {
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  Stream<AppUser?> get userChanges => _auth.userChanges().map(_toAppUser);

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  @override
  bool get supportsGoogleSignIn => _googleSignIn.supportsAuthenticate();

  @override
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    Uint8List? photoBytes,
  }) async {
    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();

    if (trimmedName.length < 2) return 'Informe seu nome.';
    if (!_looksLikeEmail(normalizedEmail)) return 'Informe um e-mail válido.';
    if (password.length < 6) {
      return 'Use uma senha com pelo menos 6 caracteres.';
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) return 'Não foi possível criar sua conta.';

      await user.updateDisplayName(trimmedName);
      if (photoBytes != null) await _saveLocalPhoto(user.uid, photoBytes);
      await _saveCloudProfile(user, trimmedName, isNew: true);
      await user.reload();
      return null;
    } on FirebaseAuthException catch (error) {
      return _messageFor(error);
    } catch (_) {
      return 'Não foi possível criar sua conta. Tente novamente.';
    }
  }

  @override
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (error) {
      return _messageFor(error);
    } catch (_) {
      return 'Não foi possível entrar. Verifique sua conexão.';
    }
  }

  @override
  Future<String?> signInWithGoogle() async {
    try {
      _googleInitialization ??=
          _googleSignIn.initialize(serverClientId: _webClientId);
      await _googleInitialization;

      final googleUser = await _googleSignIn.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null) {
        return 'Não foi possível validar sua conta Google.';
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _auth.signInWithCredential(credential);
      final user = result.user;
      if (user != null) {
        final name = user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : googleUser.displayName ?? 'Leitor';
        await _saveCloudProfile(user, name,
            isNew: result.additionalUserInfo?.isNewUser == true);
      }
      return null;
    } on FirebaseAuthException catch (error) {
      return _messageFor(error);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      return 'Não foi possível entrar com o Google. Tente novamente.';
    } catch (_) {
      return 'Não foi possível entrar com o Google. Tente novamente.';
    }
  }

  @override
  Future<void> updateProfile({
    required String name,
    Uint8List? photoBytes,
    bool removePhoto = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final trimmedName = name.trim();
    await user.updateDisplayName(trimmedName);
    if (removePhoto) {
      await _cache.delete(_photoKey(user.uid));
    } else if (photoBytes != null) {
      await _saveLocalPhoto(user.uid, photoBytes);
    }
    await _saveCloudProfile(user, trimmedName);
    await user.reload();
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
    if (supportsGoogleSignIn) await _googleSignIn.signOut();
  }

  AppUser? _toAppUser(User? user) {
    if (user == null) return null;
    final cachedPhoto = _cache.get(_photoKey(user.uid));
    final fallbackName = (user.email ?? 'Leitor').split('@').first;
    return AppUser(
      name: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : fallbackName,
      email: user.email ?? '',
      photoBytes: cachedPhoto is Uint8List
          ? cachedPhoto
          : cachedPhoto is List
              ? Uint8List.fromList(cachedPhoto.cast<int>())
              : null,
    );
  }

  Future<void> _saveLocalPhoto(String uid, Uint8List bytes) {
    return _cache.put(_photoKey(uid), bytes);
  }

  Future<void> _saveCloudProfile(
    User user,
    String displayName, {
    bool isNew = false,
  }) async {
    try {
      await _firestore.collection('users').doc(user.uid).set(
        {
          'displayName': displayName,
          'email': user.email,
          'photoUrl': user.photoURL,
          if (isNew) 'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {
      // Authentication remains usable if profile sync is temporarily offline.
    }
  }

  String _photoKey(String uid) => 'firebase_photo_$uid';

  bool _looksLikeEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  String _messageFor(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Já existe uma conta com este e-mail.';
      case 'invalid-email':
        return 'Informe um e-mail válido.';
      case 'weak-password':
        return 'Use uma senha com pelo menos 6 caracteres.';
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'E-mail ou senha incorretos.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde um pouco e tente novamente.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      default:
        return 'Não foi possível continuar. Tente novamente.';
    }
  }
}
