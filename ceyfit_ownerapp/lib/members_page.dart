import 'dart:ui';
import 'package:flutter/material.dart';
import 'add_member_page.dart';

class MembersPage extends StatefulWidget {
  const MembersPage({super.key});

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage>
    with TickerProviderStateMixin {
  String searchTerm = '';
  List<Member> filteredMembers = [];
  bool isVisible = false;
  bool isMobile = false;
  String viewMode = 'table'; // 'table' or 'cards'
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Mock Data
  final List<Member> mockMembers = [
    Member(
      id: 'GYM001',
      name: 'Alex Rodriguez',
      phone: '+1 (555) 123-4567',
      email: 'alex.rodriguez@email.com',
      membershipPlan: 'Premium',
      paymentStatus: 'Paid',
      joinDate: DateTime(2024, 1, 15),
      lastPayment: DateTime(2024, 1, 15),
      amount: 89,
    ),
    Member(
      id: 'GYM002',
      name: 'Sarah Johnson',
      phone: '+1 (555) 234-5678',
      email: 'sarah.johnson@email.com',
      membershipPlan: 'Basic',
      paymentStatus: 'Not Paid',
      joinDate: DateTime(2023, 11, 20),
      lastPayment: DateTime(2023, 12, 20),
      amount: 45,
    ),
    Member(
      id: 'GYM003',
      name: 'Michael Chen',
      phone: '+1 (555) 345-6789',
      email: 'michael.chen@email.com',
      membershipPlan: 'Elite',
      paymentStatus: 'Paid',
      joinDate: DateTime(2023, 9, 10),
      lastPayment: DateTime(2024, 1, 10),
      amount: 149,
    ),
    Member(
      id: 'GYM004',
      name: 'Emily Davis',
      phone: '+1 (555) 456-7890',
      email: 'emily.davis@email.com',
      membershipPlan: 'Premium',
      paymentStatus: 'Paid',
      joinDate: DateTime(2024, 1, 5),
      lastPayment: DateTime(2024, 1, 5),
      amount: 89,
    ),
    Member(
      id: 'GYM005',
      name: 'David Wilson',
      phone: '+1 (555) 567-8901',
      email: 'david.wilson@email.com',
      membershipPlan: 'Basic',
      paymentStatus: 'Not Paid',
      joinDate: DateTime(2023, 12, 1),
      lastPayment: DateTime(2023, 12, 1),
      amount: 45,
    ),
    Member(
      id: 'GYM006',
      name: 'Jessica Martinez',
      phone: '+1 (555) 678-9012',
      email: 'jessica.martinez@email.com',
      membershipPlan: 'Premium',
      paymentStatus: 'Paid',
      joinDate: DateTime(2023, 10, 15),
      lastPayment: DateTime(2024, 1, 12),
      amount: 89,
    ),
    Member(
      id: 'GYM007',
      name: 'Robert Brown',
      phone: '+1 (555) 789-0123',
      email: 'robert.brown@email.com',
      membershipPlan: 'Elite',
      paymentStatus: 'Not Paid',
      joinDate: DateTime(2023, 8, 20),
      lastPayment: DateTime(2023, 12, 20),
      amount: 149,
    ),
    Member(
      id: 'GYM008',
      name: 'Lisa Anderson',
      phone: '+1 (555) 890-1234',
      email: 'lisa.anderson@email.com',
      membershipPlan: 'Basic',
      paymentStatus: 'Paid',
      joinDate: DateTime(2024, 1, 8),
      lastPayment: DateTime(2024, 1, 8),
      amount: 45,
    ),
  ];

  @override
  void initState() {
    super.initState();
    filteredMembers = mockMembers;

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

  void _filterMembers(String query) {
    setState(() {
      searchTerm = query;
      filteredMembers = mockMembers.where((member) {
        return member.name.toLowerCase().contains(query.toLowerCase()) ||
            member.id.toLowerCase().contains(query.toLowerCase()) ||
            member.email.toLowerCase().contains(query.toLowerCase()) ||
            member.phone.contains(query);
      }).toList();
    });
  }

  Color _getPlanColor(String plan) {
    switch (plan) {
      case 'Elite':
        return const Color(0xFFFF6b6b);
      case 'Premium':
        return const Color(0xFF4facfe);
      case 'Basic':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    return status == 'Paid' ? const Color(0xFF4ecdc4) : const Color(0xFFff6b6b);
  }

  int get paidMembers =>
      filteredMembers.where((m) => m.paymentStatus == 'Paid').length;
  int get unpaidMembers =>
      filteredMembers.where((m) => m.paymentStatus == 'Not Paid').length;
  int get totalRevenue => filteredMembers
      .where((m) => m.paymentStatus == 'Paid')
      .fold(0, (sum, m) => sum + m.amount);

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
                          '👥 Members Management',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: isMobile ? 24 : 28,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Manage and track all gym members, payments, and membership details',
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

                // Search Bar
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(255, 255, 255, 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color.fromRGBO(255, 255, 255, 0.1),
                        ),
                      ),
                      child: TextField(
                        onChanged: _filterMembers,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search by name, ID, email, or phone...',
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
                  ),
                ),

                // Add Member Button
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddMemberPage(),
                          ),
                        );
                      },
                      icon: const Text('➕', style: TextStyle(fontSize: 16)),
                      label: const Text('Add Member'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5476e9),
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
                  ),
                ),

                // Controls and Stats
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      // View Toggle
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(255, 255, 255, 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                _buildToggleButton('📊 Table', 'table'),
                                _buildToggleButton('📋 Cards', 'cards'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Stats Bar
                      Row(
                        children: [
                          Expanded(
                              child: _buildStatCard(
                                  'Total', '${filteredMembers.length}')),
                          const SizedBox(width: 12),
                          Expanded(
                              child: _buildStatCard('Paid', '$paidMembers')),
                          const SizedBox(width: 12),
                          Expanded(
                              child:
                                  _buildStatCard('Unpaid', '$unpaidMembers')),
                          const SizedBox(width: 12),
                          Expanded(
                              child:
                                  _buildStatCard('Revenue', '\$$totalRevenue')),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Members Display
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: filteredMembers.isNotEmpty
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

  Widget _buildStatCard(String label, String value) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.03),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.1)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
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
        childAspectRatio:
            isMobile ? 2.0 : 1.8, // MUCH SHORTER numbers = TALLER cards
      ),
      itemCount: filteredMembers.length,
      itemBuilder: (context, index) {
        final member = filteredMembers[index];
        return _buildMemberCard(member);
      },
    );
  }

  Widget _buildMemberCard(Member member) {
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
        padding: EdgeInsets.all(isMobile ? 16 : 20),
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
                        member.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: isMobile ? 16 : 18,
                        ),
                      ),
                      Text(
                        member.id,
                        style: TextStyle(
                          color: const Color(0xFF4ecdc4),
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
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(member.paymentStatus),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    member.paymentStatus == 'Paid' ? '✓ Paid' : '⚠ Not Paid',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Info
            Expanded(
              child: Column(
                children: [
                  _buildInfoRow('Email:', member.email),
                  _buildInfoRow('Phone:', member.phone),
                  _buildInfoRow('Plan:', member.membershipPlan,
                      valueColor: _getPlanColor(member.membershipPlan)),
                  _buildInfoRow('Amount:', '\$${member.amount}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 45,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white70,
                fontSize: isMobile ? 11 : 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: isMobile ? 11 : 12,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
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
              DataColumn(label: Text('Member')),
              DataColumn(label: Text('ID')),
              DataColumn(label: Text('Plan')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Amount')),
            ],
            rows: filteredMembers.map((member) {
              return DataRow(
                cells: [
                  DataCell(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(member.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        Text(member.email,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ),
                  DataCell(
                    Text(member.id,
                        style: const TextStyle(
                            fontFamily: 'monospace', color: Color(0xFF4ecdc4))),
                  ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getPlanColor(member.membershipPlan),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(member.membershipPlan,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.white)),
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(member.paymentStatus),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        member.paymentStatus == 'Paid'
                            ? '✓ Paid'
                            : '⚠ Not Paid',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ),
                  DataCell(Text('\$${member.amount}')),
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
            '🔍',
            style: TextStyle(fontSize: isMobile ? 60 : 80),
          ),
          const SizedBox(height: 16),
          const Text(
            'No members found matching your search criteria',
            style: TextStyle(color: Colors.white70, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Try searching with different keywords',
            style: TextStyle(color: Colors.white54, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Member Model
class Member {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String membershipPlan;
  final String paymentStatus;
  final DateTime joinDate;
  final DateTime lastPayment;
  final int amount;

  Member({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.membershipPlan,
    required this.paymentStatus,
    required this.joinDate,
    required this.lastPayment,
    required this.amount,
  });
}
