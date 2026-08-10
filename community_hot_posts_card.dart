import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_providers.dart';

/// "실시간 해결된 질문" - 전문가 활동 증명 섹션 (Community_Posts 연동)
class CommunityHotPostsCard extends ConsumerWidget {
  const CommunityHotPostsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(hotCommunityPostsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('🔥 실시간 해결된 질문', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 10),
        postsAsync.when(
          data: (posts) {
            if (posts.isEmpty) {
              return const Text('아직 게시글이 없어요.', style: TextStyle(color: Colors.black54, fontSize: 13));
            }
            return Column(
              children: posts
                  .map((post) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _PostRow(
                          title: post.title,
                          isResolved: post.isResolved,
                          answerCount: post.answerCount,
                        ),
                      ))
                  .toList(),
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (_, __) => const Text('게시글을 불러오지 못했어요.', style: TextStyle(color: Colors.redAccent)),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              // TODO: 커뮤니티 탭으로 이동 (MainNavScreen index=2)
            },
            child: const Text('커뮤니티 더보기 >'),
          ),
        ),
      ],
    );
  }
}

class _PostRow extends StatelessWidget {
  final String title;
  final bool isResolved;
  final int answerCount;

  const _PostRow({required this.title, required this.isResolved, required this.answerCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEDEFF3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Q. $title',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isResolved ? '답변 완료 ✅' : '답변 $answerCount개',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isResolved ? const Color(0xFF16A34A) : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
