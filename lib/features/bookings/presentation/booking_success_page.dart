import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_state_providers.dart';

class BookingSuccessPage extends StatefulWidget {
  final String? serviceName;
  final String? dateTime;
  final String? barberName;

  const BookingSuccessPage({
    super.key,
    this.serviceName,
    this.dateTime,
    this.barberName,
  });

  @override
  State<BookingSuccessPage> createState() => _BookingSuccessPageState();
}

class _BookingSuccessPageState extends State<BookingSuccessPage>
    with TickerProviderStateMixin {
  late AnimationController _checkController;
  late Animation<double> _checkAnimation;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    // Checkmark draw animation (runs once)
    _checkController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _checkAnimation = CurvedAnimation(
      parent: _checkController,
      curve: Curves.easeOutBack,
    );

    // Ring pulsing animation (loops infinitely)
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
    _opacityAnimation = Tween<double>(begin: 0.6, end: 0.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );

    // Start animations
    _checkController.forward();
    _pulseController.repeat();
  }

  @override
  void dispose() {
    _checkController.dispose();
    _pulseController.dispose();
    super.dispose();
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
    // Resolve dynamic values from constructor or use mockup defaults
    final String service = widget.serviceName ?? 'Precision Fade & Sculpt';
    final String timeInfo = widget.dateTime ?? 'Oct 24, 10:30 AM';
    final String barber = widget.barberName ?? 'Julian Vane';

    return Consumer(
      builder: (context, ref, child) {
        ref.watch(themeModeProvider);
        return Scaffold(
          backgroundColor: AppColors.backgroundDark,
          body: Stack(
            children: [
              // 1. Ambient Backdrop Glows
              Positioned.fill(
                child: _buildAmbientBackdrop(),
              ),

              // 2. Main Scrollable Content
              Positioned.fill(
                child: SafeArea(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPaddingH,
                      vertical: 24,
                    ),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 32),

                            // Animated Checkmark Section
                            _buildCheckmarkSection(),
                            const SizedBox(height: 32),

                            // Header Headline
                            _buildHeadlineHeader(),
                            const SizedBox(height: 32),

                            // Appointment Details Card
                            _buildAppointmentCard(service, timeInfo, barber),
                            const SizedBox(height: 32),

                            // Action Navigation Buttons
                            _buildActionButtons(),
                            const SizedBox(height: 48),

                            // Branding Footer
                            _buildFooterBranding(),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── AMBIENT BACKDROP TINTS ─────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildAmbientBackdrop() {
    return Stack(
      children: [
        // Top-left gold blur glow
        Positioned(
          left: -100,
          top: -100,
          width: 350,
          height: 350,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.goldLight.withValues(alpha: 0.1),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Bottom-right gold blur glow
        Positioned(
          right: -100,
          bottom: -100,
          width: 300,
          height: 300,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.goldLight.withValues(alpha: 0.05),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── ANIMATED SUCCESS CHECKMARK AND PULSING RINGS ───────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildCheckmarkSection() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse Outer Ring 2 (Farthest out, fades out)
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value * 1.15,
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.goldLight.withValues(alpha: _opacityAnimation.value * 0.4),
                      width: 1.0,
                    ),
                  ),
                ),
              );
            },
          ),

          // Pulse Outer Ring 1 (Mid ring, fades out)
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.goldLight.withValues(alpha: _opacityAnimation.value),
                      width: 1.0,
                    ),
                  ),
                ),
              );
            },
          ),

          // Inner Solid Container
          Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.goldLight.withValues(alpha: 0.2),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldLight.withValues(alpha: 0.05),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Center(
              child: AnimatedBuilder(
                animation: _checkAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    size: const Size(64, 64),
                    painter: _CheckmarkPainter(
                      progress: _checkAnimation.value,
                      color: AppColors.goldLight,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── HEADER HEADLINE ────────────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildHeadlineHeader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Booking Confirmed',
          textAlign: TextAlign.center,
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: AppColors.goldLight,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'We\'ve saved a seat for you at the gallery.',
          textAlign: TextAlign.center,
          style: GoogleFonts.jost(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.white60,
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── APPOINTMENT CARD WIDGET ────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildAppointmentCard(String service, String timeInfo, String barber) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.goldLight.withValues(alpha: 0.15),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldLight.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Service Title Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'APPOINTMENT',
                      style: GoogleFonts.jost(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.0,
                        color: AppColors.goldLight,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      service,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.goldLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.content_cut_rounded,
                  color: AppColors.goldLight,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Date & Time + Barber Grid
          Container(
            padding: const EdgeInsets.only(top: 20),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.white10,
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date & Time Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date & Time',
                        style: GoogleFonts.jost(
                          fontSize: 11,
                          color: AppColors.white60,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            color: AppColors.goldLight,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              timeInfo,
                              style: GoogleFonts.jost(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Barber Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Elite Barber',
                        style: GoogleFonts.jost(
                          fontSize: 11,
                          color: AppColors.white60,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            color: AppColors.goldLight,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              barber,
                              style: GoogleFonts.jost(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Location Box Footer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.backgroundDark,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.white10,
                width: 0.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Location',
                        style: GoogleFonts.jost(
                          fontSize: 10,
                          color: AppColors.white60,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Highland Park, Suite 402',
                        style: GoogleFonts.jost(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _showComingSoonSnackBar('Map location'),
                  child: Row(
                    children: [
                      Text(
                        'Map',
                        style: GoogleFonts.jost(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.goldLight,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.open_in_new_rounded,
                        color: AppColors.goldLight,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── ACTION NAVIGATION BUTTONS ──────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Add to calendar button
        GestureDetector(
          onTap: () => _showComingSoonSnackBar('Calendar export'),
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.goldLight,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldLight.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_note_rounded,
                    color: const Color(0xFF0B0B0B),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'ADD TO CALENDAR',
                    style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0B0B0B),
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Grid buttons: WhatsApp and Call Us
        Row(
          children: [
            // WhatsApp Button
            Expanded(
              child: GestureDetector(
                onTap: () => _showComingSoonSnackBar('WhatsApp chat'),
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.goldLight.withValues(alpha: 0.3),
                      width: 1.0,
                    ),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: AppColors.white90,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'WHATSAPP',
                          style: GoogleFonts.jost(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white90,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Call Us Button
            Expanded(
              child: GestureDetector(
                onTap: () => _showComingSoonSnackBar('Phone support'),
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.goldLight.withValues(alpha: 0.3),
                      width: 1.0,
                    ),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.call_outlined,
                          color: AppColors.white90,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'CALL US',
                          style: GoogleFonts.jost(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white90,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Back to home button
        GestureDetector(
          onTap: () => context.go('/home'),
          child: Container(
            height: 48,
            color: Colors.transparent,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.white60,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'BACK TO HOME',
                    style: GoogleFonts.jost(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white60,
                      letterSpacing: 0.5,
                    ),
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
  // ── BRANDING FOOTER ────────────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildFooterBranding() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'ELITE CUTS',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.white30,
            letterSpacing: 4.0,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 48,
          height: 1,
          color: AppColors.goldLight.withValues(alpha: 0.2),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── CHECKMARK CUSTOM PAINTER ─────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _CheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CheckmarkPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final Path path = Path();
    final double scaleX = size.width / 24.0;
    final double scaleY = size.height / 24.0;

    // SVG path starts at M5 13 l4 4 L19 7
    path.moveTo(5 * scaleX, 13 * scaleY);
    path.lineTo(9 * scaleX, 17 * scaleY);
    path.lineTo(19 * scaleX, 7 * scaleY);

    // Compute metrics to extract visual sub-path based on check animation state
    final ui.PathMetrics metrics = path.computeMetrics();
    final Path extractPath = Path();
    for (final ui.PathMetric metric in metrics) {
      final double extractLength = metric.length * progress;
      extractPath.addPath(metric.extractPath(0.0, extractLength), Offset.zero);
    }

    canvas.drawPath(extractPath, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
