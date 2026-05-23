import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String nickname;
  final String phoneNumber;
  final String realName;
  final String birthDate;
  final String gender;
  final String location;
  final String profileImageUrl;
  final String intro;
  final bool isPhoneVerified;
  final bool isIdentityVerified;
  final bool isMateProfileCompleted;
  final bool isPayoutAccountRegistered;
  final String role;
  final bool nicknameCompleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AppUser({
    required this.uid,
    required this.email,
    required this.nickname,
    this.phoneNumber = '',
    this.realName = '',
    this.birthDate = '',
    this.gender = '',
    this.location = '',
    this.profileImageUrl = '',
    this.intro = '',
    this.isPhoneVerified = false,
    this.isIdentityVerified = false,
    this.isMateProfileCompleted = false,
    this.isPayoutAccountRegistered = false,
    this.role = 'user',
    this.nicknameCompleted = true,
    this.createdAt,
    this.updatedAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> data) {
    final created = data['createdAt'];
    final updated = data['updatedAt'];
    return AppUser(
      uid: data['uid'] as String? ?? '',
      email: data['email'] as String? ?? '',
      nickname: data['nickname'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String? ?? '',
      realName: data['realName'] as String? ?? '',
      birthDate: data['birthDate'] as String? ?? '',
      gender: data['gender'] as String? ?? '',
      location: data['location'] as String? ?? '',
      profileImageUrl: data['profileImageUrl'] as String? ?? '',
      intro: data['intro'] as String? ?? '',
      isPhoneVerified: data['isPhoneVerified'] as bool? ?? false,
      isIdentityVerified: data['isIdentityVerified'] as bool? ?? false,
      isMateProfileCompleted: data['isMateProfileCompleted'] as bool? ?? false,
      isPayoutAccountRegistered:
          data['isPayoutAccountRegistered'] as bool? ?? false,
      role: data['role'] as String? ?? 'user',
      nicknameCompleted: data['nicknameCompleted'] as bool? ?? true,
      createdAt: created is Timestamp ? created.toDate() : null,
      updatedAt: updated is Timestamp ? updated.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'nickname': nickname,
      'phoneNumber': phoneNumber,
      'realName': realName,
      'birthDate': birthDate,
      'gender': gender,
      'location': location,
      'profileImageUrl': profileImageUrl,
      'intro': intro,
      'isPhoneVerified': isPhoneVerified,
      'isIdentityVerified': isIdentityVerified,
      'isMateProfileCompleted': isMateProfileCompleted,
      'isPayoutAccountRegistered': isPayoutAccountRegistered,
      'role': role,
      'nicknameCompleted': nicknameCompleted,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'updatedAt': updatedAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt!),
    };
  }
}
