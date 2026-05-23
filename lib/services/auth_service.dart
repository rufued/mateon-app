import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/constants/firestore_collections.dart';
import '../core/utils/nickname_validator.dart';
import '../models/app_user.dart';

class AuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _googleInitialized = false;

  Stream<fb.User?> authStateChanges() => _auth.authStateChanges();

  fb.User? get currentUser => _auth.currentUser;

  Future<fb.UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<fb.UserCredential> signInWithGoogle() async {
    try {
      final fb.UserCredential credential;
      if (kIsWeb) {
        final provider = fb.GoogleAuthProvider()
          ..addScope('email')
          ..addScope('profile');
        credential = await _auth.signInWithPopup(provider);
      } else {
        await _ensureGoogleSignInInitialized();
        final account = await GoogleSignIn.instance.authenticate(
          scopeHint: const ['email', 'profile'],
        );
        final googleAuth = account.authentication;
        final idToken = googleAuth.idToken;
        if (idToken == null) {
          throw fb.FirebaseAuthException(
            code: 'google-id-token-missing',
            message: 'Google ID token was not returned.',
          );
        }
        final authCredential = fb.GoogleAuthProvider.credential(
          idToken: idToken,
        );
        credential = await _auth.signInWithCredential(authCredential);
      }

      final user = credential.user;
      if (user != null) {
        await _ensureGoogleUserDocument(user);
      }
      return credential;
    } on fb.FirebaseAuthException catch (e) {
      debugPrint(
        '[FirebaseAuth googleSignIn] code=${e.code}, message=${e.message}',
      );
      rethrow;
    } on GoogleSignInException catch (e) {
      debugPrint('[GoogleSignIn] code=${e.code}, description=${e.description}');
      throw GoogleLoginException(
        code: e.code.name,
        message: e.description ?? 'Google sign-in failed.',
      );
    } on PlatformException catch (e) {
      debugPrint(
        '[GoogleSignIn Platform] code=${e.code}, message=${e.message}',
      );
      throw GoogleLoginException(
        code: e.code,
        message: e.message ?? 'Google sign-in platform error.',
      );
    }
  }

  Future<fb.UserCredential> signUp({
    required String email,
    required String password,
    required String nickname,
  }) async {
    final nicknameError = NicknameValidator.validate(nickname);
    if (nicknameError != null) {
      throw NicknamePolicyException(nicknameError);
    }
    if (await _isNicknameTaken(nickname)) {
      throw const NicknameAlreadyInUseException();
    }

    late final fb.UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on fb.FirebaseAuthException catch (e) {
      debugPrint('[FirebaseAuth signUp] code=${e.code}, message=${e.message}');
      rethrow;
    }

    final user = credential.user;
    if (user != null) {
      await user.updateDisplayName(nickname.trim());
      try {
        await _db
            .collection(FirestoreCollections.users)
            .doc(user.uid)
            .set(
              AppUser(
                  uid: user.uid,
                  email: email,
                  nickname: nickname.trim(),
                ).toMap()
                ..addAll({'loginProvider': 'email', 'nicknameCompleted': true}),
            );
      } on FirebaseException catch (e) {
        debugPrint(
          '[Firestore create user] code=${e.code}, message=${e.message}',
        );
        throw UserDocumentCreateException(
          code: e.code,
          message: e.message ?? 'Firestore user document create failed.',
        );
      } catch (e) {
        debugPrint('[Firestore create user] error=$e');
        throw UserDocumentCreateException(code: 'unknown', message: '$e');
      }
    }
    return credential;
  }

  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _signOutGoogleSilently()]);
  }

  Future<void> _signOutGoogleSilently() async {
    try {
      await _ensureGoogleSignInInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      debugPrint('[GoogleSignIn signOut] error=$e');
    }
  }

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize();
    _googleInitialized = true;
  }

  Future<void> _ensureGoogleUserDocument(fb.User user) async {
    final ref = _db.collection(FirestoreCollections.users).doc(user.uid);
    try {
      final snapshot = await ref.get();
      if (snapshot.exists) {
        await ref.set({
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        return;
      }

      final nickname = await _uniqueGoogleNickname(
        NicknameValidator.sanitize(user.displayName ?? user.email ?? 'MateOn'),
      );

      await ref.set({
        'uid': user.uid,
        'email': user.email ?? '',
        'nickname': nickname,
        'profileImageUrl': user.photoURL ?? '',
        'loginProvider': 'google',
        'nicknameCompleted': false,
        'phoneNumber': '',
        'realName': '',
        'birthDate': '',
        'gender': '',
        'location': '',
        'intro': '',
        'isPhoneVerified': false,
        'isIdentityVerified': false,
        'isMateProfileCompleted': false,
        'isPayoutAccountRegistered': false,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      debugPrint(
        '[Firestore create google user] code=${e.code}, message=${e.message}',
      );
      throw UserDocumentCreateException(
        code: e.code,
        message: e.message ?? 'Firestore google user document create failed.',
      );
    } catch (e) {
      debugPrint('[Firestore create google user] error=$e');
      throw UserDocumentCreateException(code: 'unknown', message: '$e');
    }
  }

  Future<bool> _isNicknameTaken(String nickname, {String? exceptUid}) async {
    final result = await _db
        .collection(FirestoreCollections.users)
        .where('nickname', isEqualTo: nickname.trim())
        .limit(1)
        .get();
    if (result.docs.isEmpty) return false;
    if (exceptUid != null && result.docs.first.id == exceptUid) return false;
    return true;
  }

  Future<String> _uniqueGoogleNickname(String preferred) async {
    var base = NicknameValidator.sanitize(preferred);
    if (base.length > 12) base = base.substring(0, 12);
    if (!await _isNicknameTaken(base)) return base;

    for (var i = 0; i < 10; i++) {
      final suffix = ((DateTime.now().microsecondsSinceEpoch + i) % 10000)
          .toString()
          .padLeft(4, '0');
      final maxBaseLength = 16 - suffix.length;
      final prefix = base.length > maxBaseLength
          ? base.substring(0, maxBaseLength)
          : base;
      final candidate = '$prefix$suffix';
      if (!await _isNicknameTaken(candidate)) return candidate;
    }
    return 'MateOn${DateTime.now().millisecondsSinceEpoch % 100000}';
  }
}

class GoogleLoginException implements Exception {
  final String code;
  final String message;

  const GoogleLoginException({required this.code, required this.message});

  @override
  String toString() => 'GoogleLoginException($code): $message';
}

class UserDocumentCreateException implements Exception {
  final String code;
  final String message;

  const UserDocumentCreateException({
    required this.code,
    required this.message,
  });

  @override
  String toString() => 'UserDocumentCreateException($code): $message';
}

class NicknamePolicyException implements Exception {
  final String message;

  const NicknamePolicyException(this.message);

  @override
  String toString() => message;
}

class NicknameAlreadyInUseException implements Exception {
  const NicknameAlreadyInUseException();

  @override
  String toString() => '이미 사용 중인 닉네임입니다.';
}
