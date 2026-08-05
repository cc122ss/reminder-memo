import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/memo_provider.dart';
import '../providers/settings_provider.dart';
import '../services/notification_service.dart';
import 'all_memos_page.dart';
import 'upcoming_page.dart';
import 'emotion_stats_page.dart';
import 'profile_page.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});
  @override State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _idx = 0;

  final _pages = const [AllMemosPage(), UpcomingPage(), EmotionStatsPage(), ProfilePage()];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        await context.read<MemoProvider>().loadAll(auth.user!.id!);
        await NotificationService.requestPermission();
        final settings = context.read<SettingsProvider>();
        if (settings.locationOn) {
          context.read<MemoProvider>().startLocation(auth.user!.id!);
        }
      }
    });
  }

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      body: IndexedStack(index: _idx, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.notes), label: '所有备忘'),
          NavigationDestination(icon: Icon(Icons.alarm), label: '即将触发'),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: '情绪统计'),
          NavigationDestination(icon: Icon(Icons.person), label: '个人中心'),
        ],
      ),
    );
  }
}
