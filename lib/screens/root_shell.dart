import 'package:flutter/material.dart';

import 'chapters_screen.dart';
import 'course_dashboard_screen.dart';
import 'settings_screen.dart';
import 'weak_topics_screen.dart';

/// Hosts the four "home" tabs behind a bottom navigation bar. Detail and
/// quiz screens are pushed full-screen on top of this shell via the root
/// Navigator, so the tab bar naturally disappears while studying/quizzing.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _tabs = [
    CourseDashboardScreen(),
    ChaptersScreen(),
    WeakTopicsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard_rounded), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'Chapters'),
          NavigationDestination(icon: Icon(Icons.trending_down_rounded), selectedIcon: Icon(Icons.trending_down_rounded), label: 'Weak Topics'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: 'Settings'),
        ],
      ),
    );
  }
}
