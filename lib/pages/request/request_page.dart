import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants/regions.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart' as dummy;
import '../../models/request_post.dart';
import '../../providers/auth_provider.dart';
import '../../providers/request_provider.dart';
import '../../services/storage_service.dart';
import '../../widgets/common_widgets.dart';

class RequestPage extends StatelessWidget {
  const RequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<RequestProvider>();
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<RequestPost>>(
          stream: provider.watchRequests(),
          builder: (context, snapshot) {
            final items = snapshot.hasData && snapshot.data!.isNotEmpty
                ? snapshot.data!
                : dummy.requests;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                const AppHeader(hint: '어떤 메이트를 찾고 있나요?'),
                const SizedBox(height: 18),
                const SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChipLabel(text: '전체', selected: true),
                      SizedBox(width: 8),
                      ChipLabel(text: '식사 동행'),
                      SizedBox(width: 8),
                      ChipLabel(text: '카페/티타임'),
                      SizedBox(width: 8),
                      ChipLabel(text: '영화/전시'),
                      SizedBox(width: 8),
                      ChipLabel(text: '행사/모임'),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ...items.map((post) => RequestCard(post: post)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateRequestPage()),
          ).then((created) {
            if (created == true && context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('게시글이 등록되었습니다.')));
            }
          });
        },
        child: const Icon(CupertinoIcons.plus),
      ),
    );
  }
}

class RequestCard extends StatelessWidget {
  final RequestPost post;

  const RequestCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RequestDetailPage(item: post)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: softDecoration(radius: 22),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MiniPill(text: post.category),
                  const SizedBox(height: 10),
                  Text(
                    post.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      InfoLine(
                        icon: CupertinoIcons.location,
                        text: post.location,
                      ),
                      InfoLine(icon: CupertinoIcons.calendar, text: post.date),
                      InfoLine(
                        icon: CupertinoIcons.money_dollar_circle,
                        text: post.price,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    post.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF344054),
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: post.tags
                        .map((e) => MiniPill(text: '#$e'))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            ThumbBox(post: post),
          ],
        ),
      ),
    );
  }
}

class ThumbBox extends StatelessWidget {
  final RequestPost post;

  const ThumbBox({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: post.colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(post.icon, color: Colors.white, size: 36),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              post.dday,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class RequestDetailPage extends StatelessWidget {
  final RequestPost item;

  const RequestDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('요청 상세')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ThumbBox(post: item),
          const SizedBox(height: 18),
          ChipLabel(text: item.category, selected: true),
          const SizedBox(height: 14),
          Text(
            item.title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 18),
          InfoLine(icon: CupertinoIcons.location, text: item.location),
          const SizedBox(height: 8),
          InfoLine(icon: CupertinoIcons.money_dollar_circle, text: item.price),
          const SizedBox(height: 8),
          InfoLine(icon: CupertinoIcons.calendar, text: item.date),
          const SizedBox(height: 24),
          const DetailSectionTitle('요청 내용'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: softDecoration(radius: 18),
            child: Text(
              item.body,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GradientButton(
            text: '이 요청에 지원하기',
            onPressed: () => showReadyDialog(context, '지원 완료'),
          ),
        ),
      ),
    );
  }
}

class CreateRequestPage extends StatefulWidget {
  const CreateRequestPage({super.key});

  @override
  State<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends State<CreateRequestPage> {
  final title = TextEditingController();
  final description = TextEditingController();
  final price = TextEditingController();
  final storage = StorageService();
  final images = <XFile>[];
  String region1 = '서울';
  String region2 = '전체';
  String priceType = 'hourly';
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  bool isSaving = false;

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('요청글 작성')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _RequestField(controller: title, hint: '제목'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _RegionDropdown(
                  value: region1,
                  values: regionMap.keys.toList(),
                  onChanged: (v) => setState(() {
                    region1 = v;
                    region2 = '전체';
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RegionDropdown(
                  value: region2,
                  values: regionMap[region1]!,
                  onChanged: (v) => setState(() => region2 = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _RequestField(
            controller: price,
            hint: '총 금액 또는 희망 금액',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _PriceTypeChip(
                label: '시간당',
                value: 'hourly',
                current: priceType,
                onTap: () => setState(() => priceType = 'hourly'),
              ),
              _PriceTypeChip(
                label: '하루당',
                value: 'daily',
                current: priceType,
                onTap: () => setState(() => priceType = 'daily'),
              ),
              _PriceTypeChip(
                label: '건당',
                value: 'fixed',
                current: priceType,
                onTap: () => setState(() => priceType = 'fixed'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => pickTime(true),
                  child: Text(
                    startTime == null ? '시작 시간' : startTime!.format(context),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => pickTime(false),
                  child: Text(
                    endTime == null ? '종료 시간' : endTime!.format(context),
                  ),
                ),
              ),
            ],
          ),
          if (priceSummary.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              priceSummary,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          const SizedBox(height: 12),
          _RequestField(
            controller: description,
            hint: '요청 내용을 입력해주세요',
            minLines: 5,
          ),
          const SizedBox(height: 10),
          // MVP 이후 사진 첨부를 다시 켤 때 _RequestImagePicker를 복구합니다.
          GradientButton(
            text: isSaving ? '저장 중...' : '요청글 저장',
            onPressed: isSaving ? () {} : saveRequest,
          ),
        ],
      ),
    );
  }

  int get amount => int.tryParse(price.text.trim()) ?? 0;
  double get estimatedHours {
    if (startTime == null || endTime == null) return 0;
    final start = startTime!.hour * 60 + startTime!.minute;
    final end = endTime!.hour * 60 + endTime!.minute;
    if (end <= start) return 0;
    return (end - start) / 60;
  }

  String get priceSummary {
    if (priceType != 'hourly') {
      return amount > 0 ? '입력 금액 ${formatWon(amount)}원' : '';
    }
    if (amount <= 0 || estimatedHours <= 0) return '';
    final total = (amount * estimatedHours).round();
    return '예상 총액 ${formatWon(total)}원 / 총 ${estimatedHours.toStringAsFixed(estimatedHours % 1 == 0 ? 0 : 1)}시간';
  }

  String formatWon(int value) => value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );

  Future<void> pickTime(bool start) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked == null) return;
    setState(() => start ? startTime = picked : endTime = picked);
    if (startTime != null &&
        endTime != null &&
        estimatedHours <= 0 &&
        mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('종료 시간은 시작 시간보다 늦어야 합니다.')));
    }
  }

  Future<void> pickImages() async {
    final picked = await storage.pickImages(limit: 5);
    if (images.length + picked.length > 5 && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('사진은 최대 5장까지 첨부할 수 있습니다.')));
    }
    setState(() => images.addAll(picked.take(5 - images.length)));
  }

  Future<void> saveRequest() async {
    debugPrint('[RequestWrite] save button clicked');
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final currentUser = firebase_auth.FirebaseAuth.instance.currentUser;
    debugPrint('[RequestWrite] current uid: ${currentUser?.uid}');
    if (currentUser == null) {
      messenger.showSnackBar(const SnackBar(content: Text('로그인 후 이용해주세요.')));
      debugPrint('[RequestWrite] aborted: currentUser is null');
      return;
    }

    final cleanTitle = title.text.trim();
    final cleanDescription = description.text.trim();
    final isValid =
        cleanTitle.isNotEmpty && cleanDescription.isNotEmpty && amount > 0;
    debugPrint(
      '[RequestWrite] validation passed: $isValid '
      '(titleLength=${cleanTitle.length}, contentLength=${cleanDescription.length}, amount=$amount)',
    );
    if (!isValid) {
      messenger.showSnackBar(
        const SnackBar(content: Text('제목, 내용, 금액을 입력해주세요.')),
      );
      return;
    }

    if (startTime != null && endTime != null && estimatedHours <= 0) {
      messenger.showSnackBar(
        const SnackBar(content: Text('종료 시간은 시작 시간보다 늦어야 합니다.')),
      );
      debugPrint('[RequestWrite] validation failed: invalid time range');
      return;
    }
    final auth = context.read<AuthProvider>();
    final requestProvider = context.read<RequestProvider>();
    final startTimeText = startTime?.format(context) ?? '';
    final endTimeText = endTime?.format(context) ?? '';
    setState(() => isSaving = true);
    const imageUrls = <String>[];
    debugPrint('[RequestWrite] image upload skipped for MVP');
    /*
    try {
      debugPrint(
        '[RequestWrite] image upload start: ${images.length} image(s)',
      );
      if (images.isNotEmpty) {
        imageUrls = await storage
            .uploadPickedImages(
              images: images,
              directory: 'requests/${currentUser.uid}',
            )
            .timeout(const Duration(seconds: 10));
      }
      debugPrint(
        '[RequestWrite] image upload success: ${imageUrls.length} url(s)',
      );
    } on TimeoutException catch (e, stackTrace) {
      debugPrint('[RequestWrite] image upload timeout: $e');
      debugPrint('$stackTrace');
      imageUrls = [];
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('사진 업로드에 실패하여 사진 없이 게시글을 등록합니다.')),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('[RequestWrite] image upload failed: $e');
      debugPrint('$stackTrace');
      imageUrls = [];
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('사진 업로드에 실패하여 사진 없이 게시글을 등록합니다.')),
        );
      }
    }
    */

    try {
      debugPrint('[RequestWrite] firestore save start');
      await requestProvider.createRequestData({
        'title': cleanTitle,
        'description': cleanDescription,
        'region1': region1,
        'region2': region2,
        'locationLabel': '$region1 ${region2 == '전체' ? '' : region2}'.trim(),
        'priceAmount': amount,
        'priceType': priceType,
        'startTime': startTimeText,
        'endTime': endTimeText,
        'estimatedHours': estimatedHours,
        'estimatedTotalPrice': priceType == 'hourly'
            ? (amount * estimatedHours).round()
            : amount,
        'authorId': currentUser.uid,
        'authorName': auth.user?.displayName ?? currentUser.displayName ?? '익명',
        'imageUrls': imageUrls,
      });
      debugPrint('[RequestWrite] firestore save success');
      if (mounted) {
        debugPrint('[RequestWrite] final complete: success');
        navigator.pop(true);
      }
    } on FirebaseException catch (e, stackTrace) {
      debugPrint(
        '[RequestWrite] firestore save failed: code=${e.code}, message=${e.message}',
      );
      debugPrint('$stackTrace');
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Firestore 저장 실패: ${e.code}${e.message == null ? '' : ' / ${e.message}'}',
            ),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('[RequestWrite] firestore save failed: $e');
      debugPrint('$stackTrace');
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
      debugPrint('[RequestWrite] final complete');
    }
  }
}

class _RequestField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int minLines;
  final TextInputType? keyboardType;

  const _RequestField({
    required this.controller,
    required this.hint,
    this.minLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: softDecoration(radius: 18),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        minLines: minLines,
        maxLines: minLines == 1 ? 1 : 8,
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }
}

class _RegionDropdown extends StatelessWidget {
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;
  const _RegionDropdown({
    required this.value,
    required this.values,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: softDecoration(radius: 18),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: values.contains(value) ? value : values.first,
          isExpanded: true,
          items: values
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _PriceTypeChip extends StatelessWidget {
  final String label;
  final String value;
  final String current;
  final VoidCallback onTap;
  const _PriceTypeChip({
    required this.label,
    required this.value,
    required this.current,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: ChipLabel(text: label, selected: value == current),
  );
}

// ignore: unused_element
class _RequestImagePicker extends StatelessWidget {
  final List<XFile> images;
  final VoidCallback onAdd;
  final ValueChanged<XFile> onRemove;
  const _RequestImagePicker({
    required this.images,
    required this.onAdd,
    required this.onRemove,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(CupertinoIcons.photo),
          label: Text('사진 첨부 (${images.length}/5)'),
        ),
        if (images.isNotEmpty)
          SizedBox(
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final image = images[index];
                return Stack(
                  children: [
                    FutureBuilder(
                      future: image.readAsBytes(),
                      builder: (context, snapshot) => Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F1FF),
                          borderRadius: BorderRadius.circular(14),
                          image: snapshot.hasData
                              ? DecorationImage(
                                  image: MemoryImage(snapshot.data!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 4,
                      top: 4,
                      child: GestureDetector(
                        onTap: () => onRemove(image),
                        child: const CircleAvatar(
                          radius: 11,
                          backgroundColor: Colors.black54,
                          child: Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }
}
