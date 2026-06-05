import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// SettingsPage — Elite Cuts
///
/// Implements:
///   1. Sticky glassy top AppBar with gold "ELITE CUTS" wordmark.
///   2. Page header: "ACCOUNT" eyebrow + "Settings" serif title + subtitle.
///   3. Premium profile card: avatar, name, member-since, premium badge.
///   4. Preferences section: Notifications toggle, Language row, Dark Mode toggle.
///   5. Account section: Edit Profile, Change Password, Privacy Policy, Terms.
///   6. Support section: Contact Concierge CTA, Help Center, Report Issue.
///   7. About/footer: brand wordmark, version, tagline, Logout pill button.
///   8. Shared glassmorphic 5-tab bottom navigation bar.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with SingleTickerProviderStateMixin {
  final int _activeTab = 4; // Settings tab index

  // Toggle states
  bool _notificationsOn = true;
  bool _darkModeOn = true;

  // Scale states for animated press feedback
  double _conciergScale = 1.0;
  double _logoutScale = 1.0;

  // Stagger-in animation for the page entering
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.jost(
            color: AppColors.backgroundDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.goldLight,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF141414),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.goldLight.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.goldLight.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.goldLight,
                  size: 26,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Sign Out',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to sign out of your Elite Cuts account?',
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
                            'Cancel',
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
                      onTap: () {
                        Navigator.of(ctx).pop();
                        context.go('/login');
                      },
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.goldLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'Sign Out',
                            style: GoogleFonts.jost(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.backgroundDark,
                              letterSpacing: 0.5,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Stack(
          children: [
            Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(
                      left: AppSpacing.screenPaddingH,
                      right: AppSpacing.screenPaddingH,
                      top: AppSpacing.lg,
                      bottom: AppSpacing.bottomNavBuffer + 32,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Page header ───────────────────────────────────
                        _buildPageHeader(),
                        const SizedBox(height: 28),

                        // ── Profile card ──────────────────────────────────
                        _buildProfileCard(),
                        const SizedBox(height: 36),

                        // ── Preferences section ───────────────────────────
                        _buildSectionLabel('Preferences'),
                        const SizedBox(height: 12),
                        _buildPreferencesSection(),
                        const SizedBox(height: 32),

                        // ── Account section ───────────────────────────────
                        _buildSectionLabel('Account'),
                        const SizedBox(height: 12),
                        _buildAccountSection(),
                        const SizedBox(height: 32),

                        // ── Support section ───────────────────────────────
                        _buildSectionLabel('Support'),
                        const SizedBox(height: 12),
                        _buildSupportSection(),
                        const SizedBox(height: 64),

                        // ── About / footer ────────────────────────────────
                        _buildAboutFooter(),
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
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── STICKY APP BAR ────────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildAppBar() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.backgroundDark.withValues(alpha: 0.80),
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFF4D4635).withValues(alpha: 0.3),
            width: 0.5,
          ),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPaddingH,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Menu icon
                GestureDetector(
                  onTap: () => _showSnackBar('Menu is coming soon.'),
                  child: const Icon(
                    Icons.menu_rounded,
                    color: AppColors.white60,
                    size: 24,
                  ),
                ),

                // Brand wordmark — centred, tracking wide
                Text(
                  'ELITE CUTS',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldLight,
                    letterSpacing: 3.2,
                  ),
                ),

                // Notification icon
                GestureDetector(
                  onTap: () => _showSnackBar('Notifications is coming soon.'),
                  child: const Icon(
                    Icons.notifications_outlined,
                    color: AppColors.white60,
                    size: 24,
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
  // ── PAGE HEADER ───────────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildPageHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ACCOUNT',
          style: GoogleFonts.jost(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.5,
            color: AppColors.goldLight,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Settings',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Manage your preferences and account experience.',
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
  // ── PROFILE CARD ──────────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.goldLight.withValues(alpha: 0.2),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar with gold ring border
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.goldLight.withValues(alpha: 0.3),
                width: 1.5,
              ),
              gradient: const RadialGradient(
                colors: [Color(0xFF2A2210), Color(0xFF0B0B0B)],
              ),
            ),
            child: ClipOval(
              child: _ProfileAvatarPainter(),
            ),
          ),
          const SizedBox(width: 16),

          // Name + member label
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Julian Sterling',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Member Since 2023',
                  style: GoogleFonts.jost(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColors.goldLight.withValues(alpha: 0.7),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),

          // Premium badge
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.goldLight.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.goldLight,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── SECTION LABEL ─────────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSectionLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: GoogleFonts.jost(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.0,
        color: AppColors.white60,
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── PREFERENCES SECTION ───────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildPreferencesSection() {
    return Column(
      children: [
        // Notifications toggle row
        _buildToggleRow(
          icon: Icons.notifications_active_outlined,
          title: 'Notifications',
          subtitle: 'Manage push and email alerts',
          value: _notificationsOn,
          onChanged: (val) => setState(() => _notificationsOn = val),
        ),
        _buildRowDivider(),

        // Language navigation row
        _buildNavRow(
          icon: Icons.language_rounded,
          title: 'Language',
          subtitle: 'English (US)',
          onTap: () => _showSnackBar('Language settings is coming soon.'),
        ),
        _buildRowDivider(),

        // Dark Mode toggle row
        _buildToggleRow(
          icon: Icons.dark_mode_outlined,
          title: 'Dark Mode',
          subtitle: 'Always on',
          value: _darkModeOn,
          onChanged: (val) => setState(() => _darkModeOn = val),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── ACCOUNT SECTION ───────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildAccountSection() {
    return Column(
      children: [
        _buildSimpleNavRow(
          icon: Icons.person_outline_rounded,
          title: 'Edit Profile',
          onTap: () => _showSnackBar('Edit Profile is coming soon.'),
        ),
        _buildRowDivider(),
        _buildSimpleNavRow(
          icon: Icons.lock_reset_rounded,
          title: 'Change Password',
          onTap: () => context.push('/forgot-password'),
        ),
        _buildRowDivider(),
        _buildSimpleNavRow(
          icon: Icons.policy_outlined,
          title: 'Privacy Policy',
          onTap: () => _showSnackBar('Privacy Policy is coming soon.'),
        ),
        _buildRowDivider(),
        _buildSimpleNavRow(
          icon: Icons.gavel_rounded,
          title: 'Terms & Conditions',
          onTap: () => _showSnackBar('Terms & Conditions is coming soon.'),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── SUPPORT SECTION ───────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildSupportSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Contact Concierge CTA button
        GestureDetector(
          onTapDown: (_) => setState(() => _conciergScale = 0.97),
          onTapUp: (_) {
            setState(() => _conciergScale = 1.0);
            context.push('/contact');
          },
          onTapCancel: () => setState(() => _conciergScale = 1.0),
          child: AnimatedScale(
            scale: _conciergScale,
            duration: const Duration(milliseconds: 120),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.goldLight.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.goldLight.withValues(alpha: 0.2),
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.room_service_outlined,
                    color: AppColors.goldLight,
                    size: 22,
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Contact Concierge',
                    style: GoogleFonts.jost(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.goldLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),

        // Help Center row
        _buildIconRightNavRow(
          title: 'Help Center',
          trailingIcon: Icons.help_outline_rounded,
          onTap: () => _showSnackBar('Help Center is coming soon.'),
        ),
        _buildRowDivider(),

        // Report Issue row
        _buildIconRightNavRow(
          title: 'Report Issue',
          trailingIcon: Icons.flag_outlined,
          onTap: () => _showSnackBar('Report Issue is coming soon.'),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── ABOUT / FOOTER ────────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildAboutFooter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Decorative divider
        Row(
          children: [
            Expanded(
              child: Container(
                height: 0.5,
                color: AppColors.white10,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.goldLight.withValues(alpha: 0.4),
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: 0.5,
                color: AppColors.white10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),

        // Brand wordmark
        Text(
          'ELITE CUTS',
          style: GoogleFonts.playfairDisplay(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 4.8,
            color: AppColors.white30,
          ),
        ),
        const SizedBox(height: 6),

        // Version
        Text(
          'Version 1.0.0',
          style: GoogleFonts.jost(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: AppColors.white60,
          ),
        ),
        const SizedBox(height: 4),

        // Tagline
        Text(
          'Crafting Timeless Style Since 1994',
          style: GoogleFonts.jost(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            fontStyle: FontStyle.italic,
            color: AppColors.goldLight.withValues(alpha: 0.4),
          ),
        ),
        const SizedBox(height: 24),

        // Logout pill button
        GestureDetector(
          onTapDown: (_) => setState(() => _logoutScale = 0.95),
          onTapUp: (_) {
            setState(() => _logoutScale = 1.0);
            _confirmLogout();
          },
          onTapCancel: () => setState(() => _logoutScale = 1.0),
          child: AnimatedScale(
            scale: _logoutScale,
            duration: const Duration(milliseconds: 120),
            child: Container(
              width: 240,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.goldLight.withValues(alpha: 0.4),
                  width: 1.0,
                ),
              ),
              child: Center(
                child: Text(
                  'Logout',
                  style: GoogleFonts.jost(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldLight,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── ROW WIDGETS ───────────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  /// Preference row with a gold toggle switch on the right.
  Widget _buildToggleRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          // Icon box
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF201F1F),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.white10,
                width: 0.5,
              ),
            ),
            child: Center(
              child: Icon(icon, color: AppColors.goldLight, size: 20),
            ),
          ),
          const SizedBox(width: 16),

          // Labels
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.jost(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.jost(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColors.white60,
                  ),
                ),
              ],
            ),
          ),

          // Custom gold toggle switch
          _GoldToggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  /// Navigation row with icon box on the left and chevron on the right.
  Widget _buildNavRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return _PressableRow(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF201F1F),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.white10,
                  width: 0.5,
                ),
              ),
              child: Center(
                child: Icon(icon, color: AppColors.goldLight, size: 20),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.jost(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.jost(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppColors.white60,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.white60,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  /// Simple navigation row (icon-only left, chevron right) for Account section.
  Widget _buildSimpleNavRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return _PressableRow(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, color: AppColors.white60, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.jost(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: AppColors.white,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.white60,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  /// Support sub-row with title on left, a specific icon on right.
  Widget _buildIconRightNavRow({
    required String title,
    required IconData trailingIcon,
    required VoidCallback onTap,
  }) {
    return _PressableRow(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.jost(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColors.white,
              ),
            ),
            Icon(trailingIcon, color: AppColors.white60, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRowDivider() {
    return Container(
      height: 0.5,
      color: const Color(0xFF353534).withValues(alpha: 0.3),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── BOTTOM NAVIGATION BAR ─────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildBottomNavigationBar() {
    return ClipRect(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF181818).withValues(alpha: 0.95),
          border: const Border(
            top: BorderSide(color: AppColors.white10, width: 0.5),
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
        } else if (index == 3) {
          context.push('/contact');
        }
        // index == 4 is Settings (current), no-op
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
// ── GOLD TOGGLE SWITCH ────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

/// Custom toggle switch matching the HTML mockup:
///   - Thumb: white/gold circle
///   - Track: gold-tinted when on, muted dark when off
class _GoldToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _GoldToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 24,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: value
              ? const Color(0xFF4D4635)
              : AppColors.white10,
          border: Border.all(
            color: value
                ? AppColors.goldLight.withValues(alpha: 0.5)
                : AppColors.white30,
            width: 0.5,
          ),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: value ? 20 : 2,
              top: 2,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: value ? AppColors.goldLight : const Color(0xFF2A2A2A),
                  boxShadow: value
                      ? [
                          BoxShadow(
                            color: AppColors.goldLight.withValues(alpha: 0.4),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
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
// ── PRESSABLE ROW ─────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

/// Wraps a row child with press-opacity feedback (mimics HTML active:opacity-70).
class _PressableRow extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _PressableRow({required this.child, required this.onTap});

  @override
  State<_PressableRow> createState() => _PressableRowState();
}

class _PressableRowState extends State<_PressableRow> {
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
      behavior: HitTestBehavior.opaque,
      child: AnimatedOpacity(
        opacity: _pressed ? 0.65 : 1.0,
        duration: const Duration(milliseconds: 80),
        child: widget.child,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ── PROFILE AVATAR PAINTER ───────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────

/// Draws a stylized luxury avatar silhouette on canvas, avoiding any
/// network image dependency while still matching the mockup's aesthetic.
class _ProfileAvatarPainter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AvatarPainter(),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Background gradient (warm dark)
    final bgPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.8,
        colors: [const Color(0xFF2A2210), const Color(0xFF0B0B0B)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Rim light highlight (gold, top-right)
    final rimPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.6, -0.6),
        radius: 0.7,
        colors: [
          AppColors.goldLight.withValues(alpha: 0.15),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, rimPaint);

    // Head circle
    final headPaint = Paint()
      ..color = const Color(0xFF3A3020)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy * 0.75), size.width * 0.22, headPaint);

    // Shoulders arc
    final shoulderPaint = Paint()
      ..color = const Color(0xFF1E1A10)
      ..style = PaintingStyle.fill;
    final shoulderPath = Path()
      ..moveTo(cx - size.width * 0.45, size.height)
      ..quadraticBezierTo(cx, cy * 1.3, cx + size.width * 0.45, size.height)
      ..close();
    canvas.drawPath(shoulderPath, shoulderPaint);

    // Gold rim highlight on head
    final rimLinePaint = Paint()
      ..color = AppColors.goldLight.withValues(alpha: 0.3)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCircle(
          center: Offset(cx, cy * 0.75), radius: size.width * 0.22),
      -0.8,
      1.6,
      false,
      rimLinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
