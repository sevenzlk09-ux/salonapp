import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';


class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final int _activeTab = 2; // 2 = Bookings is active tab
  String? _selectedTimeSlot;
  int _currentStep = 1; // 1 = Service, 2 = Time, 3 = Confirm
  bool _isSecuring = false;
  bool _showSuccessModal = false;

  // Form Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final List<String> _timeSlots = [
    '09:00 AM',
    '10:30 AM',
    '11:15 AM',
    '01:00 PM',
    '02:30 PM',
    '03:45 PM',
  ];

  final List<String> _disabledSlots = [
    '05:00 PM',
    '06:30 PM',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _selectTimeSlot(String slot) {
    setState(() {
      _selectedTimeSlot = slot;
      if (_currentStep < 2) {
        _currentStep = 2; // Advanced to step 2 (Time selected)
      }
    });
  }

  void _simulateBooking() {
    if (_nameController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter your full name');
      return;
    }
    if (_phoneController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter your phone number');
      return;
    }
    if (_selectedTimeSlot == null) {
      _showErrorSnackBar('Please select an available time slot');
      return;
    }

    setState(() {
      _isSecuring = true;
      _currentStep = 3; // Confirm step reached
    });

    Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() {
          _isSecuring = false;
          _showSuccessModal = true;
        });
      }
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.jost(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showComingSoonSnackBar(String featureName) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$featureName is coming soon.',
          style: GoogleFonts.jost(
            color: AppColors.backgroundDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.goldLight,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Main Scroll View
          Positioned.fill(
            child: Column(
              children: [
                // Top Custom Header
                _buildTopAppBar(),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(
                      left: AppSpacing.screenPaddingH,
                      right: AppSpacing.screenPaddingH,
                      top: 24,
                      bottom: AppSpacing.bottomNavBuffer + 40,
                    ),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 800),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Progress Stepper
                            _buildStepper(),
                            const SizedBox(height: 32),

                            // 2. Selected Service Card
                            _buildSelectedServiceCard(),
                            const SizedBox(height: 32),

                            // 3. Grid containing Calendar and Time Slots
                            _buildCalendarAndTimeGrid(),
                            const SizedBox(height: 32),

                            // 4. Client Details Form
                            _buildClientDetailsForm(),
                            const SizedBox(height: 32),

                            // 5. Booking Policy Alert Box & Confirm Button
                            _buildActionSection(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Fixed Tab Navigation
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNavigationBar(),
          ),

          // Success Modal Dialog Overlay
          if (_showSuccessModal) _buildSuccessModalOverlay(),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── APP BAR WIDGET ─────────────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildTopAppBar() {
    return SafeArea(
      bottom: false,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.backgroundDark.withValues(alpha: 0.95),
          border: const Border(
            bottom: BorderSide(
              color: AppColors.white10,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.menu, color: AppColors.goldLight),
                  onPressed: () => _showComingSoonSnackBar('Menu'),
                ),
                const SizedBox(width: 8),
                Text(
                  'Elite Cuts',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldLight,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: AppColors.goldLight),
              onPressed: () => _showComingSoonSnackBar('Notifications'),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── WIZARD STEPPER PROGRESS TRACKER ────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildStepper() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Connecting Line
          Positioned(
            left: 40,
            right: 40,
            top: 20,
            child: Container(
              height: 1,
              color: AppColors.white10,
            ),
          ),

          // Steps
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStepItem(1, 'Service'),
              _buildStepItem(2, 'Time'),
              _buildStepItem(3, 'Confirm'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem(int stepNumber, String label) {
    final bool isCompleted = _currentStep >= stepNumber;
    final Color circleColor = isCompleted ? AppColors.goldLight : AppColors.backgroundCard;
    final Color textColor = isCompleted ? AppColors.backgroundDark : AppColors.white60;
    final Color labelColor = isCompleted ? AppColors.goldLight : AppColors.white30;
    final Color borderColor = isCompleted ? AppColors.goldLight : AppColors.white10;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: borderColor,
              width: 2.0,
            ),
          ),
          child: Center(
            child: Text(
              stepNumber.toString(),
              style: GoogleFonts.jost(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.jost(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: labelColor,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── SELECTED SERVICE CARD ──────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildSelectedServiceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.goldLight.withValues(alpha: 0.15),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SELECTED SERVICE',
                    style: GoogleFonts.jost(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: AppColors.goldLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'The Signature Royal Cut',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
              Text(
                '\$85',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                color: AppColors.white60,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                '45 Minutes',
                style: GoogleFonts.jost(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.white60,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── CALENDAR AND TIME SLOTS GRID ───────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildCalendarAndTimeGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isLargeScreen = constraints.maxWidth > 600;

        if (isLargeScreen) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: _buildCalendarPicker()),
              const SizedBox(width: 24),
              Expanded(flex: 5, child: _buildTimeSlotsPicker()),
            ],
          );
        } else {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCalendarPicker(),
              const SizedBox(height: 24),
              _buildTimeSlotsPicker(),
            ],
          );
        }
      },
    );
  }

  Widget _buildCalendarPicker() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.white10,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Month Header Selection
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'October 2023',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, color: AppColors.white),
                    onPressed: () => _showComingSoonSnackBar('Previous month'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, color: AppColors.white),
                    onPressed: () => _showComingSoonSnackBar('Next month'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Days Header (Mo - Su)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'].map((day) {
              return SizedBox(
                width: 32,
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.jost(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white30,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          // Grid Days
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemCount: 13, // 6 blank slots + 7 selectable days
            itemBuilder: (context, index) {
              if (index < 6) {
                // Blank spaces to push Oct 1st to Sunday
                return const SizedBox.shrink();
              }
              final int dayNumber = index - 5;
              final bool isSelected = dayNumber == 5; // Oct 5 is active in mockup

              return GestureDetector(
                onTap: () {
                  if (dayNumber != 5) {
                    _showComingSoonSnackBar('Day $dayNumber selection');
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.goldLight : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.goldLight.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      dayNumber.toString(),
                      style: GoogleFonts.jost(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? AppColors.backgroundDark : AppColors.white,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotsPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Available Slots',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Thursday, October 5th',
          style: GoogleFonts.jost(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.white60,
          ),
        ),
        const SizedBox(height: 16),

        // Scrollable Grid of Slots
        Container(
          constraints: const BoxConstraints(maxHeight: 210),
          child: Scrollbar(
            thickness: 4.0,
            radius: const Radius.circular(8),
            child: GridView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(right: 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: _timeSlots.length + _disabledSlots.length,
              itemBuilder: (context, index) {
                if (index < _timeSlots.length) {
                  final String slot = _timeSlots[index];
                  final bool isSelected = _selectedTimeSlot == slot;

                  return GestureDetector(
                    onTap: () => _selectTimeSlot(slot),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.goldLight : AppColors.backgroundCard,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.goldLight
                              : AppColors.white10,
                          width: 1.0,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.goldLight.withValues(alpha: 0.25),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          slot,
                          style: GoogleFonts.jost(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                            color: isSelected ? AppColors.backgroundDark : AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                } else {
                  // Render disabled slots
                  final String slot = _disabledSlots[index - _timeSlots.length];
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.white10.withValues(alpha: 0.5),
                        width: 0.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        slot,
                        style: GoogleFonts.jost(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white30,
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── CLIENT DETAILS FORM WIDGET ─────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildClientDetailsForm() {
    return Container(
      padding: const EdgeInsets.only(top: 24),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.white10,
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Client Details',
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 24),

          // Name and Phone inputs
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isLarge = constraints.maxWidth > 500;
              if (isLarge) {
                return Row(
                  children: [
                    Expanded(child: _buildNameField()),
                    const SizedBox(width: 16),
                    Expanded(child: _buildPhoneField()),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildNameField(),
                    const SizedBox(height: 16),
                    _buildPhoneField(),
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 16),

          // Additional Notes
          _buildNotesField(),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FULL NAME',
          style: GoogleFonts.jost(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppColors.white60,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          style: GoogleFonts.jost(color: AppColors.white, fontSize: 14),
          decoration: _getInputDecoration('e.g. Julian Sterling'),
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PHONE NUMBER',
          style: GoogleFonts.jost(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppColors.white60,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneController,
          style: GoogleFonts.jost(color: AppColors.white, fontSize: 14),
          keyboardType: TextInputType.phone,
          decoration: _getInputDecoration('+1 (555) 000-0000'),
        ),
      ],
    );
  }

  Widget _buildNotesField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ADDITIONAL NOTES (OPTIONAL)',
          style: GoogleFonts.jost(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppColors.white60,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _notesController,
          maxLines: 3,
          style: GoogleFonts.jost(color: AppColors.white, fontSize: 14),
          decoration: _getInputDecoration('Preferences or special requests...'),
        ),
      ],
    );
  }

  InputDecoration _getInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.jost(color: AppColors.white30, fontSize: 14),
      filled: true,
      fillColor: AppColors.backgroundCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.white10, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.goldLight, width: 1.0),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── ACTION SECTION (POLICY ALERT AND CONFIRM BUTTON) ───────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildActionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cancellation Policy Alert
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.goldLight.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.goldLight.withValues(alpha: 0.15),
              width: 0.75,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.goldLight,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'By confirming, you agree to our 24-hour cancellation policy. A reminder will be sent to your phone number.',
                  style: GoogleFonts.jost(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColors.white60,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Confirm Booking Button
        GestureDetector(
          onTap: _isSecuring ? null : _simulateBooking,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.goldLight,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldLight.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: _isSecuring
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.backgroundDark),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'SECURING...',
                          style: GoogleFonts.jost(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.backgroundDark,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'CONFIRM BOOKING',
                          style: GoogleFonts.jost(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.backgroundDark,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.backgroundDark,
                          size: 16,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── SUCCESS MODAL OVERLAY WIDGET ───────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildSuccessModalOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.9),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(32),
              constraints: const BoxConstraints(maxWidth: 340),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.goldLight.withValues(alpha: 0.3),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goldLight.withValues(alpha: 0.1),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Gold Check Circle
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.goldLight.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.goldLight,
                        size: 48,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Headline
                  Text(
                    'Confirmed!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.goldLight,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Message text
                  Text(
                    'Your appointment at Elite Cuts is secured. See you on October 5th.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.white60,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // CTA Button
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showSuccessModal = false;
                      });
                      context.go('/home');
                    },
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.goldLight.withValues(alpha: 0.4),
                          width: 1.0,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'BACK TO DASHBOARD',
                          style: GoogleFonts.jost(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                            letterSpacing: 1.0,
                          ),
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
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── PERSISTENT BOTTOM TAB NAVIGATION BAR WIDGET ────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildBottomNavigationBar() {
    return ClipRect(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF181818).withValues(alpha: 0.95), // elevated bg
          border: const Border(
            top: BorderSide(
              color: AppColors.white10,
              width: 0.5,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTabItem(0, Icons.home_rounded, 'Home'),
              _buildTabItem(1, Icons.content_cut_rounded, 'Services'),
              _buildTabItem(2, Icons.calendar_month_rounded, 'Bookings'),
              _buildTabItem(3, Icons.chat_bubble_rounded, 'Contact'),
              _buildTabItem(4, Icons.settings_rounded, 'Settings'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    final bool isActive = _activeTab == index;

    return GestureDetector(
      onTap: () {
        if (index == 0) {
          context.go('/home');
        } else if (index == 1) {
          context.push('/service-details');
        } else if (index != 2) {
          _showComingSoonSnackBar(label);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? AppColors.goldLight : AppColors.white60,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.jost(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.goldLight : AppColors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
