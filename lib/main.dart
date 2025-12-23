import 'package:flutter/material.dart';
import 'horizontal_bar.dart';
import 'launchpad_menu.dart';

void main() {
  runApp(const CursorHaloApp());
}

class CursorHaloApp extends StatelessWidget {
  const CursorHaloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CursorHalo Flutter Demo',
      theme: ThemeData.dark(),
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool showLaunchpad = false;

  final List<AppItem> sampleApps = [
    AppItem(id: 'chrome', icon: '🌐', name: 'Chrome'),
    AppItem(id: 'slack', icon: '💬', name: 'Slack'),
    AppItem(id: 'vscode', icon: '💻', name: 'VSCode'),
    AppItem(id: 'figma', icon: '🎨', name: 'Figma'),
    AppItem(id: 'notion', icon: '📝', name: 'Notion'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'CursorHalo Flutter Demo',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Click 🔍 to open launcher',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: HorizontalBar(
              onOpenControlCenter: () => print('Control Center'),
              onOpenStudio: () => print('Studio'),
              onSearch: () => setState(() => showLaunchpad = true),
            ),
          ),

          LaunchpadMenu(
            isOpen: showLaunchpad,
            apps: sampleApps,
            onClose: () => setState(() => showLaunchpad = false),
            onActionSelect: (id) {
              print('Selected: $id');
              setState(() => showLaunchpad = false);
            },
            onLaunchApp: (app) {
              print('Launch: ${app.name}');
              setState(() => showLaunchpad = false);
            },
          ),
        ],
      ),
    );
  }
}
