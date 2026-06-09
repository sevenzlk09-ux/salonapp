import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rootx/features/auth/presentation/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/providers/app_state_providers.dart';
import '../../services/domain/models/service_model.dart';
import '../../services/presentation/providers/services_provider.dart';
import '../domain/models/booking_model.dart';
import '../domain/models/barber_model.dart';
import 'providers/bookings_provider.dart';
import '../../../core/widgets/app_drawer.dart';

class BookingPage extends ConsumerStatefulWidget {
  final ServiceModel? preSelectedService;
  const BookingPage({super.key, this.preSelectedService});

  @override
  ConsumerState<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends ConsumerState<BookingPage> {
  final int _activeTab = 2; // 2 = Bookings is active tab
  String? _selectedTimeSlot;
  int _currentStep = 1; // 1 = Service, 2 = Time, 3 = Confirm
  bool _isSecuring = false;
  int _activeBookingMode = 0; // 0 = New Booking, 1 = My Appointments

  ServiceModel? _selectedService;
  BarberModel? _selectedBarber;
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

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
  void initState() {
    super.initState();
    _selectedService = widget.preSelectedService;
    _focusedMonth = DateTime.now();
    _selectedDate = DateTime.now();

    // Set text controllers with initial profile data if already loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = ref.read(userProfileProvider).valueOrNull;
      if (profile != null) {
        if (_nameController.text.isEmpty) {
          _nameController.text = profile.fullName;
        }
        if (_phoneController.text.isEmpty) {
          _phoneController.text = profile.phoneNumber;
        }
      }
    });
  }

  int _getDaysInMonth(DateTime date) {
    var firstDayNextMonth = DateTime(date.year, date.month + 1, 1);
    return firstDayNextMonth.difference(DateTime(date.year, date.month, 1)).inDays;
  }

  int _getFirstWeekdayOfMonth(DateTime date) {
    final firstDay = DateTime(date.year, date.month, 1);
    return firstDay.weekday - 1; // 0 for Mon, 6 for Sun
  }

  String _getMonthName(DateTime date) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _getFormattedSelectedDate() {
    final weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final weekday = weekdays[_selectedDate.weekday - 1];
    final month = months[_selectedDate.month - 1];
    
    String suffix = 'th';
    final day = _selectedDate.day;
    if (day >= 11 && day <= 13) {
      suffix = 'th';
    } else {
      switch (day % 10) {
        case 1:
          suffix = 'st';
          break;
        case 2:
          suffix = 'nd';
          break;
        case 3:
          suffix = 'rd';
          break;
      }
    }
    return '$weekday, $month $day$suffix';
  }

  void _showServiceSelectorBottomSheet(List<ServiceModel> services) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundSheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Select Service',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      final service = services[index];
                      final bool isSelected = _selectedService?.id == service.id;

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 4),
                        title: Text(
                          service.name,
                          style: GoogleFonts.jost(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? AppColors.goldLight : AppColors.white,
                          ),
                        ),
                        subtitle: Text(
                          '${service.durationMinutes} Min',
                          style: GoogleFonts.jost(color: AppColors.white60),
                        ),
                        trailing: Text(
                          '\$${service.priceDollars}',
                          style: GoogleFonts.playfairDisplay(
                            fontWeight: FontWeight.bold,
                            color: AppColors.goldLight,
                          ),
                        ),
                        onTap: () {
                          setState(() {
                            _selectedService = service;
                            if (_selectedBarber == null) {
                              _currentStep = 2;
                            } else if (_selectedTimeSlot == null) {
                              _currentStep = 3;
                            } else {
                              _currentStep = 4;
                            }
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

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
      if (_currentStep < 4) {
        _currentStep = 4; // Advanced to step 4 (Time selected)
      }
    });
  }

  void _createBooking() async {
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
    if (_selectedService == null) {
      _showErrorSnackBar('Please select a service');
      return;
    }
    if (_selectedBarber == null) {
      _showErrorSnackBar('Please select a stylist');
      return;
    }

    setState(() {
      _isSecuring = true;
      _currentStep = 4;
    });

    try {
      final activeUser = Supabase.instance.client.auth.currentUser;
      final booking = BookingModel(
        userId: activeUser?.id,
        clientName: _nameController.text.trim(),
        clientPhone: _phoneController.text.trim(),
        serviceName: _selectedService!.name,
        servicePrice: _selectedService!.priceDollars,
        bookingDate: _selectedDate,
        bookingTime: _selectedTimeSlot!,
        barberId: _selectedBarber!.id,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );

      final result = await ref.read(bookingsRepositoryProvider).createBooking(booking);

      // Refresh bookings provider cache immediately so the new booking shows up under My Bookings
      ref.invalidate(userBookingsProvider);

      if (mounted) {
        setState(() {
          _isSecuring = false;
        });

        // Format date/time to display on success page
        final dateStr = '${_getMonthName(_selectedDate).split(' ')[0]} ${_selectedDate.day}';
        
        context.go(
          '/booking-success',
          extra: {
            'serviceName': result.serviceName,
            'dateTime': '$dateStr, ${result.bookingTime}',
            'barberName': _selectedBarber!.name,
          },
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSecuring = false;
          _currentStep = 3; // rollback step state on error
        });
        _showErrorSnackBar('Failed to secure booking: $e');
      }
    }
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
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.backgroundCard,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: AppColors.goldLight.withValues(alpha: 0.3), width: 1.0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(themeModeProvider);
    final servicesAsync = ref.watch(allServicesProvider);
    final List<ServiceModel> services = servicesAsync.valueOrNull ?? [];
    final barbersAsync = ref.watch(barbersListProvider);
    final List<BarberModel> barbers = barbersAsync.valueOrNull ?? [];

    if (_selectedService == null && services.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _selectedService == null) {
          setState(() {
            _selectedService = services.first;
          });
        }
      });
    }

    if (_selectedBarber == null && barbers.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _selectedBarber == null) {
          setState(() {
            _selectedBarber = barbers.first;
            if (_currentStep < 2) {
              _currentStep = 2;
            }
          });
        }
      });
    }
    ref.listen(userProfileProvider, (previous, next) {
      final profile = next.valueOrNull;
      if (profile != null) {
        if (_nameController.text.isEmpty) {
          _nameController.text = profile.fullName;
        }
        if (_phoneController.text.isEmpty) {
          _phoneController.text = profile.phoneNumber;
        }
      }
    });

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          // Main Scroll View
          Positioned.fill(
            child: Column(
              children: [
                // Top Custom Header
                _buildTopAppBar(),

                // Tab Mode Selector
                _buildModeSelector(),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(
                      left: AppSpacing.screenPaddingH,
                      right: AppSpacing.screenPaddingH,
                      top: 12,
                      bottom: AppSpacing.bottomNavBuffer + 40,
                    ),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 800),
                        child: _activeBookingMode == 1
                            ? _buildMyBookingsSection()
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // 1. Progress Stepper
                                  _buildStepper(),
                                  const SizedBox(height: 32),

                                  // 2. Selected Service Card
                                  _buildSelectedServiceCard(),
                                  const SizedBox(height: 32),

                                  // 2.5 Barber Selector Card
                                  _buildBarberSelector(barbers, barbersAsync),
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
          border: Border(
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
                Builder(
                  builder: (builderCtx) => IconButton(
                    icon: Icon(Icons.menu, color: AppColors.goldLight),
                    onPressed: () => Scaffold.of(builderCtx).openDrawer(),
                  ),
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
              icon: Icon(Icons.notifications_outlined, color: AppColors.goldLight),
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
              _buildStepItem(2, 'Barber'),
              _buildStepItem(3, 'Time'),
              _buildStepItem(4, 'Confirm'),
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
    final servicesAsync = ref.watch(allServicesProvider);
    final List<ServiceModel> services = servicesAsync.valueOrNull ?? [];

    final name = _selectedService?.name ?? 'Loading...';
    final price = _selectedService != null ? '\$${_selectedService!.priceDollars}' : '';
    final duration = _selectedService != null ? '${_selectedService!.durationMinutes} Minutes' : '';

    return GestureDetector(
      onTap: services.isEmpty ? null : () => _showServiceSelectorBottomSheet(services),
      child: Container(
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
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
                          if (services.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.edit_rounded,
                              size: 12,
                              color: AppColors.goldLight.withValues(alpha: 0.6),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        name,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  price,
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
                Icon(
                  Icons.schedule_rounded,
                  color: AppColors.white60,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  duration,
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
      ),
    );
  }

  void _selectBarber(BarberModel barber) {
    setState(() {
      _selectedBarber = barber;
      if (_selectedTimeSlot == null) {
        _currentStep = 3;
      } else {
        _currentStep = 4;
      }
    });
  }

  Widget _buildBarberSelector(List<BarberModel> barbers, AsyncValue<List<BarberModel>> barbersAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Select Elite Stylist',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 16),
        barbersAsync.when(
          data: (barbersList) {
            if (barbersList.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'No stylists available at the moment.',
                  style: GoogleFonts.jost(color: AppColors.white60),
                ),
              );
            }
            return SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: barbersList.length,
                itemBuilder: (context, index) {
                  final barber = barbersList[index];
                  final bool isSelected = _selectedBarber?.id == barber.id;

                  return GestureDetector(
                    onTap: () => _selectBarber(barber),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 190,
                      margin: EdgeInsets.only(
                        right: index == barbersList.length - 1 ? 0 : 16,
                      ),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.goldLight
                              : AppColors.white10,
                          width: isSelected ? 1.5 : 0.5,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.goldLight.withValues(alpha: 0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AppColors.white10,
                                backgroundImage: NetworkImage(barber.avatarUrl),
                                onBackgroundImageError: (exception, stackTrace) {
                                  // fallback handled by default avatar icon
                                },
                                child: barber.avatarUrl.isEmpty
                                    ? Icon(
                                        Icons.person_rounded,
                                        color: AppColors.goldLight,
                                        size: 22,
                                      )
                                    : null,
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.goldLight.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      color: AppColors.goldLight,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      barber.rating.toStringAsFixed(1),
                                      style: GoogleFonts.jost(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.goldLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            barber.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            barber.specialization,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.jost(
                              fontSize: 11,
                              color: AppColors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
          loading: () => SizedBox(
            height: 140,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.goldLight),
            ),
          ),
          error: (e, s) => Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Failed to load stylists: $e',
              style: GoogleFonts.jost(color: AppColors.error),
            ),
          ),
        ),
      ],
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
    final int blankSlots = _getFirstWeekdayOfMonth(_focusedMonth);
    final int daysInMonth = _getDaysInMonth(_focusedMonth);
    final int totalSlots = blankSlots + daysInMonth;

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
                _getMonthName(_focusedMonth),
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.chevron_left_rounded, color: AppColors.white),
                    onPressed: () {
                      setState(() {
                        _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1, 1);
                      });
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right_rounded, color: AppColors.white),
                    onPressed: () {
                      setState(() {
                        _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 1);
                      });
                    },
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
            itemCount: totalSlots,
            itemBuilder: (context, index) {
              if (index < blankSlots) {
                return const SizedBox.shrink();
              }
              final int dayNumber = index - blankSlots + 1;
              final dayDate = DateTime(_focusedMonth.year, _focusedMonth.month, dayNumber);
              final today = DateTime.now();
              final todayDate = DateTime(today.year, today.month, today.day);
              final bool isPast = dayDate.isBefore(todayDate);
              final bool isSelected = _selectedDate.year == _focusedMonth.year &&
                  _selectedDate.month == _focusedMonth.month &&
                  _selectedDate.day == dayNumber;

              return GestureDetector(
                onTap: isPast
                    ? null
                    : () {
                        setState(() {
                          _selectedDate = dayDate;
                        });
                      },
                child: Opacity(
                  opacity: isPast ? 0.25 : 1.0,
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
                          color: isSelected ? const Color(0xFF0B0B0B) : AppColors.white,
                        ),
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
          _getFormattedSelectedDate(),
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
                            color: isSelected ? const Color(0xFF0B0B0B) : AppColors.white,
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
      decoration: BoxDecoration(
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
        borderSide: BorderSide(color: AppColors.white10, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.goldLight, width: 1.0),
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
              Icon(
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
          onTap: _isSecuring ? null : _createBooking,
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
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0B0B0B)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'SECURING...',
                          style: GoogleFonts.jost(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0B0B0B),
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
                            color: const Color(0xFF0B0B0B),
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: const Color(0xFF0B0B0B),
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
  // ── PERSISTENT BOTTOM TAB NAVIGATION BAR WIDGET ────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildBottomNavigationBar() {
    return ClipRect(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundCard.withValues(alpha: 0.95), // elevated bg
          border: Border(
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
              _buildTabItem(0, Icons.home_rounded, 'home'.tr(ref)),
              _buildTabItem(1, Icons.content_cut_rounded, 'services'.tr(ref)),
              _buildTabItem(2, Icons.calendar_month_rounded, 'bookings'.tr(ref)),
              _buildTabItem(3, Icons.chat_bubble_rounded, 'contact'.tr(ref)),
              _buildTabItem(4, Icons.settings_rounded, 'settings'.tr(ref)),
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
        } else if (index == 3) {
          context.push('/contact');
        } else if (index == 4) {
          context.push('/settings');
        }
        // index == 2 is Bookings (current), no-op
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

  Widget _buildModeSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.backgroundDark,
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: AppColors.white10,
              width: 0.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _activeBookingMode = 0;
                    });
                  },
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: _activeBookingMode == 0 ? AppColors.goldLight : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: Text(
                        'New Booking',
                        style: GoogleFonts.jost(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _activeBookingMode == 0 ? const Color(0xFF0B0B0B) : AppColors.white60,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _activeBookingMode = 1;
                    });
                  },
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: _activeBookingMode == 1 ? AppColors.goldLight : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: Text(
                        'My Bookings',
                        style: GoogleFonts.jost(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _activeBookingMode == 1 ? const Color(0xFF0B0B0B) : AppColors.white60,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyBookingsSection() {
    ref.watch(authStateProvider); // watch for auth state changes
    final activeUser = Supabase.instance.client.auth.currentUser;
    if (activeUser == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(
              Icons.account_circle_outlined,
              size: 64,
              color: AppColors.white30,
            ),
            const SizedBox(height: 16),
            Text(
              'Manage Your Bookings',
              style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please sign in to view and manage your booked services.',
              textAlign: TextAlign.center,
              style: GoogleFonts.jost(
                fontSize: 13,
                color: AppColors.white60,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldLight,
                foregroundColor: const Color(0xFF0B0B0B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () => context.go('/login'),
              child: Text(
                'SIGN IN NOW',
                style: GoogleFonts.jost(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    final bookingsAsync = ref.watch(userBookingsProvider);
    return bookingsAsync.when(
      data: (bookings) {
        if (bookings.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: Column(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  size: 64,
                  color: AppColors.white30,
                ),
                const SizedBox(height: 16),
                Text(
                  'No Bookings Found',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You have no scheduled appointments at the moment.',
                  style: GoogleFonts.jost(
                    fontSize: 13,
                    color: AppColors.white60,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.goldLight,
                    foregroundColor: const Color(0xFF0B0B0B),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: () {
                    setState(() {
                      _activeBookingMode = 0;
                    });
                  },
                  child: Text(
                    'BOOK AN APPOINTMENT',
                    style: GoogleFonts.jost(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: bookings.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final booking = bookings[index];
            final dateStr = '${_getMonthName(booking.bookingDate).split(' ')[0]} ${booking.bookingDate.day}, ${booking.bookingDate.year}';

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          booking.serviceName,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      Text(
                        '\$${booking.servicePrice}',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.goldLight),
                      const SizedBox(width: 8),
                      Text(
                        '$dateStr @ ${booking.bookingTime}',
                        style: GoogleFonts.jost(fontSize: 13, color: AppColors.white90),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.person_outline_rounded, size: 14, color: AppColors.goldLight),
                      const SizedBox(width: 8),
                      Text(
                        booking.barberName ?? 'Julian Vane',
                        style: GoogleFonts.jost(fontSize: 13, color: AppColors.white90),
                      ),
                    ],
                  ),
                  if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.notes_rounded, size: 14, color: AppColors.white30),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            booking.notes!,
                            style: GoogleFonts.jost(fontSize: 12, color: AppColors.white60, fontStyle: FontStyle.italic),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          foregroundColor: AppColors.error,
                          side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        onPressed: () => _cancelBookingConfirm(booking),
                        child: Text(
                          'CANCEL BOOKING',
                          style: GoogleFonts.jost(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: CircularProgressIndicator(color: AppColors.goldLight),
        ),
      ),
      error: (e, s) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Text(
            'Failed to load bookings: $e',
            style: GoogleFonts.jost(color: AppColors.error),
          ),
        ),
      ),
    );
  }

  void _cancelBookingConfirm(BookingModel booking) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.error.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.error,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Cancel Appointment?',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to cancel your appointment for ${booking.serviceName}?',
                textAlign: TextAlign.center,
                style: GoogleFonts.jost(
                  fontSize: 13,
                  color: AppColors.white60,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.of(ctx).pop(),
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.white30,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'No, Keep',
                            style: GoogleFonts.jost(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white60,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        Navigator.of(ctx).pop();
                        try {
                          await ref.read(bookingsRepositoryProvider).cancelBooking(booking.id!);
                          ref.invalidate(userBookingsProvider);
                          _showSuccessSnackBar('Appointment cancelled successfully.');
                        } catch (e) {
                          _showErrorSnackBar('Failed to cancel booking: $e');
                        }
                      },
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'Yes, Cancel',
                            style: GoogleFonts.jost(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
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
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
