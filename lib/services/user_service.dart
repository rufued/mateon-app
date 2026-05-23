import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../core/utils/nickname_validator.dart';
import '../models/app_user.dart';
import 'auth_service.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) {
    return _db.collection(FirestoreCollections.users).doc(uid);
  }

  Stream<AppUser?> watchUser(String uid) {
    return _userRef(uid).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      return AppUser.fromMap(data);
    });
  }

  Future<AppUser?> getUser(String uid) async {
    final doc = await _userRef(uid).get();
    final data = doc.data();
    if (data == null) return null;
    return AppUser.fromMap(data);
  }

  Future<void> updateProfile({
    required String uid,
    String? nickname,
    required String phoneNumber,
    required String gender,
    required String birthDate,
    required String location,
    required String intro,
    String profileImageUrl = '',
  }) async {
    final update = <String, dynamic>{
      'phoneNumber': phoneNumber,
      'gender': gender,
      'birthDate': birthDate,
      'location': location,
      'intro': intro,
      'profileImageUrl': profileImageUrl,
      'isMateProfileCompleted':
          phoneNumber.isNotEmpty &&
          gender.isNotEmpty &&
          birthDate.isNotEmpty &&
          location.isNotEmpty &&
          intro.isNotEmpty,
      'isProfileCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final trimmedNickname = nickname?.trim();
    if (trimmedNickname != null && trimmedNickname.isNotEmpty) {
      final nicknameError = NicknameValidator.validate(trimmedNickname);
      if (nicknameError != null) {
        throw NicknamePolicyException(nicknameError);
      }
      if (await isNicknameTaken(trimmedNickname, exceptUid: uid)) {
        throw const NicknameAlreadyInUseException();
      }
      update['nickname'] = trimmedNickname;
    }

    return _userRef(uid).set(update, SetOptions(merge: true));
  }

  Future<void> updateNickname({
    required String uid,
    required String nickname,
  }) async {
    final trimmed = nickname.trim();
    final nicknameError = NicknameValidator.validate(trimmed);
    if (nicknameError != null) {
      throw NicknamePolicyException(nicknameError);
    }
    if (await isNicknameTaken(trimmed, exceptUid: uid)) {
      throw const NicknameAlreadyInUseException();
    }
    await _userRef(uid).set({
      'nickname': trimmed,
      'nicknameCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<bool> isNicknameTaken(String nickname, {String? exceptUid}) async {
    final result = await _db
        .collection(FirestoreCollections.users)
        .where('nickname', isEqualTo: nickname.trim())
        .limit(1)
        .get();
    if (result.docs.isEmpty) return false;
    if (exceptUid != null && result.docs.first.id == exceptUid) return false;
    return true;
  }

  Future<void> savePayoutAccount({
    required String uid,
    required String bankName,
    required String accountHolder,
    required String accountNumber,
  }) async {
    await _userRef(uid).collection('payout_account').doc('info').set({
      'bankName': bankName,
      'accountHolder': accountHolder,
      'accountNumber': accountNumber,
      'isVerified': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _userRef(uid).set({
      'isPayoutAccountRegistered': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
