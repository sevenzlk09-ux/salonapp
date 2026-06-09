import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../services/domain/models/service_model.dart';
import '../../services/presentation/providers/services_provider.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/providers/app_state_providers.dart';
import '../../../core/widgets/app_drawer.dart';


/// HomeScreen — The luxury dashboard for Elite Cuts
///
/// Implements:
///   1. Scroll-responsive sticky top bar changing background opacity and blur.
///   2. Luxury Hero Banner (55% height) with BOOK NOW CTA.
///   3. Featured Signature Services horizontal list with tap zoom/color states.
///   4. Elite Standard value grid (Concierge, tools, barbers).
///   5. Loop testimonial slider ("Whispers of Perfection") with cross-fade.
///   6. Glassmorphic 5-tab bottom navigation bar.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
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
        content: Text(
          '$tabName screen is coming soon!',
          style: GoogleFonts.jost(
            color: AppColors.isDarkMode ? AppColors.white : const Color(0xFF141414),
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.backgroundCard,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: AppColors.goldLight.withValues(alpha: 0.5), width: 1.0),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(themeModeProvider);
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      drawer: const AppDrawer(),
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
              color: AppColors.isDarkMode
                  ? null
                  : Colors.white.withValues(alpha: 0.20),
              colorBlendMode: AppColors.isDarkMode
                  ? null
                  : BlendMode.lighten,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: AppColors.backgroundBase),
            ),
          ),

          // Theme-aware gradient overlay — dark scrim in dark mode, soft cream wash in light mode
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.isDarkMode
                      ? [
                          const Color(0xFF0B0B0B).withValues(alpha: 0.13),
                          const Color(0xFF0B0B0B).withValues(alpha: 0.55),
                          AppColors.backgroundDark,
                        ]
                      : [
                          const Color(0xFFFAF9F6).withValues(alpha: 0.05),
                          const Color(0xFFFAF9F6).withValues(alpha: 0.35),
                          AppColors.backgroundDark,
                        ],
                  stops: const [0.0, 0.65, 1.0],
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
                  onPressed: () => context.push('/bookings'),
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
                    'signature_services'.tr(ref),
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.isDarkMode ? AppColors.white : const Color(0xFF141414),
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

        // Horizontal List View (Live Data from Supabase)
        ref.watch(featuredServicesProvider).when(
          data: (List<ServiceModel> services) {
            if (services.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPaddingH),
                child: Text('No featured services available.', style: GoogleFonts.jost(color: AppColors.white60)),
              );
            }
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPaddingH,
              ),
              child: Row(
                children: [
                  ...services.map((service) {
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.lg),
                      child: _ServiceCard(
                        name: service.name,
                        price: '\$${service.priceDollars}',
                        duration: '${service.durationMinutes} MIN',
                        imageUrl: service.imageUrl,
                      ),
                    );
                  }),
                  const SizedBox(width: 8), // trailing end margin buffer
                ],
              ),
            );
          },
          loading: () => Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator(color: AppColors.goldLight)),
          ),
          error: (error, stack) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPaddingH),
            child: Text('Failed to load services', style: GoogleFonts.jost(color: AppColors.error)),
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
            'elite_standard'.tr(ref),
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: AppColors.isDarkMode ? AppColors.white : const Color(0xFF141414),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Grid style stack cards
          Column(
            children: [
              _EliteStandardCard(
                icon: Icons.diamond_rounded,
                title: 'Artisanal Craft',
                description:
                    'Master barbers with decades of collective experience in precision grooming.',
              ),
              const SizedBox(height: AppSpacing.md),
              _EliteStandardCard(
                icon: Icons.content_cut_rounded,
                title: 'Premium Tools',
                description:
                    'We use only the finest Japanese steel and organic luxury styling products.',
              ),
              const SizedBox(height: AppSpacing.md),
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
      color: AppColors.backgroundWarm,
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
                'whispers_perfection'.tr(ref),
                style: GoogleFonts.playfairDisplay(
                   fontSize: 24,
                   fontWeight: FontWeight.w600,
                   color: AppColors.isDarkMode ? AppColors.white : const Color(0xFF141414),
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
            color: AppColors.backgroundDark.withValues(alpha: _headerOpacity == 0.0 ? 0.0 : 0.90 * _headerOpacity),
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
              Builder(
                builder: (builderCtx) => GestureDetector(
                  onTap: () => Scaffold.of(builderCtx).openDrawer(),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.menu_rounded,
                      color: AppColors.goldLight,
                      size: 24,
                    ),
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
                child: Padding(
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
        child: Icon(
          Icons.calendar_month_rounded,
          color: const Color(0xFF0B0B0B),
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
          color: AppColors.backgroundCard.withValues(alpha: 0.95),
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
              color: isActive
                  ? AppColors.goldLight
                  : (AppColors.isDarkMode ? const Color(0x99FFFFFF) : const Color(0x99141414)),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.jost(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isActive
                    ? AppColors.goldLight
                    : (AppColors.isDarkMode ? const Color(0x99FFFFFF) : const Color(0x99141414)),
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

class _HeroCTAButton extends ConsumerStatefulWidget {
  final VoidCallback onPressed;

  const _HeroCTAButton({required this.onPressed});

  @override
  ConsumerState<_HeroCTAButton> createState() => _HeroCTAButtonState();
}

class _HeroCTAButtonState extends ConsumerState<_HeroCTAButton> {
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
            'book_now'.tr(ref),
            style: GoogleFonts.jost(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0B0B0B),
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
                    color: AppColors.isDarkMode
                        ? null
                        : Colors.white.withValues(alpha: 0.20),
                    colorBlendMode: AppColors.isDarkMode
                        ? null
                        : BlendMode.lighten,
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
                      color: AppColors.backgroundCard.withValues(alpha: 0.85),
                      border: Border(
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
        color: AppColors.backgroundCard,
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
              color: AppColors.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF141414),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.jost(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.isDarkMode ? const Color(0x99FFFFFF) : const Color(0x99141414),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
