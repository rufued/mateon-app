import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/community_post.dart';
import '../../widgets/common_widgets.dart';

class CommunityDetailPage extends StatelessWidget {
  final CommunityPost post;

  const CommunityDetailPage({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    const comments = [
      ['익명K', '저도 오늘 산책하려고요. 저녁 공기가 좋더라고요.'],
      ['익명L', '강남 쪽이면 양재천 코스 추천해요!'],
      ['익명M', '동행 예약 전에 이런 글 보니까 분위기가 더 편해지네요.'],
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('자유게시판'),
        actions: [
          IconButton(
            onPressed: () => showReportReasonDialog(context),
            icon: const Icon(Icons.flag_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ChipLabel(text: post.category, selected: post.category == '공지'),
          const SizedBox(height: 14),
          Text(
            post.title,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          Text(
            '${post.author} · ${post.location} · ${post.time}',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: softDecoration(radius: 22),
            child: Text(
              post.content,
              style: const TextStyle(fontSize: 16, height: 1.65),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(CupertinoIcons.heart, color: AppColors.primary),
              const SizedBox(width: 6),
              Text('좋아요 ${post.likes}'),
              const SizedBox(width: 18),
              const Icon(CupertinoIcons.chat_bubble, color: AppColors.primary),
              const SizedBox(width: 6),
              Text('댓글 ${post.comments}'),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: softDecoration(radius: 26),
            child: const Row(
              children: [
                Expanded(
                  child: Text(
                    '댓글을 입력해보세요',
                    style: TextStyle(color: Color(0xFFA3ACBD)),
                  ),
                ),
                Icon(CupertinoIcons.paperplane_fill, color: AppColors.primary),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...comments.map(
            (comment) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: softDecoration(radius: 18),
              child: Text('${comment[0]}\n${comment[1]}'),
            ),
          ),
        ],
      ),
    );
  }
}
