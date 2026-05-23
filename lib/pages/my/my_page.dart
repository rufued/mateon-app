import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common_widgets.dart';
import '../admin/admin_page.dart';
import '../mate/mate_register_page.dart';
import 'payout_account_page.dart';
import 'profile_completion_page.dart';

class MyPage extends StatelessWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const AppHeader(hint: '내 활동을 확인해보세요'),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: softDecoration(radius: 24),
            child: Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: appGradient,
                  ),
                  child: const Icon(
                    CupertinoIcons.person_fill,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        auth.user?.displayName ?? '게스트 회원',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '프리미엄 메이트와 편안한 시간을 예약해보세요.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ActionStatCard(
                  icon: Icons.star_rounded,
                  value: '4.8',
                  label: '내 별점',
                  subtitle: '평균 별점',
                  onTap: () => showReadyDialog(context, '내 별점'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ActionStatCard(
                  icon: CupertinoIcons.calendar,
                  value: '일정',
                  label: '스케줄 관리',
                  subtitle: '예약/가능시간 관리',
                  onTap: () => showReadyDialog(context, '스케줄 관리'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            '메뉴',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          MenuTile(
            icon: Icons.verified_user_outlined,
            title: '프로필 완성하기',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileCompletionPage()),
            ),
          ),
          MenuTile(
            icon: Icons.workspace_premium_outlined,
            title: '메이트 활동 등록',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MateRegisterPage()),
            ),
          ),
          MenuTile(
            icon: CupertinoIcons.creditcard,
            title: '정산 계좌 관리',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PayoutAccountPage()),
            ),
          ),
          const MenuTile(icon: Icons.article_outlined, title: '내가 쓴 요청'),
          const MenuTile(icon: Icons.inbox_outlined, title: '내가 받은 요청'),
          const MenuTile(icon: CupertinoIcons.heart, title: '찜한 메이트'),
          const MenuTile(icon: Icons.support_agent_outlined, title: '고객센터'),
          MenuTile(
            icon: Icons.shield_outlined,
            title: '안전 가이드',
            onTap: () => showReadyDialog(context, '준비 중인 기능입니다.'),
          ),
          MenuTile(
            icon: Icons.flag_outlined,
            title: '신고 내역',
            onTap: () => showReadyDialog(context, '준비 중인 기능입니다.'),
          ),
          MenuTile(
            icon: CupertinoIcons.shield,
            title: '관리자 도구',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminPage()),
            ),
          ),
          const MenuTile(icon: CupertinoIcons.gear, title: '설정'),
          MenuTile(
            icon: CupertinoIcons.square_arrow_right,
            title: '로그아웃',
            onTap: () => auth.signOut(),
          ),
        ],
      ),
    );
  }
}

class ActionStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const ActionStatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: softDecoration(radius: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F1FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(height: 16),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const MenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: softDecoration(radius: 18),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        trailing: const Icon(CupertinoIcons.chevron_right, size: 18),
        onTap: onTap ?? () => showReadyDialog(context, title),
      ),
    );
  }
}
