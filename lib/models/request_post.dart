import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RequestPost {
  final String id;
  final String category;
  final String title;
  final String location;
  final String date;
  final String price;
  final String body;
  final String dday;
  final List<String> tags;
  final List<Color> colors;
  final IconData icon;
  final String authorId;
  final List<String> imageUrls;
  final DateTime? createdAt;

  const RequestPost({
    this.id = '',
    required this.category,
    required this.title,
    required this.location,
    required this.date,
    required this.price,
    required this.body,
    required this.dday,
    required this.tags,
    required this.colors,
    required this.icon,
    this.authorId = '',
    this.imageUrls = const [],
    this.createdAt,
  });

  factory RequestPost.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final created = data['createdAt'];
    return RequestPost(
      id: doc.id,
      category: data['category'] as String? ?? '기타',
      title: data['title'] as String? ?? '',
      location:
          data['locationLabel'] as String? ?? data['location'] as String? ?? '',
      date: '${data['startTime'] ?? data['dateTime'] ?? ''}',
      price: _priceLabel(data),
      body: data['description'] as String? ?? '',
      dday: '모집중',
      tags: List<String>.from(data['tags'] as List? ?? const []),
      colors: const [Color(0xFF6B4F3F), Color(0xFF18181B)],
      icon: Icons.event_available_rounded,
      authorId: data['authorId'] as String? ?? '',
      imageUrls: List<String>.from(data['imageUrls'] as List? ?? const []),
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': body,
      'category': category,
      'location': location,
      'dateTime': date,
      'price': price,
      'authorId': authorId,
      'createdAt': FieldValue.serverTimestamp(),
      'imageUrls': imageUrls,
    };
  }

  static String _priceLabel(Map<String, dynamic> data) {
    final amount = data['priceAmount'] ?? data['price'];
    final type = data['priceType'];
    if (amount == null) return '';
    final suffix = switch (type) {
      'hourly' => '시간당',
      'daily' => '하루당',
      'fixed' => '건당',
      _ => '',
    };
    return suffix.isEmpty ? '$amount' : '$amount원 / $suffix';
  }
}
