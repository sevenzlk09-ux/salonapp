import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/providers/app_state_providers.dart';
import '../../../core/widgets/app_drawer.dart';
import '../domain/models/service_model.dart';
import 'providers/services_provider.dart';

class ServiceDetailsPage extends ConsumerStatefulWidget {
  const ServiceDetailsPage({super.key});

  @override
  ConsumerState<ServiceDetailsPage> createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends ConsumerState<ServiceDetailsPage> {
  final int _activeTab = 1; // 1 = Services is active on this screen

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

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          // Main Scrollable Area
          Positioned.fill(
            child: Column(
              children: [
                // Top Custom Header
                _buildTopAppBar(),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.bottomNavBuffer + 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Hero Header
                        _buildHeroBanner(),

                        // 2. Main Content
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenPaddingH,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: AppSpacing.xxl),

                              // Dynamic Catalog
                              servicesAsync.when(
                                data: (services) => _buildServicesCatalog(services),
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
                                      'Failed to load catalog menu: $e',
                                      style: GoogleFonts.jost(color: AppColors.error),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.x7l),

                              // The Experience Title
                              _buildSectionHeader('The Elite Standard'),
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
              ],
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
  // ── HERO BANNER WIDGET ─────────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildHeroBanner() {
    return Container(
      height: 240,
      color: AppColors.backgroundBase,
      child: Stack(
        children: [
          // Background cover image
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?auto=format&fit=crop&q=80&w=600',
              fit: BoxFit.cover,
              color: AppColors.isDarkMode
                  ? Colors.black.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0.20),
              colorBlendMode: AppColors.isDarkMode
                  ? BlendMode.dstATop
                  : BlendMode.lighten,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: AppColors.backgroundCard),
            ),
          ),
          
          // Scrim overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.isDarkMode
                      ? [
                          Colors.transparent,
                          const Color(0xFF0B0B0B).withValues(alpha: 0.3),
                          AppColors.backgroundDark,
                        ]
                      : [
                          Colors.transparent,
                          const Color(0xFFFAF9F6).withValues(alpha: 0.3),
                          AppColors.backgroundDark,
                        ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
            ),
          ),
          
          // Typography text details
          Positioned(
            left: AppSpacing.screenPaddingH,
            right: AppSpacing.screenPaddingH,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.goldLight.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: AppColors.goldLight.withValues(alpha: 0.3),
                        width: 0.75,
                      ),
                    ),
                    child: Text(
                      'ELITE SALON MENU',
                      style: GoogleFonts.jost(
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.0,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Our Curated Services',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.goldLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Explore our tailored grooming treatments designed for the modern gentleman.',
                  style: GoogleFonts.jost(
                    fontSize: 12,
                    color: AppColors.white60,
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
  // ── DYNAMIC SERVICES CATALOG LIST ──────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildServicesCatalog(List<ServiceModel> services) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader('Grooming Catalog'),
        const SizedBox(height: 20),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: services.length,
          separatorBuilder: (context, index) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final service = services[index];
            return _buildServiceCatalogCard(service);
          },
        ),
      ],
    );
  }

  Widget _buildServiceCatalogCard(ServiceModel service) {
    return Container(
      height: 190,
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.white10,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                service.imageUrl,
                fit: BoxFit.cover,
                color: AppColors.isDarkMode
                    ? Colors.black.withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.20),
                colorBlendMode: AppColors.isDarkMode
                    ? BlendMode.dstATop
                    : BlendMode.lighten,
                errorBuilder: (context, error, stackTrace) =>
                    Container(color: AppColors.backgroundCard),
              ),
            ),
          ),
          
          // Scrim overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.8),
                  ],
                  stops: const [0.4, 1.0],
                ),
              ),
            ),
          ),
          
          // Info Content
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        service.name,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            color: AppColors.goldLight,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${service.durationMinutes} Min',
                            style: GoogleFonts.jost(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.payments_outlined,
                            color: AppColors.goldLight,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '\$${service.priceDollars}',
                            style: GoogleFonts.playfairDisplay(
                              color: AppColors.goldLight,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    backgroundColor: AppColors.goldLight,
                    foregroundColor: const Color(0xFF0B0B0B),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () => context.go('/bookings', extra: service),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'BOOK NOW',
                        style: GoogleFonts.jost(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 11,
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
  // ── SECTION HEADER ─────────────────────────────────────────────────────────
  // ───────────────────────────────────────────────────────────────────────────

  Widget _buildSectionHeader(String title, {bool showLeftBar = true}) {
    if (showLeftBar) {
      return Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.goldLight,
              borderRadius: const BorderRadius.all(Radius.circular(2)),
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
            color: AppColors.backgroundCard, // dynamic card container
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
              child: Icon(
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
        } else if (index == 2) {
          context.push('/bookings');
        } else if (index == 3) {
          context.push('/contact');
        } else if (index == 4) {
          context.push('/settings');
        }
        // index == 1 is Services (current), no-op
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
                        color: AppColors.isDarkMode
                            ? null
                            : Colors.white.withValues(alpha: 0.20),
                        colorBlendMode: AppColors.isDarkMode
                            ? null
                            : BlendMode.lighten,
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
                        color: AppColors.isDarkMode
                            ? null
                            : Colors.white.withValues(alpha: 0.20),
                        colorBlendMode: AppColors.isDarkMode
                            ? null
                            : BlendMode.lighten,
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
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.goldLight,
                          AppColors.goldLight,
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.15, 0.85, 1.0],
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
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chevron_left_rounded,
                            color: const Color(0xFF0B0B0B),
                            size: 16,
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: const Color(0xFF0B0B0B),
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
