import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart' as dummy;
import '../../models/mate.dart';
import '../../providers/mate_provider.dart';
import '../../widgets/common_widgets.dart';
import 'mate_detail_page.dart';

class MatePage extends StatelessWidget {
  const MatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<MateProvider>();
    return SafeArea(
      child: StreamBuilder<List<Mate>>(
        stream: provider.watchMates(),
        builder: (context, snapshot) {
          final items = snapshot.hasData && snapshot.data!.isNotEmpty
              ? snapshot.data!
              : dummy.mates;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              const AppHeader(hint: '메이트 이름 또는 활동을 검색해보세요'),
              const SizedBox(height: 18),
              const SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChipLabel(text: '전체 활동', icon: CupertinoIcons.chevron_down),
                    SizedBox(width: 8),
                    ChipLabel(text: '가격', icon: CupertinoIcons.chevron_down),
                    SizedBox(width: 8),
                    ChipLabel(text: '성별', icon: CupertinoIcons.chevron_down),
                    SizedBox(width: 8),
                    ChipLabel(text: '연령', icon: CupertinoIcons.chevron_down),
                    SizedBox(width: 8),
                    ChipLabel(text: '정렬', icon: CupertinoIcons.chevron_down),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ...items.map((mate) => MateListCard(mate: mate)),
            ],
          );
        },
      ),
    );
  }
}

class MateListCard extends StatelessWidget {
  final Mate mate;

  const MateListCard({super.key, required this.mate});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MateDetailPage(mate: mate)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: softDecoration(radius: 22),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AvatarImage(
              mate: mate,
              width: 112,
              height: 134,
              radius: 16,
              online: mate.online,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: mate.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    '  ${mate.age} · ${mate.area} · ${mate.online ? '온라인' : '오프라인'}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 2,
                        ),
                      ),
                      const Icon(
                        CupertinoIcons.heart,
                        color: Color(0xFF344054),
                        size: 24,
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    mate.intro,
                    style: const TextStyle(
                      color: Color(0xFF344054),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: mate.tags.map((e) => MiniPill(text: e)).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      Text(
                        ' ${mate.rating} (${mate.reviews})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Text(
                        mate.price,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
