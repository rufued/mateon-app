import 'package:cloud_firestore/cloud_firestore.dart';

class CommunityPost {
  final String id;
  final String category;
  final String title;
  final String content;
  final String authorId;
  final String author;
  final String location;
  final String time;
  final int likes;
  final int comments;
  final List<String> imageUrls;
  final DateTime? createdAt;

  const CommunityPost({
    this.id = '',
    required this.category,
    required this.title,
    required this.content,
    this.authorId = '',
    required this.author,
    required this.location,
    required this.time,
    required this.likes,
    required this.comments,
    this.imageUrls = const [],
    this.createdAt,
  });

  factory CommunityPost.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final created = data['createdAt'];
    return CommunityPost(
      id: doc.id,
      category: data['category'] as String? ?? '자유글',
      title: data['title'] as String? ?? '',
      content: data['content'] as String? ?? '',
      authorId: data['authorId'] as String? ?? '',
      author: data['authorName'] as String? ?? '익명',
      location: data['location'] as String? ?? '전체 지역',
      time: '',
      likes: data['likes'] as int? ?? 0,
      comments: data['commentsCount'] as int? ?? 0,
      imageUrls: List<String>.from(data['imageUrls'] as List? ?? const []),
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'authorId': authorId,
      'authorName': author,
      'createdAt': FieldValue.serverTimestamp(),
      'likes': likes,
      'commentsCount': comments,
      'location': location,
      'imageUrls': imageUrls,
    };
  }
}
