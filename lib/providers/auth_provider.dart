import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  late final StreamSubscription<fb.User?> _sub;
  fb.User? user;
  bool isInitializing = true;
  bool isLoading = false;
  String? error;

  AuthProvider() {
    _sub = _service.authStateChanges().listen(
      (value) {
        user = value;
        isInitializing = false;
        notifyListeners();
      },
      onError: (Object e) {
        error = '$e';
        isInitializing = false;
        notifyListeners();
      },
    );
  }

  bool get isLoggedIn => user != null;

  Future<bool> signIn(String email, String password) async {
    return _run(() => _service.signIn(email, password));
  }

  Future<bool> signInWithGoogle() async {
    return _run(() => _service.signInWithGoogle());
  }

  Future<bool> signUp(String email, String password, String nickname) async {
    return _run(
      () =>
          _service.signUp(email: email, password: password, nickname: nickname),
    );
  }

  Future<void> signOut() => _service.signOut();

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      error = _friendlyError(e);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _friendlyError(Object error) {
    debugPrint('[AuthProvider] error=$error');

    if (error is fb.FirebaseAuthException) {
      debugPrint(
        '[FirebaseAuthException] code=${error.code}, message=${error.message}',
      );
      switch (error.code) {
        case 'email-already-in-use':
          return '이미 가입된 이메일입니다.';
        case 'invalid-email':
          return '이메일 형식이 올바르지 않습니다.';
        case 'weak-password':
          return '비밀번호는 6자리 이상이어야 합니다.';
        case 'operation-not-allowed':
          return 'Firebase Console에서 이메일/비밀번호 로그인을 활성화해주세요.';
        case 'network-request-failed':
          return '네트워크 연결을 확인해주세요.';
        case 'popup-closed-by-user':
        case 'popup_closed_by_user':
        case 'cancelled-popup-request':
        case 'cancelled_popup_request':
          return 'Google 로그인이 취소되었습니다.';
        case 'account-exists-with-different-credential':
          return '이미 다른 로그인 방식으로 가입된 이메일입니다.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return '이메일 또는 비밀번호가 올바르지 않습니다.';
        default:
          return error.message ?? '인증 요청을 처리하지 못했습니다. (${error.code})';
      }
    }

    if (error is UserDocumentCreateException) {
      return '회원가입은 완료되었지만 사용자 정보 저장에 실패했습니다. 관리자에게 문의해주세요. (${error.code})';
    }

    if (error is NicknamePolicyException) {
      return error.message;
    }

    if (error is NicknameAlreadyInUseException) {
      return '이미 사용 중인 닉네임입니다.';
    }

    if (error is GoogleLoginException) {
      debugPrint(
        '[GoogleLoginException] code=${error.code}, message=${error.message}',
      );
      switch (error.code) {
        case 'canceled':
        case 'interrupted':
        case 'popup_closed':
        case 'popup_closed_by_user':
        case 'popup-closed-by-user':
        case 'cancelled_popup_request':
        case 'cancelled-popup-request':
          return 'Google 로그인이 취소되었습니다.';
        case 'network_error':
        case 'network-request-failed':
          return '네트워크 연결을 확인해주세요.';
        default:
          return 'Google 로그인을 완료하지 못했습니다. (${error.code})';
      }
    }

    if (error is PlatformException) {
      debugPrint(
        '[PlatformException] code=${error.code}, message=${error.message}',
      );
      if (error.code == 'popup_closed' ||
          error.code == 'sign_in_canceled' ||
          error.code == 'canceled') {
        return 'Google 로그인이 취소되었습니다.';
      }
      if (error.code == 'network_error') return '네트워크 연결을 확인해주세요.';
      return error.message ?? 'Google 로그인 중 오류가 발생했습니다.';
    }

    return '요청을 처리하지 못했습니다. 잠시 후 다시 시도해주세요.';
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
