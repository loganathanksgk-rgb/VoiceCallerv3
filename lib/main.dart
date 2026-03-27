// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/groups_screen.dart';
import 'screens/voice_notes_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/reports_screen.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: AppTheme.primaryDark,
    statusBarIconBrightness: Brightness.light,
    navigationBarColor: Colors.white,
    navigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const VoiceCallerApp());
}

class VoiceCallerApp extends StatelessWidget {
  const VoiceCallerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoiceCaller',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final _pages = const [
    GroupsScreen(),
    VoiceNotesScreen(),
    ScheduleScreen(),
    ReportsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08),
                blurRadius: 20, offset: const Offset(0, -4)),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          elevation: 0,
          backgroundColor: Colors.transparent,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.textHint,
          selectedLabelStyle: GoogleFonts.nunito(
              fontSize: 11, fontWeight: FontWeight.w700),
          unselectedLabelStyle: GoogleFonts.nunito(fontSize: 11),
          items: [
            BottomNavigationBarItem(
              icon: _NavIcon(Icons.group_outlined, false),
              activeIcon: _NavIcon(Icons.group, true),
              label: 'Groups',
            ),
            BottomNavigationBarItem(
              icon: _NavIcon(Icons.mic_none, false),
              activeIcon: _NavIcon(Icons.mic, true),
              label: 'Voice Notes',
            ),
            BottomNavigationBarItem(
              icon: _NavIcon(Icons.campaign_outlined, false),
              activeIcon: _NavIcon(Icons.campaign, true),
              label: 'Schedule',
            ),
            BottomNavigationBarItem(
              icon: _NavIcon(Icons.bar_chart_outlined, false),
              activeIcon: _NavIcon(Icons.bar_chart, true),
              label: 'Reports',
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon; final bool active;
  const _NavIcon(this.icon, this.active);
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    padding: EdgeInsets.symmetric(horizontal: active ? 14 : 0, vertical: 4),
    decoration: BoxDecoration(
      color: active ? AppTheme.primaryBg : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Icon(icon, size: 22),
  );
}
