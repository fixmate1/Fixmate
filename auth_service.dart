import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/user_model.dart';

/// 인증 및 회원 생성 담당.
/// 정책: [필수] 이용약관/개인정보 동의 없이는 signUp 자체가 진행되지 않는다.
class AuthService {
  final SupabaseClient _client = SupabaseConfig.client;

  static const String currentTermsVersion = 'v1.1';

  Future<AppUser> signUpWithTerms({
    required String email,
    required String password,
    required String nickname,
    required bool agreedTerms, // [필수] 이용약관
    required bool agreedPrivacy, // [필수] 개인정보 처리방침
  }) async {
    if (!agreedTerms || !agreedPrivacy) {
      throw Exception('이용약관 및 개인정보 처리방침에 모두 동의해야 가입할 수 있습니다.');
    }

    final authRes = await _client.auth.signUp(email: email, password: password);
    final uid = authRes.user!.id;

    // 필수 동의를 완료한 시점에만 users row 생성 + 버전 기록
    final inserted = await _client
        .from('users')
        .insert({
          'id': uid,
          'nickname': nickname,
          'role': 'customer',
          'points': 0,
          'app_noti_enabled': false, // 푸시는 별도 선택 동의 플로우에서 true로 전환
          'agreed_terms_version': currentTermsVersion,
        })
        .select()
        .single();

    return AppUser.fromJson(inserted);
  }

  /// [선택] 푸시 알림 동의 시에만 호출. OS 팝업은 이 호출 이전에 별도로 트리거됨.
  Future<void> enablePushNotification(String uid) async {
    await _client.from('users').update({'app_noti_enabled': true}).eq('id', uid);
  }

  Future<AppUser?> currentUser() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;
    final row = await _client.from('users').select().eq('id', uid).maybeSingle();
    return row == null ? null : AppUser.fromJson(row);
  }

  Future<void> signOut() => _client.auth.signOut();
}
