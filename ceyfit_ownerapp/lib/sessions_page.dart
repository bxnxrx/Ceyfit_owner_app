import 'dart:ui';
import 'package:flutter/material.dart';
import 'add_session_page.dart';

class SessionsPage extends StatefulWidget {
  const SessionsPage({super.key});

  @override
  State<SessionsPage> createState() => _SessionsPageState();
}

class _SessionsPageState extends State<SessionsPage>
    with TickerProviderStateMixin {
  String searchTerm = '';
  List<GymSession> filteredSessions = [];
  bool isVisible = false;
  bool isMobile = false;
  String viewMode = 'cards'; // 'table' or 'cards'
  String density = 'comfortable'; // 'compact' or 'comfortable'
  List<String> selectedStatuses = ['All'];
  List<String> selectedIds = [];
  GymSession? selectedSession;
  String dateRange = 'today';
  String selectedCoach = '';

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Mock Data
  final List<GymSession> mockSessions = [
    GymSession(
      id: 'SES-001',
      name: 'HIIT Blast',
      category: 'Cardio',
      coach: 'Ava Thompson',
      membersEnrolled: 18,
      capacity: 24,
      location: 'Studio A',
      date: DateTime(2025, 8, 20),
      startTime: const TimeOfDay(hour: 6, minute: 30),
      endTime: const TimeOfDay(hour: 7, minute: 15),
      difficulty: 'Intermediate',
      status: 'Open',
      notes: 'Bring water & towel',
    ),
    GymSession(
      id: 'SES-002',
      name: 'Power Yoga Flow',
      category: 'Yoga',
      coach: 'Marcus Chen',
      membersEnrolled: 22,
      capacity: 25,
      location: 'Studio B',
      date: DateTime(2025, 8, 20),
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 0),
      difficulty: 'Advanced',
      status: 'Filling Fast',
      notes: 'Yoga mats provided',
    ),
    GymSession(
      id: 'SES-003',
      name: 'Strength Training',
      category: 'Strength',
      coach: 'Jake Wilson',
      membersEnrolled: 16,
      capacity: 16,
      location: 'Weight Room',
      date: DateTime(2025, 8, 20),
      startTime: const TimeOfDay(hour: 10, minute: 0),
      endTime: const TimeOfDay(hour: 11, minute: 0),
      difficulty: 'Beginner',
      status: 'Full',
      notes: 'Perfect for beginners',
    ),
    GymSession(
      id: 'SES-004',
      name: 'Spin Cycle',
      category: 'Cycling',
      coach: 'Sarah Davis',
      membersEnrolled: 0,
      capacity: 20,
      location: 'Cycling Studio',
      date: DateTime(2025, 8, 20),
      startTime: const TimeOfDay(hour: 12, minute: 0),
      endTime: const TimeOfDay(hour: 12, minute: 45),
      difficulty: 'Intermediate',
      status: 'Cancelled',
      notes: 'Session cancelled due to equipment maintenance',
    ),
    GymSession(
      id: 'SES-005',
      name: 'CrossFit WOD',
      category: 'CrossFit',
      coach: 'Ryan Martinez',
      membersEnrolled: 12,
      capacity: 15,
      location: 'CrossFit Box',
      date: DateTime(2025, 8, 20),
      startTime: const TimeOfDay(hour: 17, minute: 30),
      endTime: const TimeOfDay(hour: 18, minute: 30),
      difficulty: 'Advanced',
      status: 'Open',
      notes: 'Workout of the day',
    ),
    GymSession(
      id: 'SES-006',
      name: 'Pilates Core',
      category: 'Pilates',
      coach: 'Emma Rodriguez',
      membersEnrolled: 14,
      capacity: 18,
      location: 'Studio C',
      date: DateTime(2025, 8, 20),
      startTime: const TimeOfDay(hour: 19, minute: 0),
      endTime: const TimeOfDay(hour: 20, minute: 0),
      difficulty: 'Beginner',
      status: 'Open',
      notes: 'Focus on core strength',
    ),
    GymSession(
      id: 'SES-007',
      name: 'Recovery Stretching',
      category: 'Recovery',
      coach: 'Lisa Park',
      membersEnrolled: 8,
      capacity: 12,
      location: 'Wellness Room',
      date: DateTime(2025, 8, 21),
      startTime: const TimeOfDay(hour: 7, minute: 0),
      endTime: const TimeOfDay(hour: 7, minute: 45),
      difficulty: 'Beginner',
      status: 'Open',
      notes: 'Gentle recovery session',
    ),
    GymSession(
      id: 'SES-008',
      name: 'Morning Yoga',
      category: 'Yoga',
      coach: 'David Kim',
      membersEnrolled: 20,
      capacity: 20,
      location: 'Studio A',
      date: DateTime(2025, 8, 19),
      startTime: const TimeOfDay(hour: 9, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 0),
      difficulty: 'Intermediate',
      status: 'Completed',
      notes: 'Energizing morning flow',
    ),
  ];

  @override
  void initState() {
    super.initState();
    filteredSessions = mockSessions;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    Future.delayed(const Duration(milliseconds: 100), () {
      setState(() => isVisible = true);
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.of(context).size.width;
    final newIsMobile = width <= 768;
    if (newIsMobile != isMobile) {
      setState(() {
        isMobile = newIsMobile;
        if (isMobile && viewMode == 'table') {
          viewMode = 'cards';
        }
      });
    }
  }

  void _filterSessions(String query) {
    setState(() {
      searchTerm = query;
      _applyFilters();
    });
  }

  void _applyFilters() {
    filteredSessions = mockSessions.where((session) {
      // Text filter
      if (searchTerm.isNotEmpty) {
        final searchLower = searchTerm.toLowerCase();
        if (!session.name.toLowerCase().contains(searchLower) &&
            !session.coach.toLowerCase().contains(searchLower) &&
            !session.notes.toLowerCase().contains(searchLower)) {
          return false;
        }
      }

      // Date filter
      final today = DateTime(2025, 8, 20);
      final tomorrow = DateTime(2025, 8, 21);
      if (dateRange == 'today' && !_isSameDay(session.date, today))
        return false;
      if (dateRange == 'tomorrow' && !_isSameDay(session.date, tomorrow))
        return false;

      // Coach filter
      if (selectedCoach.isNotEmpty && session.coach != selectedCoach)
        return false;

      // Status filter
      if (!selectedStatuses.contains('All') &&
          !selectedStatuses.contains(session.status)) {
        return false;
      }

      return true;
    }).toList();
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Open':
        return const Color(0xFF4ecdc4);
      case 'Filling Fast':
        return const Color(0xFFfeca57);
      case 'Full':
        return const Color(0xFFff6b6b);
      case 'Cancelled':
        return Colors.white38;
      case 'Completed':
        return const Color(0xFF4ecdc4);
      default:
        return const Color(0xFF4ecdc4);
    }
  }

  Color _getProgressColor(int percent, String status) {
    if (status == 'Cancelled') return Colors.white38;
    if (percent < 60) return const Color(0xFF4ecdc4);
    if (percent < 90) return const Color(0xFFfeca57);
    return const Color(0xFFff6b6b);
  }

  int _getCapacityPercent(int enrolled, int capacity) {
    if (capacity == 0) return 0;
    return ((enrolled / capacity) * 100).round();
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour == 0 ? 12 : hour}:${time.minute.toString().padLeft(2, '0')} $period';
  }

  void _toggleStatusFilter(String status) {
    setState(() {
      if (status == 'All') {
        selectedStatuses = ['All'];
      } else {
        if (selectedStatuses.contains('All')) {
          selectedStatuses = [status];
        } else if (selectedStatuses.contains(status)) {
          selectedStatuses.remove(status);
          if (selectedStatuses.isEmpty) {
            selectedStatuses = ['All'];
          }
        } else {
          selectedStatuses.add(status);
        }
      }
      _applyFilters();
    });
  }

  void _toggleSessionSelection(String id) {
    setState(() {
      if (selectedIds.contains(id)) {
        selectedIds.remove(id);
      } else {
        selectedIds.add(id);
      }
    });
  }

  List<String> get uniqueCoaches {
    return mockSessions.map((s) => s.coach).toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0c0c0c), Color(0xFF1a1a1a), Color(0xFF2d2d2d)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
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
                SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '🏋️‍♀️ Sessions Management',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: isMobile ? 24 : 28,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Schedule, capacity, and session management',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: isMobile ? 16 : 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Controls Bar
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    padding: EdgeInsets.all(isMobile ? 12 : 20),
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(255, 255, 255, 0.03),
                      borderRadius: BorderRadius.circular(isMobile ? 12 : 20),
                      border: Border.all(
                        color: const Color.fromRGBO(255, 255, 255, 0.1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Search Bar
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: const Color.fromRGBO(255, 255, 255, 0.06),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color.fromRGBO(255, 255, 255, 0.1),
                            ),
                          ),
                          child: TextField(
                            onChanged: _filterSessions,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Search sessions, coaches, notes...',
                              hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(0.5)),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.white.withOpacity(0.7),
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 16 : 20,
                                vertical: isMobile ? 14 : 16,
                              ),
                            ),
                          ),
                        ),

                        // Filter Controls
                        if (!isMobile) ...[
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: dateRange,
                                  onChanged: (value) {
                                    setState(() {
                                      dateRange = value!;
                                      _applyFilters();
                                    });
                                  },
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: const Color.fromRGBO(
                                        255, 255, 255, 0.06),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color:
                                            Color.fromRGBO(255, 255, 255, 0.1),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color:
                                            Color.fromRGBO(255, 255, 255, 0.1),
                                      ),
                                    ),
                                  ),
                                  dropdownColor: const Color(0xFF1a1a1a),
                                  style: const TextStyle(color: Colors.white),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'today', child: Text('Today')),
                                    DropdownMenuItem(
                                        value: 'tomorrow',
                                        child: Text('Tomorrow')),
                                    DropdownMenuItem(
                                        value: 'week',
                                        child: Text('This Week')),
                                    DropdownMenuItem(
                                        value: 'all', child: Text('All Dates')),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: selectedCoach.isEmpty
                                      ? null
                                      : selectedCoach,
                                  onChanged: (value) {
                                    setState(() {
                                      selectedCoach = value ?? '';
                                      _applyFilters();
                                    });
                                  },
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: const Color.fromRGBO(
                                        255, 255, 255, 0.06),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color:
                                            Color.fromRGBO(255, 255, 255, 0.1),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color:
                                            Color.fromRGBO(255, 255, 255, 0.1),
                                      ),
                                    ),
                                  ),
                                  dropdownColor: const Color(0xFF1a1a1a),
                                  style: const TextStyle(color: Colors.white),
                                  hint: const Text('All Coaches',
                                      style: TextStyle(color: Colors.white70)),
                                  items: [
                                    const DropdownMenuItem(
                                        value: '', child: Text('All Coaches')),
                                    ...uniqueCoaches.map((coach) =>
                                        DropdownMenuItem(
                                            value: coach, child: Text(coach))),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              ElevatedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    density = density == 'compact'
                                        ? 'comfortable'
                                        : 'compact';
                                  });
                                },
                                icon: Icon(density == 'compact'
                                    ? Icons.view_compact
                                    : Icons.view_comfortable),
                                label: Text(density == 'compact'
                                    ? 'Compact'
                                    : 'Comfortable'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color.fromRGBO(255, 255, 255, 0.06),
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color.fromRGBO(255, 255, 255, 0.1),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const AddSessionPage(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('New Session'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4facfe),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          // Mobile controls
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      density = density == 'compact'
                                          ? 'comfortable'
                                          : 'compact';
                                    });
                                  },
                                  icon: Icon(density == 'compact'
                                      ? Icons.view_compact
                                      : Icons.view_comfortable),
                                  label: Text(density == 'compact'
                                      ? 'Compact'
                                      : 'Comfortable'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromRGBO(
                                        255, 255, 255, 0.06),
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: Color.fromRGBO(255, 255, 255, 0.1),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const AddSessionPage(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text('New Session'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF4facfe),
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Status Filters
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'All',
                      'Open',
                      'Filling Fast',
                      'Full',
                      'Cancelled',
                      'Completed'
                    ]
                        .map((status) => FilterChip(
                              label: Text(status),
                              selected: selectedStatuses.contains(status),
                              onSelected: (_) => _toggleStatusFilter(status),
                              backgroundColor:
                                  const Color.fromRGBO(255, 255, 255, 0.06),
                              selectedColor: _getStatusColor(
                                  status == 'All' ? 'Open' : status),
                              labelStyle: TextStyle(
                                color: selectedStatuses.contains(status)
                                    ? Colors.white
                                    : Colors.white70,
                                fontSize: 12,
                              ),
                              side: BorderSide(
                                color: selectedStatuses.contains(status)
                                    ? Colors.transparent
                                    : const Color.fromRGBO(255, 255, 255, 0.1),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 24),

                // Sessions Grid
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: filteredSessions.isEmpty
                      ? _buildEmptyState()
                      : _buildSessionsGrid(),
                ),
              ],
            ),
          ),
        ),
        // Floating bulk actions
        floatingActionButton: selectedIds.isNotEmpty
            ? Container(
                margin: EdgeInsets.only(bottom: isMobile ? 80 : 0),
                child: FloatingActionButton.extended(
                  onPressed: () => _showBulkActionsDialog(),
                  backgroundColor: const Color(0xFF4facfe),
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: Text('${selectedIds.length} selected',
                      style: const TextStyle(color: Colors.white)),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const Text('🏃‍♀️', style: TextStyle(fontSize: 80)),
          const SizedBox(height: 16),
          const Text(
            'No sessions found',
            style: TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try adjusting your filters or create a new session',
            style: TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                searchTerm = '';
                dateRange = 'today';
                selectedCoach = '';
                selectedStatuses = ['All'];
                _applyFilters();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromRGBO(255, 255, 255, 0.06),
              foregroundColor: Colors.white,
              side: const BorderSide(
                color: Color.fromRGBO(255, 255, 255, 0.1),
              ),
            ),
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 2,
        crossAxisSpacing: density == 'compact' ? 12 : 16,
        mainAxisSpacing: density == 'compact' ? 12 : 16,
        childAspectRatio: isMobile
            ? (density == 'compact' ? 0.9 : 0.75) // Much taller for mobile
            : (density == 'compact' ? 1.0 : 0.8), // Much taller for desktop
      ),
      itemCount: filteredSessions.length,
      itemBuilder: (context, index) {
        final session = filteredSessions[index];
        return _buildSessionCard(session, index);
      },
    );
  }

  Widget _buildSessionCard(GymSession session, int index) {
    final capacityPercent =
        _getCapacityPercent(session.membersEnrolled, session.capacity);
    final isSelected = selectedIds.contains(session.id);
    final isCompleted = session.status == 'Completed';
    final isCancelled = session.status == 'Cancelled';

    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + (index * 50)),
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          color: const Color.fromRGBO(255, 255, 255, 0.03),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF4ecdc4)
                : const Color.fromRGBO(255, 255, 255, 0.1),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(isMobile ? 12 : 20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isMobile ? 12 : 20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: EdgeInsets.all(density == 'compact'
                  ? (isMobile ? 12 : 16)
                  : (isMobile ? 16 : 20)),
              decoration: const BoxDecoration(
                color: Colors.transparent,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with selection and status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: isSelected,
                                  onChanged: (_) =>
                                      _toggleSessionSelection(session.id),
                                  activeColor: const Color(0xFF4ecdc4),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                Expanded(
                                  child: Text(
                                    session.name,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: isMobile ? 16 : 18,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(session.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          session.status.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Session details grid
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildDetailItem(
                                'TIME',
                                '${_formatTime(session.startTime)}–${_formatTime(session.endTime)}',
                              ),
                            ),
                            Expanded(
                              child: _buildDetailItem('COACH', session.coach),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: _buildDetailItem(
                                'DATE',
                                '${session.date.month}/${session.date.day}',
                              ),
                            ),
                            Expanded(
                              child: _buildDetailItem(
                                  'LOCATION', session.location),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: _buildDetailItem(
                                  'CATEGORY', session.category),
                            ),
                            Expanded(
                              child: _buildDetailItem(
                                  'DIFFICULTY', session.difficulty),
                            ),
                          ],
                        ),

                        const Spacer(),

                        // Capacity progress
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Capacity',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Text(
                                  '${session.membersEnrolled}/${session.capacity} ($capacityPercent%)',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: const Color.fromRGBO(255, 255, 255, 0.1),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: session.status == 'Cancelled'
                                      ? 0
                                      : capacityPercent / 100,
                                  backgroundColor: Colors.transparent,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    _getProgressColor(
                                        capacityPercent, session.status),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Notes
                        if (session.notes.isNotEmpty) ...[
                          Text(
                            session.notes,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Action buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  // Edit session
                                  print('Edit session ${session.id}');
                                },
                                icon: const Icon(Icons.edit, size: 16),
                                label: const Text('Edit'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color.fromRGBO(255, 255, 255, 0.06),
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color.fromRGBO(255, 255, 255, 0.1),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: isMobile ? 12 : 8,
                                    horizontal: 16,
                                  ),
                                  textStyle:
                                      TextStyle(fontSize: isMobile ? 12 : 13),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: isCancelled
                                    ? null
                                    : () {
                                        setState(() {
                                          selectedSession = session;
                                        });
                                        _showSessionManagementDrawer();
                                      },
                                icon: const Icon(Icons.group, size: 16),
                                label: const Text('Manage'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isCancelled
                                      ? Colors.grey.withOpacity(0.3)
                                      : const Color(0xFF667eea),
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    vertical: isMobile ? 12 : 8,
                                    horizontal: 16,
                                  ),
                                  textStyle:
                                      TextStyle(fontSize: isMobile ? 12 : 13),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  void _showBulkActionsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: Text(
          'Bulk Actions (${selectedIds.length} sessions)',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.cancel, color: Color(0xFFff6b6b)),
              title: const Text('Cancel Sessions',
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _bulkAction('cancel');
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle, color: Color(0xFF4ecdc4)),
              title: const Text('Mark Completed',
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _bulkAction('complete');
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline, color: Colors.white70),
              title: const Text('Change Coach',
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _bulkAction('changeCoach');
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy, color: Colors.white70),
              title: const Text('Duplicate',
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _bulkAction('duplicate');
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  void _bulkAction(String action) {
    print('Bulk action: $action on sessions: $selectedIds');
    setState(() {
      selectedIds.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Applied $action to selected sessions'),
        backgroundColor: const Color(0xFF4ecdc4),
      ),
    );
  }

  void _showSessionManagementDrawer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1a1a1a),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white38,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Manage: ${selectedSession?.name ?? "Session"}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 18 : 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          selectedSession = null;
                        });
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                if (selectedSession != null) ...[
                  // Session Overview
                  _buildManagementCard(
                    'Session Overview',
                    Column(
                      children: [
                        _buildOverviewItem('Coach', selectedSession!.coach),
                        _buildOverviewItem(
                          'Time',
                          '${_formatTime(selectedSession!.startTime)} - ${_formatTime(selectedSession!.endTime)}',
                        ),
                        _buildOverviewItem(
                            'Location', selectedSession!.location),
                        _buildOverviewItem(
                            'Category', selectedSession!.category),
                        _buildOverviewItem(
                            'Difficulty', selectedSession!.difficulty),
                      ],
                    ),
                  ),

                  // Capacity Management
                  _buildManagementCard(
                    'Capacity Management',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Maximum Capacity:',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 14),
                            ),
                            const Spacer(),
                            SizedBox(
                              width: 80,
                              child: TextField(
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color.fromRGBO(255, 255, 255, 0.1),
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                ),
                                controller: TextEditingController(
                                  text: selectedSession!.capacity.toString(),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Current enrollment: ${selectedSession!.membersEnrolled}/${selectedSession!.capacity} (${_getCapacityPercent(selectedSession!.membersEnrolled, selectedSession!.capacity)}%)',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),

                  // Member Roster
                  _buildManagementCard(
                    'Member Roster',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${selectedSession!.membersEnrolled} members enrolled',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color.fromRGBO(255, 255, 255, 0.1),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListView.builder(
                            itemCount: selectedSession!.membersEnrolled,
                            itemBuilder: (context, index) => ListTile(
                              title: Text(
                                'Member ${index + 1}',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 13),
                              ),
                              trailing: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFF4ecdc4).withOpacity(0.2),
                                  foregroundColor: const Color(0xFF4ecdc4),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                ),
                                child: const Text('Check-in',
                                    style: TextStyle(fontSize: 11)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Quick Actions
                  _buildManagementCard(
                    'Quick Actions',
                    Column(
                      children: [
                        _buildActionButton(
                          '📧 Message All Members',
                          () => print('Message members'),
                        ),
                        const SizedBox(height: 8),
                        _buildActionButton(
                          '📋 Duplicate Session',
                          () => print('Duplicate session'),
                        ),
                        const SizedBox(height: 8),
                        _buildActionButton(
                          '❌ Cancel Session',
                          () => print('Cancel session'),
                          color: const Color(0xFFff6b6b),
                        ),
                        const SizedBox(height: 8),
                        _buildActionButton(
                          '✅ Mark as Completed',
                          () => print('Mark completed'),
                          color: const Color(0xFF4ecdc4),
                        ),
                      ],
                    ),
                  ),

                  // Save/Close Buttons
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            print('Save changes for ${selectedSession!.id}');
                            setState(() {
                              selectedSession = null;
                            });
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4facfe),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              vertical: isMobile ? 16 : 12,
                            ),
                          ),
                          child: const Text('Save Changes'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              selectedSession = null;
                            });
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color.fromRGBO(255, 255, 255, 0.06),
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: Color.fromRGBO(255, 255, 255, 0.1),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: isMobile ? 16 : 12,
                            ),
                          ),
                          child: const Text('Close'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildManagementCard(String title, Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.03),
        border: Border.all(
          color: const Color.fromRGBO(255, 255, 255, 0.1),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildOverviewItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String text, VoidCallback onPressed,
      {Color? color}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color?.withOpacity(0.1) ??
              const Color.fromRGBO(255, 255, 255, 0.06),
          foregroundColor: color ?? Colors.white,
          side: BorderSide(
            color: color?.withOpacity(0.3) ??
                const Color.fromRGBO(255, 255, 255, 0.1),
          ),
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 16 : 12,
          ),
          alignment: Alignment.centerLeft,
        ),
        child: Text(text),
      ),
    );
  }
}

// Session Model
class GymSession {
  final String id;
  final String name;
  final String category;
  final String coach;
  final int membersEnrolled;
  final int capacity;
  final String location;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String difficulty;
  final String status;
  final String notes;

  GymSession({
    required this.id,
    required this.name,
    required this.category,
    required this.coach,
    required this.membersEnrolled,
    required this.capacity,
    required this.location,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.difficulty,
    required this.status,
    required this.notes,
  });

  GymSession copyWith({
    String? id,
    String? name,
    String? category,
    String? coach,
    int? membersEnrolled,
    int? capacity,
    String? location,
    DateTime? date,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    String? difficulty,
    String? status,
    String? notes,
  }) {
    return GymSession(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      coach: coach ?? this.coach,
      membersEnrolled: membersEnrolled ?? this.membersEnrolled,
      capacity: capacity ?? this.capacity,
      location: location ?? this.location,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      difficulty: difficulty ?? this.difficulty,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}
