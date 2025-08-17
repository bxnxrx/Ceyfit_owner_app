import 'package:flutter/material.dart';

// Import all your pages
import '../members_page.dart';
import '../add_member_page.dart';
import '../today_updates_page.dart';
import '../revenue_billing_page.dart';
import '../staff_management_page.dart';
import '../equipment_management_page.dart';
import '../sessions_page.dart';
import '../add_session_page.dart';
import '../chat_page.dart'; // Add chat page import

/// Centralized route management for the gym owner dashboard
class AppRoutes {
  /// Route constants
  static const String dashboard = 'dashboard';
  static const String todayUpdates = 'ongoingstats';
  static const String members = 'members';
  static const String billing = 'billing';
  static const String staff = 'staff';
  static const String equipment = 'equipment';
  static const String sessions =
      'sessions'; // Changed from 'classes' to 'sessions'
  static const String analytics = 'analytics'; // This will be the chat page
  static const String settings = 'settings';

  /// Get the appropriate page widget for a given route
  static Widget getPageForRoute(String route) {
    switch (route) {
      case dashboard:
        return const DashboardPage();

      case todayUpdates:
        return const TodayUpdatesPage();

      case members:
        return const MembersPage();

      case billing:
        return const RevenueBillingPage();

      case staff:
        return const StaffManagementPage();

      case equipment:
        return const EquipmentManagementPage();

      case sessions: // Updated to match sidebar
        return const SessionsPage();

      case analytics: // Chat page
        return const ChatPage();

      case settings:
        return const _PlaceholderPage(
          title: 'Settings',
          icon: '⚙️',
        );

      default:
        return const DashboardPage();
    }
  }

  /// Get page title for route (used in mobile header)
  static String getTitleForRoute(String route) {
    switch (route) {
      case dashboard:
        return 'Dashboard';
      case todayUpdates:
        return 'Today Updates';
      case members:
        return 'Members';
      case billing:
        return 'Revenue & Billing';
      case staff:
        return 'Staff Schedule';
      case equipment:
        return 'Equipment';
      case sessions: // Updated from 'classes'
        return 'Sessions';
      case analytics: // Chat page
        return 'Chat';
      case settings:
        return 'Settings';
      default:
        return 'Dashboard';
    }
  }

  /// Check if route requires special permissions or conditions
  static bool isRouteAccessible(String route,
      {Map<String, bool>? permissions}) {
    // Add any access control logic here
    // For now, all routes are accessible
    return true;
  }

  /// Get all available routes
  static List<String> getAllRoutes() {
    return [
      dashboard,
      todayUpdates,
      members,
      billing,
      staff,
      equipment,
      sessions, // Updated from 'classes'
      analytics,
      settings,
    ];
  }
}

/// Simple Dashboard Page
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width <= 768;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0c0c0c), Color(0xFF1a1a1a), Color(0xFF2d2d2d)],
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: isMobile ? 16 : 24,
          right: isMobile ? 16 : 24,
          top: isMobile ? 80 : 24,
          bottom: isMobile ? 16 : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Good morning, Owner! 👋',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: isMobile ? 24 : 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Here's your gym's performance overview for today",
              style: TextStyle(
                color: Colors.white70,
                fontSize: isMobile ? 16 : 17,
              ),
            ),
            const SizedBox(height: 32),

            // Stats Grid
            GridView.count(
              crossAxisCount: isMobile ? 2 : 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: isMobile ? 12 : 16,
              mainAxisSpacing: isMobile ? 12 : 16,
              children: [
                _StatsCard(
                  icon: '👥',
                  title: 'Total Members',
                  value: '342',
                  change: '+12 this month',
                ),
                _StatsCard(
                  icon: '🏃',
                  title: 'Active Today',
                  value: '87',
                  change: '+5% from yesterday',
                ),
                _StatsCard(
                  icon: '💰',
                  title: "Today's Revenue",
                  value: '\$2,450',
                  change: '+8% from yesterday',
                ),
                _StatsCard(
                  icon: '🆕',
                  title: 'New Signups',
                  value: '5',
                  change: '2 pending approval',
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Quick Actions
            Text(
              '🚀 Quick Actions',
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 18 : 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: isMobile ? 2 : 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: isMobile ? 12 : 16,
              mainAxisSpacing: isMobile ? 12 : 16,
              childAspectRatio: isMobile ? 1.5 : 2,
              children: [
                _QuickActionCard(
                  icon: '👥',
                  title: 'Add Member',
                  subtitle: 'Register new member',
                  onTap: () {
                    // Navigate to add member
                    print('Navigate to add member');
                  },
                ),
                _QuickActionCard(
                  icon: '🏋️‍♀️',
                  title: 'New Session',
                  subtitle: 'Create training session',
                  onTap: () {
                    // Navigate to add session
                    print('Navigate to add session');
                  },
                ),
                _QuickActionCard(
                  icon: '💰',
                  title: 'Payment',
                  subtitle: 'Process payment',
                  onTap: () {
                    // Navigate to payments
                    print('Navigate to payments');
                  },
                ),
                _QuickActionCard(
                  icon: '📊',
                  title: 'Reports',
                  subtitle: 'View analytics',
                  onTap: () {
                    // Navigate to analytics
                    print('Navigate to analytics');
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Overview Section
            const Text(
              '📊 Dashboard Overview',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(255, 255, 255, 0.03),
                border:
                    Border.all(color: const Color.fromRGBO(255, 255, 255, 0.1)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome to CeyFit Management System',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Use the sidebar to navigate between different sections:',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                  _OverviewItem('👥', 'Members',
                      'Manage member registrations, payments, and profiles'),
                  _OverviewItem('💰', 'Revenue',
                      'Track payments, billing, and financial reports'),
                  _OverviewItem(
                      '📅', 'Staff', 'Manage staff schedules and attendance'),
                  _OverviewItem('🏋️‍♀️', 'Sessions',
                      'Schedule and manage training sessions'),
                  _OverviewItem('⚙️', 'Equipment',
                      'Track equipment maintenance and status'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stats Card Widget
class _StatsCard extends StatelessWidget {
  final String icon;
  final String title;
  final String value;
  final String change;

  const _StatsCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.change,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.03),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.1)),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6b6b), Color(0xFFFeca57)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(icon, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text(
                '↗',
                style: TextStyle(color: Color(0xFF4ecdc4), fontSize: 12),
              ),
              const SizedBox(width: 4),
              Text(
                change,
                style: const TextStyle(
                  color: Color(0xFF4ecdc4),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Quick Action Card Widget
class _QuickActionCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color.fromRGBO(255, 255, 255, 0.03),
          border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.1)),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Overview Item Widget
class _OverviewItem extends StatelessWidget {
  final String icon;
  final String title;
  final String description;

  const _OverviewItem(this.icon, this.title, this.description);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder page widget for unimplemented routes
class _PlaceholderPage extends StatelessWidget {
  final String title;
  final String icon;

  const _PlaceholderPage({
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0c0c0c),
            Color(0xFF1a1a1a),
            Color(0xFF2d2d2d),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 28,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This admin panel is under construction',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(255, 255, 255, 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Coming Soon',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
