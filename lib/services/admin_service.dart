import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';

class AdminService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> report({
    required String targetType,
    required String targetId,
    required String reason,
    required String reporterId,
  }) {
    return _db.collection(FirestoreCollections.reports).add({
      'targetType': targetType,
      'targetId': targetId,
      'reason': reason,
      'reporterId': reporterId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteCommunityPost(String postId) {
    return _db
        .collection(FirestoreCollections.communityPosts)
        .doc(postId)
        .delete();
  }

  Future<void> blockUser(String uid) {
    return _db.collection(FirestoreCollections.admin).doc('blocked_users').set({
      uid: {'blocked': true, 'blockedAt': FieldValue.serverTimestamp()},
    }, SetOptions(merge: true));
  }
}
