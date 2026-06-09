import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rootx/features/auth/presentation/providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../localization/l10n.dart';
import '../providers/app_state_providers.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(themeModeProvider);
    final activeUser = Supabase.instance.client.auth.currentUser;
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final isGuest = activeUser == null;

    return Drawer(
      backgroundColor: AppColors.backgroundDark,
      child: Column(
        children: [
          // Drawer Header
          _buildHeader(context, isGuest, profile, activeUser),
          
          // Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildDrawerItem(
                  context,
                  ref,
                  icon: Icons.home_rounded,
                  title: 'home'.tr(ref),
                  route: '/home',
                ),
                _buildDrawerItem(
                  context,
                  ref,
                  icon: Icons.content_cut_rounded,
                  title: 'services'.tr(ref),
                  route: '/service-details',
                ),
                _buildDrawerItem(
                  context,
                  ref,
                  icon: Icons.calendar_month_rounded,
                  title: 'bookings'.tr(ref),
                  route: '/bookings',
                ),
                _buildDrawerItem(
                  context,
                  ref,
                  icon: Icons.chat_bubble_rounded,
                  title: 'contact'.tr(ref),
                  route: '/contact',
                ),
                _buildDrawerItem(
                  context,
                  ref,
                  icon: Icons.settings_rounded,
                  title: 'settings'.tr(ref),
                  route: '/settings',
                ),
              ],
            ),
          ),

          // Footer Section
          _buildFooter(context, ref, isGuest),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isGuest, dynamic profile, User? activeUser) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, bottom: 24, left: 24, right: 24),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border(
          bottom: BorderSide(
            color: AppColors.white10,
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ELITE CUTS',
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.goldLight,
              letterSpacing: 3.0,
            ),
          ),
          const SizedBox(height: 24),
          if (isGuest) ...[
            Text(
              'Welcome, Guest',
              style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to sync your bookings and profiles.',
              style: GoogleFonts.jost(
                fontSize: 12,
                color: AppColors.white60,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close drawer
                context.go('/login');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldLight,
                foregroundColor: AppColors.backgroundDark,
                minimumSize: const Size(120, 36),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                'SIGN IN',
                style: GoogleFonts.jost(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ] else ...[
            Row(
              children: [
                // Mini Gold ring profile avatar
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.goldLight.withValues(alpha: 0.4),
                      width: 1.5,
                    ),
                    color: AppColors.backgroundDark,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.person_rounded,
                      color: AppColors.goldLight,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.fullName ?? 'Julian Sterling',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        activeUser?.email ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
          ],
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context,
    WidgetRef ref, {
    required IconData icon,
    required String title,
    required String route,
  }) {
    // Check if the current route matches this item to highlight it
    final String currentRoute = GoRouterState.of(context).uri.path;
    final bool isSelected = currentRoute == route;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: () {
          Navigator.of(context).pop(); // Close drawer
          if (route == '/home') {
            context.go(route);
          } else {
            // Use go/push based on how the route is defined
            context.push(route);
          }
        },
        leading: Icon(
          icon,
          color: isSelected ? AppColors.goldLight : AppColors.white60,
          size: 22,
        ),
        title: Text(
          title,
          style: GoogleFonts.jost(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? AppColors.goldLight : AppColors.white,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        tileColor: isSelected ? AppColors.goldLight.withValues(alpha: 0.08) : Colors.transparent,
      ),
    );
  }

  Widget _buildFooter(BuildContext context, WidgetRef ref, bool isGuest) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border(
          top: BorderSide(
            color: AppColors.white10,
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        children: [
          if (!isGuest) ...[
            ListTile(
              onTap: () async {
                final router = GoRouter.of(context);
                Navigator.of(context).pop(); // Close drawer
                await ref.read(authRepositoryProvider).signOut();
                router.go('/login');
              },
              leading: Icon(
                Icons.logout_rounded,
                color: AppColors.error,
                size: 20,
              ),
              title: Text(
                'logout'.tr(ref),
                style: GoogleFonts.jost(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.error,
                ),
              ),
              contentPadding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(height: 12),
          ],
          Text(
            'Version 1.0.0',
            style: GoogleFonts.jost(
              fontSize: 11,
              color: AppColors.white30,
            ),
          ),
        ],
      ),
    );
  }
}
