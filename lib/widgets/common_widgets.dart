import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/mate.dart';

class AppHeader extends StatelessWidget {
  final String? hint;
  final bool showSearch;

  const AppHeader({super.key, this.hint, this.showSearch = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Image.asset(
              'assets/mateonlogo.png',
              height: 40,
              fit: BoxFit.contain,
            ),
            const Spacer(),
            const HeaderIcon(icon: CupertinoIcons.bell, hasDot: true),
            const SizedBox(width: 12),
            const HeaderIcon(icon: CupertinoIcons.slider_horizontal_3),
          ],
        ),
        if (showSearch) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: softDecoration(radius: 24),
                  child: Row(
                    children: [
                      const Icon(
                        CupertinoIcons.search,
                        size: 20,
                        color: Color(0xFF98A2B3),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          hint ?? '메이트를 검색해보세요',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF98A2B3),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const HeaderIcon(icon: CupertinoIcons.slider_horizontal_3),
            ],
          ),
        ],
      ],
    );
  }
}

class HeaderIcon extends StatelessWidget {
  final IconData icon;
  final bool hasDot;

  const HeaderIcon({super.key, required this.icon, this.hasDot = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, size: 25, color: AppColors.textPrimary),
        if (hasDot)
          const Positioned(
            right: -1,
            top: -2,
            child: CircleAvatar(radius: 4, backgroundColor: Color(0xFFFF2D55)),
          ),
      ],
    );
  }
}

class GradientButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;

  const GradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: appGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 19),
        label: Text(text),
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}

class ChipLabel extends StatelessWidget {
  final String text;
  final bool selected;
  final IconData? icon;

  const ChipLabel({
    super.key,
    required this.text,
    this.selected = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        gradient: selected ? appGradient : null,
        color: selected ? null : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? Colors.transparent : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 15,
              color: selected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class MiniPill extends StatelessWidget {
  final String text;
  final bool selected;

  const MiniPill({super.key, required this.text, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : const Color(0xFFF3F5FB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: selected ? Colors.white : const Color(0xFF4A5572),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class VerificationBadge extends StatelessWidget {
  final String label;
  final IconData icon;

  const VerificationBadge({
    super.key,
    required this.label,
    this.icon = Icons.verified,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F1FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class SafetyNoticeCard extends StatelessWidget {
  final String title;
  final List<String> messages;
  final IconData icon;

  const SafetyNoticeCard({
    super.key,
    required this.title,
    required this.messages,
    this.icon = Icons.verified_user_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD9E8FF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accent, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                ...messages.map(
                  (message) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '· $message',
                      style: const TextStyle(
                        color: Color(0xFF344054),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AvatarImage extends StatelessWidget {
  final Mate mate;
  final double width;
  final double height;
  final double radius;
  final bool online;

  const AvatarImage({
    super.key,
    required this.mate,
    required this.width,
    required this.height,
    this.radius = 18,
    this.online = true,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final resolvedWidth = width.isFinite
            ? width
            : constraints.maxWidth.clamp(120.0, 420.0);
        final faceSize = resolvedWidth * 0.34;
        return Stack(
          children: [
            Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                gradient: mate.images.isEmpty
                    ? LinearGradient(
                        colors: mate.colors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                image: mate.images.isEmpty
                    ? null
                    : DecorationImage(
                        image: NetworkImage(mate.images.first),
                        fit: BoxFit.cover,
                      ),
                borderRadius: BorderRadius.circular(radius),
              ),
              child: mate.images.isEmpty
                  ? Center(
                      child: Container(
                        width: faceSize,
                        height: faceSize,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.86),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            mate.emoji,
                            style: TextStyle(fontSize: faceSize * 0.42),
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
            if (online)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class DetailSectionTitle extends StatelessWidget {
  final String title;

  const DetailSectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const InfoLine({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF536079)),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFF344054),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

void showReadyDialog(BuildContext context, String title) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: const Text('해당 기능은 다음 단계에서 연결될 예정입니다.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('확인'),
        ),
      ],
    ),
  );
}

void showReportReasonDialog(BuildContext context) {
  const reasons = ['사칭', '불법 홍보', '폭언/욕설', '성희롱', '사기 의심', '기타'];
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('신고 사유 선택'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: reasons
            .map(
              (reason) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.flag_outlined),
                title: Text(reason),
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('신고 접수 안내'),
                      content: Text('$reason 신고 기능은 다음 단계에서 저장 처리됩니다.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('확인'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
            .toList(),
      ),
    ),
  );
}
