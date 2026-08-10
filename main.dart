import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/supabase_config.dart';
import 'features/main_navigation/main_nav_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  // Firebase.initializeApp() 은 [선택] 푸시 동의 플로우 진입 시점에 lazy 초기화 권장
  runApp(const ProviderScope(child: FixMateApp()));
}

class FixMateApp extends StatelessWidget {
  const FixMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FixMate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3D5CFF), // 신뢰감 있는 블루 계열
        fontFamily: 'Pretendard',
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
      ),
      home: const MainNavScreen(),
    );
  }
}
