import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class AddMemberPage extends StatefulWidget {
  const AddMemberPage({super.key});

  @override
  State<AddMemberPage> createState() => _AddMemberPageState();
}

class _AddMemberPageState extends State<AddMemberPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  bool isMobile = false;
  bool isVisible = false;
  bool endDateManuallyEdited = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Form Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _healthIssuesController = TextEditingController();

  // Form Data
  DateTime? _dateOfBirth;
  String? _membershipType;
  DateTime? _startDate;
  String? _duration;
  DateTime? _endDate;
  bool _requiresMedicalClearance = false;
  File? _memberPhoto;

  // Validation errors
  Map<String, String> _errors = {};
  Set<String> _touched = {};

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
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _addressController.dispose();
    _healthIssuesController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.of(context).size.width;
    setState(() {
      isMobile = width <= 768;
    });
  }

  void _validateField(String fieldName, dynamic value) {
    setState(() {
      _errors.remove(fieldName);

      switch (fieldName) {
        case 'name':
          if (value == null || value.toString().trim().isEmpty) {
            _errors[fieldName] = 'Full name is required';
          } else if (value.toString().trim().length < 2) {
            _errors[fieldName] = 'Name must be at least 2 characters';
          }
          break;

        case 'email':
          if (value == null || value.toString().trim().isEmpty) {
            _errors[fieldName] = 'Email is required';
          } else if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
              .hasMatch(value.toString())) {
            _errors[fieldName] = 'Please enter a valid email address';
          }
          break;

        case 'phone':
        case 'emergencyPhone':
          final phoneDigits = value.toString().replaceAll(RegExp(r'\D'), '');
          if (phoneDigits.isEmpty) {
            _errors[fieldName] = 'Phone number is required';
          } else if (phoneDigits.length < 10 || phoneDigits.length > 15) {
            _errors[fieldName] = 'Phone number must be 10-15 digits';
          }
          break;

        case 'dob':
          if (value == null) {
            _errors[fieldName] = 'Date of birth is required';
          } else {
            final age =
                DateTime.now().difference(value as DateTime).inDays / 365;
            if (age < 16) {
              _errors[fieldName] = 'Member must be at least 16 years old';
            }
          }
          break;

        case 'membershipType':
          if (value == null || value.toString().isEmpty) {
            _errors[fieldName] = 'Membership type is required';
          }
          break;

        case 'startDate':
          if (value == null) {
            _errors[fieldName] = 'Start date is required';
          } else if ((value as DateTime)
              .isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
            _errors[fieldName] = 'Start date must be today or later';
          }
          break;

        case 'duration':
          if (value == null || value.toString().isEmpty) {
            _errors[fieldName] = 'Duration is required';
          }
          break;

        case 'endDate':
          if (value == null) {
            _errors[fieldName] = 'End date is required';
          } else if (_startDate != null &&
              (value as DateTime).isBefore(_startDate!)) {
            _errors[fieldName] = 'End date must be after start date';
          }
          break;

        case 'emergencyName':
          if (value == null || value.toString().trim().isEmpty) {
            _errors[fieldName] = 'Emergency contact name is required';
          }
          break;

        case 'address':
          if (value == null || value.toString().trim().isEmpty) {
            _errors[fieldName] = 'Address is required';
          } else if (value.toString().trim().length < 5) {
            _errors[fieldName] = 'Address must be at least 5 characters';
          }
          break;

        case 'healthIssues':
          if (value != null &&
              value.toString().trim().isNotEmpty &&
              value.toString().trim().length < 5) {
            _errors[fieldName] =
                'Health issues must be at least 5 characters if provided';
          }
          break;

        case 'photo':
          if (value == null) {
            _errors[fieldName] = 'Member photo is required';
          }
          break;
      }
    });
  }

  void _calculateEndDate() {
    if (_startDate != null && _duration != null && !endDateManuallyEdited) {
      final months = int.parse(_duration!);
      setState(() {
        _endDate = DateTime(
            _startDate!.year, _startDate!.month + months, _startDate!.day);
      });
    }
  }

  bool _isFormValid() {
    return _nameController.text.trim().isNotEmpty &&
        _emailController.text.trim().isNotEmpty &&
        _phoneController.text.trim().isNotEmpty &&
        _dateOfBirth != null &&
        _membershipType != null &&
        _startDate != null &&
        _duration != null &&
        _endDate != null &&
        _emergencyNameController.text.trim().isNotEmpty &&
        _emergencyPhoneController.text.trim().isNotEmpty &&
        _addressController.text.trim().isNotEmpty &&
        _memberPhoto != null &&
        _errors.isEmpty;
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _memberPhoto = File(pickedFile.path);
          _errors.remove('photo');
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _memberPhoto = File(pickedFile.path);
          _errors.remove('photo');
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error taking photo: $e')),
      );
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color.fromRGBO(255, 255, 255, 0.05),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Photo Source',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildImageSourceButton(
                    '📷',
                    'Camera',
                    _pickImageFromCamera,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildImageSourceButton(
                    '🖼️',
                    'Gallery',
                    _pickImage,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSourceButton(
      String emoji, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color.fromRGBO(255, 255, 255, 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.2)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resetForm() {
    setState(() {
      _nameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _emergencyNameController.clear();
      _emergencyPhoneController.clear();
      _addressController.clear();
      _healthIssuesController.clear();
      _dateOfBirth = null;
      _membershipType = null;
      _startDate = null;
      _duration = null;
      _endDate = null;
      _requiresMedicalClearance = false;
      _memberPhoto = null;
      _errors.clear();
      _touched.clear();
      endDateManuallyEdited = false;
    });
  }

  void _submitForm() {
    // Validate all fields
    _validateField('name', _nameController.text);
    _validateField('email', _emailController.text);
    _validateField('phone', _phoneController.text);
    _validateField('dob', _dateOfBirth);
    _validateField('membershipType', _membershipType);
    _validateField('startDate', _startDate);
    _validateField('duration', _duration);
    _validateField('endDate', _endDate);
    _validateField('emergencyName', _emergencyNameController.text);
    _validateField('emergencyPhone', _emergencyPhoneController.text);
    _validateField('address', _addressController.text);
    _validateField('healthIssues', _healthIssuesController.text);
    _validateField('photo', _memberPhoto);

    if (!_isFormValid()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix all errors before submitting'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Generate member ID
    final memberId =
        'GYM${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

    // Create member data
    final memberData = {
      'id': memberId,
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'dob': _dateOfBirth!.toIso8601String(),
      'membershipType': _membershipType,
      'startDate': _startDate!.toIso8601String(),
      'endDate': _endDate!.toIso8601String(),
      'duration': _duration,
      'emergencyContact': {
        'name': _emergencyNameController.text.trim(),
        'phone': _emergencyPhoneController.text.trim(),
      },
      'address': _addressController.text.trim(),
      'health': {
        'issues': _healthIssuesController.text.trim(),
        'requiresMedicalClearance': _requiresMedicalClearance,
      },
      'photo': _memberPhoto?.path,
    };

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Member $memberId added successfully!'),
        backgroundColor: Colors.green,
      ),
    );

    // Navigate back
    Navigator.pop(context);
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
            'Add New Member',
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Center(
                      child: Column(
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFF4facfe), Color(0xFF4ecdc4)],
                            ).createShader(bounds),
                            child: Text(
                              '👤 Add New Member',
                              style: TextStyle(
                                fontSize: isMobile ? 24 : 32,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Create a new gym membership profile',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: isMobile ? 16 : 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Form Card
                    Container(
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(255, 255, 255, 0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color.fromRGBO(255, 255, 255, 0.1),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.4),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(isMobile ? 20 : 32),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Personal Information Section
                              _buildSectionHeader('👤 Personal Information'),
                              const SizedBox(height: 20),

                              if (isMobile) ...[
                                _buildTextField(
                                    'Full Name', _nameController, 'name'),
                                const SizedBox(height: 16),
                                _buildTextField(
                                    'Email Address', _emailController, 'email',
                                    keyboardType: TextInputType.emailAddress),
                                const SizedBox(height: 16),
                                _buildTextField(
                                    'Phone Number', _phoneController, 'phone',
                                    keyboardType: TextInputType.phone),
                                const SizedBox(height: 16),
                                _buildDateField(
                                    'Date of Birth', _dateOfBirth, 'dob',
                                    (date) {
                                  setState(() => _dateOfBirth = date);
                                  _validateField('dob', date);
                                }),
                              ] else ...[
                                Row(
                                  children: [
                                    Expanded(
                                        child: _buildTextField('Full Name',
                                            _nameController, 'name')),
                                    const SizedBox(width: 16),
                                    Expanded(
                                        child: _buildTextField('Email Address',
                                            _emailController, 'email',
                                            keyboardType:
                                                TextInputType.emailAddress)),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                        child: _buildTextField('Phone Number',
                                            _phoneController, 'phone',
                                            keyboardType: TextInputType.phone)),
                                    const SizedBox(width: 16),
                                    Expanded(
                                        child: _buildDateField('Date of Birth',
                                            _dateOfBirth, 'dob', (date) {
                                      setState(() => _dateOfBirth = date);
                                      _validateField('dob', date);
                                    })),
                                  ],
                                ),
                              ],

                              const SizedBox(height: 32),

                              // Membership Information Section
                              _buildSectionHeader('🏋️ Membership Information'),
                              const SizedBox(height: 20),

                              if (isMobile) ...[
                                _buildDropdownField('Membership Type',
                                    _membershipType, 'membershipType', [
                                  'Basic',
                                  'Premium',
                                  'Elite',
                                ], (value) {
                                  setState(() => _membershipType = value);
                                  _validateField('membershipType', value);
                                }),
                                const SizedBox(height: 16),
                                _buildDateField(
                                    'Start Date', _startDate, 'startDate',
                                    (date) {
                                  setState(() => _startDate = date);
                                  _validateField('startDate', date);
                                  _calculateEndDate();
                                }),
                                const SizedBox(height: 16),
                                _buildDropdownField(
                                    'Duration', _duration, 'duration', [
                                  '1',
                                  '3',
                                  '6',
                                  '12',
                                ], (value) {
                                  setState(() => _duration = value);
                                  _validateField('duration', value);
                                  _calculateEndDate();
                                }, suffixText: 'months'),
                                const SizedBox(height: 16),
                                _buildDateField('End Date', _endDate, 'endDate',
                                    (date) {
                                  setState(() {
                                    _endDate = date;
                                    endDateManuallyEdited = true;
                                  });
                                  _validateField('endDate', date);
                                }),
                              ] else ...[
                                Row(
                                  children: [
                                    Expanded(
                                        child: _buildDropdownField(
                                            'Membership Type',
                                            _membershipType,
                                            'membershipType', [
                                      'Basic',
                                      'Premium',
                                      'Elite',
                                    ], (value) {
                                      setState(() => _membershipType = value);
                                      _validateField('membershipType', value);
                                    })),
                                    const SizedBox(width: 16),
                                    Expanded(
                                        child: _buildDateField('Start Date',
                                            _startDate, 'startDate', (date) {
                                      setState(() => _startDate = date);
                                      _validateField('startDate', date);
                                      _calculateEndDate();
                                    })),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                        child: _buildDropdownField(
                                            'Duration', _duration, 'duration', [
                                      '1',
                                      '3',
                                      '6',
                                      '12',
                                    ], (value) {
                                      setState(() => _duration = value);
                                      _validateField('duration', value);
                                      _calculateEndDate();
                                    }, suffixText: 'months')),
                                    const SizedBox(width: 16),
                                    Expanded(
                                        child: _buildDateField(
                                            'End Date', _endDate, 'endDate',
                                            (date) {
                                      setState(() {
                                        _endDate = date;
                                        endDateManuallyEdited = true;
                                      });
                                      _validateField('endDate', date);
                                    })),
                                  ],
                                ),
                              ],

                              const SizedBox(height: 32),

                              // Emergency Contact Section
                              _buildSectionHeader('🚨 Emergency Contact'),
                              const SizedBox(height: 20),

                              if (isMobile) ...[
                                _buildTextField('Emergency Contact Name',
                                    _emergencyNameController, 'emergencyName'),
                                const SizedBox(height: 16),
                                _buildTextField('Emergency Contact Phone',
                                    _emergencyPhoneController, 'emergencyPhone',
                                    keyboardType: TextInputType.phone),
                              ] else ...[
                                Row(
                                  children: [
                                    Expanded(
                                        child: _buildTextField(
                                            'Emergency Contact Name',
                                            _emergencyNameController,
                                            'emergencyName')),
                                    const SizedBox(width: 16),
                                    Expanded(
                                        child: _buildTextField(
                                            'Emergency Contact Phone',
                                            _emergencyPhoneController,
                                            'emergencyPhone',
                                            keyboardType: TextInputType.phone)),
                                  ],
                                ),
                              ],

                              const SizedBox(height: 32),

                              // Address Section
                              _buildSectionHeader('🏠 Address'),
                              const SizedBox(height: 20),
                              _buildTextField(
                                  'Full Address', _addressController, 'address',
                                  maxLines: 3),

                              const SizedBox(height: 32),

                              // Health Information Section
                              _buildSectionHeader('🏥 Health Information'),
                              const SizedBox(height: 20),
                              _buildTextField('Health Issues (Optional)',
                                  _healthIssuesController, 'healthIssues',
                                  maxLines: 3),
                              const SizedBox(height: 16),
                              _buildCheckboxField('Requires Medical Clearance',
                                  _requiresMedicalClearance, (value) {
                                setState(() =>
                                    _requiresMedicalClearance = value ?? false);
                              }),

                              const SizedBox(height: 32),

                              // Photo Section
                              _buildSectionHeader('📷 Member Photo'),
                              const SizedBox(height: 20),
                              _buildPhotoUpload(),

                              const SizedBox(height: 40),

                              // Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed:
                                          _isFormValid() ? _submitForm : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _isFormValid()
                                            ? const Color(0xFF4facfe)
                                            : Colors.grey,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(
                                          vertical: isMobile ? 16 : 20,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: const [
                                          Text('💾',
                                              style: TextStyle(fontSize: 16)),
                                          SizedBox(width: 8),
                                          Text('Save Member',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _resetForm,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        side: const BorderSide(
                                            color: Colors.white54),
                                        padding: EdgeInsets.symmetric(
                                          vertical: isMobile ? 16 : 20,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: const [
                                          Text('🔄',
                                              style: TextStyle(fontSize: 16)),
                                          SizedBox(width: 8),
                                          Text('Reset',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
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

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white,
        fontSize: isMobile ? 18 : 20,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String fieldName, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label + (fieldName != 'healthIssues' ? ' *' : ''),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color.fromRGBO(255, 255, 255, 0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color.fromRGBO(255, 255, 255, 0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _errors.containsKey(fieldName)
                    ? Colors.red
                    : const Color.fromRGBO(255, 255, 255, 0.1),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF4facfe)),
            ),
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
          ),
          onChanged: (value) => _validateField(fieldName, value),
          onTap: () => _touched.add(fieldName),
        ),
        if (_errors.containsKey(fieldName) && _touched.contains(fieldName))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '⚠️ ${_errors[fieldName]}',
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildDateField(
    String label,
    DateTime? value,
    String fieldName,
    Function(DateTime?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label *',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            _touched.add(fieldName);
            final date = await showDatePicker(
              context: context,
              initialDate: value ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime(2100),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.dark(
                      primary: Color(0xFF4facfe),
                      surface: Color(0xFF1a1a1a),
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (date != null) {
              onChanged(date);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: isMobile ? 14 : 16,
            ),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(255, 255, 255, 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _errors.containsKey(fieldName)
                    ? Colors.red
                    : const Color.fromRGBO(255, 255, 255, 0.1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value != null
                      ? DateFormat('MMM dd, yyyy').format(value)
                      : 'Select date',
                  style: TextStyle(
                    color: value != null ? Colors.white : Colors.white54,
                  ),
                ),
                const Icon(Icons.calendar_today, color: Colors.white54),
              ],
            ),
          ),
        ),
        if (_errors.containsKey(fieldName) && _touched.contains(fieldName))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '⚠️ ${_errors[fieldName]}',
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    String? value,
    String fieldName,
    List<String> options,
    Function(String?) onChanged, {
    String? suffixText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label *',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          onChanged: onChanged,
          onTap: () => _touched.add(fieldName),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color.fromRGBO(255, 255, 255, 0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color.fromRGBO(255, 255, 255, 0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _errors.containsKey(fieldName)
                    ? Colors.red
                    : const Color.fromRGBO(255, 255, 255, 0.1),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF4facfe)),
            ),
            suffixText: suffixText,
            suffixStyle: const TextStyle(color: Colors.white70),
          ),
          dropdownColor: const Color(0xFF1a1a1a),
          items: options.map((option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            );
          }).toList(),
        ),
        if (_errors.containsKey(fieldName) && _touched.contains(fieldName))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '⚠️ ${_errors[fieldName]}',
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildCheckboxField(
      String label, bool value, Function(bool?) onChanged) {
    return Row(
      children: [
        Checkbox(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF4facfe),
        ),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _showImagePickerOptions,
          child: Container(
            width: double.infinity,
            height: _memberPhoto != null ? null : 150,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(255, 255, 255, 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _errors.containsKey('photo')
                    ? Colors.red
                    : const Color.fromRGBO(255, 255, 255, 0.1),
                style: BorderStyle.solid,
              ),
            ),
            child: _memberPhoto != null
                ? Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _memberPhoto!,
                          height: 120,
                          width: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: _showImagePickerOptions,
                            icon: const Icon(Icons.edit,
                                color: Color(0xFF4facfe)),
                            label: const Text(
                              'Change Photo',
                              style: TextStyle(color: Color(0xFF4facfe)),
                            ),
                          ),
                          const SizedBox(width: 16),
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _memberPhoto = null;
                                _errors['photo'] = 'Member photo is required';
                              });
                            },
                            icon: const Icon(Icons.delete, color: Colors.red),
                            label: const Text(
                              'Remove',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '📷',
                        style: TextStyle(fontSize: 40),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Click to upload photo',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'JPG, PNG only • Max 5MB',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (_errors.containsKey('photo'))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '⚠️ ${_errors['photo']}',
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
