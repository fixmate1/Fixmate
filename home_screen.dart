import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_providers.dart';
import '../widgets/hero_diagnosis_card.dart';
import '../widgets/trust_guarantee_card.dart';
import '../widgets/my_pc_summary_card.dart';
import '../widgets/community_hot_posts_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationLabel = ref.watch(currentLocationLabelProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        appBar: _buildHeader(context, locationLabel, unreadCount),
        body: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(myPcProfileProvider);
            ref.invalidate(hotCommunityPostsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: const [
              // 히어로 섹션: AI 표준 견적 CTA + 안심 보장 + 기사 호출
              HeroDiagnosisCard(),
              SizedBox(height: 12),
              TrustGuaranteeCard(),
              SizedBox(height: 20),
              // 내 PC 요약 ('내 PC' 탭 데이터 연동)
              MyPcSummaryCard(),
              SizedBox(height: 20),
              // 커뮤니티 핫게시글 요약
              CommunityHotPostsCard(),
              SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildHeader(
    BuildContext context,
    String locationLabel,
    int unreadCount,
  ) {
    return AppBar(
      backgroundColor: const Color(0xFFF7F8FA),
      elevation: 0,
      titleSpacing: 12,
      title: InkWell(
        onTap: () {
          // TODO: 위치 선택 바텀시트 오픈
        },
        borderRadius: BorderRadius.circular(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on_outlined, size: 20, color: Colors.black87),
            const SizedBox(width: 4),
            Text(
              locationLabel,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: Colors.black54),
          ],
        ),
      ),
      actions: [
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded, color: Colors.black87),
              onPressed: () {
                // TODO: 알림 리스트 화면 이동
              },
            ),
            if (unreadCount > 0)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$unreadCount',
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
