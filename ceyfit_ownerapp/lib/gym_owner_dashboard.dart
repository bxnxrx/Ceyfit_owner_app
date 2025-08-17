import 'dart:ui';
import 'package:flutter/material.dart';

// Import widgets
import 'widgets/sidebar.dart';
import 'widgets/mobile_header.dart';

// Import route manager
import 'routes/app_routes.dart';

class GymOwnerDashboard extends StatefulWidget {
  const GymOwnerDashboard({super.key});

  @override
  State<GymOwnerDashboard> createState() => _GymOwnerDashboardState();
}

class _GymOwnerDashboardState extends State<GymOwnerDashboard> {
  // --- Routing state ---
  String activeRoute = 'dashboard';
  bool sidebarCollapsed = false;
  bool mobileMenuOpen = false;

  // --- Responsive ---
  bool get isMobile {
    final w = MediaQuery.of(context).size.width;
    return w <= 768;
  }

  // --- Theme ---
  static const currentTheme = SidebarTheme.dark;

  // Actions
  void _handleNavigation(String route) {
    setState(() => activeRoute = route);
  }

  void _toggleSidebar() {
    setState(() => sidebarCollapsed = !sidebarCollapsed);
  }

  void _toggleMobileMenu() {
    setState(() => mobileMenuOpen = !mobileMenuOpen);
  }

  @override
  Widget build(BuildContext context) {
    final double drawerWidth = isMobile ? 280 : (sidebarCollapsed ? 80 : 280);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Main content area
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
            margin: EdgeInsets.only(left: isMobile ? 0 : drawerWidth),
            child: Column(
              children: [
                if (isMobile)
                  MobileHeader(
                    activeRoute: activeRoute,
                    theme: currentTheme,
                    onMenuTap: _toggleMobileMenu,
                  ),
                Expanded(
                  child: _RenderedContent(
                    activeRoute: activeRoute,
                    isMobile: isMobile,
                  ),
                ),
              ],
            ),
          ),

          // Sidebar
          Sidebar(
            theme: currentTheme,
            menuItems: DefaultMenuItems.gymOwner,
            activeRoute: activeRoute,
            isMobile: isMobile,
            sidebarCollapsed: sidebarCollapsed,
            mobileMenuOpen: mobileMenuOpen,
            onItemTap: (route) {
              _handleNavigation(route);
              if (isMobile) _toggleMobileMenu();
            },
            onToggleTap: () {
              if (isMobile) {
                _toggleMobileMenu();
              } else {
                _toggleSidebar();
              }
            },
            appTitle: 'CeyFit',
            appSubtitle: 'CeyFit by CeyNode',
            logoEmoji: '🏋️',
          ),
        ],
      ),
    );
  }
}

/* ========================= CONTENT ROUTER ========================= */

class _RenderedContent extends StatefulWidget {
  final String activeRoute;
  final bool isMobile;

  const _RenderedContent({
    required this.activeRoute,
    required this.isMobile,
  });

  @override
  State<_RenderedContent> createState() => _RenderedContentState();
}

class _RenderedContentState extends State<_RenderedContent> {
  bool contentVisible = false;

  @override
  void initState() {
    super.initState();
    contentVisible = true;
  }

  @override
  void didUpdateWidget(covariant _RenderedContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeRoute != widget.activeRoute) {
      setState(() => contentVisible = false);
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) setState(() => contentVisible = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use the route manager to get the correct page
    Widget child = AppRoutes.getPageForRoute(widget.activeRoute);

    return AnimatedOpacity(
      opacity: contentVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: child,
    );
  }
}
