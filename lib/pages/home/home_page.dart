import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart' as dummy;
import '../../models/community_post.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/common_widgets.dart';
import 'community_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final firestore = FirestoreService();
  final posts = <CommunityPost>[];
  dynamic lastDoc;
  bool isLoading = false;
  bool hasMore = true;

  @override
  void initState() {
    super.initState();
    loadFirstPage();
  }

  Future<void> loadFirstPage() async {
    setState(() {
      posts.clear();
      lastDoc = null;
      hasMore = true;
    });
    await loadMore();
  }

  Future<void> loadMore() async {
    if (isLoading || !hasMore) return;
    setState(() => isLoading = true);
    try {
      final snapshot = await firestore.getCommunityPostsPage(
        startAfter: lastDoc,
      );
      final page = snapshot.docs.map(CommunityPost.fromDoc).toList();
      if (!mounted) return;
      setState(() {
        posts.addAll(page);
        if (snapshot.docs.isNotEmpty) lastDoc = snapshot.docs.last;
        hasMore = snapshot.docs.length == FirestoreService.pageSize;
      });
    } catch (_) {
      if (!mounted) return;
      if (posts.isEmpty) {
        setState(() {
          posts.addAll(dummy.communityPosts);
          hasMore = false;
        });
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadFirstPage,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
            children: [
              const AppHeader(showSearch: false),
              const SizedBox(height: 26),
              const Text(
                '자유게시판',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              const Text(
                '메이트온 회원들과 자유롭게 이야기를 나눠보세요.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 22),
              const CommunitySearchFilters(),
              const SizedBox(height: 18),
              const SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChipLabel(text: '전체', selected: true),
                    SizedBox(width: 8),
                    ChipLabel(text: '자유글'),
                    SizedBox(width: 8),
                    ChipLabel(text: '후기'),
                    SizedBox(width: 8),
                    ChipLabel(text: '질문'),
                    SizedBox(width: 8),
                    ChipLabel(text: '동행 이야기'),
                    SizedBox(width: 8),
                    ChipLabel(text: '공지'),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ...posts.map((post) => CommunityPostCard(post: post)),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (hasMore)
                OutlinedButton(onPressed: loadMore, child: const Text('더보기')),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: appGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton(
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CreateCommunityPostPage(),
              ),
            ).then((created) {
              if (created == true && context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('게시글이 등록되었습니다.')));
                loadFirstPage();
              }
            });
          },
          child: const Icon(CupertinoIcons.pencil),
        ),
      ),
    );
  }
}

class CommunitySearchFilters extends StatelessWidget {
  const CommunitySearchFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: softDecoration(radius: 25),
          child: const Row(
            children: [
              Icon(CupertinoIcons.search, size: 20, color: Color(0xFF98A2B3)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  '궁금한 글이나 키워드를 검색해보세요',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Color(0xFF98A2B3), fontSize: 14),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            ChipLabel(text: '전체 지역 ▼'),
            SizedBox(width: 8),
            ChipLabel(text: '최신순 ▼'),
          ],
        ),
      ],
    );
  }
}

class CommunityPostCard extends StatelessWidget {
  final CommunityPost post;

  const CommunityPostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CommunityDetailPage(post: post)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: softDecoration(radius: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: appGradient,
                  ),
                  child: Center(
                    child: Text(
                      post.author == 'MateOn'
                          ? 'M'
                          : post.author.characters.last,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.author,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${post.location} · ${post.time}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                MiniPill(text: post.category, selected: post.category == '공지'),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              post.title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              post.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF344054),
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                const Icon(
                  CupertinoIcons.location,
                  size: 15,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 5),
                Text(
                  post.location,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  post.time,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                const Icon(
                  CupertinoIcons.heart,
                  size: 17,
                  color: Color(0xFF536079),
                ),
                const SizedBox(width: 4),
                Text(
                  '${post.likes}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  CupertinoIcons.chat_bubble,
                  size: 17,
                  color: Color(0xFF536079),
                ),
                const SizedBox(width: 4),
                Text(
                  '${post.comments}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CreateCommunityPostPage extends StatefulWidget {
  const CreateCommunityPostPage({super.key});

  @override
  State<CreateCommunityPostPage> createState() =>
      _CreateCommunityPostPageState();
}

class _CreateCommunityPostPageState extends State<CreateCommunityPostPage> {
  final title = TextEditingController();
  final content = TextEditingController();
  final storage = StorageService();
  final images = <XFile>[];
  String category = '자유글';
  bool isSaving = false;

  @override
  void dispose() {
    title.dispose();
    content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('글쓰기')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 8,
            children: ['자유글', '후기', '질문', '동행 이야기', '공지']
                .map(
                  (item) => GestureDetector(
                    onTap: () => setState(() => category = item),
                    child: ChipLabel(text: item, selected: category == item),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          _PostField(controller: title, hint: '제목'),
          const SizedBox(height: 12),
          _PostField(controller: content, hint: '내용을 입력해주세요', minLines: 6),
          const SizedBox(height: 10),
          // MVP 이후 사진 첨부를 다시 켤 때 ImageAttachmentPicker를 복구합니다.
          GradientButton(
            text: isSaving ? '저장 중...' : '게시글 저장',
            onPressed: isSaving ? () {} : savePost,
          ),
        ],
      ),
    );
  }

  Future<void> pickImages() async {
    final picked = await storage.pickImages(limit: 5);
    if (images.length + picked.length > 5) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('사진은 최대 5장까지 첨부할 수 있습니다.')));
    }
    setState(() {
      images.addAll(picked.take(5 - images.length));
    });
  }

  Future<void> savePost() async {
    debugPrint('[CommunityWrite] save button clicked');
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final currentUser = firebase_auth.FirebaseAuth.instance.currentUser;
    debugPrint('[CommunityWrite] current uid: ${currentUser?.uid}');
    if (currentUser == null) {
      messenger.showSnackBar(const SnackBar(content: Text('로그인 후 이용해주세요.')));
      debugPrint('[CommunityWrite] aborted: currentUser is null');
      return;
    }

    final cleanTitle = title.text.trim();
    final cleanContent = content.text.trim();
    final isValid = cleanTitle.isNotEmpty && cleanContent.isNotEmpty;
    debugPrint(
      '[CommunityWrite] validation passed: $isValid '
      '(titleLength=${cleanTitle.length}, contentLength=${cleanContent.length})',
    );
    if (!isValid) {
      messenger.showSnackBar(const SnackBar(content: Text('제목과 내용을 입력해주세요.')));
      return;
    }

    final auth = context.read<AuthProvider>();
    final communityProvider = context.read<CommunityProvider>();
    setState(() => isSaving = true);
    const imageUrls = <String>[];
    debugPrint('[CommunityWrite] image upload skipped for MVP');
    /*
    try {
      debugPrint(
        '[CommunityWrite] image upload start: ${images.length} image(s)',
      );
      if (images.isNotEmpty) {
        imageUrls = await storage
            .uploadPickedImages(
              images: images,
              directory: 'community_posts/${currentUser.uid}',
            )
            .timeout(const Duration(seconds: 10));
      }
      debugPrint(
        '[CommunityWrite] image upload success: ${imageUrls.length} url(s)',
      );
    } on TimeoutException catch (e, stackTrace) {
      debugPrint('[CommunityWrite] image upload timeout: $e');
      debugPrint('$stackTrace');
      imageUrls = [];
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('사진 업로드에 실패하여 사진 없이 게시글을 등록합니다.')),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('[CommunityWrite] image upload failed: $e');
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
      debugPrint('[CommunityWrite] firestore save start');
      await communityProvider.createPost(
        CommunityPost(
          category: category,
          title: cleanTitle,
          content: cleanContent,
          authorId: currentUser.uid,
          author: auth.user?.displayName ?? currentUser.displayName ?? '익명',
          location: '전체 지역',
          time: '방금 전',
          likes: 0,
          comments: 0,
          imageUrls: imageUrls,
        ),
      );
      debugPrint('[CommunityWrite] firestore save success');
      if (mounted) {
        debugPrint('[CommunityWrite] final complete: success');
        navigator.pop(true);
      }
    } on FirebaseException catch (e, stackTrace) {
      debugPrint(
        '[CommunityWrite] firestore save failed: code=${e.code}, message=${e.message}',
      );
      debugPrint('$stackTrace');
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Firestore 저장 실패: ${e.code}${e.message == null ? '' : ' / ${e.message}'}',
          ),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('[CommunityWrite] firestore save failed: $e');
      debugPrint('$stackTrace');
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => isSaving = false);
      debugPrint('[CommunityWrite] final complete');
    }
  }
}

class ImageAttachmentPicker extends StatelessWidget {
  final List<XFile> images;
  final VoidCallback onAdd;
  final ValueChanged<XFile> onRemove;

  const ImageAttachmentPicker({
    super.key,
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
        if (images.isNotEmpty) ...[
          const SizedBox(height: 10),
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
                      builder: (context, snapshot) {
                        return Container(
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
                        );
                      },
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
      ],
    );
  }
}

class _PostField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int minLines;

  const _PostField({
    required this.controller,
    required this.hint,
    this.minLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: softDecoration(radius: 18),
      child: TextField(
        controller: controller,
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
