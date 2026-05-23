import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart' as dummy;
import '../../widgets/common_widgets.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final chats = [
      [dummy.mates[0], '예약 가능 시간 확인해드릴게요.', '오후 2:10'],
      [dummy.mates[1], '문의 주셔서 감사합니다 :)', '어제'],
      [dummy.mates[2], '주말 카페 동행도 가능해요.', '월요일'],
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const AppHeader(hint: '대화 내용을 검색해보세요'),
          const SizedBox(height: 22),
          const ChatSafetyBanner(),
          const SizedBox(height: 18),
          const Text(
            '채팅',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          ...chats.map((chat) {
            final mate = chat[0] as dynamic;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: softDecoration(radius: 20),
              child: Row(
                children: [
                  AvatarImage(mate: mate, width: 58, height: 58, radius: 18),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mate.name as String,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          chat[1] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF667085)),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    chat[2] as String,
                    style: const TextStyle(
                      color: Color(0xFF667085),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class ChatSafetyBanner extends StatefulWidget {
  const ChatSafetyBanner({super.key});

  @override
  State<ChatSafetyBanner> createState() => _ChatSafetyBannerState();
}

class _ChatSafetyBannerState extends State<ChatSafetyBanner> {
  bool visible = true;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD9E8FF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, color: AppColors.accent, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'MateOn은 안전한 커뮤니티를 지향합니다.\n금전 요구, 사칭, 불법 행위 발견 시 신고해주세요.',
              style: TextStyle(
                color: Color(0xFF344054),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => visible = false),
            child: const Icon(
              Icons.close,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
