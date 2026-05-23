import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nickname_validator.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/common_widgets.dart';

class NicknameSetupPage extends StatefulWidget {
  const NicknameSetupPage({super.key});

  @override
  State<NicknameSetupPage> createState() => _NicknameSetupPageState();
}

class _NicknameSetupPageState extends State<NicknameSetupPage> {
  final formKey = GlobalKey<FormState>();
  final nickname = TextEditingController();
  final service = UserService();
  bool isSaving = false;

  @override
  void dispose() {
    nickname.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;
    setState(() => isSaving = true);
    try {
      await service.updateNickname(uid: uid, nickname: nickname.text.trim());
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(child: Image.asset('assets/mateonlogo.png', height: 46)),
              const SizedBox(height: 42),
              const Text(
                '닉네임을 설정해주세요',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              const Text(
                '커뮤니티에서 사용할 닉네임은 한글, 영문, 숫자만 사용할 수 있어요.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              Container(
                decoration: softDecoration(radius: 18),
                child: TextFormField(
                  controller: nickname,
                  validator: (value) =>
                      NicknameValidator.validate(value?.trim() ?? ''),
                  decoration: const InputDecoration(
                    hintText: '닉네임',
                    prefixIcon: Icon(CupertinoIcons.person),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                ),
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
              const SizedBox(height: 24),
              GradientButton(
                text: isSaving ? '저장 중...' : '닉네임 저장',
                onPressed: isSaving ? () {} : save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
