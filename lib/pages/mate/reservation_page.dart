import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/mate.dart';
import '../../widgets/common_widgets.dart';

class ReservationPage extends StatelessWidget {
  final Mate mate;

  const ReservationPage({super.key, required this.mate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('동행 예약문의')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: softDecoration(radius: 22),
            child: Row(
              children: [
                AvatarImage(mate: mate, width: 84, height: 104, radius: 16),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${mate.name}  ${mate.age} · ${mate.area}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(mate.tags.take(3).join(' · ')),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '30,000원 / 2시간',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const DetailSectionTitle('1. 날짜와 시간을 선택해주세요'),
          const Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ChipLabel(text: '오늘 (금)', selected: true),
              ChipLabel(text: '내일 (토)'),
              ChipLabel(text: '5/26 (일)'),
              ChipLabel(text: '달력 선택', icon: CupertinoIcons.calendar),
            ],
          ),
          const SizedBox(height: 24),
          const DetailSectionTitle('2. 하고 싶은 활동을 선택해주세요'),
          const Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              ChipLabel(text: '영화', selected: true),
              ChipLabel(text: '카페'),
              ChipLabel(text: '산책'),
              ChipLabel(text: '전시회'),
              ChipLabel(text: '드라이브'),
              ChipLabel(text: '맛집 탐방'),
            ],
          ),
          const SizedBox(height: 24),
          const DetailSectionTitle('3. 한 마디 남겨주세요'),
          Container(
            height: 96,
            padding: const EdgeInsets.all(16),
            decoration: softDecoration(radius: 18),
            alignment: Alignment.topLeft,
            child: const Text(
              '예) 안녕하세요! 함께 영화 보고 이야기를 나누고 싶어요 :)',
              style: TextStyle(color: Color(0xFFA3ACBD), height: 1.5),
            ),
          ),
          const SizedBox(height: 20),
          SafetyNoticeCard(
            title: '안전한 예약 안내',
            messages: const [
              '외부 금전 거래를 유도하는 행위에 주의해주세요.',
              '앱 외부 연락처 교환 시 주의해주세요.',
              '위험 상황 발생 시 즉시 신고해주세요.',
            ],
            icon: Icons.shield_outlined,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => showReportReasonDialog(context),
            icon: const Icon(Icons.flag_outlined),
            label: const Text('안전 신고하기'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.border),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 96),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GradientButton(
            text: '예약문의 보내기',
            onPressed: () => showReadyDialog(context, '예약문의가 전송되었습니다'),
          ),
        ),
      ),
    );
  }
}
