import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// ContactPage — Elite Cuts
///
/// Implements:
///   1. Sticky top AppBar (gold title + menu/notification icons).
///   2. Hero header: "Reach Out" title + subtitle.
///   3. Stylized dark map with animated bouncing location pin and address overlay.
///   4. Contact methods bento grid: Phone + Email cards.
///   5. Business hours table: Mon–Fri, Saturday, Sunday (gold highlight).
///   6. Social links row: Instagram + Facebook outline buttons.
///   7. WhatsApp CTA: Full-width gold button with ripple animation.
///   8. Shared glassmorphic 5-tab bottom navigation bar.
class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage>
    with TickerProviderStateMixin {
  final int _activeTab = 3; // Contact tab is index 3

  // Bounce animation for the map location pin
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  // Ripple effect state for WhatsApp button
  Offset? _rippleOffset;
  bool _showRipple = false;
  late AnimationController _rippleController;
  late Animation<double> _rippleAnimation;
  late Animation<double> _rippleOpacity;

  // Press scale for buttons
  double _whatsappScale = 1.0;
  double _instagramScale = 1.0;
  double _facebookScale = 1.0;

  @override
  void initState() {
    super.initState();

    // Bounce animation for location pin — loops
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _bounceAnimation = Tween<double>(begin: 0.0, end: -12.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
    _bounceController.repeat(reverse: true);

    // Ripple animation for WhatsApp CTA button
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _rippleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );
    _rippleOpacity = Tween<double>(begin: 0.3, end: 0.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );
    _rippleController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _showRipple = false);
      }
    });
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _rippleController.dispose();
    super.dispose();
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

  void _triggerWhatsAppRipple(TapDownDetails details) {
    setState(() {
      _rippleOffset = details.localPosition;
      _showRipple = true;
    });
    _rippleController.forward(from: 0.0);
    _showComingSoonSnackBar('WhatsApp chat');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Main scrollable content
          Column(
            children: [
              // Sticky header
              _buildAppBar(),
              // Scrollable body
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(
                    left: AppSpacing.screenPaddingH,
                    right: AppSpacing.screenPaddingH,
                    top: AppSpacing.x3l,
                    bottom: AppSpacing.bottomNavBuffer + 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Hero Title Section ───────────────────────────────
                      _buildHeroSection(),
                      const SizedBox(height: 40),

                      // ── Interactive Stylized Map ──────────────────────────
                      _buildMapSection(),
                      const SizedBox(height: 40),

                      // ── Contact Methods Bento Grid ────────────────────────
                      _buildContactMethodsSection(),
                      const SizedBox(height: 40),

                      // ── Business Hours Section ────────────────────────────
                      _buildBusinessHoursSection(),
                      const SizedBox(height: 40),

                      // ── Socials & CTA ─────────────────────────────────────
                      _buildSocialsCTASection(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Fixed bottom navigation bar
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

  // ─────────────────────────────────────────────────────────────────────────
  // ── STICKY APP BAR ────────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildAppBar() {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.backgroundDark.withValues(alpha: 0.95),
        border: Border(
          bottom: BorderSide(
            color: AppColors.goldLight.withValues(alpha: 0.2),
            width: 0.5,
          ),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPaddingH,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => _showComingSoonSnackBar('Menu'),
                      child: Icon(
                        Icons.menu_rounded,
                        color: AppColors.goldLight,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Elite Cuts',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: AppColors.goldLight,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => _showComingSoonSnackBar('Notifications'),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: AppColors.goldLight,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── HERO TITLE SECTION ────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildHeroSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reach Out',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'The pinnacle of grooming excellence awaits your arrival.',
          style: GoogleFonts.jost(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.white60,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── STYLIZED MAP SECTION ──────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildMapSection() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 260,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.goldLight.withValues(alpha: 0.2),
            width: 1.0,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            // Map background — dark stylized city grid
            Positioned.fill(
              child: _MapGridPainterWidget(),
            ),

            // Dark gradient overlay at bottom
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.backgroundDark.withValues(alpha: 0.95),
                    ],
                    stops: const [0.3, 1.0],
                  ),
                ),
              ),
            ),

            // Animated bouncing pin in center
            Positioned.fill(
              child: Center(
                child: AnimatedBuilder(
                  animation: _bounceAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _bounceAnimation.value - 20),
                      child: child,
                    );
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.goldLight.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldLight.withValues(alpha: 0.6),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: AppColors.backgroundDark,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ),

            // Address overlay card at bottom
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: GestureDetector(
                onTap: () => _showComingSoonSnackBar('Map directions'),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundCard.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.goldLight.withValues(alpha: 0.2),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'OUR LOCATION',
                                  style: GoogleFonts.jost(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.8,
                                    color: AppColors.goldLight,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Fifth Avenue, Suite 120, Manhattan',
                                  style: GoogleFonts.jost(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.white,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.open_in_new_rounded,
                            color: AppColors.goldLight.withValues(alpha: 0.6),
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── CONTACT METHODS BENTO GRID ────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildContactMethodsSection() {
    return Column(
      children: [
        _buildContactCard(
          icon: Icons.call_rounded,
          label: 'PHONE',
          value: '+1 (212) 555-0198',
          onTap: () => _showComingSoonSnackBar('Phone call'),
        ),
        const SizedBox(height: 12),
        _buildContactCard(
          icon: Icons.mail_outline_rounded,
          label: 'EMAIL',
          value: 'concierge@elitecuts.com',
          onTap: () => _showComingSoonSnackBar('Email client'),
        ),
      ],
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return _HoverContactCard(
      icon: icon,
      label: label,
      value: value,
      onTap: onTap,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── BUSINESS HOURS SECTION ────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildBusinessHoursSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              color: AppColors.goldLight,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              'At Your Service',
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
                height: 1.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Hours table
        Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: AppColors.goldLight.withValues(alpha: 0.1),
                width: 0.5,
              ),
              bottom: BorderSide(
                color: AppColors.goldLight.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
          ),
          child: Column(
            children: [
              _buildHoursRow(
                day: 'Monday — Friday',
                hours: '09:00 AM — 08:00 PM',
                isHighlight: false,
              ),
              _buildHoursDivider(),
              _buildHoursRow(
                day: 'Saturday',
                hours: '10:00 AM — 06:00 PM',
                isHighlight: false,
              ),
              _buildHoursDivider(),
              _buildHoursRow(
                day: 'Sunday',
                hours: 'Private Appointments Only',
                isHighlight: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHoursRow({
    required String day,
    required String hours,
    required bool isHighlight,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 16,
        horizontal: isHighlight ? 16 : 0,
      ),
      decoration: BoxDecoration(
        color: isHighlight
            ? AppColors.goldLight.withValues(alpha: 0.05)
            : Colors.transparent,
        borderRadius:
            isHighlight ? BorderRadius.circular(8) : BorderRadius.zero,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            day,
            style: GoogleFonts.jost(
              fontSize: 14,
              fontWeight:
                  isHighlight ? FontWeight.w700 : FontWeight.w400,
              color: isHighlight ? AppColors.goldLight : AppColors.white60,
              height: 1.4,
            ),
          ),
          Text(
            hours,
            style: GoogleFonts.jost(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: isHighlight ? AppColors.goldLight : AppColors.white,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHoursDivider() {
    return Container(
      height: 0.5,
      color: AppColors.goldLight.withValues(alpha: 0.1),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── SOCIALS & CTA SECTION ────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSocialsCTASection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Social media row
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTapDown: (_) =>
                    setState(() => _instagramScale = 0.95),
                onTapUp: (_) {
                  setState(() => _instagramScale = 1.0);
                  _showComingSoonSnackBar('Instagram');
                },
                onTapCancel: () =>
                    setState(() => _instagramScale = 1.0),
                child: AnimatedScale(
                  scale: _instagramScale,
                  duration: const Duration(milliseconds: 120),
                  child: _buildSocialButton(
                    icon: Icons.camera_alt_outlined,
                    label: 'INSTAGRAM',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTapDown: (_) =>
                    setState(() => _facebookScale = 0.95),
                onTapUp: (_) {
                  setState(() => _facebookScale = 1.0);
                  _showComingSoonSnackBar('Facebook');
                },
                onTapCancel: () =>
                    setState(() => _facebookScale = 1.0),
                child: AnimatedScale(
                  scale: _facebookScale,
                  duration: const Duration(milliseconds: 120),
                  child: _buildSocialButton(
                    icon: Icons.public_rounded,
                    label: 'FACEBOOK',
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // WhatsApp CTA — full-width gold button with ripple
        GestureDetector(
          onTapDown: (details) {
            setState(() => _whatsappScale = 0.97);
            _triggerWhatsAppRipple(details);
          },
          onTapUp: (_) => setState(() => _whatsappScale = 1.0),
          onTapCancel: () => setState(() => _whatsappScale = 1.0),
          child: AnimatedScale(
            scale: _whatsappScale,
            duration: const Duration(milliseconds: 120),
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.goldLight,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goldLight.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.hardEdge,
              child: Stack(
                children: [
                  // Ripple animation layer
                  if (_showRipple && _rippleOffset != null)
                    AnimatedBuilder(
                      animation: _rippleController,
                      builder: (context, _) {
                        final radius = _rippleAnimation.value * 200;
                        return Positioned(
                          left: _rippleOffset!.dx - radius,
                          top: _rippleOffset!.dy - radius,
                          child: Container(
                            width: radius * 2,
                            height: radius * 2,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(
                                  alpha: _rippleOpacity.value),
                            ),
                          ),
                        );
                      },
                    ),

                  // Button content
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.chat_bubble_rounded,
                          color: AppColors.backgroundDark,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'CHAT ON WHATSAPP',
                          style: GoogleFonts.jost(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.backgroundDark,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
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

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.goldLight.withValues(alpha: 0.1),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.white90, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.jost(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.white90,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── GLASSMORPHIC BOTTOM NAV BAR ───────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildBottomNavigationBar() {
    return ClipRect(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF181818).withValues(alpha: 0.95),
          border: const Border(
            top: BorderSide(
              color: AppColors.white10,
              width: 0.5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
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
        } else if (index == 2) {
          context.push('/bookings');
        } else if (index == 4) {
          _showComingSoonSnackBar('Settings');
        }
        // index == 3 is Contact (current page), no-op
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

// ─────────────────────────────────────────────────────────────────────────────
// ── HOVER CONTACT CARD ────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

/// A contact method card that transitions its icon background from dark to gold
/// on hover/press (mimicking the HTML group-hover effect).
class _HoverContactCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _HoverContactCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  State<_HoverContactCard> createState() => _HoverContactCardState();
}

class _HoverContactCardState extends State<_HoverContactCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.x3l),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1B1B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _pressed
                ? AppColors.goldLight.withValues(alpha: 0.3)
                : AppColors.goldLight.withValues(alpha: 0.1),
            width: 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon box — transitions to gold on press
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _pressed
                    ? AppColors.goldLight
                    : const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Icon(
                  widget.icon,
                  size: 22,
                  color: _pressed
                      ? AppColors.backgroundDark
                      : AppColors.goldLight,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.label,
                    style: GoogleFonts.jost(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.0,
                      color: AppColors.white60,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.value,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white,
                      height: 1.4,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── MAP GRID PAINTER ─────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

/// Draws a stylised dark city-grid pattern on a canvas to simulate a luxury
/// dark-mode map — avoids any network dependency for the map section.
class _MapGridPainterWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MapGridPainter(),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Dark background
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0E0E0E),
    );

    final Paint majorRoadPaint = Paint()
      ..color = const Color(0xFF1E1E1E)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke;

    final Paint minorRoadPaint = Paint()
      ..color = const Color(0xFF181818)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final Paint blockPaint = Paint()
      ..color = const Color(0xFF141414)
      ..style = PaintingStyle.fill;

    // Draw city block fills
    const double blockSize = 48.0;
    const double roadGap = 10.0;
    for (double x = 0; x < size.width; x += blockSize + roadGap) {
      for (double y = 0; y < size.height; y += blockSize + roadGap) {
        canvas.drawRect(
          Rect.fromLTWH(x, y, blockSize, blockSize),
          blockPaint,
        );
      }
    }

    // Draw horizontal major roads
    for (double y = 0; y < size.height; y += blockSize + roadGap) {
      canvas.drawLine(Offset(0, y - roadGap / 2),
          Offset(size.width, y - roadGap / 2), majorRoadPaint);
    }

    // Draw vertical major roads
    for (double x = 0; x < size.width; x += blockSize + roadGap) {
      canvas.drawLine(Offset(x - roadGap / 2, 0),
          Offset(x - roadGap / 2, size.height), majorRoadPaint);
    }

    // Draw subtle minor road details inside blocks
    for (double x = 12; x < size.width; x += blockSize + roadGap) {
      canvas.drawLine(
          Offset(x, 0), Offset(x, size.height), minorRoadPaint);
    }

    // Subtle radial glow around center
    final Paint glowPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.45,
        colors: [
          const Color(0xFFD4AF37).withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
