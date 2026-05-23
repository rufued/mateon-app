import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/common_widgets.dart';

class MateRegisterPage extends StatelessWidget {
  const MateRegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().user?.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('메이트 활동 등록')),
      body: uid == null
          ? const Center(child: Text('로그인이 필요합니다.'))
          : StreamBuilder<AppUser?>(
              stream: UserService().watchUser(uid),
              builder: (context, snapshot) {
                final user = snapshot.data;
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const SafetyNoticeCard(
                      title: '안전한 메이트 활동 안내',
                      messages: [
                        '실명 기반 활동을 권장합니다.',
                        '허위 프로필 등록 시 이용 제한될 수 있습니다.',
                        '범죄 예방 및 안전한 거래를 위해 일부 인증이 필요할 수 있습니다.',
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: const [
                        VerificationBadge(label: '휴대폰 인증'),
                        VerificationBadge(label: '본인 인증'),
                        VerificationBadge(label: '프로필 인증'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    GradientButton(
                      text: '메이트 활동 등록하기',
                      onPressed: () => _validateAndStart(context, user),
                    ),
                  ],
                );
              },
            ),
    );
  }

  void _validateAndStart(BuildContext context, AppUser? user) {
    if (user == null ||
        user.phoneNumber.isEmpty ||
        user.isPhoneVerified == false) {
      _showMessage(context, '메이트 활동을 등록하려면 휴대폰 인증이 필요합니다.');
      return;
    }

    if (user.gender.isEmpty ||
        user.birthDate.isEmpty ||
        user.location.isEmpty ||
        user.intro.isEmpty ||
        user.isMateProfileCompleted == false) {
      _showMessage(context, '프로필 정보를 먼저 완성해주세요.');
      return;
    }

    _showMessage(context, '메이트 활동 등록 화면은 다음 단계에서 연결됩니다.');
  }

  void _showMessage(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('안내'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }
}
