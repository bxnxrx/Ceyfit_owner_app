import 'package:flutter/material.dart';

class AddEquipmentPage extends StatefulWidget {
  const AddEquipmentPage({super.key});

  @override
  State<AddEquipmentPage> createState() => _AddEquipmentPageState();
}

class _AddEquipmentPageState extends State<AddEquipmentPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  bool _showSuccess = false;
  bool _isMobile = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Form controllers
  final TextEditingController _equipmentNameController =
      TextEditingController();
  final TextEditingController _itemCodeController = TextEditingController();
  final TextEditingController _purchaseDateController = TextEditingController();
  final TextEditingController _lastServiceDateController =
      TextEditingController();
  final TextEditingController _nextServiceDueController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Form values
  String _condition = 'Good';
  String _location = 'Cardio Zone';

  // Error messages
  Map<String, String?> _errors = {};

  final List<String> _locationOptions = [
    'Cardio Zone',
    'Weight Area',
    'Free Weights',
    'Functional Training',
    'Group Fitness Studio',
    'Spin Studio',
    'Stretching Area',
    'Locker Room',
    'Reception',
    'Storage Room',
  ];

  final List<Map<String, String>> _conditionOptions = [
    {'value': 'Excellent', 'label': 'Excellent - Like new condition'},
    {'value': 'Good', 'label': 'Good - Working properly'},
    {'value': 'Fair', 'label': 'Fair - Minor issues'},
    {'value': 'Needs Maintenance', 'label': 'Needs Maintenance'},
    {'value': 'Needs Repair', 'label': 'Needs Repair'},
    {'value': 'Out of Service', 'label': 'Out of Service'},
  ];

  @override
  void initState() {
    super.initState();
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

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _equipmentNameController.dispose();
    _itemCodeController.dispose();
    _purchaseDateController.dispose();
    _lastServiceDateController.dispose();
    _nextServiceDueController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isMobile = MediaQuery.of(context).size.width <= 768;
  }

  bool _validateForm() {
    _errors.clear();

    if (_equipmentNameController.text.trim().isEmpty) {
      _errors['equipmentName'] = 'Equipment name is required';
    }

    if (_itemCodeController.text.trim().isEmpty) {
      _errors['itemCode'] = 'Item code is required';
    }

    if (_purchaseDateController.text.isEmpty) {
      _errors['purchaseDate'] = 'Purchase date is required';
    }

    if (_lastServiceDateController.text.isEmpty) {
      _errors['lastServiceDate'] = 'Last service date is required';
    }

    if (_nextServiceDueController.text.isEmpty) {
      _errors['nextServiceDue'] = 'Next service due date is required';
    }

    // Validate date logic
    if (_purchaseDateController.text.isNotEmpty &&
        _lastServiceDateController.text.isNotEmpty) {
      final purchaseDate = DateTime.parse(_purchaseDateController.text);
      final lastServiceDate = DateTime.parse(_lastServiceDateController.text);
      if (lastServiceDate.isBefore(purchaseDate)) {
        _errors['lastServiceDate'] =
            'Last service date cannot be before purchase date';
      }
    }

    if (_lastServiceDateController.text.isNotEmpty &&
        _nextServiceDueController.text.isNotEmpty) {
      final lastServiceDate = DateTime.parse(_lastServiceDateController.text);
      final nextServiceDate = DateTime.parse(_nextServiceDueController.text);
      if (nextServiceDate.isBefore(lastServiceDate) ||
          nextServiceDate.isAtSameMomentAs(lastServiceDate)) {
        _errors['nextServiceDue'] =
            'Next service date must be after last service date';
      }
    }

    setState(() {});
    return _errors.isEmpty;
  }

  Future<void> _handleSubmit() async {
    if (!_validateForm()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      debugPrint('Equipment data submitted: {');
      debugPrint('  equipmentName: ${_equipmentNameController.text}');
      debugPrint('  itemCode: ${_itemCodeController.text}');
      debugPrint('  purchaseDate: ${_purchaseDateController.text}');
      debugPrint('  lastServiceDate: ${_lastServiceDateController.text}');
      debugPrint('  nextServiceDue: ${_nextServiceDueController.text}');
      debugPrint('  condition: $_condition');
      debugPrint('  location: $_location');
      debugPrint('  notes: ${_notesController.text}');
      debugPrint('  submittedAt: ${DateTime.now().toIso8601String()}');
      debugPrint('}');

      // Show success message
      setState(() {
        _showSuccess = true;
      });

      // Reset form after successful submission
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _equipmentNameController.clear();
            _itemCodeController.clear();
            _purchaseDateController.clear();
            _lastServiceDateController.clear();
            _nextServiceDueController.clear();
            _notesController.clear();
            _condition = 'Good';
            _location = 'Cardio Zone';
            _showSuccess = false;
          });
        }
      });
    } catch (error) {
      debugPrint('Submission error: $error');
      setState(() {
        _errors['general'] = 'Failed to save equipment. Please try again.';
      });
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  void _clearError(String field) {
    if (_errors[field] != null) {
      setState(() {
        _errors.remove(field);
      });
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
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Add New Equipment',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
        body: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(_isMobile ? 16 : 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Breadcrumb
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            'Equipment Management',
                            style: TextStyle(
                              color: Color(0xFF4facfe),
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const Text(
                          ' › Add Equipment',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Header
                    Text(
                      '➕ Add New Equipment',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: _isMobile ? 24 : 28,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add new gym equipment to your inventory management system',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: _isMobile ? 16 : 17,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Form Container
                    Container(
                      padding: EdgeInsets.all(_isMobile ? 20 : 32),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(255, 255, 255, 0.03),
                        borderRadius:
                            BorderRadius.circular(_isMobile ? 16 : 24),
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
                          // Success Message
                          if (_showSuccess)
                            Container(
                              margin: const EdgeInsets.only(bottom: 24),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4ecdc4),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Text('✅', style: TextStyle(fontSize: 20)),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Equipment added successfully! The form has been reset.',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // General Error
                          if (_errors['general'] != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 24),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFff6b6b),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Text('❌',
                                      style: TextStyle(fontSize: 20)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _errors['general']!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Form Fields
                          _buildFormGrid(),
                          const SizedBox(height: 32),

                          // Action Buttons
                          _buildActionButtons(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormGrid() {
    return Column(
      children: [
        // Basic Information
        if (_isMobile)
          Column(
            children: [
              _buildFormField(
                'Equipment Name',
                _equipmentNameController,
                'equipmentName',
                'e.g., Treadmill Pro X1',
                isRequired: true,
              ),
              _buildFormField(
                'Item Code / ID',
                _itemCodeController,
                'itemCode',
                'e.g., TREAD-001',
                isRequired: true,
                helpText: 'Unique identifier for tracking',
              ),
              _buildDateField(
                'Purchase Date',
                _purchaseDateController,
                'purchaseDate',
                isRequired: true,
              ),
              _buildDateField(
                'Last Service Date',
                _lastServiceDateController,
                'lastServiceDate',
                isRequired: true,
              ),
              _buildDateField(
                'Next Service Due',
                _nextServiceDueController,
                'nextServiceDue',
                isRequired: true,
              ),
              _buildDropdownField(
                'Condition / Status',
                _condition,
                _conditionOptions
                    .map((option) => DropdownMenuItem(
                          value: option['value'],
                          child: Text(option['label']!),
                        ))
                    .toList(),
                (value) => setState(() => _condition = value!),
              ),
              _buildDropdownField(
                'Location',
                _location,
                _locationOptions
                    .map((location) => DropdownMenuItem(
                          value: location,
                          child: Text(location),
                        ))
                    .toList(),
                (value) => setState(() => _location = value!),
              ),
            ],
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildFormField(
                      'Equipment Name',
                      _equipmentNameController,
                      'equipmentName',
                      'e.g., Treadmill Pro X1',
                      isRequired: true,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildFormField(
                      'Item Code / ID',
                      _itemCodeController,
                      'itemCode',
                      'e.g., TREAD-001',
                      isRequired: true,
                      helpText: 'Unique identifier for tracking',
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(
                      'Purchase Date',
                      _purchaseDateController,
                      'purchaseDate',
                      isRequired: true,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildDateField(
                      'Last Service Date',
                      _lastServiceDateController,
                      'lastServiceDate',
                      isRequired: true,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(
                      'Next Service Due',
                      _nextServiceDueController,
                      'nextServiceDue',
                      isRequired: true,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildDropdownField(
                      'Condition / Status',
                      _condition,
                      _conditionOptions
                          .map((option) => DropdownMenuItem(
                                value: option['value'],
                                child: Text(option['label']!),
                              ))
                          .toList(),
                      (value) => setState(() => _condition = value!),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildDropdownField(
                      'Location',
                      _location,
                      _locationOptions
                          .map((location) => DropdownMenuItem(
                                value: location,
                                child: Text(location),
                              ))
                          .toList(),
                      (value) => setState(() => _location = value!),
                    ),
                  ),
                  const Expanded(child: SizedBox()), // Empty space
                ],
              ),
            ],
          ),

        // Notes Field (Full Width)
        _buildNotesField(),
      ],
    );
  }

  Widget _buildFormField(
    String label,
    TextEditingController controller,
    String fieldName,
    String placeholder, {
    bool isRequired = false,
    String? helpText,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: _isMobile ? 20 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label${isRequired ? ' *' : ''}',
            style: TextStyle(
              fontSize: _isMobile ? 16 : 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            style: TextStyle(
              color: Colors.white,
              fontSize: _isMobile ? 18 : 16,
            ),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
              filled: true,
              fillColor: const Color.fromRGBO(255, 255, 255, 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color.fromRGBO(255, 255, 255, 0.1),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _errors[fieldName] != null
                      ? const Color(0xFFff6b6b)
                      : const Color.fromRGBO(255, 255, 255, 0.1),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF4facfe),
                  width: 2,
                ),
              ),
              contentPadding: EdgeInsets.all(_isMobile ? 16 : 14),
            ),
            onChanged: (value) => _clearError(fieldName),
          ),
          if (_errors[fieldName] != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _errors[fieldName]!,
                style: const TextStyle(
                  color: Color(0xFFff6b6b),
                  fontSize: 14,
                ),
              ),
            ),
          if (helpText != null && _errors[fieldName] == null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                helpText,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDateField(
    String label,
    TextEditingController controller,
    String fieldName, {
    bool isRequired = false,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: _isMobile ? 20 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label${isRequired ? ' *' : ''}',
            style: TextStyle(
              fontSize: _isMobile ? 16 : 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            style: TextStyle(
              color: Colors.white,
              fontSize: _isMobile ? 18 : 16,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color.fromRGBO(255, 255, 255, 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color.fromRGBO(255, 255, 255, 0.1),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _errors[fieldName] != null
                      ? const Color(0xFFff6b6b)
                      : const Color.fromRGBO(255, 255, 255, 0.1),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF4facfe),
                  width: 2,
                ),
              ),
              contentPadding: EdgeInsets.all(_isMobile ? 16 : 14),
              suffixIcon: const Icon(
                Icons.calendar_today,
                color: Colors.white54,
              ),
            ),
            readOnly: true,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                controller.text = picked.toIso8601String().split('T')[0];
                _clearError(fieldName);
              }
            },
            onChanged: (value) => _clearError(fieldName),
          ),
          if (_errors[fieldName] != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _errors[fieldName]!,
                style: const TextStyle(
                  color: Color(0xFFff6b6b),
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    String value,
    List<DropdownMenuItem<String>> items,
    void Function(String?) onChanged,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: _isMobile ? 20 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: _isMobile ? 16 : 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: _isMobile ? 16 : 14),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(255, 255, 255, 0.05),
              border: Border.all(
                color: const Color.fromRGBO(255, 255, 255, 0.1),
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                onChanged: onChanged,
                dropdownColor: const Color(0xFF1a1a1a),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: _isMobile ? 18 : 16,
                ),
                isExpanded: true,
                items: items,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesField() {
    return Container(
      margin: EdgeInsets.only(bottom: _isMobile ? 20 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notes / Description',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _notesController,
            maxLines: 4,
            style: TextStyle(
              color: Colors.white,
              fontSize: _isMobile ? 18 : 16,
            ),
            decoration: InputDecoration(
              hintText:
                  'Additional details, specifications, or maintenance notes...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
              filled: true,
              fillColor: const Color.fromRGBO(255, 255, 255, 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color.fromRGBO(255, 255, 255, 0.1),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color.fromRGBO(255, 255, 255, 0.1),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF4facfe),
                  width: 2,
                ),
              ),
              contentPadding: EdgeInsets.all(_isMobile ? 16 : 14),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Optional additional information',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: EdgeInsets.only(top: _isMobile ? 20 : 24),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Color.fromRGBO(255, 255, 255, 0.1),
          ),
        ),
      ),
      child: Column(
        children: _isMobile
            ? [
                // Mobile: Stacked buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: !_isSubmitting ? _handleSubmit : null,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('💾', style: TextStyle(fontSize: 16)),
                    label: Text(_isSubmitting ? 'Saving...' : 'Save Equipment'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4facfe),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back to Equipment List'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(
                        color: Color.fromRGBO(255, 255, 255, 0.1),
                      ),
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ]
            : [
                // Desktop: Row of buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back to Equipment List'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(
                          color: Color.fromRGBO(255, 255, 255, 0.1),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: !_isSubmitting ? _handleSubmit : null,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('💾', style: TextStyle(fontSize: 16)),
                      label:
                          Text(_isSubmitting ? 'Saving...' : 'Save Equipment'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4facfe),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
      ),
    );
  }
}
