# FixMate (픽스메이트) - 초기 세팅 v0.1

## 스택 선택 이유
- **Flutter**: 단일 코드로 iOS/Android 동시 대응, QR스캔(mobile_scanner)·위치(geolocator) 등 하드웨어 연동 패키지 생태계 성숙.
- **Supabase (PostgreSQL 기반)**: Firebase RTDB/Firestore보다 `Repair_Matches`, `Tech_Profiles` 같은 **관계형 FK + 상태(status) 트랜잭션**에 강함. PostGIS로 반경 5km 매칭 쿼리를 SQL 레벨에서 처리 가능. Auth/Realtime/Storage/Edge Function은 Firebase와 동등하게 제공.
- **Riverpod**: 전역 상태(로그인 유저, 위치, PC 자산)와 비동기 DB 조회(FutureProvider/StreamProvider)를 타입 안전하게 관리.

## 폴더 구조
```
lib/
├── main.dart                     # 앱 진입점, Supabase 초기화
├── core/
│   ├── config/supabase_config.dart
│   ├── models/                   # Users, PC_Profiles, Repair_Matches, Community_Posts
│   ├── services/                 # AuthService, MatchService, PermissionService
│   └── providers/app_providers.dart
└── features/
    ├── home/                     # ✅ 이번 단계 구현: 탭1 메인 홈
    │   ├── screens/home_screen.dart
    │   └── widgets/ (hero, trust, my_pc, community_hot_posts, symptom_selector)
    └── main_navigation/main_nav_screen.dart   # 하단 GNB
supabase/schema.sql               # DB 테이블 + RLS + 반경 5km 매칭 함수
```

## 실행 전 설정
1. Supabase 프로젝트 생성 후 `lib/core/config/supabase_config.dart`의 `supabaseUrl`, `supabaseAnonKey` 교체.
2. Supabase SQL Editor에서 `supabase/schema.sql` 실행 (PostGIS 확장 자동 활성화).
3. `flutter pub get` 실행.
4. `flutter run`.

## 구현 완료 (이번 단계)
- [x] 프로젝트 폴더 구조 / 5개 테이블 DDL + RLS 정책
- [x] Auth 서비스 (필수 약관 동의 없이는 가입 불가 로직)
- [x] Match 서비스 (룰 기반 AI 견적 계산 + 매칭 요청 insert + 실시간 status 스트림 + 반경 5km RPC)
- [x] Permission 서비스 골격 (Just-in-Time 원칙)
- [x] **홈 화면 UI**: 헤더(위치/알림) → 히어로(AI견적 CTA+증상선택 바텀시트) → 안심보장 → 내PC요약 → 커뮤니티 핫게시글 → 하단 GNB

## 다음 단계 제안 (TODO 표시된 부분)
1. `HeroDiagnosisCard._navigateToNearbyTechList` → 반경 5km 기사 리스트 화면
2. `MyPcSummaryCard._openQrScan` → mobile_scanner 기반 QR 스캔 화면 (카메라 권한 Just-in-Time 요청)
3. Repair_Matches 생성 시 반경 5km 기사에게 FCM 발송하는 Supabase Edge Function (`notify-nearby-techs`)
4. 커뮤니티 CRUD + 답변 채택 시 포인트 트랜잭션 (Postgres `plpgsql` 함수로 원자성 보장 권장)
5. 에스크로 결제 모듈 (PortOne/토스페이먼츠 등 PG 연동 검토)
