import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('관리자 도구')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: softDecoration(radius: 22),
            child: const Text(
              '신고 확인, 게시글 삭제, 유저 차단을 위한 관리자 구조가 준비되었습니다.\n\nFirestore: reports, admin/blocked_users',
              style: TextStyle(height: 1.5),
            ),
          ),
          const SizedBox(height: 14),
          GradientButton(
            text: '신고 목록 확인',
            onPressed: () => showReadyDialog(context, '신고 목록'),
          ),
        ],
      ),
    );
  }
}
