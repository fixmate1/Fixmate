import 'package:flutter/material.dart';
import '../widgets/symptom_selector_sheet.dart';

/// "PC가 이상하신가요?" 히어로 섹션
/// - 메인 CTA: AI 표준 견적 알아보기 -> 증상 태그 선택 바텀시트
/// - 서브 액션: 내 주변 안심 수리 기사 부르기 -> 반경 5km 기사 리스트
class HeroDiagnosisCard extends StatelessWidget {
  const HeroDiagnosisCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PC가 이상하신가요?\n바가지 요금 없이 해결해 드릴게요.',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.35),
        ),
        const SizedBox(height: 16),

        // 메인 액션 버튼 (가장 크고 눈에 띄어야 함)
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => _openSymptomSelector(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3D5CFF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_rounded),
                SizedBox(width: 8),
                Text('AI 표준 견적 알아보기', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 서브 액션 버튼
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () => _navigateToNearbyTechList(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1F2937),
              side: const BorderSide(color: Color(0xFFE1E4EA)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              backgroundColor: Colors.white,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.build_rounded, size: 18),
                SizedBox(width: 6),
                Text('내 주변 안심 수리 기사 부르기', style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _openSymptomSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const SymptomSelectorSheet(),
    );
  }

  void _navigateToNearbyTechList(BuildContext context) {
    // TODO: geolocator로 현재 위치 취득 -> MatchService.findNearbyTechs 호출 후
    // 반경 5km 내 평점 높은 인증 기사 리스트 화면으로 push
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('내 주변 안심 기사 리스트 화면으로 이동 (구현 예정)')),
    );
  }
}
