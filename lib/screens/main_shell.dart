import 'package:flutter/material.dart';

import '../widgets/bottom_nav_dock.dart';
import 'ai_guide_chat_screen.dart';
import 'birth_details_screen.dart';
import 'cosmic_map_screen.dart';
import 'home_dashboard_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialTab = AppTab.home});

  final AppTab initialTab;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late AppTab current;

  @override
  void initState() {
    super.initState();
    current = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: current.index,
            children: [
              HomeDashboardScreen(
                onOpenMap: () => setState(() => current = AppTab.map),
                onOpenGuide: () => setState(() => current = AppTab.guide),
                onOpenProfile: () => setState(() => current = AppTab.profile),
              ),
              const CosmicMapScreen(),
              const AiGuideChatScreen(embedded: true),
              const BirthDetailsScreen(showBack: false),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomNavDock(
              current: current,
              onSelect: (tab) => setState(() => current = tab),
            ),
          ),
        ],
      ),
    );
  }
}
