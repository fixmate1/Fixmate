import 'package:flutter/material.dart';
import '../home/screens/home_screen.dart';

/// 하단 고정 네비게이션 바 (GNB)
/// 탭 1: 홈(구현 대상) / 탭 2: 내 PC / 탭 3: 커뮤니티 / 탭 4: 내 정보
class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 0;

  // TODO: 내 PC / 커뮤니티 / 내 정보 화면은 각 기능 구현 단계에서 교체
  final List<Widget> _tabs = const [
    HomeScreen(),
    _PlaceholderTab(label: '내 PC'),
    _PlaceholderTab(label: '커뮤니티'),
    _PlaceholderTab(label: '내 정보'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: '홈'),
          NavigationDestination(icon: Icon(Icons.laptop_mac_rounded), label: '내 PC'),
          NavigationDestination(icon: Icon(Icons.forum_rounded), label: '커뮤니티'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: '내 정보'),
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String label;
  const _PlaceholderTab({required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('$label 화면 (구현 예정)'));
  }
}
