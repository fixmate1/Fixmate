import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/pc_profile_model.dart';
import '../models/community_post_model.dart';
import '../services/auth_service.dart';
import '../services/match_service.dart';
import '../services/permission_service.dart';
import '../config/supabase_config.dart';

final authServiceProvider = Provider((ref) => AuthService());
final matchServiceProvider = Provider((ref) => MatchService());
final permissionServiceProvider = Provider((ref) => PermissionService());

/// 현재 로그인한 유저 정보 (닉네임, 포인트, 위치 등 - 헤더/PC요약 카드에서 사용)
final currentUserProvider = FutureProvider<AppUser?>((ref) async {
  return ref.read(authServiceProvider).currentUser();
});

/// 현재 선택된 위치 텍스트 (헤더 상단 "서울시 관악구 신림동 ▼")
final currentLocationLabelProvider = StateProvider<String>((ref) => '위치 설정 필요');

/// 안 읽은 알림 개수 (헤더 벨 아이콘 뱃지)
final unreadNotificationCountProvider = StateProvider<int>((ref) => 0);

/// 내 PC 요약 정보 (홈 화면 "내 PC 상태" 섹션, '내 PC' 탭과 데이터 연동)
final myPcProfileProvider = FutureProvider<PcProfile?>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null) return null;
  final rows = await SupabaseConfig.client
      .from('pc_profiles')
      .select()
      .eq('user_id', user.id)
      .order('registered_at', ascending: false)
      .limit(1);
  if (rows.isEmpty) return null;
  return PcProfile.fromJson(rows.first);
});

/// 커뮤니티 핫게시글 요약 (홈 화면 하단 섹션)
final hotCommunityPostsProvider = FutureProvider<List<CommunityPost>>((ref) async {
  final rows = await SupabaseConfig.client
      .from('community_posts')
      .select()
      .order('created_at', ascending: false)
      .limit(3);
  return rows.map<CommunityPost>((r) => CommunityPost.fromJson(r)).toList();
});
