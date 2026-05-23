import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nickname_validator.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/common_widgets.dart';

class ProfileCompletionPage extends StatefulWidget {
  const ProfileCompletionPage({super.key});

  @override
  State<ProfileCompletionPage> createState() => _ProfileCompletionPageState();
}

class _ProfileCompletionPageState extends State<ProfileCompletionPage> {
  final formKey = GlobalKey<FormState>();
  final nickname = TextEditingController();
  final phoneNumber = TextEditingController();
  final birthDate = TextEditingController();
  final location = TextEditingController();
  final intro = TextEditingController();
  final service = UserService();
  String gender = '여성';
  bool isSaving = false;

  @override
  void dispose() {
    nickname.dispose();
    phoneNumber.dispose();
    birthDate.dispose();
    location.dispose();
    intro.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    setState(() => isSaving = true);
    try {
      await service.updateProfile(
        uid: uid,
        nickname: nickname.text.trim(),
        phoneNumber: phoneNumber.text.trim(),
        gender: gender,
        birthDate: birthDate.text.trim(),
        location: location.text.trim(),
        intro: intro.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('프로필이 저장되었습니다.')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('프로필 완성하기')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  gradient: appGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  CupertinoIcons.camera_fill,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ),
            const SizedBox(height: 22),
            _ProfileField(
              controller: nickname,
              hint: '닉네임',
              icon: CupertinoIcons.person,
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) return null;
                return NicknameValidator.validate(trimmed);
              },
            ),
            const SizedBox(height: 8),
            const Text(
              '닉네임은 한글, 영문, 숫자만 사용 가능하며 2~16자로 입력해주세요.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            _ProfileField(
              controller: phoneNumber,
              hint: '휴대폰 번호',
              icon: CupertinoIcons.phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: softDecoration(radius: 18),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: gender,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: '여성', child: Text('여성')),
                    DropdownMenuItem(value: '남성', child: Text('남성')),
                    DropdownMenuItem(value: '기타', child: Text('기타')),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => gender = value);
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            _ProfileField(
              controller: birthDate,
              hint: '생년월일 예: 1998-05-24',
              icon: CupertinoIcons.calendar,
            ),
            const SizedBox(height: 12),
            _ProfileField(
              controller: location,
              hint: '활동 지역 예: 서울 강남',
              icon: CupertinoIcons.location,
            ),
            const SizedBox(height: 12),
            _ProfileField(
              controller: intro,
              hint: '소개글',
              icon: CupertinoIcons.text_alignleft,
              minLines: 4,
            ),
            const SizedBox(height: 24),
            GradientButton(
              text: isSaving ? '저장 중...' : '프로필 저장',
              onPressed: isSaving ? () {} : save,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final int minLines;
  final String? Function(String?)? validator;

  const _ProfileField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.minLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: softDecoration(radius: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        minLines: minLines,
        maxLines: minLines == 1 ? 1 : 6,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.primary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}
