import 'dart:ui';
import 'package:flutter/material.dart';

class TodayUpdatesPage extends StatefulWidget {
  const TodayUpdatesPage({super.key});

  @override
  State<TodayUpdatesPage> createState() => _TodayUpdatesPageState();
}

class _TodayUpdatesPageState extends State<TodayUpdatesPage>
    with TickerProviderStateMixin {
  bool isVisible = false;
  late AnimationController _animationController;
  late List<AnimationController> _cardAnimationControllers;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Create animation controllers for each card
    _cardAnimationControllers = List.generate(
      4,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 800),
        vsync: this,
      ),
    );

    // Trigger animations
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() => isVisible = true);
        _animationController.forward();

        // Stagger card animations
        for (int i = 0; i < _cardAnimationControllers.length; i++) {
          Future.delayed(Duration(milliseconds: (i + 1) * 100), () {
            if (mounted) _cardAnimationControllers[i].forward();
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (var controller in _cardAnimationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get isMobile => MediaQuery.of(context).size.width <= 768;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0c0c0c), Color(0xFF1a1a1a), Color(0xFF2d2d2d)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, isVisible ? 0 : -20),
                      child: Opacity(
                        opacity: _animationController.value,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: isMobile ? 60 : 0),
                              child: Text(
                                'Today Updates',
                                style: TextStyle(
                                  fontSize: isMobile ? 24 : 36,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Real-time gym operations overview',
                              style: TextStyle(
                                fontSize: isMobile ? 16 : 20,
                                color: Colors.white70,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: isMobile ? 24 : 32),

                // Staff Status & Payments Summary Grid
                isMobile
                    ? Column(
                        children: [
                          _StaffStatusCard(
                            animationController: _cardAnimationControllers[0],
                            isMobile: isMobile,
                          ),
                          const SizedBox(height: 24),
                          _PaymentsSummaryCard(
                            animationController: _cardAnimationControllers[1],
                            isMobile: isMobile,
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _StaffStatusCard(
                              animationController: _cardAnimationControllers[0],
                              isMobile: isMobile,
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(
                            child: _PaymentsSummaryCard(
                              animationController: _cardAnimationControllers[1],
                              isMobile: isMobile,
                            ),
                          ),
                        ],
                      ),
                SizedBox(height: isMobile ? 24 : 32),

                // Visited Members Card
                _VisitedMembersCard(
                  animationController: _cardAnimationControllers[2],
                  isMobile: isMobile,
                ),
                SizedBox(height: isMobile ? 24 : 32),

                // Special Notes Card
                _SpecialNotesCard(
                  animationController: _cardAnimationControllers[3],
                  isMobile: isMobile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Staff Status Card Widget
class _StaffStatusCard extends StatelessWidget {
  final AnimationController animationController;
  final bool isMobile;

  const _StaffStatusCard({
    required this.animationController,
    required this.isMobile,
  });

  static const staffData = [
    StaffMember(
        id: 1,
        name: 'John Smith',
        role: 'Personal Trainer',
        status: 'On Duty',
        shiftStart: '6:00 AM',
        location: 'Main Floor'),
    StaffMember(
        id: 2,
        name: 'Sarah Wilson',
        role: 'Yoga Instructor',
        status: 'On Duty',
        shiftStart: '8:00 AM',
        location: 'Studio 1'),
    StaffMember(
        id: 3,
        name: 'Mike Johnson',
        role: 'Front Desk',
        status: 'On Leave',
        shiftStart: '2:00 PM',
        location: 'Reception'),
    StaffMember(
        id: 4,
        name: 'Emma Davis',
        role: 'Nutritionist',
        status: 'On Duty',
        shiftStart: '10:00 AM',
        location: 'Consultation Room'),
    StaffMember(
        id: 5,
        name: 'Chris Lee',
        role: 'Maintenance',
        status: 'Offline',
        shiftStart: '7:00 AM',
        location: 'Equipment Area'),
    StaffMember(
        id: 6,
        name: 'Anna Miller',
        role: 'Group Fitness',
        status: 'On Duty',
        shiftStart: '9:00 AM',
        location: 'Studio 2'),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - animationController.value) * 30),
          child: Opacity(
            opacity: animationController.value,
            child: _GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('👨‍💼', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Text(
                        'Staff Status',
                        style: TextStyle(
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ...staffData.map((staff) => _StaffListItem(
                        staff: staff,
                        isMobile: isMobile,
                      )),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Payments Summary Card Widget
class _PaymentsSummaryCard extends StatelessWidget {
  final AnimationController animationController;
  final bool isMobile;

  const _PaymentsSummaryCard({
    required this.animationController,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - animationController.value) * 30),
          child: Opacity(
            opacity: animationController.value,
            child: _GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('💰', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Text(
                        "Today's Payments",
                        style: TextStyle(
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  isMobile
                      ? Column(
                          children: [
                            _SummaryItem(
                                value: '\$398', label: 'Total Collected'),
                            const SizedBox(height: 16),
                            _SummaryItem(value: '5', label: 'Members Paid'),
                            const SizedBox(height: 16),
                            _SummaryItem(
                                value: '\$79.60', label: 'Average Payment'),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                                child: _SummaryItem(
                                    value: '\$398', label: 'Total Collected')),
                            Expanded(
                                child: _SummaryItem(
                                    value: '5', label: 'Members Paid')),
                            Expanded(
                                child: _SummaryItem(
                                    value: '\$79.60',
                                    label: 'Average Payment')),
                          ],
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Visited Members Card Widget
class _VisitedMembersCard extends StatelessWidget {
  final AnimationController animationController;
  final bool isMobile;

  const _VisitedMembersCard({
    required this.animationController,
    required this.isMobile,
  });

  static const visitedMembers = [
    VisitedMember(
        id: 1,
        name: 'Alex Rodriguez',
        checkIn: '6:15 AM',
        payment: 0,
        membershipType: 'Premium'),
    VisitedMember(
        id: 2,
        name: 'Lisa Chen',
        checkIn: '7:30 AM',
        payment: 25,
        membershipType: 'Basic',
        paymentType: 'Day Pass'),
    VisitedMember(
        id: 3,
        name: 'David Brown',
        checkIn: '8:45 AM',
        payment: 89,
        membershipType: 'Premium',
        paymentType: 'Monthly'),
    VisitedMember(
        id: 4,
        name: 'Jessica Taylor',
        checkIn: '9:20 AM',
        payment: 0,
        membershipType: 'Elite'),
    VisitedMember(
        id: 5,
        name: 'Michael Garcia',
        checkIn: '10:10 AM',
        payment: 150,
        membershipType: 'Basic',
        paymentType: 'Personal Training'),
    VisitedMember(
        id: 6,
        name: 'Emily Johnson',
        checkIn: '11:00 AM',
        payment: 0,
        membershipType: 'Premium'),
    VisitedMember(
        id: 7,
        name: 'Robert Wilson',
        checkIn: '11:45 AM',
        payment: 45,
        membershipType: 'Basic',
        paymentType: 'Day Pass'),
    VisitedMember(
        id: 8,
        name: 'Sophie Martinez',
        checkIn: '12:30 PM',
        payment: 89,
        membershipType: 'Premium',
        paymentType: 'Monthly'),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - animationController.value) * 30),
          child: Opacity(
            opacity: animationController.value,
            child: _GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('🏃‍♂️', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Text(
                        "Today's Visitors (${visitedMembers.length})",
                        style: TextStyle(
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ...visitedMembers.map((member) => _VisitorListItem(
                        member: member,
                        isMobile: isMobile,
                      )),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Special Notes Card Widget
class _SpecialNotesCard extends StatelessWidget {
  final AnimationController animationController;
  final bool isMobile;

  const _SpecialNotesCard({
    required this.animationController,
    required this.isMobile,
  });

  static const specialNotes = [
    SpecialNote(
        id: 1,
        author: 'John Smith (Staff)',
        timestamp: '11:30 AM',
        message:
            'Treadmill #3 making unusual noise - scheduled maintenance for 2 PM',
        type: 'maintenance'),
    SpecialNote(
        id: 2,
        author: 'Alex Rodriguez (Member)',
        timestamp: '10:45 AM',
        message:
            'Suggestion: Could we get more 25lb plates for the free weight area?',
        type: 'suggestion'),
    SpecialNote(
        id: 3,
        author: 'Sarah Wilson (Staff)',
        timestamp: '9:15 AM',
        message:
            'Yoga class at 10 AM is fully booked - may need to add additional session',
        type: 'info'),
    SpecialNote(
        id: 4,
        author: 'David Brown (Member)',
        timestamp: '8:50 AM',
        message:
            'Left my water bottle in locker #47 yesterday - can someone check?',
        type: 'lost-found'),
    SpecialNote(
        id: 5,
        author: 'Emma Davis (Staff)',
        timestamp: '8:00 AM',
        message:
            'New member orientation scheduled for 3 PM today with the Johnson family',
        type: 'appointment'),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - animationController.value) * 30),
          child: Opacity(
            opacity: animationController.value,
            child: _GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('📝', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Text(
                        'Special Notes',
                        style: TextStyle(
                          fontSize: isMobile ? 18 : 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ...specialNotes.map((note) => _NoteItem(
                        note: note,
                        isMobile: isMobile,
                      )),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Reusable Glass Card Widget
class _GlassCard extends StatelessWidget {
  final Widget child;

  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color.fromRGBO(255, 255, 255, 0.1),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.3),
            blurRadius: 40,
            offset: Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: child,
          ),
        ),
      ),
    );
  }
}

// Staff List Item Widget
class _StaffListItem extends StatelessWidget {
  final StaffMember staff;
  final bool isMobile;

  const _StaffListItem({
    required this.staff,
    required this.isMobile,
  });

  Color _getStatusColor(String status) {
    switch (status) {
      case 'On Duty':
        return const Color(0xFF4ecdc4);
      case 'On Leave':
        return const Color(0xFFfeca57);
      case 'Offline':
        return Colors.white38;
      default:
        return Colors.white38;
    }
  }

  String _getStatusIcon(String status) {
    switch (status) {
      case 'On Duty':
        return '✅';
      case 'On Leave':
        return '🏖️';
      case 'Offline':
        return '⭕';
      default:
        return '❓';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color.fromRGBO(255, 255, 255, 0.1),
          ),
        ),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staff.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${staff.role} • ${staff.location} • Since ${staff.shiftStart}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(staff.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_getStatusIcon(staff.status)} ${staff.status}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        staff.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${staff.role} • ${staff.location} • Since ${staff.shiftStart}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(staff.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_getStatusIcon(staff.status)} ${staff.status}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// Summary Item Widget
class _SummaryItem extends StatelessWidget {
  final String value;
  final String label;

  const _SummaryItem({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color.fromRGBO(79, 172, 254, 0.2),
            Color.fromRGBO(78, 205, 196, 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color.fromRGBO(255, 255, 255, 0.1),
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Visitor List Item Widget
class _VisitorListItem extends StatelessWidget {
  final VisitedMember member;
  final bool isMobile;

  const _VisitorListItem({
    required this.member,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color.fromRGBO(255, 255, 255, 0.1),
          ),
        ),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Check-in: ${member.checkIn} • ${member.membershipType}${member.paymentType != null ? ' • ${member.paymentType}' : ''}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                member.payment > 0
                    ? Text(
                        '+\$${member.payment}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4ecdc4),
                        ),
                      )
                    : const Text(
                        'No payment',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white54,
                        ),
                      ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Check-in: ${member.checkIn} • ${member.membershipType}${member.paymentType != null ? ' • ${member.paymentType}' : ''}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                member.payment > 0
                    ? Text(
                        '+\$${member.payment}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4ecdc4),
                        ),
                      )
                    : const Text(
                        'No payment',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white54,
                        ),
                      ),
              ],
            ),
    );
  }
}

// Note Item Widget
class _NoteItem extends StatelessWidget {
  final SpecialNote note;
  final bool isMobile;

  const _NoteItem({
    required this.note,
    required this.isMobile,
  });

  String _getNoteTypeIcon(String type) {
    switch (type) {
      case 'maintenance':
        return '🔧';
      case 'suggestion':
        return '💡';
      case 'info':
        return 'ℹ️';
      case 'lost-found':
        return '🔍';
      case 'appointment':
        return '📅';
      default:
        return '📝';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.02),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromRGBO(255, 255, 255, 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _getNoteTypeIcon(note.type),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            note.author,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      note.timestamp,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          _getNoteTypeIcon(note.type),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          note.author,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      note.timestamp,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
          const SizedBox(height: 8),
          Text(
            note.message,
            style: TextStyle(
              fontSize: isMobile ? 14 : 15,
              color: Colors.white70,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// Data Models
class StaffMember {
  final int id;
  final String name;
  final String role;
  final String status;
  final String shiftStart;
  final String location;

  const StaffMember({
    required this.id,
    required this.name,
    required this.role,
    required this.status,
    required this.shiftStart,
    required this.location,
  });
}

class VisitedMember {
  final int id;
  final String name;
  final String checkIn;
  final int payment;
  final String membershipType;
  final String? paymentType;

  const VisitedMember({
    required this.id,
    required this.name,
    required this.checkIn,
    required this.payment,
    required this.membershipType,
    this.paymentType,
  });
}

class SpecialNote {
  final int id;
  final String author;
  final String timestamp;
  final String message;
  final String type;

  const SpecialNote({
    required this.id,
    required this.author,
    required this.timestamp,
    required this.message,
    required this.type,
  });
}
