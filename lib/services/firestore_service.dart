import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/community_post.dart';
import '../models/mate.dart';
import '../models/request_post.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const int pageSize = 20;

  Stream<List<CommunityPost>> watchCommunityPosts() {
    return _db
        .collection(FirestoreCollections.communityPosts)
        .orderBy('createdAt', descending: true)
        .limit(pageSize)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(CommunityPost.fromDoc).toList());
  }

  Future<QuerySnapshot<Map<String, dynamic>>> getCommunityPostsPage({
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
  }) {
    var query = _db
        .collection(FirestoreCollections.communityPosts)
        .orderBy('createdAt', descending: true)
        .limit(pageSize);
    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }
    return query.get();
  }

  Future<void> createCommunityPost(CommunityPost post) async {
    // TODO: Enforce this cooldown in Firestore Rules or Cloud Functions.
    if (post.authorId.isNotEmpty) {
      final latest = await _db
          .collection(FirestoreCollections.communityPosts)
          .where('authorId', isEqualTo: post.authorId)
          .limit(5)
          .get();
      Timestamp? latestCreatedAt;
      for (final doc in latest.docs) {
        final created = doc.data()['createdAt'];
        if (created is Timestamp &&
            (latestCreatedAt == null ||
                created.toDate().isAfter(latestCreatedAt.toDate()))) {
          latestCreatedAt = created;
        }
      }
      if (latestCreatedAt != null) {
        if (DateTime.now().difference(latestCreatedAt.toDate()).inMinutes < 3) {
          throw const CommunityCooldownException();
        }
      }
    }
    await _db.collection(FirestoreCollections.communityPosts).add(post.toMap());
  }

  Stream<List<RequestPost>> watchRequests() {
    return _db
        .collection(FirestoreCollections.requests)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(RequestPost.fromDoc).toList());
  }

  Future<void> createRequest(RequestPost post) {
    return _db.collection(FirestoreCollections.requests).add(post.toMap());
  }

  Future<void> createRequestData(Map<String, dynamic> data) {
    return _db.collection(FirestoreCollections.requests).add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Mate>> watchMates() {
    return _db
        .collection(FirestoreCollections.mates)
        .orderBy('rating', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Mate.fromDoc).toList());
  }
}

class CommunityCooldownException implements Exception {
  const CommunityCooldownException();

  @override
  String toString() => '도배 방지를 위해 게시글은 3분에 1개만 작성할 수 있습니다.';
}
