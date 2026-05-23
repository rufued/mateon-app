import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/mate.dart';
import '../../widgets/common_widgets.dart';
import 'reservation_page.dart';

class MateDetailPage extends StatelessWidget {
  final Mate mate;

  const MateDetailPage({super.key, required this.mate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('메이트 정보'),
        actions: [
          const Icon(CupertinoIcons.bookmark, size: 24),
          const SizedBox(width: 14),
          const Icon(CupertinoIcons.share, size: 24),
          const SizedBox(width: 6),
          IconButton(
            onPressed: () => showReportReasonDialog(context),
            icon: const Icon(Icons.flag_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Stack(
            children: [
              AvatarImage(
                mate: mate,
                width: double.infinity,
                height: 344,
                radius: 24,
                online: false,
              ),
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(
                        radius: 5,
                        backgroundColor: AppColors.success,
                      ),
                      SizedBox(width: 6),
                      Text(
                        '온라인',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    '1 / 3',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: mate.name,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                    children: [
                      TextSpan(
                        text: '  ${mate.age} · ${mate.area}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Icon(
                CupertinoIcons.heart,
                size: 32,
                color: Color(0xFF344054),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MetricPill(
                icon: Icons.star_rounded,
                label: '${mate.rating}  후기 ${mate.reviews}개',
              ),
              const MetricPill(
                icon: Icons.verified_user_rounded,
                label: '본인 인증 완료',
              ),
              const MetricPill(
                icon: Icons.person_pin_circle_rounded,
                label: '노쇼율 0%',
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              VerificationBadge(label: '휴대폰 인증 완료'),
              VerificationBadge(label: '본인 인증 완료'),
              VerificationBadge(label: '프로필 인증 완료'),
            ],
          ),
          const SizedBox(height: 20),
          const DetailSectionTitle('소개글'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: softDecoration(radius: 18),
            child: Text(
              '“ ${mate.intro} ”',
              style: const TextStyle(fontSize: 17, height: 1.45),
            ),
          ),
          const SizedBox(height: 20),
          const DetailSectionTitle('좋아하는 활동'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: mate.tags.map((tag) => ChipLabel(text: tag)).toList(),
          ),
          const SizedBox(height: 96),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showReadyDialog(context, '문의하기'),
                  icon: const Icon(CupertinoIcons.chat_bubble_fill),
                  label: const Text('문의하기'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  text: '동행 예약문의',
                  icon: CupertinoIcons.paperplane_fill,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReservationPage(mate: mate),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MetricPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const MetricPill({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: softDecoration(radius: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
