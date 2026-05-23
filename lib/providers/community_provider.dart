import 'package:flutter/foundation.dart';

import '../services/firestore_service.dart';
import '../models/community_post.dart';

class CommunityProvider extends ChangeNotifier {
  final FirestoreService service = FirestoreService();

  Stream<List<CommunityPost>> watchPosts() => service.watchCommunityPosts();

  Future<void> createPost(CommunityPost post) =>
      service.createCommunityPost(post);

  Future<List<CommunityPost>> fetchPostPage() async {
    final snapshot = await service.getCommunityPostsPage();
    return snapshot.docs.map(CommunityPost.fromDoc).toList();
  }
}
