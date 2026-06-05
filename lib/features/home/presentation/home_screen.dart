import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';


/// HomeScreen — The luxury dashboard for Elite Cuts
///
/// Implements:
///   1. Scroll-responsive sticky top bar changing background opacity and blur.
///   2. Luxury Hero Banner (55% height) with BOOK NOW CTA.
///   3. Featured Signature Services horizontal list with tap zoom/color states.
///   4. Elite Standard value grid (Concierge, tools, barbers).
///   5. Loop testimonial slider ("Whispers of Perfection") with cross-fade.
///   6. Glassmorphic 5-tab bottom navigation bar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  double _headerOpacity = 0.0;

  int _activeTab = 0; // 0 = Home, 1 = Services, 2 = Bookings, 3 = Contact, 4 = Settings

  // Testimonials Slider variables
  int _testimonialIndex = 0;
  late final Timer _testimonialTimer;
  final List<Map<String, String>> _testimonials = const [
    {
      'quote':
          '"The attention to detail at Elite Cuts is unparalleled. It\'s not just a haircut; it\'s a meditative experience that resets my week."',
      'author': 'Julian D.',
      'role': 'Venture Architect',
      'initials': 'JD'
    },
    {
      'quote':
          '"Finally found a place that understands editorial styling. The luxury shave is a ritual I now can\'t live without."',
      'author': 'Marcus T.',
      'role': 'Creative Director',
      'initials': 'MT'
    }
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // Testimonial auto cycle timer
    _testimonialTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        setState(() {
          _testimonialIndex = (_testimonialIndex + 1) % _testimonials.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _testimonialTimer.cancel();
    super.dispose();
  }

  void _onScroll() {
    final double offset = _scrollController.offset;
    final double opacity = (offset / 120.0).clamp(0.0, 1.0);
    if (opacity != _headerOpacity) {
      setState(() {
        _headerOpacity = opacity;
      });
    }
  }

  void _showComingSoonSnackBar(String tabName) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.backgroundSheet,
        content: Text(
          '$tabName screen is coming soon!',
          style: GoogleFonts.jost(color: AppColors.goldLight),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: Stack(
        children: [
          // ── Scrollable Dashboard Body ──────────────────────────────────────
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Luxury Hero Banner (55% Height)
                  _buildHeroSection(screenHeight),

                  // 2. Featured Services Horizontal Scroll
                  _buildFeaturedServices(),

                  // 3. The Elite Standard Bento Cards
                  _buildEliteStandardGrid(),

                  // 4. Testimonials Slider
                  _buildTestimonialSection(),

                  // Bottom padding spacer to clear the floating action and navigation bar
                  const SizedBox(height: 160),
                ],
              ),
            ),
          ),

          // ── Sticky Header (Scroll Responsive) ──────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildStickyHeader(),
          ),

          // ── Floating Action Button (Calendar Booking) ──────────────────────
          Positioned(
            bottom: 96,
            right: 24,
            child: _buildFloatingActionButton(),
          ),

          // ── Bottom Navigation Bar (Glassmorphic) ───────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomNavigationBar(),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── HERO BANNER WIDGET ─────────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildHeroSection(double screenHeight) {
    return SizedBox(
      height: screenHeight * 0.55,
      child: Stack(
        children: [
          // Background Hero image
          Positioned.fill(
            child: Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBU5YP0h_AyhnMJ1wlvQfpvUaUwY9LkA-MP3iEHeWxpWEB_xc3XbxQwMkA5pMG0qdxwuaf7v4nJqLBYcdmJGoI0Qr_BDM25DfjsOOvl7GWbX5t_-J_ZLUpChgvqmEncTTtsGKEWBHilStPbSGiUg8G3Z83PSoOz9ysey6u_rJGcKl9vIZfUClYM77w7DzAXkrM4RAQykkqBjsqShhTpv3T-31lbqP58Szolcuw0_L2PG1EF5sl4goD_AiWzT8N7bjbE0MjOPFbR-gH-',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: AppColors.backgroundBase),
            ),
          ),

          // Darkness overlay gradient matching hero fade-to-bottom
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x220B0B0B),
                    Color(0x990B0B0B),
                    Color(0xFF0B0B0B),
                  ],
                  stops: [0.0, 0.70, 1.0],
                ),
              ),
            ),
          ),

          // Bottom alignment content overlay
          Positioned(
            bottom: 32,
            left: AppSpacing.screenPaddingH,
            right: AppSpacing.screenPaddingH,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EST. 1994',
                  style: GoogleFonts.jost(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldLight,
                    letterSpacing: 4.2,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Elevate Your Style',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 36,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                    height: 1.25,
                    shadows: [
                      const Shadow(
                        color: Colors.black54,
                        blurRadius: 16,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _HeroCTAButton(
                  onPressed: () => _showComingSoonSnackBar('Booking system'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── FEATURED SERVICES CAROUSEL ─────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildFeaturedServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title Row
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPaddingH,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Our Signature Services',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 48,
                    height: 2,
                    color: AppColors.goldLight,
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => _showComingSoonSnackBar('Services list'),
                child: Text(
                  'VIEW ALL',
                  style: GoogleFonts.jost(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldLight,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Horizontal List View
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPaddingH,
          ),
          child: Row(
            children: const [
              _ServiceCard(
                name: 'Precision Cut',
                price: '\$65.00',
                duration: '45 MIN',
                imageUrl:
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuDh9Bz2XnGGmemXNeq0bDUsVAdNtIHJYOGIBXb_iqZq1izsekNbxS7uJ-QRApepjzl35sBXxlym4gcul0Z9TjxKmEhN8wHG1NISpq_DsAVPbSEWujhFjWTIDj6blFktPaGLHy0aPnmRAG5kALQ0V41Czigp1d5cEDW-S4BQZ4jasTmzqcTc4G42ULzUzhNlSsAWogt5NHPmzGaDnHcwkM1-DITp6ML5Rjny3zszXgx3ZblddZpEA-ye_DBdKV2a2YjmIvHb8XOox5Fp',
              ),
              SizedBox(width: AppSpacing.lg),
              _ServiceCard(
                name: 'Luxury Shave',
                price: '\$50.00',
                duration: '30 MIN',
                imageUrl:
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuAZ3gnO1xHQ6635Zp5qHbG3qr67M-sVraI8WXcEBeYi6xNX-OKZZIKPxFB922qBqPV2mGn68oQWSpNjk7EDvDQxs5CW2xpIolJ-O8ip4l48QQCeFXq34RLt_MCjqvza7BC_TQNDczHLBjcxwtmcd4T2YC0KUOePD-2KwrFQGM9uebX632XEMroU9wpvX6bdb8Zfn-k8rxsyVK5GyOlPO1UZI2GTY5WZmVTIt6ZRqL-iaHnwjbxMNfNnOrf3VVy4AjPq61844RRPylwr',
              ),
              SizedBox(width: AppSpacing.lg),
              _ServiceCard(
                name: 'Signature Styling',
                price: '\$85.00',
                duration: '60 MIN',
                imageUrl:
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuCQsyw3BY0iyD-eIvRgg1msiW8BPXuJD2KX3zfhP-l4osgRiZWK-CTPvEHj1cJK93gc486b06UHAYG0rrcNzHUNHzvpOsR96WlrER1wyNfr-YdGzDb2EwOiGbkGjCLWmb42GLWfjIuz09PuI159GX3oqr54ycggIOAhW5SkerZA4uM8XDXfS86ONgmUiy_M_meoBsg6iTdFqoj2e5yCiX4SwD4OJJ_E0wMFmbze3jzB1YZHsslm1Kxtn5N8qyE_bRXrQkDtze1GPwLu',
              ),
              SizedBox(width: 8), // trailing end margin buffer
            ],
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── ELITE STANDARD WIDGET ──────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildEliteStandardGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPaddingH,
        vertical: AppSpacing.x7l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'The Elite Standard',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Grid style stack cards
          Column(
            children: const [
              _EliteStandardCard(
                icon: Icons.diamond_rounded,
                title: 'Artisanal Craft',
                description:
                    'Master barbers with decades of collective experience in precision grooming.',
              ),
              SizedBox(height: AppSpacing.md),
              _EliteStandardCard(
                icon: Icons.content_cut_rounded,
                title: 'Premium Tools',
                description:
                    'We use only the finest Japanese steel and organic luxury styling products.',
              ),
              SizedBox(height: AppSpacing.md),
              _EliteStandardCard(
                icon: Icons.local_cafe_rounded,
                title: 'Concierge Bar',
                description:
                    'Enjoy premium single-origin coffee or aged whiskey during your session.',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── TESTIMONIAL SECTION WIDGET ─────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildTestimonialSection() {
    final testimonial = _testimonials[_testimonialIndex];

    return Container(
      color: const Color(0xFF0F0F0F), // surface dim variant
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPaddingH,
        vertical: AppSpacing.x7l,
      ),
      child: Stack(
        children: [
          // Background giant quotes mark icon
          Positioned(
            right: -24,
            top: -24,
            child: Opacity(
              opacity: 0.04,
              child: Icon(
                Icons.format_quote_rounded,
                size: 200,
                color: AppColors.goldLight,
              ),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Whispers of Perfection',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Cross-fading quote animation
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.04),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey<int>(_testimonialIndex),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        testimonial['quote']!,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white.withValues(alpha: 0.9),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          // Author initials circle
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.goldLight.withValues(alpha: 0.15),
                              border: Border.all(
                                color: AppColors.goldLight,
                                width: 1.0,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                testimonial['initials']!,
                                style: GoogleFonts.jost(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.goldLight,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                testimonial['author']!,
                                style: GoogleFonts.jost(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Text(
                                testimonial['role']!,
                                style: GoogleFonts.jost(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.white.withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── RESPONSIVE HEADER APP BAR WIDGET ───────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildStickyHeader() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 10 * _headerOpacity,
          sigmaY: 10 * _headerOpacity,
        ),
        child: Container(
          height: 64, // h-16
          decoration: BoxDecoration(
            color: Color(0xFF131313).withValues(alpha: _headerOpacity == 0.0 ? 0.0 : 0.90 * _headerOpacity),
            border: Border(
              bottom: BorderSide(
                color: AppColors.goldLight.withValues(alpha: 0.1 * _headerOpacity),
                width: 0.5,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Menu Button
              GestureDetector(
                onTap: () => _showComingSoonSnackBar('Menu'),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.menu_rounded,
                    color: AppColors.goldLight,
                    size: 24,
                  ),
                ),
              ),

              // Centered Branding
              Text(
                'Elite Cuts',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.goldLight,
                  letterSpacing: 0.5,
                ),
              ),

              // Notifications
              GestureDetector(
                onTap: () => _showComingSoonSnackBar('Notifications'),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.notifications_rounded,
                    color: AppColors.goldLight,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── FLOATING CALENDAR ACTION BUTTON ────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildFloatingActionButton() {
    return GestureDetector(
      onTap: () {
        context.push('/bookings');
      },
      child: Container(

        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.goldLight,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.calendar_month_rounded,
          color: AppColors.backgroundDark,
          size: 24,
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── BOTTOM TAB NAVIGATION BAR WIDGET ───────────────────────────────────────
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
        setState(() {
          _activeTab = index;
        });
        if (index == 1) {
          context.push('/service-details');
        } else if (index == 2) {
          context.push('/bookings');
        } else if (index == 3) {
          context.push('/contact');
        } else if (index == 4) {
          context.push('/settings');
        }
        // index == 0 is Home (current), no-op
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
// ── HERO CTA BUTTON WIDGET ───────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _HeroCTAButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _HeroCTAButton({required this.onPressed});

  @override
  State<_HeroCTAButton> createState() => _HeroCTAButtonState();
}

class _HeroCTAButtonState extends State<_HeroCTAButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.96),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.goldLight,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: AppColors.goldLight.withValues(alpha: 0.2),
                blurRadius: 24,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            'BOOK NOW',
            style: GoogleFonts.jost(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.backgroundDark,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── FEATURED SERVICE CAR CARD WIDGET ─────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _ServiceCard extends StatefulWidget {
  final String name;
  final String price;
  final String duration;
  final String imageUrl;

  const _ServiceCard({
    required this.name,
    required this.price,
    required this.duration,
    required this.imageUrl,
  });

  @override
  State<_ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<_ServiceCard> {
  bool _isActive = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isActive = true),
      onTapUp: (_) => setState(() => _isActive = false),
      onTapCancel: () => setState(() => _isActive = false),
      onTap: () {
        context.push('/service-details');
      },
      child: Container(

        width: 280,
        height: 373, // 3:4 aspect ratio base (280 width -> 373 height)
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isActive
                ? AppColors.goldLight
                : AppColors.goldLight.withValues(alpha: 0.15),
            width: 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Grayscale to Color animated Image
            Positioned.fill(
              child: AnimatedScale(
                scale: _isActive ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    Colors.grey,
                    _isActive ? BlendMode.dst : BlendMode.saturation,
                  ),
                  child: Image.network(
                    widget.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(color: AppColors.backgroundBase),
                  ),
                ),
              ),
            ),

            // Card Overlay Details (Bottom-pinned glass card)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF131313).withValues(alpha: 0.85),
                      border: const Border(
                        left: BorderSide(
                          color: AppColors.goldLight,
                          width: 2.0,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.price} • ${widget.duration}',
                          style: GoogleFonts.jost(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.white.withValues(alpha: 0.6),
                            letterSpacing: 1.0,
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
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── ELITE STANDARD CARD WIDGET ───────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _EliteStandardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _EliteStandardCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1C1B1B), // bg-surface-container
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.goldLight.withValues(alpha: 0.1),
          width: 1.0,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          Icon(
            icon,
            size: 48,
            color: AppColors.goldLight,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.jost(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.white.withValues(alpha: 0.6),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
