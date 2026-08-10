import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_providers.dart';

/// "내 PC 상태" 섹션 - PC_Profiles 테이블과 연동, '내 PC' 탭과 데이터 공유
class MyPcSummaryCard extends ConsumerWidget {
  const MyPcSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final pcAsync = ref.watch(myPcProfileProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEFF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          userAsync.when(
            data: (user) => Text(
              '💻 내 PC 상태 (${user?.nickname ?? '게스트'}님)',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            loading: () => const Text('💻 내 PC 상태', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            error: (_, __) => const Text('💻 내 PC 상태', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ),
          const SizedBox(height: 12),
          pcAsync.when(
            data: (pc) {
              if (pc == null) {
                return _EmptyPcState(onTapRegister: () => _openQrScan(context));
              }
              final spec = [pc.cpuModel, pc.ramCapacity, pc.gpuModel]
                  .where((e) => e != null && e.isNotEmpty)
                  .join(' / ');
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('사양: $spec', style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Text('상태: 🟡 램(RAM) 업그레이드 권장', style: TextStyle(fontSize: 14)),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () {
                          // TODO: 부품 제휴 웹뷰(쿠팡/다나와) 이동
                        },
                        child: const Text(
                          '자세히 보기 >',
                          style: TextStyle(fontSize: 13, color: Color(0xFF3D5CFF), fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
            loading: () => const SizedBox(
              height: 40,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (_, __) => const Text('PC 정보를 불러오지 못했어요.', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _openQrScan(BuildContext context) {
    // TODO: PermissionService.requestCameraForQrScan() 호출 후 mobile_scanner 화면 push
    // (Just-in-Time: 이 버튼을 눌렀을 때만 카메라 권한 요청)
  }
}

class _EmptyPcState extends StatelessWidget {
  final VoidCallback onTapRegister;
  const _EmptyPcState({required this.onTapRegister});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text('등록된 PC 정보가 없어요. QR을 스캔해서 내 PC를 등록해보세요!', style: TextStyle(fontSize: 13, color: Colors.black54)),
        ),
        TextButton(onPressed: onTapRegister, child: const Text('QR 스캔')),
      ],
    );
  }
}
