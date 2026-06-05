import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';


class ServiceDetailsPage extends StatefulWidget {
  const ServiceDetailsPage({super.key});

  @override
  State<ServiceDetailsPage> createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends State<ServiceDetailsPage> {
  final int _activeTab = 1; // 1 = Services is active on this screen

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
    final double screenHeight = MediaQuery.of(context).size.height;
    final double heroHeight = (screenHeight * 0.5).clamp(400.0, 600.0);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Main Scrollable Area
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: AppSpacing.bottomNavBuffer + 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Hero Header
                  _buildHeroHeader(heroHeight),

                  // 2. Main Content
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPaddingH,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.xxl),

                        // Quick Info Bar
                        _buildQuickInfoBar(),
                        const SizedBox(height: AppSpacing.x3l),

                        // The Experience Title
                        _buildSectionHeader('The Experience'),
                        const SizedBox(height: AppSpacing.xl),

                        // The Experience Grid
                        _buildExperienceGrid(),
                        const SizedBox(height: AppSpacing.x7l),

                        // Visual Mastery Title
                        _buildSectionHeader('Visual Mastery', showLeftBar: false),
                        const SizedBox(height: AppSpacing.xl),

                        // Visual Mastery Split Image
                        _buildVisualMastery(),
                        const SizedBox(height: AppSpacing.x7l),

                        // Stylist Quote Card
                        _buildStylistQuoteCard(),
                        const SizedBox(height: AppSpacing.xxl),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Persistent Bottom Navigation Bar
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
  // ── HERO HEADER WIDGET ─────────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildHeroHeader(double height) {
    return Container(
      height: height,
      color: AppColors.backgroundBase,
      child: Stack(
        children: [
          // Hero Network Image
          Positioned.fill(
            child: Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuC0CehcdJR6_jpwYxxLu84DE8fI43N7n3BQE8byztH2ewXgoh-5NBLty8Oa-FarLbD9qFXsOF2IA__-QiXLdIlIQ9iGDGcLMozO0-IgBq8E9AR7mA4NA7-t3IjJRASupcCgbX2QZfx41-MyrqRP-RSpHWetAbaJJvNJMCEOCQBUi2qIZwWf6F2yvdBq1hJAgbnpyE7iiAy2b91Iq71AQFIQEBimL30Xm_5VAErAcpib5uIPj3BOS0d6W1LPu9KVNhBWRdL3DrIhN5Xo',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: AppColors.backgroundCard),
            ),
          ),

          // Bottom Dark Gradient Fade
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.backgroundDark.withValues(alpha: 0.2),
                    AppColors.backgroundDark.withValues(alpha: 0.8),
                    AppColors.backgroundDark,
                  ],
                  stops: const [0.0, 0.5, 0.85, 1.0],
                ),
              ),
            ),
          ),

          // Back Button (Floating Glassmorphic)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.screenPaddingH, top: 12),
              child: GestureDetector(
                onTap: () => context.pop(),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white10,
                          width: 0.5,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.goldLight,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Hero Text Content (Signature Experience & Headline)
          Positioned(
            left: AppSpacing.screenPaddingH,
            right: AppSpacing.screenPaddingH,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tag capsule
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.goldLight.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: AppColors.goldLight.withValues(alpha: 0.3),
                        width: 0.75,
                      ),
                    ),
                    child: Text(
                      'SIGNATURE EXPERIENCE',
                      style: GoogleFonts.jost(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.0,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Title
                Text(
                  'The Executive Grooming',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                    color: AppColors.goldLight,
                    height: 1.2,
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
  // ── QUICK INFO BAR WIDGET ──────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildQuickInfoBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.goldLight.withValues(alpha: 0.1),
          width: 1.0,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Duration Item
            Expanded(
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    color: AppColors.goldLight,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'DURATION',
                        style: GoogleFonts.jost(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                          color: AppColors.white60,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '75 Minutes',
                        style: GoogleFonts.jost(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Divider Line
            VerticalDivider(
              color: AppColors.goldLight.withValues(alpha: 0.15),
              width: 1,
              thickness: 1,
              indent: 4,
              endIndent: 4,
            ),
            const SizedBox(width: 16),

            // Investment Item
            Expanded(
              child: Row(
                children: [
                  const Icon(
                    Icons.payments_outlined,
                    color: AppColors.goldLight,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'INVESTMENT',
                        style: GoogleFonts.jost(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                          color: AppColors.white60,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '\$125.00',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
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
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── SECTION HEADER ─────────────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildSectionHeader(String title, {bool showLeftBar = true}) {
    if (showLeftBar) {
      return Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: const BoxDecoration(
              color: AppColors.goldLight,
              borderRadius: BorderRadius.all(Radius.circular(2)),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
        ],
      );
    } else {
      return Text(
        title,
        style: GoogleFonts.playfairDisplay(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
      );
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── EXPERIENCE BENEFITS GRID WIDGET ────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildExperienceGrid() {
    // 2-column layout mapping with cards
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isTablet = constraints.maxWidth > 600;
        if (isTablet) {
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildBenefitCard(
                      Icons.content_cut_rounded,
                      'Precision Tailoring',
                      'Customized cut based on facial structure and hair growth patterns.',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildBenefitCard(
                      Icons.hot_tub_rounded,
                      'Hot Towel Ritual',
                      'Steam treatment infused with eucalyptus and sandalwood essential oils.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildBenefitCard(
                      Icons.face_rounded,
                      'Skin Therapy',
                      'Post-shave luxury balm application to restore hydration and soothe.',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildBenefitCard(
                      Icons.liquor_rounded,
                      'Aged Spirit Pairing',
                      'Complementary premium single malt or artisanal espresso.',
                    ),
                  ),
                ],
              ),
            ],
          );
        } else {
          return Column(
            children: [
              _buildBenefitCard(
                Icons.content_cut_rounded,
                'Precision Tailoring',
                'Customized cut based on facial structure and hair growth patterns.',
              ),
              const SizedBox(height: 12),
              _buildBenefitCard(
                Icons.hot_tub_rounded,
                'Hot Towel Ritual',
                'Steam treatment infused with eucalyptus and sandalwood essential oils.',
              ),
              const SizedBox(height: 12),
              _buildBenefitCard(
                Icons.face_rounded,
                'Skin Therapy',
                'Post-shave luxury balm application to restore hydration and soothe.',
              ),
              const SizedBox(height: 12),
              _buildBenefitCard(
                Icons.liquor_rounded,
                'Aged Spirit Pairing',
                'Complementary premium single malt or artisanal espresso.',
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildBenefitCard(IconData icon, String title, String description) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        border: Border(
          left: BorderSide(
            color: AppColors.goldLight.withValues(alpha: 0.35),
            width: 2.0,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppColors.goldLight,
            size: 20,
          ),
          const SizedBox(height: 8),
          Text(
            title.toUpperCase(),
            style: GoogleFonts.jost(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: AppColors.goldLight,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: GoogleFonts.jost(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.white60,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // ── VISUAL MASTERY WIDGET ──────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildVisualMastery() {
    return const AspectRatio(
      aspectRatio: 4 / 3,
      child: _BeforeAfterImageSlider(
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDu4mXKAOOKLtvxi40kn1L7g-Hq8FuS-AY4QhP2Ri2QROngx22XeNlE3YlHz-GC3FSrXcdNFwWn0-_jm_d46erKxCNPcVzaXfoclGJlkX6zL63XBx3w9O8yvvEtzdWkSQKjV-aIZDhT4soLefvGbygmWkYxI5j44wNAKX8X6BDrS1dQGX5kxvyNM82ak7_Whnyf9x-i7hAWpzD3oO3KVjcNTSvxDZBP1kS8a5ktHmGFkpOf3FzGIaZO2BHpHUb-c4y2sPiw24JSGb4D',
      ),
    );
  }



  // ───────────────────────────────────────────────────────────────────────────
  // ── STYLIST QUOTE CARD WIDGET ──────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildStylistQuoteCard() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            color: const Color(0xFF0E0E0E), // very dark container
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.white10,
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '"Grooming is the silent language of ambition. We don\'t just cut hair; we sculpt the visual identity of your success."',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: AppColors.white90,
                  fontStyle: FontStyle.italic,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '— MARCUS VANE, LEAD STYLIST',
                textAlign: TextAlign.center,
                style: GoogleFonts.jost(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2.0,
                  color: AppColors.goldLight,
                ),
              ),
            ],
          ),
        ),

        // Floating Quote Icon overlapping top border
        Positioned(
          top: -16,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              color: AppColors.backgroundDark,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: const Icon(
                Icons.format_quote_rounded,
                color: AppColors.goldLight,
                size: 30,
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
        } else if (index == 2) {
          context.push('/bookings');
        } else if (index == 3) {
          context.push('/contact');
        } else if (index != 1) {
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

// ─────────────────────────────────────────────────────────────────────────────
// ── BEFORE/AFTER IMAGE SLIDER COMPARISON WIDGET ──────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

class _BeforeAfterImageSlider extends StatefulWidget {
  final String imageUrl;

  const _BeforeAfterImageSlider({required this.imageUrl});

  @override
  State<_BeforeAfterImageSlider> createState() => _BeforeAfterImageSliderState();
}

class _BeforeAfterImageSliderState extends State<_BeforeAfterImageSlider> {
  double _dragPosition = 0.5; // Ranges from 0.0 to 1.0

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.white10,
          width: 0.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;

          return GestureDetector(
            onHorizontalDragUpdate: (details) {
              setState(() {
                _dragPosition = (_dragPosition + details.primaryDelta! / width).clamp(0.0, 1.0);
              });
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. Before Image (Left half of image stretched to cover full area)
                Positioned.fill(
                  child: ClipRect(
                    child: FractionallySizedBox(
                      widthFactor: 2.0,
                      alignment: Alignment.centerLeft,
                      child: Image.network(
                        widget.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: AppColors.backgroundCard),
                      ),
                    ),
                  ),
                ),

                // "BEFORE" label
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: AppColors.white10,
                        width: 0.5,
                      ),
                    ),

                    child: Text(
                      'BEFORE',
                      style: GoogleFonts.jost(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),

                // 2. After Image (Right half of image stretched, clipped to show from dragPos to 1.0)
                Positioned.fill(
                  child: ClipRect(
                    clipper: _SliderClipper(_dragPosition),
                    child: FractionallySizedBox(
                      widthFactor: 2.0,
                      alignment: Alignment.centerRight,
                      child: Image.network(
                        widget.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: AppColors.backgroundCard),
                      ),
                    ),
                  ),
                ),

                // "AFTER" label
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(4),

                      border: Border.all(
                        color: AppColors.white10,
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      'AFTER',
                      style: GoogleFonts.jost(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),

                // 3. Vertical Divider Line
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: width * _dragPosition - 1,
                  child: Container(
                    width: 2,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.goldLight,
                          AppColors.goldLight,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.15, 0.85, 1.0],
                      ),
                    ),
                  ),
                ),

                // 4. Circular Slider Handle
                Positioned(
                  top: (constraints.maxHeight / 2) - 20,
                  left: width * _dragPosition - 20,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.goldLight,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 8,

                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.backgroundDark,
                            size: 16,
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.backgroundDark,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SliderClipper extends CustomClipper<Rect> {
  final double dragPosition;

  _SliderClipper(this.dragPosition);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(size.width * dragPosition, 0.0, size.width, size.height);
  }

  @override
  bool shouldReclip(_SliderClipper oldClipper) {
    return oldClipper.dragPosition != dragPosition;
  }
}

