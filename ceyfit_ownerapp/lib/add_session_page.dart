import 'dart:ui';
import 'package:flutter/material.dart';

class AddSessionPage extends StatefulWidget {
  const AddSessionPage({super.key});

  @override
  State<AddSessionPage> createState() => _AddSessionPageState();
}

class _AddSessionPageState extends State<AddSessionPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool isVisible = false;
  bool isMobile = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Form controllers
  final _sessionNameController = TextEditingController();
  final _notesController = TextEditingController();
  final _capacityController = TextEditingController(text: '20');

  // Form state
  String selectedCategory = 'Cardio';
  String selectedCoach = '';
  String selectedLocation = '';
  String selectedDifficulty = 'Beginner';
  DateTime selectedDate = DateTime.now();
  TimeOfDay startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay endTime = const TimeOfDay(hour: 10, minute: 0);

  // Options data
  final List<String> categories = [
    'Cardio',
    'Strength',
    'Yoga',
    'Pilates',
    'CrossFit',
    'Cycling',
    'Recovery',
    'Dance',
    'Boxing',
    'Swimming'
  ];

  final List<String> coaches = [
    'Ava Thompson',
    'Marcus Chen',
    'Jake Wilson',
    'Sarah Davis',
    'Ryan Martinez',
    'Emma Rodriguez',
    'Lisa Park',
    'David Kim',
    'Mike Johnson',
    'Anna Miller'
  ];

  final List<String> locations = [
    'Studio A',
    'Studio B',
    'Studio C',
    'Weight Room',
    'Cycling Studio',
    'CrossFit Box',
    'Wellness Room',
    'Main Floor',
    'Pool Area',
    'Outdoor Space'
  ];

  final List<String> difficulties = ['Beginner', 'Intermediate', 'Advanced'];

  @override
  void initState() {
    super.initState();
    selectedCoach = coaches.first;
    selectedLocation = locations.first;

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
    _sessionNameController.dispose();
    _notesController.dispose();
    _capacityController.dispose();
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

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour == 0 ? 12 : hour}:${time.minute.toString().padLeft(2, '0')} $period';
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF4facfe),
              surface: Color(0xFF1a1a1a),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void _selectStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: startTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF4facfe),
              surface: Color(0xFF1a1a1a),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        startTime = picked;
        // Auto-adjust end time to be 1 hour after start time
        final minutes = picked.hour * 60 + picked.minute + 60;
        endTime = TimeOfDay(hour: (minutes ~/ 60) % 24, minute: minutes % 60);
      });
    }
  }

  void _selectEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: endTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF4facfe),
              surface: Color(0xFF1a1a1a),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        endTime = picked;
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Here you would typically save the session to your database
      print('Session Created:');
      print('Name: ${_sessionNameController.text}');
      print('Category: $selectedCategory');
      print('Coach: $selectedCoach');
      print('Location: $selectedLocation');
      print('Date: $selectedDate');
      print('Start Time: $startTime');
      print('End Time: $endTime');
      print('Difficulty: $selectedDifficulty');
      print('Capacity: ${_capacityController.text}');
      print('Notes: ${_notesController.text}');

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session created successfully!'),
          backgroundColor: Color(0xFF4ecdc4),
        ),
      );

      // Navigate back
      Navigator.pop(context);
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
            'Create New Session',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Text(
                        '🏋️‍♀️ Create New Session',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: isMobile ? 24 : 28,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Set up a new training session for your members',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: isMobile ? 16 : 17,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Basic Information Card
                      _buildFormCard(
                        'Basic Information',
                        Column(
                          children: [
                            // Session Name
                            _buildTextField(
                              controller: _sessionNameController,
                              label: 'Session Name',
                              hint: 'e.g., Morning HIIT Blast',
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a session name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // Category and Difficulty Row
                            isMobile
                                ? Column(
                                    children: [
                                      _buildDropdown(
                                        label: 'Category',
                                        value: selectedCategory,
                                        items: categories,
                                        onChanged: (value) {
                                          setState(() {
                                            selectedCategory = value!;
                                          });
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      _buildDropdown(
                                        label: 'Difficulty Level',
                                        value: selectedDifficulty,
                                        items: difficulties,
                                        onChanged: (value) {
                                          setState(() {
                                            selectedDifficulty = value!;
                                          });
                                        },
                                      ),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Expanded(
                                        child: _buildDropdown(
                                          label: 'Category',
                                          value: selectedCategory,
                                          items: categories,
                                          onChanged: (value) {
                                            setState(() {
                                              selectedCategory = value!;
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: _buildDropdown(
                                          label: 'Difficulty Level',
                                          value: selectedDifficulty,
                                          items: difficulties,
                                          onChanged: (value) {
                                            setState(() {
                                              selectedDifficulty = value!;
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                            const SizedBox(height: 20),

                            // Coach and Location Row
                            isMobile
                                ? Column(
                                    children: [
                                      _buildDropdown(
                                        label: 'Coach',
                                        value: selectedCoach,
                                        items: coaches,
                                        onChanged: (value) {
                                          setState(() {
                                            selectedCoach = value!;
                                          });
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      _buildDropdown(
                                        label: 'Location',
                                        value: selectedLocation,
                                        items: locations,
                                        onChanged: (value) {
                                          setState(() {
                                            selectedLocation = value!;
                                          });
                                        },
                                      ),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Expanded(
                                        child: _buildDropdown(
                                          label: 'Coach',
                                          value: selectedCoach,
                                          items: coaches,
                                          onChanged: (value) {
                                            setState(() {
                                              selectedCoach = value!;
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: _buildDropdown(
                                          label: 'Location',
                                          value: selectedLocation,
                                          items: locations,
                                          onChanged: (value) {
                                            setState(() {
                                              selectedLocation = value!;
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Schedule & Capacity Card
                      _buildFormCard(
                        'Schedule & Capacity',
                        Column(
                          children: [
                            // Date Selection
                            GestureDetector(
                              onTap: _selectDate,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color:
                                      const Color.fromRGBO(255, 255, 255, 0.06),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color.fromRGBO(
                                        255, 255, 255, 0.1),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today,
                                        color: Colors.white70),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Session Date',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    const Icon(Icons.edit,
                                        color: Colors.white54, size: 18),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Time Selection Row
                            isMobile
                                ? Column(
                                    children: [
                                      _buildTimeSelector(
                                        'Start Time',
                                        startTime,
                                        _selectStartTime,
                                      ),
                                      const SizedBox(height: 20),
                                      _buildTimeSelector(
                                        'End Time',
                                        endTime,
                                        _selectEndTime,
                                      ),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Expanded(
                                        child: _buildTimeSelector(
                                          'Start Time',
                                          startTime,
                                          _selectStartTime,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: _buildTimeSelector(
                                          'End Time',
                                          endTime,
                                          _selectEndTime,
                                        ),
                                      ),
                                    ],
                                  ),
                            const SizedBox(height: 20),

                            // Capacity
                            _buildTextField(
                              controller: _capacityController,
                              label: 'Maximum Capacity',
                              hint: 'e.g., 20',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter the maximum capacity';
                                }
                                final capacity = int.tryParse(value);
                                if (capacity == null || capacity <= 0) {
                                  return 'Please enter a valid number';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Additional Details Card
                      _buildFormCard(
                        'Additional Details',
                        Column(
                          children: [
                            _buildTextField(
                              controller: _notesController,
                              label: 'Session Notes (Optional)',
                              hint:
                                  'Any special instructions or requirements...',
                              maxLines: 4,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color.fromRGBO(255, 255, 255, 0.06),
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                  color: Color.fromRGBO(255, 255, 255, 0.1),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: isMobile ? 16 : 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: _submitForm,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4facfe),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  vertical: isMobile ? 16 : 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Create Session'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard(String title, Widget child) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.03),
        borderRadius: BorderRadius.circular(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 18 : 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
            filled: true,
            fillColor: const Color.fromRGBO(255, 255, 255, 0.06),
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFff6b6b),
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color.fromRGBO(255, 255, 255, 0.06),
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
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          dropdownColor: const Color(0xFF1a1a1a),
          style: const TextStyle(color: Colors.white),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTimeSelector(String label, TimeOfDay time, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(255, 255, 255, 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Color.fromRGBO(255, 255, 255, 0.1),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time, color: Colors.white70),
                const SizedBox(width: 12),
                Text(
                  _formatTime(time),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.edit, color: Colors.white54, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
