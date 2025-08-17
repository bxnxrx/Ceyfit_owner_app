import 'package:flutter/material.dart';
import 'sidebar.dart';

class MobileHeader extends StatelessWidget {
  final String activeRoute;
  final SidebarTheme theme;
  final VoidCallback onMenuTap;
  final Map<String, String>? customRouteTitles;

  const MobileHeader({
    super.key,
    required this.activeRoute,
    required this.theme,
    required this.onMenuTap,
    this.customRouteTitles,
  });

  String _titleFor(String route) {
    // Check custom titles first
    if (customRouteTitles != null && customRouteTitles!.containsKey(route)) {
      return customRouteTitles![route]!;
    }

    // Default titles
    const map = {
      'dashboard': 'Dashboard',
      'ongoingstats': 'Today Updates',
      'members': 'Members',
      'billing': 'Revenue & Billing',
      'staff': 'Staff Schedule',
      'equipment': 'Equipment',
      'classes': 'Classes',
      'analytics': 'Chat',
      'settings': 'Settings',
    };
    return map[route] ?? 'Dashboard';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: theme.sidebarBg,
        border: Border(bottom: BorderSide(color: theme.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            const SizedBox(width: 12),
            CircleIconButton(
              title: 'Menu',
              gradient: theme.activeBgGradient,
              onTap: onMenuTap,
              child: const Icon(Icons.menu, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _titleFor(activeRoute),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: theme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 17),
              ),
            ),
            const SizedBox(width: 42), // placeholder to balance the menu btn
          ],
        ),
      ),
    );
  }
}
