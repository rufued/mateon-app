import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Mate {
  final String uid;
  final String name;
  final int age;
  final String area;
  final String intro;
  final String rating;
  final String reviews;
  final String price;
  final int pricePerHour;
  final List<String> tags;
  final List<String> images;
  final List<Color> colors;
  final String emoji;
  final bool online;

  const Mate({
    this.uid = '',
    required this.name,
    required this.age,
    required this.area,
    required this.intro,
    required this.rating,
    this.reviews = '0',
    required this.price,
    this.pricePerHour = 0,
    required this.tags,
    this.images = const [],
    required this.colors,
    required this.emoji,
    this.online = true,
  });

  factory Mate.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final pricePerHour = data['pricePerHour'] as int? ?? 0;
    return Mate(
      uid: data['uid'] as String? ?? doc.id,
      name: data['nickname'] as String? ?? '메이트',
      age: data['age'] as int? ?? 0,
      area: data['location'] as String? ?? '지역 미설정',
      intro: data['intro'] as String? ?? '',
      rating: '${data['rating'] ?? '0.0'}',
      reviews: '${data['reviews'] ?? 0}',
      price: '${pricePerHour.toString()}원/시간',
      pricePerHour: pricePerHour,
      tags: List<String>.from(data['tags'] as List? ?? const []),
      images: List<String>.from(data['images'] as List? ?? const []),
      colors: const [Color(0xFFEBC7A5), Color(0xFF7D5A50)],
      emoji: data['emoji'] as String? ?? '😊',
      online: data['online'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nickname': name,
      'age': age,
      'location': area,
      'intro': intro,
      'tags': tags,
      'rating': double.tryParse(rating) ?? 0,
      'pricePerHour': pricePerHour,
      'images': images,
      'online': online,
    };
  }
}
