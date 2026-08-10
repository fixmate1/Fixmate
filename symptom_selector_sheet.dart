import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/app_providers.dart';

/// "전원이 안 켜져요" / "화면이 깨져요" / "소음이 심해요" 등
/// 직관적인 증상 태그를 선택하면 AI 표준 견적(Range) 팝업을 노출한다.
class SymptomSelectorSheet extends ConsumerStatefulWidget {
  const SymptomSelectorSheet({super.key});

  @override
  ConsumerState<SymptomSelectorSheet> createState() => _SymptomSelectorSheetState();
}

class _SymptomSelectorSheetState extends ConsumerState<SymptomSelectorSheet> {
  final List<String> _allSymptoms = const [
    '전원 불량',
    '화면 깨짐',
    '소음',
    '과열',
    '부팅 지연',
    '블루스크린',
  ];
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat.decimalPattern('ko_KR');

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('어떤 증상이 있나요?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('중복 선택 가능해요', style: TextStyle(color: Colors.black54, fontSize: 13)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allSymptoms.map((symptom) {
              final selected = _selected.contains(symptom);
              return FilterChip(
                label: Text(symptom),
                selected: selected,
                onSelected: (v) => setState(() {
                  v ? _selected.add(symptom) : _selected.remove(symptom);
                }),
                selectedColor: const Color(0xFF3D5CFF).withOpacity(0.12),
                checkmarkColor: const Color(0xFF3D5CFF),
                labelStyle: TextStyle(
                  color: selected ? const Color(0xFF3D5CFF) : Colors.black87,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: selected ? const Color(0xFF3D5CFF) : const Color(0xFFE1E4EA)),
                ),
                backgroundColor: Colors.white,
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _selected.isEmpty ? null : () => _showEstimatePopup(context, numberFormat),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3D5CFF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('적정 수리비 확인하기', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  void _showEstimatePopup(BuildContext context, NumberFormat fmt) {
    final matchService = ref.read(matchServiceProvider);
    final range = matchService.estimatePrice(_selected.toList());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('AI 표준 견적'),
        content: Text(
          '선택하신 증상의 적정 수리비는\n'
          '${fmt.format(range.min)}원 ~ ${fmt.format(range.max)}원 입니다.\n\n'
          '표준 견적보다 비싸게 청구되면 100% 환불해 드려요.',
          style: const TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기'),
          ),
          FilledButton(
            onPressed: () {
              // TODO: MatchService.createMatchRequest 호출 -> 매칭 진행 화면으로 이동
              Navigator.pop(context); // 다이얼로그 닫기
              Navigator.pop(context); // 바텀시트 닫기
            },
            child: const Text('안심 기사 매칭받기'),
          ),
        ],
      ),
    );
  }
}
