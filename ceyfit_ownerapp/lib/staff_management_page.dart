import 'dart:ui';
import 'package:flutter/material.dart';
import 'add_staff_page.dart';

class StaffManagementPage extends StatefulWidget {
  const StaffManagementPage({super.key});

  @override
  State<StaffManagementPage> createState() => _StaffManagementPageState();
}

class _StaffManagementPageState extends State<StaffManagementPage>
    with TickerProviderStateMixin {
  String searchTerm = '';
  List<StaffMember> staffData = [];
  bool isVisible = false;
  bool isMobile = false;
  String viewMode = 'table'; // 'table' or 'cards'
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  String selectedDate = DateTime.now().toIso8601String().split('T')[0];

  // Mock Data
  final List<StaffMember> initialStaffData = [
    StaffMember(
      id: 'STAFF001',
      name: 'John Smith',
      role: 'Personal Trainer',
      shift: '6:00 AM - 2:00 PM',
      attendanceStatus: 'Present',
      checkInTime: '5:55 AM',
      location: 'Main Floor',
      phone: '+1 (555) 123-4567',
      shiftHours: 8,
    ),
    StaffMember(
      id: 'STAFF002',
      name: 'Sarah Wilson',
      role: 'Yoga Instructor',
      shift: '8:00 AM - 4:00 PM',
      attendanceStatus: 'Present',
      checkInTime: '7:45 AM',
      location: 'Studio 1',
      phone: '+1 (555) 234-5678',
      shiftHours: 8,
    ),
    StaffMember(
      id: 'STAFF003',
      name: 'Mike Johnson',
      role: 'Receptionist',
      shift: '2:00 PM - 10:00 PM',
      attendanceStatus: 'Late',
      checkInTime: '2:15 PM',
      location: 'Front Desk',
      phone: '+1 (555) 345-6789',
      shiftHours: 8,
    ),
    StaffMember(
      id: 'STAFF004',
      name: 'Emma Davis',
      role: 'Nutritionist',
      shift: '10:00 AM - 6:00 PM',
      attendanceStatus: 'Present',
      checkInTime: '9:50 AM',
      location: 'Consultation Room',
      phone: '+1 (555) 456-7890',
      shiftHours: 8,
    ),
    StaffMember(
      id: 'STAFF005',
      name: 'Chris Lee',
      role: 'Maintenance',
      shift: '7:00 AM - 3:00 PM',
      attendanceStatus: 'Absent',
      checkInTime: null,
      location: 'Equipment Area',
      phone: '+1 (555) 567-8901',
      shiftHours: 8,
    ),
    StaffMember(
      id: 'STAFF006',
      name: 'Anna Miller',
      role: 'Group Fitness',
      shift: '9:00 AM - 5:00 PM',
      attendanceStatus: 'Present',
      checkInTime: '8:55 AM',
      location: 'Studio 2',
      phone: '+1 (555) 678-9012',
      shiftHours: 8,
    ),
  ];

  @override
  void initState() {
    super.initState();
    staffData = initialStaffData;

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

  void _filterStaff(String query) {
    setState(() {
      searchTerm = query;
    });
  }

  List<StaffMember> get filteredStaff {
    return staffData.where((staff) {
      return staff.name.toLowerCase().contains(searchTerm.toLowerCase()) ||
          staff.role.toLowerCase().contains(searchTerm.toLowerCase()) ||
          staff.location.toLowerCase().contains(searchTerm.toLowerCase());
    }).toList();
  }

  int get presentCount => filteredStaff
      .where((staff) => staff.attendanceStatus == 'Present')
      .length;
  int get absentCount =>
      filteredStaff.where((staff) => staff.attendanceStatus == 'Absent').length;
  int get lateCount =>
      filteredStaff.where((staff) => staff.attendanceStatus == 'Late').length;
  int get totalStaff => filteredStaff.length;

  void _handleAttendanceChange(String staffId, String newStatus) {
    setState(() {
      staffData = staffData.map((staff) {
        if (staff.id == staffId) {
          return staff.copyWith(
            attendanceStatus: newStatus,
            checkInTime: newStatus == 'Present'
                ? TimeOfDay.now().format(context)
                : newStatus == 'Absent'
                    ? null
                    : staff.checkInTime,
          );
        }
        return staff;
      }).toList();
    });
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'Personal Trainer':
        return const Color(0xFF4facfe);
      case 'Yoga Instructor':
        return const Color(0xFF4ecdc4);
      case 'Receptionist':
        return const Color(0xFFfeca57);
      case 'Nutritionist':
        return const Color(0xFF9f7aea);
      case 'Maintenance':
        return Colors.grey;
      case 'Group Fitness':
        return const Color(0xFFed64a6);
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Present':
        return const Color(0xFF4ecdc4);
      case 'Absent':
        return const Color(0xFFff6b6b);
      case 'Late':
        return const Color(0xFFfeca57);
      default:
        return Colors.grey;
    }
  }

  String _getStatusIcon(String status) {
    switch (status) {
      case 'Present':
        return '✅';
      case 'Absent':
        return '❌';
      case 'Late':
        return '⚠️';
      default:
        return '❓';
    }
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
                          '👨‍💼 Staff Schedule',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: isMobile ? 24 : 28,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Manage daily staff schedules, attendance, and shift assignments',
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
                  child: Column(
                    children: [
                      // Date Selector and Add Button Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Date Selector
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(255, 255, 255, 0.03),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color.fromRGBO(255, 255, 255, 0.1),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('📅',
                                    style: TextStyle(fontSize: 20)),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Schedule Date:',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    GestureDetector(
                                      onTap: () async {
                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate:
                                              DateTime.parse(selectedDate),
                                          firstDate: DateTime.now().subtract(
                                              const Duration(days: 30)),
                                          lastDate: DateTime.now()
                                              .add(const Duration(days: 30)),
                                        );
                                        if (picked != null) {
                                          setState(() {
                                            selectedDate = picked
                                                .toIso8601String()
                                                .split('T')[0];
                                          });
                                        }
                                      },
                                      child: Text(
                                        selectedDate,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Add Staff Button
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddStaffPage(),
                                ),
                              );
                            },
                            icon:
                                const Text('➕', style: TextStyle(fontSize: 16)),
                            label: Text(isMobile ? 'Add' : 'Add Staff'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4ecdc4),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 16 : 24,
                                vertical: isMobile ? 12 : 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(255, 255, 255, 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color.fromRGBO(255, 255, 255, 0.1),
                          ),
                        ),
                        child: TextField(
                          onChanged: _filterStaff,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText:
                                'Search staff by name, role, or location...',
                            hintStyle:
                                TextStyle(color: Colors.white.withOpacity(0.5)),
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
                      const SizedBox(height: 16),

                      // View Toggle
                      Container(
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(255, 255, 255, 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildToggleButton('📊 Table', 'table'),
                            _buildToggleButton('📋 Cards', 'cards'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Statistics Bar
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: GridView.count(
                    crossAxisCount: isMobile ? 2 : 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: isMobile ? 12 : 16,
                    mainAxisSpacing: isMobile ? 12 : 16,
                    childAspectRatio: isMobile ? 1.3 : 1.5,
                    children: [
                      _buildStatCard('👥', 'Total Staff', '$totalStaff'),
                      _buildStatCard('✅', 'Present', '$presentCount'),
                      _buildStatCard('⚠️', 'Late', '$lateCount'),
                      _buildStatCard('❌', 'Absent', '$absentCount'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Staff Data Display
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: filteredStaff.isNotEmpty
                      ? (viewMode == 'cards'
                          ? _buildCardsView()
                          : _buildTableView())
                      : _buildNoResults(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToggleButton(String text, String mode) {
    final isActive = viewMode == mode;
    return GestureDetector(
      onTap: () => setState(() => viewMode = mode),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 20,
          vertical: isMobile ? 12 : 10,
        ),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF4facfe) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white70,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            fontSize: isMobile ? 14 : 16,
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String icon, String label, String value) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.03),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.1)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            icon,
            style: TextStyle(fontSize: isMobile ? 20 : 24),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: isMobile ? 16 : 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: isMobile ? 10 : 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCardsView() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile ? 1.1 : 1.0,
      ),
      itemCount: filteredStaff.length,
      itemBuilder: (context, index) {
        final staff = filteredStaff[index];
        return _buildStaffCard(staff);
      },
    );
  }

  Widget _buildStaffCard(StaffMember staff) {
    return Container(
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
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 20 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        staff.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: isMobile ? 18 : 20,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        staff.id,
                        style: TextStyle(
                          color: const Color(0xFF4facfe),
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w600,
                          fontSize: isMobile ? 12 : 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(staff.attendanceStatus),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_getStatusIcon(staff.attendanceStatus)} ${staff.attendanceStatus}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Role Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getRoleColor(staff.role).withOpacity(0.2),
                border: Border.all(
                    color: _getRoleColor(staff.role).withOpacity(0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                staff.role,
                style: TextStyle(
                  color: _getRoleColor(staff.role),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Shift Info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shift:',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: isMobile ? 12 : 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      staff.shift,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: isMobile ? 13 : 14,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Location:',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: isMobile ? 12 : 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      staff.location,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: isMobile ? 13 : 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Check-in and Action
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Check-in:',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: isMobile ? 12 : 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      staff.checkInTime ?? 'No check-in',
                      style: TextStyle(
                        color: staff.checkInTime != null
                            ? Colors.white
                            : Colors.white54,
                        fontWeight: FontWeight.w500,
                        fontSize: isMobile ? 13 : 14,
                        fontStyle:
                            staff.checkInTime == null ? FontStyle.italic : null,
                      ),
                    ),
                  ],
                ),
                DropdownButton<String>(
                  value: staff.attendanceStatus,
                  onChanged: (newValue) {
                    if (newValue != null) {
                      _handleAttendanceChange(staff.id, newValue);
                    }
                  },
                  dropdownColor: const Color(0xFF1a1a1a),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  items: ['Present', 'Absent', 'Late']
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ))
                      .toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableView() {
    return Container(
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: isMobile ? 20 : 40,
            headingRowColor: MaterialStateProperty.all(
              const Color.fromRGBO(26, 26, 46, 1),
            ),
            headingTextStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            dataTextStyle: const TextStyle(color: Colors.white),
            columns: const [
              DataColumn(label: Text('Staff Member')),
              DataColumn(label: Text('Role')),
              DataColumn(label: Text('Shift')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Check-in')),
              DataColumn(label: Text('Action')),
            ],
            rows: filteredStaff.map((staff) {
              return DataRow(
                cells: [
                  DataCell(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(staff.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${staff.location} • ${staff.phone}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getRoleColor(staff.role).withOpacity(0.2),
                        border: Border.all(
                            color: _getRoleColor(staff.role).withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(staff.role,
                          style: TextStyle(
                              fontSize: 12, color: _getRoleColor(staff.role))),
                    ),
                  ),
                  DataCell(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(staff.shift,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${staff.shiftHours} hours',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(staff.attendanceStatus),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_getStatusIcon(staff.attendanceStatus)} ${staff.attendanceStatus}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      staff.checkInTime ?? 'No check-in',
                      style: TextStyle(
                        color: staff.checkInTime != null
                            ? Colors.white
                            : Colors.white54,
                        fontStyle:
                            staff.checkInTime == null ? FontStyle.italic : null,
                      ),
                    ),
                  ),
                  DataCell(
                    DropdownButton<String>(
                      value: staff.attendanceStatus,
                      onChanged: (newValue) {
                        if (newValue != null) {
                          _handleAttendanceChange(staff.id, newValue);
                        }
                      },
                      dropdownColor: const Color(0xFF1a1a1a),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      items: ['Present', 'Absent', 'Late']
                          .map((status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        children: [
          Text(
            '👥',
            style: TextStyle(fontSize: isMobile ? 60 : 80),
          ),
          const SizedBox(height: 16),
          const Text(
            'No staff members found',
            style: TextStyle(color: Colors.white70, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Try adjusting your search criteria',
            style: TextStyle(color: Colors.white54, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Staff Member Model
class StaffMember {
  final String id;
  final String name;
  final String role;
  final String shift;
  final String attendanceStatus;
  final String? checkInTime;
  final String location;
  final String phone;
  final int shiftHours;

  StaffMember({
    required this.id,
    required this.name,
    required this.role,
    required this.shift,
    required this.attendanceStatus,
    this.checkInTime,
    required this.location,
    required this.phone,
    required this.shiftHours,
  });

  StaffMember copyWith({
    String? id,
    String? name,
    String? role,
    String? shift,
    String? attendanceStatus,
    String? checkInTime,
    String? location,
    String? phone,
    int? shiftHours,
  }) {
    return StaffMember(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      shift: shift ?? this.shift,
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
      checkInTime: checkInTime ?? this.checkInTime,
      location: location ?? this.location,
      phone: phone ?? this.phone,
      shiftHours: shiftHours ?? this.shiftHours,
    );
  }
}
