import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RevenueBillingPage extends StatefulWidget {
  const RevenueBillingPage({super.key});

  @override
  State<RevenueBillingPage> createState() => _RevenueBillingPageState();
}

class _RevenueBillingPageState extends State<RevenueBillingPage>
    with TickerProviderStateMixin {
  String searchTerm = '';
  List<BillingRecord> billingData = [];
  bool isVisible = false;
  bool isMobile = false;
  String viewMode = 'table'; // 'table' or 'cards'
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Mock Data
  final List<BillingRecord> initialBillingData = [
    BillingRecord(
      id: 'GYM001',
      memberName: 'Alex Rodriguez',
      planName: 'Premium Monthly',
      amountDue: 89,
      paymentMethod: 'Card',
      status: 'Paid',
      dueDate: DateTime(2024, 1, 15),
      paidDate: DateTime(2024, 1, 15),
    ),
    BillingRecord(
      id: 'GYM002',
      memberName: 'Sarah Johnson',
      planName: 'Basic Monthly',
      amountDue: 45,
      paymentMethod: 'Cash',
      status: 'Not Paid',
      dueDate: DateTime(2024, 1, 10),
      paidDate: null,
    ),
    BillingRecord(
      id: 'GYM003',
      memberName: 'Michael Chen',
      planName: 'Elite Quarterly',
      amountDue: 399,
      paymentMethod: 'UPI',
      status: 'Paid',
      dueDate: DateTime(2024, 1, 12),
      paidDate: DateTime(2024, 1, 12),
    ),
    BillingRecord(
      id: 'GYM004',
      memberName: 'Emily Davis',
      planName: 'Premium Monthly',
      amountDue: 89,
      paymentMethod: 'Card',
      status: 'Not Paid',
      dueDate: DateTime(2024, 1, 8),
      paidDate: null,
    ),
    BillingRecord(
      id: 'GYM005',
      memberName: 'David Wilson',
      planName: 'Basic Monthly',
      amountDue: 45,
      paymentMethod: 'Cash',
      status: 'Not Paid',
      dueDate: DateTime(2024, 1, 14),
      paidDate: null,
    ),
    BillingRecord(
      id: 'GYM006',
      memberName: 'Jessica Martinez',
      planName: 'Premium Monthly',
      amountDue: 89,
      paymentMethod: 'UPI',
      status: 'Paid',
      dueDate: DateTime(2024, 1, 11),
      paidDate: DateTime(2024, 1, 11),
    ),
    BillingRecord(
      id: 'GYM007',
      memberName: 'Robert Brown',
      planName: 'Elite Monthly',
      amountDue: 149,
      paymentMethod: 'Card',
      status: 'Not Paid',
      dueDate: DateTime(2024, 1, 9),
      paidDate: null,
    ),
    BillingRecord(
      id: 'GYM008',
      memberName: 'Lisa Anderson',
      planName: 'Basic Monthly',
      amountDue: 45,
      paymentMethod: 'Cash',
      status: 'Paid',
      dueDate: DateTime(2024, 1, 13),
      paidDate: DateTime(2024, 1, 13),
    ),
    BillingRecord(
      id: 'GYM009',
      memberName: 'Chris Thompson',
      planName: 'Premium Monthly',
      amountDue: 89,
      paymentMethod: 'UPI',
      status: 'Not Paid',
      dueDate: DateTime(2024, 1, 7),
      paidDate: null,
    ),
    BillingRecord(
      id: 'GYM010',
      memberName: 'Anna Garcia',
      planName: 'Elite Monthly',
      amountDue: 149,
      paymentMethod: 'Card',
      status: 'Paid',
      dueDate: DateTime(2024, 1, 16),
      paidDate: DateTime(2024, 1, 16),
    ),
  ];

  @override
  void initState() {
    super.initState();
    billingData = initialBillingData;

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

  void _filterData(String query) {
    setState(() {
      searchTerm = query;
    });
  }

  List<BillingRecord> get filteredData {
    return billingData.where((record) {
      return record.memberName
              .toLowerCase()
              .contains(searchTerm.toLowerCase()) ||
          record.id.toLowerCase().contains(searchTerm.toLowerCase());
    }).toList();
  }

  // Calculate summary statistics
  double get totalCollected => billingData
      .where((item) => item.status == 'Paid')
      .fold(0.0, (sum, item) => sum + item.amountDue);

  double get pendingAmount => billingData
      .where((item) => item.status == 'Not Paid')
      .fold(0.0, (sum, item) => sum + item.amountDue);

  int get paidCount =>
      billingData.where((item) => item.status == 'Paid').length;
  int get unpaidCount =>
      billingData.where((item) => item.status == 'Not Paid').length;

  void _handlePaymentMethodChange(String memberId, String newMethod) {
    setState(() {
      billingData = billingData.map((item) {
        if (item.id == memberId) {
          return item.copyWith(paymentMethod: newMethod);
        }
        return item;
      }).toList();
    });
  }

  void _handleMarkAsPaid(String memberId) {
    setState(() {
      billingData = billingData.map((item) {
        if (item.id == memberId) {
          return item.copyWith(
            status: 'Paid',
            paidDate: DateTime.now(),
          );
        }
        return item;
      }).toList();
    });
  }

  Color _getStatusColor(String status) {
    return status == 'Paid' ? const Color(0xFF4ecdc4) : const Color(0xFFff6b6b);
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
                          '💰 Revenue & Billing',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: isMobile ? 24 : 28,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Track payments, manage billing records, and monitor revenue',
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

                // Summary Cards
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
                      _buildSummaryCard('💵', 'Total Collected',
                          '\$${totalCollected.toInt()}'),
                      _buildSummaryCard('⏳', 'Pending Payments',
                          '\$${pendingAmount.toInt()}'),
                      _buildSummaryCard('✅', 'Paid Members', '$paidCount'),
                      _buildSummaryCard('❌', 'Unpaid Members', '$unpaidCount'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Search and Controls
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      // Search Bar
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color.fromRGBO(255, 255, 255, 0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color.fromRGBO(255, 255, 255, 0.1),
                            ),
                          ),
                          child: TextField(
                            onChanged: _filterData,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Search by member name or ID...',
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
                      ),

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
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Billing Data Display
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: filteredData.isNotEmpty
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

  Widget _buildSummaryCard(String icon, String label, String value) {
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

  Widget _buildCardsView() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile
            ? 1.0
            : 0.9, // Made cards taller (smaller ratio = taller cards)
      ),
      itemCount: filteredData.length,
      itemBuilder: (context, index) {
        final record = filteredData[index];
        return _buildBillingCard(record);
      },
    );
  }

  Widget _buildBillingCard(BillingRecord record) {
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
        padding: EdgeInsets.all(isMobile ? 20 : 24), // Increased padding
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
                        record.memberName,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: isMobile ? 18 : 20, // Increased font size
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6), // Increased spacing
                      Text(
                        record.id,
                        style: TextStyle(
                          color: const Color(0xFF4facfe),
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w600,
                          fontSize: isMobile ? 14 : 16, // Increased font size
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6), // Increased padding
                  decoration: BoxDecoration(
                    color: _getStatusColor(record.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    record.status == 'Paid' ? '✓ Paid' : '⚠ Not Paid',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13, // Increased font size
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16), // Increased spacing

            // Plan Badge
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 6), // Increased padding
              decoration: BoxDecoration(
                color: const Color(0xFF4facfe).withOpacity(0.2),
                border:
                    Border.all(color: const Color(0xFF4facfe).withOpacity(0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                record.planName,
                style: const TextStyle(
                  color: Color(0xFF4facfe),
                  fontSize: 14, // Increased font size
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 16), // Increased spacing

            // Amount and Due Date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Amount Due:',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: isMobile ? 14 : 15, // Increased font size
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${record.amountDue}',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: isMobile ? 20 : 22, // Increased font size
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Due Date:',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: isMobile ? 14 : 15, // Increased font size
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('MMM dd').format(record.dueDate),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: isMobile ? 15 : 16, // Increased font size
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20), // Increased spacing

            // Payment Method and Action
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (record.status == 'Paid')
                  Text(
                    record.paymentMethod,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15, // Increased font size
                    ),
                  )
                else
                  DropdownButton<String>(
                    value: record.paymentMethod,
                    onChanged: (newValue) {
                      if (newValue != null) {
                        _handlePaymentMethodChange(record.id, newValue);
                      }
                    },
                    dropdownColor: const Color(0xFF1a1a1a),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14), // Increased font size
                    items: ['Cash', 'Card', 'UPI', 'Bank Transfer']
                        .map((method) => DropdownMenuItem(
                              value: method,
                              child: Text(method),
                            ))
                        .toList(),
                  ),
                if (record.status == 'Not Paid' &&
                    record.paymentMethod == 'Cash')
                  ElevatedButton(
                    onPressed: () => _handleMarkAsPaid(record.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4ecdc4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10), // Increased padding
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Mark Paid',
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white), // Increased font size
                    ),
                  )
                else if (record.status == 'Paid')
                  const Text(
                    '✓ Completed',
                    style: TextStyle(
                      color: Color(0xFF4ecdc4),
                      fontSize: 14, // Increased font size
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else
                  const Text(
                    'Pending',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 14, // Increased font size
                    ),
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
            columns: [
              const DataColumn(label: Text('Member')),
              if (!isMobile) const DataColumn(label: Text('Member ID')),
              const DataColumn(label: Text('Plan')),
              const DataColumn(label: Text('Amount')),
              if (!isMobile) const DataColumn(label: Text('Payment Method')),
              const DataColumn(label: Text('Status')),
              const DataColumn(label: Text('Action')),
            ],
            rows: filteredData.map((record) {
              return DataRow(
                cells: [
                  DataCell(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(record.memberName,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        Text(
                            'Due: ${DateFormat('MMM dd').format(record.dueDate)}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ),
                  if (!isMobile)
                    DataCell(
                      Text(record.id,
                          style: const TextStyle(
                              fontFamily: 'monospace',
                              color: Color(0xFF4facfe))),
                    ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4facfe).withOpacity(0.2),
                        border: Border.all(
                            color: const Color(0xFF4facfe).withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(record.planName,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF4facfe))),
                    ),
                  ),
                  DataCell(
                    Text('\$${record.amountDue}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  if (!isMobile)
                    DataCell(
                      record.status == 'Paid'
                          ? Text(record.paymentMethod)
                          : DropdownButton<String>(
                              value: record.paymentMethod,
                              onChanged: (newValue) {
                                if (newValue != null) {
                                  _handlePaymentMethodChange(
                                      record.id, newValue);
                                }
                              },
                              dropdownColor: const Color(0xFF1a1a1a),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                              items: ['Cash', 'Card', 'UPI', 'Bank Transfer']
                                  .map((method) => DropdownMenuItem(
                                        value: method,
                                        child: Text(method),
                                      ))
                                  .toList(),
                            ),
                    ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(record.status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        record.status == 'Paid' ? '✓ Paid' : '⚠ Not Paid',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ),
                  DataCell(
                    record.status == 'Not Paid' &&
                            record.paymentMethod == 'Cash'
                        ? ElevatedButton(
                            onPressed: () => _handleMarkAsPaid(record.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4ecdc4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Mark Paid',
                                style: TextStyle(fontSize: 10)),
                          )
                        : record.status == 'Paid'
                            ? const Text('✓',
                                style: TextStyle(
                                    color: Color(0xFF4ecdc4), fontSize: 16))
                            : const Text('Pending',
                                style: TextStyle(
                                    color: Colors.white54, fontSize: 12)),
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
            '🔍',
            style: TextStyle(fontSize: isMobile ? 60 : 80),
          ),
          const SizedBox(height: 16),
          const Text(
            'No billing records found matching your search criteria',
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

// Billing Record Model
class BillingRecord {
  final String id;
  final String memberName;
  final String planName;
  final int amountDue;
  final String paymentMethod;
  final String status;
  final DateTime dueDate;
  final DateTime? paidDate;

  BillingRecord({
    required this.id,
    required this.memberName,
    required this.planName,
    required this.amountDue,
    required this.paymentMethod,
    required this.status,
    required this.dueDate,
    this.paidDate,
  });

  BillingRecord copyWith({
    String? id,
    String? memberName,
    String? planName,
    int? amountDue,
    String? paymentMethod,
    String? status,
    DateTime? dueDate,
    DateTime? paidDate,
  }) {
    return BillingRecord(
      id: id ?? this.id,
      memberName: memberName ?? this.memberName,
      planName: planName ?? this.planName,
      amountDue: amountDue ?? this.amountDue,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      paidDate: paidDate ?? this.paidDate,
    );
  }
}
