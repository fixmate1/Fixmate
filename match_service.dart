import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/repair_match_model.dart';

/// AI 표준 견적 산출 + O2O 매칭 요청/실시간 상태 관리
class MatchService {
  final SupabaseClient _client = SupabaseConfig.client;

  /// 증상 태그 기반 표준 견적(Range) 산출.
  /// MVP 단계에서는 룰 기반 테이블로 시작 -> 추후 Edge Function/모델로 교체 가능.
  static const Map<String, List<int>> _priceTable = {
    '전원 불량': [20000, 40000],
    '화면 깨짐': [50000, 150000],
    '소음': [15000, 30000],
    '과열': [20000, 50000],
    '부팅 지연': [10000, 25000],
    '블루스크린': [30000, 70000],
  };

  ({int min, int max}) estimatePrice(List<String> symptomTags) {
    if (symptomTags.isEmpty) return (min: 10000, max: 20000);
    int min = 0, max = 0;
    for (final tag in symptomTags) {
      final range = _priceTable[tag] ?? [10000, 20000];
      min += range[0];
      max += range[1];
    }
    return (min: min, max: max);
  }

  /// 매칭 요청 생성 -> 서버(Edge Function/DB Trigger)가 반경 5km 기사에게 푸시 발송
  Future<String> createMatchRequest({
    required String customerId,
    required List<String> symptomTags,
    required int aiEstimatedPrice,
  }) async {
    final inserted = await _client
        .from('repair_matches')
        .insert({
          'customer_id': customerId,
          'symptom_tags': symptomTags,
          'ai_estimated_price': aiEstimatedPrice,
          'status': 'pending',
        })
        .select('match_id')
        .single();

    // 실제 구현 시: supabase.functions.invoke('notify-nearby-techs', body: {...})
    // 로 반경 5km 내 인증 기사에게 FCM 발송을 트리거한다.
    return inserted['match_id'] as String;
  }

  /// 매칭 상태(대기->매칭->수리중->완료)를 실시간으로 구독
  Stream<RepairMatch> watchMatchStatus(String matchId) {
    return _client
        .from('repair_matches')
        .stream(primaryKey: ['match_id'])
        .eq('match_id', matchId)
        .map((rows) => RepairMatch.fromJson(rows.first));
  }

  /// 기사 수락 처리 (기사 앱에서 호출)
  Future<void> acceptMatch({required String matchId, required String techId}) async {
    await _client
        .from('repair_matches')
        .update({'tech_id': techId, 'status': 'matched'})
        .eq('match_id', matchId)
        .eq('status', 'pending'); // 이미 다른 기사가 수락했으면 무시(race condition 방지)
  }

  /// 반경 5km 내 인증 기사 조회 (schema.sql의 find_nearby_techs 함수 호출)
  Future<List<Map<String, dynamic>>> findNearbyTechs({
    required double lat,
    required double lng,
    double radiusKm = 5,
  }) async {
    final res = await _client.rpc('find_nearby_techs', params: {
      'customer_lat': lat,
      'customer_lng': lng,
      'radius_km': radiusKm,
    });
    return List<Map<String, dynamic>>.from(res as List);
  }
}
