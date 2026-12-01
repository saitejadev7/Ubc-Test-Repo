import 'package:flutter/material.dart';
import '../core/constants/elly_data.dart';
import '../core/theme/app_colors.dart';
import '../widgets/primitives.dart';
import 'splash_screen.dart';
import 'pathway_screen.dart';
import 'sign_in_screen.dart';
import 'chat_screen.dart';
import 'hub_screen.dart';
import 'ecosystem_screen.dart';
import 'console/business_console_screen.dart';

enum AppScreen { splash, pathway, signin, chat, hub, ecosystem, console }

class MainShell extends StatefulWidget {
  final bool darkMode;
  final ValueChanged<bool> onToggleDarkMode;

  const MainShell({
    super.key,
    required this.darkMode,
    required this.onToggleDarkMode,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  AppScreen _currentScreen = AppScreen.splash;
  ConsoleTab _consoleTab = ConsoleTab.business;
  AppScreen _consoleReturn = AppScreen.hub;
  String _userName = 'Test User';
  int _unread = EllyData.initialNotifications.length;
  PanelData? _currentPanel;

  void _openConsole(AppScreen from) {
    setState(() {
      _currentPanel = null;
      _consoleReturn = from;
      _consoleTab = ConsoleTab.business;
      _currentScreen = AppScreen.console;
    });
  }

  void _openNotifications() {
    setState(() {
      _unread = 0;
    });

    final colors = ThemeColors(widget.darkMode);

    setState(() {
      _currentPanel = PanelData(
        title: 'Notifications',
        description: 'All caught up',
        child: Column(
          children: EllyData.initialNotifications.map((n) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border, width: 0.8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.title,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: colors.foreground,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          n.time,
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors(widget.darkMode);

    return ScrollConfiguration(
      behavior: const ScrollBehavior().copyWith(scrollbars: false),
      child: Scaffold(
        backgroundColor: colors.background,
        body: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            decoration: BoxDecoration(
              color: colors.frame,
              border: Border.symmetric(
                vertical: BorderSide(
                  color: colors.border,
                  width: 1,
                ),
              ),
            ),
            child: Stack(
              children: [
                AmbientBackground(isDark: widget.darkMode),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: _buildCurrentScreen(),
                ),

                // In-Frame Sliding Drawer (strictly aligned within the 440px phone container)
                if (_currentPanel != null)
                  InFrameDrawer(
                    data: _currentPanel!,
                    onClose: () => setState(() => _currentPanel = null),
                    isDark: widget.darkMode,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_currentScreen) {
      case AppScreen.splash:
        return SplashScreen(
          key: const ValueKey('splash'),
          onDone: () => setState(() => _currentScreen = AppScreen.pathway),
        );
      case AppScreen.pathway:
        return PathwayScreen(
          key: const ValueKey('pathway'),
          isDark: widget.darkMode,
          onSelectUser: () => setState(() => _currentScreen = AppScreen.signin),
        );
      case AppScreen.signin:
        return SignInScreen(
          key: const ValueKey('signin'),
          isDark: widget.darkMode,
          onBack: () => setState(() => _currentScreen = AppScreen.pathway),
          onSignIn: (name) => setState(() {
            _userName = name;
            _currentScreen = AppScreen.chat;
          }),
        );
      case AppScreen.chat:
        return ChatScreen(
          key: const ValueKey('chat'),
          isDark: widget.darkMode,
          onOpenHub: () => setState(() => _currentScreen = AppScreen.hub),
          onOpenEcosystem: () => setState(() => _currentScreen = AppScreen.ecosystem),
        );
      case AppScreen.hub:
        return HubScreen(
          key: const ValueKey('hub'),
          userName: _userName,
          darkMode: widget.darkMode,
          onToggleDark: widget.onToggleDarkMode,
          onBack: () => setState(() => _currentScreen = AppScreen.chat),
          onOpenConsole: () => _openConsole(AppScreen.hub),
          onOpenNotifications: _openNotifications,
          onShowPanel: (panel) => setState(() => _currentPanel = panel),
          onSignOut: () => setState(() {
            _unread = EllyData.initialNotifications.length;
            _currentScreen = AppScreen.pathway;
          }),
        );
      case AppScreen.ecosystem:
        return EcosystemScreen(
          key: const ValueKey('ecosystem'),
          isDark: widget.darkMode,
          onBack: () => setState(() => _currentScreen = AppScreen.chat),
          onOpenConsole: () => _openConsole(AppScreen.ecosystem),
          onShowPanel: (panel) => setState(() => _currentPanel = panel),
        );
      case AppScreen.console:
        return BusinessConsoleScreen(
          key: const ValueKey('console'),
          initialTab: _consoleTab,
          isDark: widget.darkMode,
          onBack: () => setState(() => _currentScreen = _consoleReturn),
          unreadNotifications: _unread,
          onOpenNotifications: _openNotifications,
          onShowPanel: (panel) => setState(() => _currentPanel = panel),
        );
    }
  }
}
