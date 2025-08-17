import 'dart:ui';
import 'package:flutter/material.dart';
import 'add_equipment_page.dart';

class EquipmentManagementPage extends StatefulWidget {
  const EquipmentManagementPage({super.key});

  @override
  State<EquipmentManagementPage> createState() =>
      _EquipmentManagementPageState();
}

class _EquipmentManagementPageState extends State<EquipmentManagementPage>
    with TickerProviderStateMixin {
  String searchTerm = '';
  String statusFilter = 'All';
  String locationFilter = 'All';
  String viewMode = 'cards'; // 'cards' or 'table'
  List<Equipment> equipmentData = [];
  bool isVisible = false;
  bool isMobile = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Mock Data
  final List<Equipment> initialEquipmentData = [
    Equipment(
      id: 'EQ001',
      name: 'NordicTrack Commercial X32i',
      itemCode: 'NT-X32I-001',
      category: 'Cardio',
      lastServiceDate: DateTime(2024, 1, 15),
      nextServiceDate: DateTime(2024, 4, 15),
      serviceStatus: 'Excellent',
      location: 'Cardio Zone A',
      manufacturer: 'NordicTrack',
      model: 'Commercial X32i',
      serialNumber: 'NT20240115001',
      purchaseDate: DateTime(2023, 6, 15),
      warrantyExpiry: DateTime(2026, 6, 15),
      cost: '\$4,999',
      condition: 95,
      usageHours: 1250,
    ),
    Equipment(
      id: 'EQ002',
      name: 'Hammer Strength Leg Press',
      itemCode: 'HS-LP-002',
      category: 'Strength',
      lastServiceDate: DateTime(2023, 12, 10),
      nextServiceDate: DateTime(2024, 3, 10),
      serviceStatus: 'Needs Service',
      location: 'Weight Room B',
      manufacturer: 'Life Fitness',
      model: 'Hammer Strength',
      serialNumber: 'HS20221208002',
      purchaseDate: DateTime(2022, 12, 8),
      warrantyExpiry: DateTime(2024, 12, 8),
      cost: '\$8,500',
      condition: 78,
      usageHours: 3200,
    ),
    Equipment(
      id: 'EQ003',
      name: 'Concept2 Model D Rower',
      itemCode: 'C2-MD-003',
      category: 'Cardio',
      lastServiceDate: DateTime(2024, 1, 20),
      nextServiceDate: DateTime(2024, 7, 20),
      serviceStatus: 'Excellent',
      location: 'Functional Training',
      manufacturer: 'Concept2',
      model: 'Model D',
      serialNumber: 'C220240120003',
      purchaseDate: DateTime(2023, 8, 20),
      warrantyExpiry: DateTime(2025, 8, 20),
      cost: '\$1,200',
      condition: 92,
      usageHours: 800,
    ),
    Equipment(
      id: 'EQ004',
      name: 'TechnoGym Selection Pro',
      itemCode: 'TG-SP-004',
      category: 'Strength',
      lastServiceDate: DateTime(2023, 11, 5),
      nextServiceDate: DateTime(2024, 2, 5),
      serviceStatus: 'Needs Repair',
      location: 'Weight Room A',
      manufacturer: 'TechnoGym',
      model: 'Selection Pro',
      serialNumber: 'TG20231105004',
      purchaseDate: DateTime(2022, 10, 15),
      warrantyExpiry: DateTime(2024, 10, 15),
      cost: '\$12,000',
      condition: 65,
      usageHours: 4500,
    ),
    Equipment(
      id: 'EQ005',
      name: 'Peloton Commercial Bike+',
      itemCode: 'PL-CB-005',
      category: 'Cardio',
      lastServiceDate: DateTime(2024, 1, 18),
      nextServiceDate: DateTime(2024, 4, 18),
      serviceStatus: 'Good',
      location: 'Spin Studio',
      manufacturer: 'Peloton',
      model: 'Commercial Bike+',
      serialNumber: 'PL20240118005',
      purchaseDate: DateTime(2023, 9, 12),
      warrantyExpiry: DateTime(2025, 9, 12),
      cost: '\$2,800',
      condition: 88,
      usageHours: 950,
    ),
    Equipment(
      id: 'EQ006',
      name: 'Matrix Ultra Treadmill',
      itemCode: 'MX-UT-006',
      category: 'Cardio',
      lastServiceDate: DateTime(2024, 1, 12),
      nextServiceDate: DateTime(2024, 4, 12),
      serviceStatus: 'Excellent',
      location: 'Cardio Zone B',
      manufacturer: 'Matrix',
      model: 'Ultra Series',
      serialNumber: 'MX20240112006',
      purchaseDate: DateTime(2023, 5, 22),
      warrantyExpiry: DateTime(2026, 5, 22),
      cost: '\$6,500',
      condition: 96,
      usageHours: 1100,
    ),
    Equipment(
      id: 'EQ007',
      name: 'Cybex Arc Trainer',
      itemCode: 'CX-AT-007',
      category: 'Cardio',
      lastServiceDate: DateTime(2023, 10, 20),
      nextServiceDate: DateTime(2024, 1, 20),
      serviceStatus: 'Overdue',
      location: 'Cardio Zone A',
      manufacturer: 'Cybex',
      model: 'Arc Trainer 770AT',
      serialNumber: 'CX20231020007',
      purchaseDate: DateTime(2022, 7, 18),
      warrantyExpiry: DateTime(2024, 7, 18),
      cost: '\$7,200',
      condition: 72,
      usageHours: 3800,
    ),
    Equipment(
      id: 'EQ008',
      name: 'StairMaster StepMill SM3',
      itemCode: 'SM-SM3-008',
      category: 'Cardio',
      lastServiceDate: DateTime(2024, 1, 8),
      nextServiceDate: DateTime(2024, 4, 8),
      serviceStatus: 'Good',
      location: 'Cardio Zone B',
      manufacturer: 'StairMaster',
      model: 'StepMill SM3',
      serialNumber: 'SM20240108008',
      purchaseDate: DateTime(2023, 1, 28),
      warrantyExpiry: DateTime(2025, 1, 28),
      cost: '\$4,200',
      condition: 85,
      usageHours: 1800,
    ),
  ];

  @override
  void initState() {
    super.initState();
    equipmentData = initialEquipmentData;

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

  List<Equipment> get filteredEquipment {
    return equipmentData.where((equipment) {
      final matchesSearch = equipment.name
              .toLowerCase()
              .contains(searchTerm.toLowerCase()) ||
          equipment.itemCode.toLowerCase().contains(searchTerm.toLowerCase()) ||
          equipment.manufacturer
              .toLowerCase()
              .contains(searchTerm.toLowerCase());

      final matchesStatus =
          statusFilter == 'All' || equipment.serviceStatus == statusFilter;
      final matchesLocation =
          locationFilter == 'All' || equipment.location == locationFilter;

      return matchesSearch && matchesStatus && matchesLocation;
    }).toList();
  }

  int get totalEquipment => filteredEquipment.length;
  int get excellentCondition =>
      filteredEquipment.where((eq) => eq.serviceStatus == 'Excellent').length;
  int get needsService => filteredEquipment
      .where((eq) => ['Needs Service', 'Needs Repair', 'Overdue']
          .contains(eq.serviceStatus))
      .length;
  int get avgCondition {
    if (filteredEquipment.isEmpty) return 0;
    return (filteredEquipment.fold(0, (sum, eq) => sum + eq.condition) /
            filteredEquipment.length)
        .round();
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Excellent':
        return const Color(0xFF4ecdc4);
      case 'Good':
        return const Color(0xFF4facfe);
      case 'Needs Service':
        return const Color(0xFFfeca57);
      case 'Needs Repair':
        return const Color(0xFFff6b6b);
      case 'Overdue':
        return const Color(0xFFff6b6b);
      default:
        return Colors.grey;
    }
  }

  Color getConditionColor(int condition) {
    if (condition >= 90) return const Color(0xFF4ecdc4);
    if (condition >= 75) return const Color(0xFF4facfe);
    if (condition >= 60) return const Color(0xFFfeca57);
    return const Color(0xFFff6b6b);
  }

  void _handleEdit(String id) {
    debugPrint('Edit equipment: $id');
    // TODO: Navigate to edit page
  }

  void _handleService(String id) {
    debugPrint('Schedule service: $id');
    // TODO: Open service dialog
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
                          '📦 Equipment Management',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: isMobile ? 24 : 28,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Advanced equipment tracking and maintenance management system',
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

                // Statistics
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
                      _buildStatCard(
                          '📦', 'Total Equipment', '$totalEquipment'),
                      _buildStatCard(
                          '✅', 'Excellent Condition', '$excellentCondition'),
                      _buildStatCard('⚠️', 'Needs Attention', '$needsService'),
                      _buildStatCard(
                          '📊', 'Average Condition', '$avgCondition%'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Control Panel
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    padding: EdgeInsets.all(isMobile ? 16 : 20),
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(255, 255, 255, 0.03),
                      borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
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
                        // Search and Filters Row
                        if (isMobile)
                          Column(
                            children: [
                              _buildSearchBar(),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(child: _buildStatusFilter()),
                                  const SizedBox(width: 12),
                                  Expanded(child: _buildLocationFilter()),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(child: _buildViewToggle()),
                                  const SizedBox(width: 12),
                                  Expanded(child: _buildAddButton()),
                                ],
                              ),
                            ],
                          )
                        else
                          Row(
                            children: [
                              Expanded(child: _buildSearchBar()),
                              const SizedBox(width: 16),
                              _buildStatusFilter(),
                              const SizedBox(width: 16),
                              _buildLocationFilter(),
                              const SizedBox(width: 16),
                              _buildViewToggle(),
                              const SizedBox(width: 16),
                              _buildAddButton(),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Equipment Display
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: filteredEquipment.isNotEmpty
                      ? _buildEquipmentGrid()
                      : _buildNoResults(),
                ),
              ],
            ),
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

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromRGBO(255, 255, 255, 0.1),
        ),
      ),
      child: TextField(
        onChanged: (value) => setState(() => searchTerm = value),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search equipment, codes, or manufacturers...',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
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
    );
  }

  Widget _buildStatusFilter() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromRGBO(255, 255, 255, 0.1),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: statusFilter,
          onChanged: (value) => setState(() => statusFilter = value!),
          dropdownColor: const Color(0xFF1a1a1a),
          style: const TextStyle(color: Colors.white),
          isExpanded: true,
          items: [
            'All',
            'Excellent',
            'Good',
            'Needs Service',
            'Needs Repair',
            'Overdue'
          ]
              .map((status) => DropdownMenuItem(
                    value: status,
                    child: Text(status == 'All' ? 'All Status' : status),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildLocationFilter() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromRGBO(255, 255, 255, 0.1),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: locationFilter,
          onChanged: (value) => setState(() => locationFilter = value!),
          dropdownColor: const Color(0xFF1a1a1a),
          style: const TextStyle(color: Colors.white),
          isExpanded: true,
          items: [
            'All',
            'Cardio Zone A',
            'Cardio Zone B',
            'Weight Room A',
            'Weight Room B',
            'Functional Training',
            'Spin Studio'
          ]
              .map((location) => DropdownMenuItem(
                    value: location,
                    child: Text(location == 'All' ? 'All Locations' : location),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildViewToggle() {
    return Container(
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => viewMode = 'cards'),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 12 : 16,
                  vertical: isMobile ? 8 : 10,
                ),
                decoration: BoxDecoration(
                  color: viewMode == 'cards'
                      ? const Color(0xFF4facfe)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '📋 Cards',
                  style: TextStyle(
                    color: viewMode == 'cards' ? Colors.white : Colors.white70,
                    fontWeight: viewMode == 'cards'
                        ? FontWeight.w600
                        : FontWeight.normal,
                    fontSize: isMobile ? 14 : 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => viewMode = 'table'),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 12 : 16,
                  vertical: isMobile ? 8 : 10,
                ),
                decoration: BoxDecoration(
                  color: viewMode == 'table'
                      ? const Color(0xFF4facfe)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '📊 Table',
                  style: TextStyle(
                    color: viewMode == 'table' ? Colors.white : Colors.white70,
                    fontWeight: viewMode == 'table'
                        ? FontWeight.w600
                        : FontWeight.normal,
                    fontSize: isMobile ? 14 : 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AddEquipmentPage(),
          ),
        );
      },
      icon: const Text('➕', style: TextStyle(fontSize: 16)),
      label: Text(isMobile ? 'Add' : 'Add Equipment'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4facfe),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 24,
          vertical: isMobile ? 12 : 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildEquipmentGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile ? 0.8 : 0.7,
      ),
      itemCount: filteredEquipment.length,
      itemBuilder: (context, index) {
        final equipment = filteredEquipment[index];
        return _buildEquipmentCard(equipment);
      },
    );
  }

  Widget _buildEquipmentCard(Equipment equipment) {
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        equipment.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: isMobile ? 16 : 18,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(255, 255, 255, 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          equipment.itemCode,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: getStatusColor(equipment.serviceStatus),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    equipment.serviceStatus,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Info Grid
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                          child:
                              _buildInfoItem('Location', equipment.location)),
                      Expanded(
                          child: _buildInfoItem(
                              'Manufacturer', equipment.manufacturer)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: _buildInfoItem('Last Service',
                              '${equipment.lastServiceDate.day}/${equipment.lastServiceDate.month}/${equipment.lastServiceDate.year}')),
                      Expanded(
                          child: _buildInfoItem('Usage Hours',
                              '${equipment.usageHours.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}h')),
                    ],
                  ),
                ],
              ),
            ),

            // Condition Bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'EQUIPMENT CONDITION',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        '${equipment.condition}%',
                        style: TextStyle(
                          color: getConditionColor(equipment.condition),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(255, 255, 255, 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: equipment.condition / 100,
                      child: Container(
                        decoration: BoxDecoration(
                          color: getConditionColor(equipment.condition),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _handleEdit(equipment.id),
                    icon: const Text('✏️', style: TextStyle(fontSize: 14)),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(
                        color: Color.fromRGBO(255, 255, 255, 0.1),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _handleService(equipment.id),
                    icon: const Text('🔧', style: TextStyle(fontSize: 14)),
                    label: const Text('Service'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4facfe),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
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
            'No equipment found matching your criteria',
            style: TextStyle(color: Colors.white70, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Equipment Model
class Equipment {
  final String id;
  final String name;
  final String itemCode;
  final String category;
  final DateTime lastServiceDate;
  final DateTime nextServiceDate;
  final String serviceStatus;
  final String location;
  final String manufacturer;
  final String model;
  final String serialNumber;
  final DateTime purchaseDate;
  final DateTime warrantyExpiry;
  final String cost;
  final int condition;
  final int usageHours;

  Equipment({
    required this.id,
    required this.name,
    required this.itemCode,
    required this.category,
    required this.lastServiceDate,
    required this.nextServiceDate,
    required this.serviceStatus,
    required this.location,
    required this.manufacturer,
    required this.model,
    required this.serialNumber,
    required this.purchaseDate,
    required this.warrantyExpiry,
    required this.cost,
    required this.condition,
    required this.usageHours,
  });
}
