import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/common_widgets.dart';

class PayoutAccountPage extends StatefulWidget {
  const PayoutAccountPage({super.key});

  @override
  State<PayoutAccountPage> createState() => _PayoutAccountPageState();
}

class _PayoutAccountPageState extends State<PayoutAccountPage> {
  final bankName = TextEditingController();
  final accountHolder = TextEditingController();
  final accountNumber = TextEditingController();
  final service = UserService();
  bool isSaving = false;

  @override
  void dispose() {
    bankName.dispose();
    accountHolder.dispose();
    accountNumber.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;
    setState(() => isSaving = true);
    await service.savePayoutAccount(
      uid: uid,
      bankName: bankName.text.trim(),
      accountHolder: accountHolder.text.trim(),
      accountNumber: accountNumber.text.trim(),
    );
    if (!mounted) return;
    setState(() => isSaving = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('정산 계좌 관리')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _AccountField(
            controller: bankName,
            hint: '은행명',
            icon: CupertinoIcons.building_2_fill,
          ),
          const SizedBox(height: 12),
          _AccountField(
            controller: accountHolder,
            hint: '예금주',
            icon: CupertinoIcons.person,
          ),
          const SizedBox(height: 12),
          _AccountField(
            controller: accountNumber,
            hint: '계좌번호',
            icon: CupertinoIcons.creditcard,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 24),
          GradientButton(
            text: isSaving ? '저장 중...' : '정산 계좌 저장',
            onPressed: isSaving ? () {} : save,
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F1FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              '정산 정보는 정산 목적 외에는 사용되지 않으며 안전하게 관리됩니다.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;

  const _AccountField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: softDecoration(radius: 18),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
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
