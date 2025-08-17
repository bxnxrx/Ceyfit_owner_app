import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Menu item model
class MenuItem {
  final String icon;
  final String label;
  final String route;

  const MenuItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}

// Theme styles for sidebar
class SidebarTheme {
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Gradient activeBgGradient;
  final Color sidebarBg;
  final Color overlay;

  const SidebarTheme({
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.activeBgGradient,
    required this.sidebarBg,
    required this.overlay,
  });

  // Default dark theme
  static const SidebarTheme dark = SidebarTheme(
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color.fromRGBO(255, 255, 255, 0.7),
    border: Color.fromRGBO(255, 255, 255, 0.1),
    activeBgGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF6b6b), Color(0xFFFeca57)],
    ),
    sidebarBg: Color.fromRGBO(15, 23, 42, 0.95),
    overlay: Color.fromRGBO(0, 0, 0, 0.5),
  );
}

// Default menu items
class DefaultMenuItems {
  static const List<MenuItem> gymOwner = [
    MenuItem(icon: '📊', label: 'Dashboard', route: 'dashboard'),
    MenuItem(icon: '📈', label: 'Today Updates', route: 'ongoingstats'),
    MenuItem(icon: '👥', label: 'Member Management', route: 'members'),
    MenuItem(icon: '💰', label: 'Revenue & Billing', route: 'billing'),
    MenuItem(icon: '📅', label: 'Staff Management', route: 'staff'),
    MenuItem(icon: '⚙️', label: 'Equipment', route: 'equipment'),
    MenuItem(
        icon: '🏋️',
        label: 'Sessions',
        route: 'sessions'), // Changed from 'Classes' to 'Sessions'
    MenuItem(icon: '💬', label: 'Chat', route: 'analytics'),
    MenuItem(icon: '⚙️', label: 'Settings', route: 'settings'),
  ];
}

// Main Sidebar Widget
class Sidebar extends StatelessWidget {
  final SidebarTheme theme;
  final List<MenuItem> menuItems;
  final String activeRoute;
  final bool isMobile;
  final bool sidebarCollapsed;
  final bool mobileMenuOpen;
  final void Function(String route) onItemTap;
  final VoidCallback onToggleTap;
  final String? appTitle;
  final String? appSubtitle;
  final String? logoEmoji;

  const Sidebar({
    super.key,
    required this.theme,
    required this.menuItems,
    required this.activeRoute,
    required this.isMobile,
    required this.sidebarCollapsed,
    required this.mobileMenuOpen,
    required this.onItemTap,
    required this.onToggleTap,
    this.appTitle = 'CeyFit',
    this.appSubtitle = 'CeyFit by CeyNode',
    this.logoEmoji = '🏋️',
  });

  @override
  Widget build(BuildContext context) {
    final width = isMobile ? 280.0 : (sidebarCollapsed ? 80.0 : 280.0);

    final sidebar = Align(
      alignment: Alignment.centerLeft,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
        width: width,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          color: theme.sidebarBg,
          border: Border(right: BorderSide(color: theme.border)),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 16)],
        ),
        child: Column(
          children: [
            // Header
            _SidebarHeader(
              theme: theme,
              isMobile: isMobile,
              sidebarCollapsed: sidebarCollapsed,
              onToggleTap: onToggleTap,
              appTitle: appTitle!,
              appSubtitle: appSubtitle!,
              logoEmoji: logoEmoji!,
            ),
            // Menu
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: menuItems.length,
                itemBuilder: (context, i) {
                  final item = menuItems[i];
                  final bool isActive = item.route == activeRoute;
                  return SidebarItem(
                    item: item,
                    theme: theme,
                    isActive: isActive,
                    collapsed: (!isMobile && sidebarCollapsed),
                    onTap: () => onItemTap(item.route),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (!isMobile) return sidebar;

    // Mobile: overlay + slide in/out
    return Stack(
      children: [
        // dim overlay
        IgnorePointer(
          ignoring: !mobileMenuOpen,
          child: AnimatedOpacity(
            opacity: mobileMenuOpen ? 1 : 0,
            duration: const Duration(milliseconds: 250),
            child: Container(color: theme.overlay),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
          left: mobileMenuOpen ? 0 : -280,
          top: 0,
          bottom: 0,
          child: sidebar,
        ),
      ],
    );
  }
}

// Sidebar Header Component
class _SidebarHeader extends StatelessWidget {
  final SidebarTheme theme;
  final bool isMobile;
  final bool sidebarCollapsed;
  final VoidCallback onToggleTap;
  final String appTitle;
  final String appSubtitle;
  final String logoEmoji;

  const _SidebarHeader({
    required this.theme,
    required this.isMobile,
    required this.sidebarCollapsed,
    required this.onToggleTap,
    required this.appTitle,
    required this.appSubtitle,
    required this.logoEmoji,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: theme.activeBgGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(logoEmoji, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedOpacity(
                  opacity: (!isMobile && sidebarCollapsed) ? 0 : 1,
                  duration: const Duration(milliseconds: 250),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(appTitle,
                          style: TextStyle(
                              color: theme.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 18)),
                      Text(appSubtitle,
                          style: TextStyle(
                              color: theme.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          Positioned(
            right: isMobile ? 0 : -15,
            top: isMobile ? 5 : 6,
            child: CircleIconButton(
              title: isMobile
                  ? 'Close'
                  : (sidebarCollapsed ? 'Expand' : 'Collapse'),
              gradient: theme.activeBgGradient,
              onTap: onToggleTap,
              child: Text(
                isMobile ? '✕' : (sidebarCollapsed ? '▶' : '◀'),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
    );
  }
}

// Sidebar Item Component
class SidebarItem extends StatefulWidget {
  final MenuItem item;
  final SidebarTheme theme;
  final bool isActive;
  final bool collapsed;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.item,
    required this.theme,
    required this.isActive,
    required this.collapsed,
    required this.onTap,
  });

  @override
  State<SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<SidebarItem> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.isActive
        ? widget.theme.activeBgGradient
        : (hovering
            ? const LinearGradient(colors: [
                Color.fromRGBO(255, 255, 255, 0.1),
                Color.fromRGBO(255, 255, 255, 0.1)
              ])
            : null);

    final child = Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        gradient: bg,
        borderRadius: BorderRadius.circular(12),
        boxShadow: widget.isActive
            ? const [
                BoxShadow(
                    color: Color.fromRGBO(255, 107, 107, 0.3),
                    blurRadius: 15,
                    offset: Offset(0, 4))
              ]
            : null,
      ),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(12),
        onHover: (h) {
          if (!kIsWeb) return;
          setState(() => hovering = h);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.collapsed ? 16 : 20,
            vertical: 14,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: Center(
                  child: Text(widget.item.icon,
                      style: const TextStyle(fontSize: 18)),
                ),
              ),
              if (!widget.collapsed) const SizedBox(width: 12),
              if (!widget.collapsed)
                Expanded(
                  child: Text(
                    widget.item.label,
                    style: TextStyle(
                      color: widget.isActive
                          ? Colors.white
                          : widget.theme.textSecondary,
                      fontWeight: FontWeight.w500,
                      fontSize: 14.5,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    // Tooltip when collapsed (desktop)
    if (widget.collapsed) {
      return Tooltip(message: widget.item.label, child: child);
    }
    return child;
  }
}

// Circle Icon Button Component
class CircleIconButton extends StatelessWidget {
  final String title;
  final Gradient gradient;
  final VoidCallback onTap;
  final Widget child;

  const CircleIconButton({
    super.key,
    required this.title,
    required this.gradient,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Ink(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              gradient: gradient,
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                    color: Colors.black26, blurRadius: 12, offset: Offset(0, 4))
              ],
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
