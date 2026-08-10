import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase 프로젝트 접속 정보 및 초기화 담당
/// 실제 배포 시에는 --dart-define 또는 .env 파일로 분리 관리할 것.
class SupabaseConfig {
  static const String supabaseUrl = 'https://YOUR_PROJECT_ID.supabase.co';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      // 매칭 상태(status) 변경을 실시간으로 감지하기 위해 realtime 옵션 유지
      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.info,
      ),
    );
  }

  /// 앱 어디서든 이 client를 통해 DB/Auth/Storage/Realtime에 접근
  static SupabaseClient get client => Supabase.instance.client;
}
