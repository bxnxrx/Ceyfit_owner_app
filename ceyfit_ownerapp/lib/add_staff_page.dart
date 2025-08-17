import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddStaffPage extends StatefulWidget {
  const AddStaffPage({super.key});

  @override
  State<AddStaffPage> createState() => _AddStaffPageState();
}

class _AddStaffPageState extends State<AddStaffPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Form controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nicNumberController = TextEditingController();
  final TextEditingController _professionController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  // Image files
  XFile? _staffPhoto;
  XFile? _nicPhotoFront;
  XFile? _nicPhotoBack;

  // Form state
  bool _isSubmitting = false;
  bool _showSuccess = false;
  bool _isMobile = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Error messages
  Map<String, String?> _errors = {};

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
    _fullNameController.dispose();
    _telephoneController.dispose();
    _emailController.dispose();
    _nicNumberController.dispose();
    _professionController.dispose();
    _experienceController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isMobile = MediaQuery.of(context).size.width <= 768;
  }

  // Validation functions
  bool _validateEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
  }

  bool _validateTelephone(String phone) {
    return RegExp(r'^[0-9]{10}$').hasMatch(phone.replaceAll(RegExp(r'\s'), ''));
  }

  bool _validateNIC(String nic) {
    // Old NIC: 9 digits + V
    final oldNICRegex = RegExp(r'^[0-9]{9}[vV]$');
    // New NIC: 12 digits
    final newNICRegex = RegExp(r'^[0-9]{12}$');
    return oldNICRegex.hasMatch(nic) || newNICRegex.hasMatch(nic);
  }

  bool _validateForm() {
    _errors.clear();

    if (_fullNameController.text.trim().length < 2) {
      _errors['fullName'] = 'Full name is required (minimum 2 characters)';
    }

    if (_telephoneController.text.isEmpty) {
      _errors['telephone'] = 'Telephone number is required';
    } else if (!_validateTelephone(_telephoneController.text)) {
      _errors['telephone'] = 'Please enter a valid 10-digit telephone number';
    }

    if (_emailController.text.isEmpty) {
      _errors['email'] = 'Email is required';
    } else if (!_validateEmail(_emailController.text)) {
      _errors['email'] = 'Please enter a valid email address';
    }

    if (_nicNumberController.text.isEmpty) {
      _errors['nicNumber'] = 'NIC number is required';
    } else if (!_validateNIC(_nicNumberController.text)) {
      _errors['nicNumber'] = 'Please enter a valid NIC number';
    }

    if (_professionController.text.trim().length < 2) {
      _errors['profession'] = 'Profession is required (minimum 2 characters)';
    }

    if (_experienceController.text.isEmpty) {
      _errors['experience'] = 'Experience is required';
    } else if (int.tryParse(_experienceController.text) == null ||
        int.parse(_experienceController.text) < 0) {
      _errors['experience'] = 'Please enter a valid number of years';
    }

    if (_addressController.text.trim().length < 5) {
      _errors['address'] = 'Address is required (minimum 5 characters)';
    }

    if (_staffPhoto == null) {
      _errors['staffPhoto'] = 'Staff member photo is required';
    }

    if (_nicPhotoFront == null) {
      _errors['nicPhotoFront'] = 'NIC front photo is required';
    }

    if (_nicPhotoBack == null) {
      _errors['nicPhotoBack'] = 'NIC back photo is required';
    }

    setState(() {});
    return _errors.isEmpty;
  }

  Future<void> _pickImage(String imageType) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        // Check file size (5MB limit)
        final fileSize = await File(image.path).length();
        if (fileSize > 5 * 1024 * 1024) {
          _setError(imageType, 'File size must be less than 5MB');
          return;
        }

        setState(() {
          switch (imageType) {
            case 'staffPhoto':
              _staffPhoto = image;
              break;
            case 'nicPhotoFront':
              _nicPhotoFront = image;
              break;
            case 'nicPhotoBack':
              _nicPhotoBack = image;
              break;
          }
          _errors.remove(imageType);
        });
      }
    } catch (e) {
      _setError(imageType, 'Failed to pick image');
    }
  }

  void _setError(String field, String message) {
    setState(() {
      _errors[field] = message;
    });
  }

  void _removeImage(String imageType) {
    setState(() {
      switch (imageType) {
        case 'staffPhoto':
          _staffPhoto = null;
          break;
        case 'nicPhotoFront':
          _nicPhotoFront = null;
          break;
        case 'nicPhotoBack':
          _nicPhotoBack = null;
          break;
      }
    });
  }

  Future<void> _handleSubmit() async {
    if (!_validateForm()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isSubmitting = false;
      _showSuccess = true;
    });

    // Hide success message after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showSuccess = false;
        });
      }
    });

    // Print data for debugging
    debugPrint('Staff Member Data: {');
    debugPrint('  fullName: ${_fullNameController.text}');
    debugPrint('  telephone: ${_telephoneController.text}');
    debugPrint('  email: ${_emailController.text}');
    debugPrint('  nicNumber: ${_nicNumberController.text}');
    debugPrint('  profession: ${_professionController.text}');
    debugPrint('  experience: ${_experienceController.text}');
    debugPrint('  address: ${_addressController.text}');
    debugPrint('  staffPhoto: ${_staffPhoto?.name}');
    debugPrint('  nicPhotoFront: ${_nicPhotoFront?.name}');
    debugPrint('  nicPhotoBack: ${_nicPhotoBack?.name}');
    debugPrint('}');
  }

  void _handleReset() {
    setState(() {
      _fullNameController.clear();
      _telephoneController.clear();
      _emailController.clear();
      _nicNumberController.clear();
      _professionController.clear();
      _experienceController.clear();
      _addressController.clear();
      _staffPhoto = null;
      _nicPhotoFront = null;
      _nicPhotoBack = null;
      _errors.clear();
    });
  }

  void _handleCancel() {
    Navigator.pop(context);
  }

  bool get _isFormValid {
    return _fullNameController.text.trim().length >= 2 &&
        _validateTelephone(_telephoneController.text) &&
        _validateEmail(_emailController.text) &&
        _validateNIC(_nicNumberController.text) &&
        _professionController.text.trim().length >= 2 &&
        _experienceController.text.isNotEmpty &&
        int.tryParse(_experienceController.text) != null &&
        int.parse(_experienceController.text) >= 0 &&
        _addressController.text.trim().length >= 5 &&
        _staffPhoto != null &&
        _nicPhotoFront != null &&
        _nicPhotoBack != null &&
        _errors.isEmpty;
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
            onPressed: _handleCancel,
          ),
          title: const Text(
            'Add New Staff Member',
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
                    // Header
                    Container(
                      margin: EdgeInsets.only(bottom: _isMobile ? 24 : 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fill in the details below to add a new staff member to your gym',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: _isMobile ? 14 : 16,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Success Alert
                    if (_showSuccess)
                      Container(
                        margin: EdgeInsets.only(bottom: _isMobile ? 20 : 24),
                        padding: EdgeInsets.all(_isMobile ? 12 : 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4ecdc4).withOpacity(0.1),
                          border: Border.all(color: const Color(0xFF4ecdc4)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: _isMobile ? 24 : 20,
                              height: _isMobile ? 24 : 20,
                              decoration: const BoxDecoration(
                                color: Color(0xFF4ecdc4),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Success! Staff member has been added successfully.',
                              style: TextStyle(
                                color: Color(0xFF4ecdc4),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Form Card
                    Container(
                      padding: EdgeInsets.all(_isMobile ? 20 : 32),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(255, 255, 255, 0.03),
                        borderRadius:
                            BorderRadius.circular(_isMobile ? 12 : 16),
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
                          // Form Fields Grid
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
                'Full Name',
                _fullNameController,
                'fullName',
                Icons.person,
                'Enter full name',
              ),
              _buildFormField(
                'Telephone Number',
                _telephoneController,
                'telephone',
                Icons.phone,
                '0771234567',
                keyboardType: TextInputType.phone,
              ),
              _buildFormField(
                'Email Address',
                _emailController,
                'email',
                Icons.email,
                'john.doe@example.com',
                keyboardType: TextInputType.emailAddress,
              ),
              _buildFormField(
                'NIC Number',
                _nicNumberController,
                'nicNumber',
                Icons.credit_card,
                '123456789V or 200012345678',
              ),
              _buildFormField(
                'Profession',
                _professionController,
                'profession',
                Icons.work,
                'e.g., Personal Trainer, Nutritionist',
              ),
              _buildFormField(
                'Experience (Years)',
                _experienceController,
                'experience',
                Icons.access_time,
                '0',
                keyboardType: TextInputType.number,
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
                      'Full Name',
                      _fullNameController,
                      'fullName',
                      Icons.person,
                      'Enter full name',
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildFormField(
                      'Telephone Number',
                      _telephoneController,
                      'telephone',
                      Icons.phone,
                      '0771234567',
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildFormField(
                      'Email Address',
                      _emailController,
                      'email',
                      Icons.email,
                      'john.doe@example.com',
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildFormField(
                      'NIC Number',
                      _nicNumberController,
                      'nicNumber',
                      Icons.credit_card,
                      '123456789V or 200012345678',
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildFormField(
                      'Profession',
                      _professionController,
                      'profession',
                      Icons.work,
                      'e.g., Personal Trainer, Nutritionist',
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: _buildFormField(
                      'Experience (Years)',
                      _experienceController,
                      'experience',
                      Icons.access_time,
                      '0',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ],
          ),

        // Image Upload Section
        if (_isMobile)
          Column(
            children: [
              _buildImageUpload(
                  'Staff Member Photo', 'staffPhoto', _staffPhoto),
              _buildImageUpload(
                  'NIC Photo (Front)', 'nicPhotoFront', _nicPhotoFront),
              _buildImageUpload(
                  'NIC Photo (Back)', 'nicPhotoBack', _nicPhotoBack),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                  child: _buildImageUpload(
                      'Staff Photo', 'staffPhoto', _staffPhoto)),
              const SizedBox(width: 24),
              Expanded(
                  child: _buildImageUpload(
                      'NIC Front', 'nicPhotoFront', _nicPhotoFront)),
              const SizedBox(width: 24),
              Expanded(
                  child: _buildImageUpload(
                      'NIC Back', 'nicPhotoBack', _nicPhotoBack)),
            ],
          ),

        // Address Field (Full Width)
        _buildFormField(
          'Address',
          _addressController,
          'address',
          Icons.location_on,
          'Enter full address',
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildFormField(
    String label,
    TextEditingController controller,
    String fieldName,
    IconData icon,
    String placeholder, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: _isMobile ? 20 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: _isMobile ? 20 : 16, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                '$label *',
                style: TextStyle(
                  fontSize: _isMobile ? 16 : 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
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
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color.fromRGBO(255, 255, 255, 0.1),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _errors[fieldName] != null
                      ? const Color(0xFFff6b6b)
                      : const Color.fromRGBO(255, 255, 255, 0.1),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFFff8a65),
                  width: 2,
                ),
              ),
              contentPadding: EdgeInsets.all(_isMobile ? 16 : 14),
            ),
            onChanged: (value) {
              if (_errors[fieldName] != null) {
                setState(() {
                  _errors.remove(fieldName);
                });
              }
            },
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

  Widget _buildImageUpload(String label, String fieldName, XFile? image) {
    return Container(
      margin: EdgeInsets.only(bottom: _isMobile ? 20 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                fieldName == 'staffPhoto' ? Icons.person : Icons.credit_card,
                size: _isMobile ? 20 : 16,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Text(
                '$label *',
                style: TextStyle(
                  fontSize: _isMobile ? 16 : 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _pickImage(fieldName),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(_isMobile ? 24 : 32),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _errors[fieldName] != null
                      ? const Color(0xFFff6b6b)
                      : const Color.fromRGBO(255, 255, 255, 0.1),
                  width: 2,
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(12),
                color: const Color.fromRGBO(255, 255, 255, 0.02),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.cloud_upload,
                    size: _isMobile ? 28 : 32,
                    color: Colors.white.withOpacity(0.7),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Click to upload $label',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: _isMobile ? 14 : 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'JPG or PNG, max 5MB',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: _isMobile ? 12 : 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (image != null)
            Container(
              margin: const EdgeInsets.only(top: 16),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(image.path),
                      width: _isMobile ? 100 : 120,
                      height: _isMobile ? 100 : 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: -8,
                    right: -8,
                    child: GestureDetector(
                      onTap: () => _removeImage(fieldName),
                      child: Container(
                        width: _isMobile ? 32 : 28,
                        height: _isMobile ? 32 : 28,
                        decoration: const BoxDecoration(
                          color: Color(0xFFff6b6b),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: _isMobile ? 18 : 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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
                    onPressed:
                        _isFormValid && !_isSubmitting ? _handleSubmit : null,
                    icon: _isSubmitting
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _isFormValid ? Colors.white : Colors.white54,
                              ),
                            ),
                          )
                        : const Icon(Icons.save),
                    label:
                        Text(_isSubmitting ? 'Saving...' : 'Save Staff Member'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFormValid && !_isSubmitting
                          ? const Color(0xFF4ecdc4)
                          : const Color.fromRGBO(255, 255, 255, 0.1),
                      foregroundColor: _isFormValid && !_isSubmitting
                          ? Colors.white
                          : Colors.white54,
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _handleReset,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFfeca57),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _handleCancel,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Cancel'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(
                        color: Color.fromRGBO(255, 255, 255, 0.1),
                      ),
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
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
                      onPressed: _handleCancel,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Cancel'),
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
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _handleReset,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFfeca57),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed:
                          _isFormValid && !_isSubmitting ? _handleSubmit : null,
                      icon: _isSubmitting
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _isFormValid ? Colors.white : Colors.white54,
                                ),
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                          _isSubmitting ? 'Saving...' : 'Save Staff Member'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isFormValid && !_isSubmitting
                            ? const Color(0xFF4ecdc4)
                            : const Color.fromRGBO(255, 255, 255, 0.1),
                        foregroundColor: _isFormValid && !_isSubmitting
                            ? Colors.white
                            : Colors.white54,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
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
