import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rootx/features/auth/presentation/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/providers/app_state_providers.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/widgets/app_drawer.dart';

/// SettingsPage — Elite Cuts
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage>
    with SingleTickerProviderStateMixin {
  final int _activeTab = 4; // Settings tab index

  // Toggle states
  bool _notificationsOn = true;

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
            color: AppColors.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF141414),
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

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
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
                child: Icon(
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
                      onTap: () async {
                        Navigator.of(ctx).pop();
                        await ref.read(authRepositoryProvider).signOut();
                        if (mounted) {
                          context.go('/login');
                        }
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
                              color: const Color(0xFF0B0B0B),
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

  void _confirmDeleteAccount() {
    bool isDialogLoading = false;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.goldLight.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Warning Icon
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
                  'delete_account'.tr(ref),
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'delete_account_warning'.tr(ref),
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
                        onTap: isDialogLoading ? null : () => Navigator.of(ctx).pop(),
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
                              'cancel'.tr(ref),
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
                        onTap: isDialogLoading
                            ? null
                            : () async {
                                setDialogState(() => isDialogLoading = true);
                                try {
                                  // Call Supabase RPC to delete user cascade
                                  await Supabase.instance.client.rpc('delete_current_user');
                                  
                                  // Sign out locally
                                  await ref.read(authRepositoryProvider).signOut();
                                  
                                  if (ctx.mounted) {
                                    Navigator.of(ctx).pop();
                                    context.go('/login');
                                    _showSnackBar('account_deleted'.tr(ref));
                                  }
                                } catch (e) {
                                  if (ctx.mounted) {
                                    setDialogState(() => isDialogLoading = false);
                                    Navigator.of(ctx).pop();
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                        content: Text('Failed to delete account: ${e.toString()}'),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                }
                              },
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: isDialogLoading
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    'delete_account'.tr(ref),
                                    style: GoogleFonts.jost(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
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
      ),
    );
  }



  void _showChangePasswordDialog() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isDialogLoading = false;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.goldLight.withValues(alpha: 0.2),
              ),
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'change_password'.tr(ref),
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: oldPasswordController,
                    obscureText: true,
                    style: GoogleFonts.jost(color: AppColors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'old_password'.tr(ref),
                      hintStyle: GoogleFonts.jost(color: AppColors.white30),
                      filled: true,
                      fillColor: AppColors.backgroundWarm,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.white10),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.goldLight),
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'enter_password'.tr(ref);
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: newPasswordController,
                    obscureText: true,
                    style: GoogleFonts.jost(color: AppColors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'new_password'.tr(ref),
                      hintStyle: GoogleFonts.jost(color: AppColors.white30),
                      filled: true,
                      fillColor: AppColors.backgroundWarm,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.white10),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.goldLight),
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'enter_password'.tr(ref);
                      }
                      if (val.length < 8) {
                        return 'password_length_error'.tr(ref);
                      }
                      if (!RegExp(r'[A-Z]').hasMatch(val)) {
                        return 'Must contain at least 1 capital letter';
                      }
                      if (!RegExp(r'[a-z]').hasMatch(val)) {
                        return 'Must contain at least 1 small letter';
                      }
                      if (!RegExp(r'[0-9]').hasMatch(val)) {
                        return 'Must contain at least 1 number';
                      }
                      if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(val)) {
                        return 'Must contain at least 1 special character';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: isDialogLoading ? null : () => Navigator.of(ctx).pop(),
                        child: Text(
                          'cancel'.tr(ref),
                          style: GoogleFonts.jost(color: AppColors.white60),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.goldLight,
                          foregroundColor: AppColors.backgroundDark,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          minimumSize: const Size(80, 40),
                        ),
                        onPressed: isDialogLoading
                            ? null
                            : () async {
                                if (formKey.currentState?.validate() ?? false) {
                                  setDialogState(() => isDialogLoading = true);
                                  try {
                                    final email = Supabase.instance.client.auth.currentUser?.email;
                                    if (email == null) {
                                      throw Exception('No authenticated user session found.');
                                    }

                                    // Verify old password
                                    try {
                                      await Supabase.instance.client.auth.signInWithPassword(
                                        email: email,
                                        password: oldPasswordController.text,
                                      );
                                    } catch (e) {
                                      throw Exception('incorrect_old_password'.tr(ref));
                                    }

                                    // Update to new password
                                    await Supabase.instance.client.auth.updateUser(
                                      UserAttributes(password: newPasswordController.text),
                                    );

                                    if (ctx.mounted) {
                                      Navigator.of(ctx).pop();
                                      _showSnackBar('password_changed'.tr(ref));
                                    }
                                  } catch (e) {
                                    if (ctx.mounted) {
                                      setDialogState(() => isDialogLoading = false);
                                      final errorMsg = e.toString().replaceAll('Exception: ', '');
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(
                                          content: Text(errorMsg),
                                          backgroundColor: AppColors.error,
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                        child: isDialogLoading
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.backgroundDark,
                                ),
                              )
                            : Text(
                                'save'.tr(ref),
                                style: GoogleFonts.jost(fontWeight: FontWeight.bold),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEditProfileDialog() {
    final profile = ref.read(userProfileProvider).valueOrNull;
    final nameController = TextEditingController(text: profile?.fullName);
    final phoneController = TextEditingController(text: profile?.phoneNumber);
    final emailController = TextEditingController(text: Supabase.instance.client.auth.currentUser?.email);
    final formKey = GlobalKey<FormState>();
    bool isDialogLoading = false;

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: StatefulBuilder(
          builder: (context, setDialogState) => Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.goldLight.withValues(alpha: 0.2),
              ),
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'edit_profile'.tr(ref),
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'full_name'.tr(ref).toUpperCase(),
                      style: GoogleFonts.jost(fontSize: 10, color: AppColors.white60, letterSpacing: 1.0),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: nameController,
                      style: GoogleFonts.jost(color: AppColors.white, fontSize: 14),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.backgroundWarm,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.white10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.goldLight),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'enter_name'.tr(ref);
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'phone_number'.tr(ref).toUpperCase(),
                      style: GoogleFonts.jost(fontSize: 10, color: AppColors.white60, letterSpacing: 1.0),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      style: GoogleFonts.jost(color: AppColors.white, fontSize: 14),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.backgroundWarm,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.white10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.goldLight),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'enter_phone'.tr(ref);
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'email'.tr(ref).toUpperCase(),
                      style: GoogleFonts.jost(fontSize: 10, color: AppColors.white60, letterSpacing: 1.0),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: GoogleFonts.jost(color: AppColors.white, fontSize: 14),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.backgroundWarm,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.white10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.goldLight),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty || !val.contains('@') || !val.contains('.')) {
                          return 'enter_email'.tr(ref);
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: isDialogLoading ? null : () => Navigator.of(ctx).pop(),
                          child: Text(
                            'cancel'.tr(ref),
                            style: GoogleFonts.jost(color: AppColors.white60),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.goldLight,
                            foregroundColor: AppColors.backgroundDark,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            minimumSize: const Size(80, 40),
                          ),
                          onPressed: isDialogLoading
                              ? null
                              : () async {
                                  if (formKey.currentState?.validate() ?? false) {
                                    setDialogState(() => isDialogLoading = true);
                                    try {
                                      final currentUserId = Supabase.instance.client.auth.currentUser?.id;
                                      if (currentUserId != null) {
                                        // Update Auth email if changed
                                        final oldEmail = Supabase.instance.client.auth.currentUser?.email;
                                        final newEmail = emailController.text.trim();
                                        if (newEmail != oldEmail) {
                                          await Supabase.instance.client.auth.updateUser(
                                            UserAttributes(email: newEmail),
                                          );
                                        }

                                        // Update profiles table
                                        await Supabase.instance.client.from('profiles').update({
                                          'full_name': nameController.text.trim(),
                                          'phone_number': phoneController.text.trim(),
                                        }).eq('id', currentUserId);

                                        ref.invalidate(userProfileProvider);

                                        if (ctx.mounted) {
                                          Navigator.of(ctx).pop();
                                          _showSnackBar('profile_updated'.tr(ref));
                                        }
                                      }
                                    } catch (e) {
                                      if (ctx.mounted) {
                                        setDialogState(() => isDialogLoading = false);
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(
                                            content: Text('Error: ${e.toString()}'),
                                            backgroundColor: AppColors.error,
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                          child: isDialogLoading
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.backgroundDark,
                                  ),
                                )
                              : Text(
                                  'save'.tr(ref),
                                  style: GoogleFonts.jost(fontWeight: FontWeight.bold),
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageSelectionDialog() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.goldLight.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'select_language'.tr(ref),
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 20),
              _buildLanguageOption(ctx, 'en', 'english'.tr(ref)),
              _buildLanguageOption(ctx, 'ur', 'urdu'.tr(ref)),
              _buildLanguageOption(ctx, 'hi', 'hindi'.tr(ref)),
              _buildLanguageOption(ctx, 'zh', 'chinese'.tr(ref)),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    'cancel'.tr(ref),
                    style: GoogleFonts.jost(color: AppColors.white60),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption(BuildContext ctx, String code, String label) {
    final bool isSelected = ref.watch(localeProvider) == code;
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: () {
          ref.read(localeProvider.notifier).state = code;
          Navigator.of(ctx).pop();
        },
        leading: Icon(
          isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
          color: isSelected ? AppColors.goldLight : AppColors.white30,
          size: 20,
        ),
        title: Text(
          label,
          style: GoogleFonts.jost(
            color: isSelected ? AppColors.goldLight : AppColors.white,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  void _showTextDialog(String title, String content) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.goldLight.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Text(
                    content,
                    style: GoogleFonts.jost(
                      fontSize: 13,
                      color: AppColors.white.withValues(alpha: 0.7),
                      height: 1.6,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.goldLight,
                    foregroundColor: AppColors.backgroundDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    minimumSize: const Size(80, 40),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    'Close',
                    style: GoogleFonts.jost(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(themeModeProvider);
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      drawer: const AppDrawer(),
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
                Builder(
                  builder: (builderCtx) => GestureDetector(
                    onTap: () => Scaffold.of(builderCtx).openDrawer(),
                    child: Icon(
                      Icons.menu_rounded,
                      color: AppColors.white60,
                      size: 24,
                    ),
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
                  child: Icon(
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
          'account'.tr(ref).toUpperCase(),
          style: GoogleFonts.jost(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.5,
            color: AppColors.goldLight,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'settings'.tr(ref),
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'manage_preferences'.tr(ref),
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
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
              gradient: RadialGradient(
                colors: [AppColors.goldSubtle, AppColors.backgroundDark],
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
                  ref.watch(userProfileProvider).valueOrNull?.fullName ?? 'Julian Sterling',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${'member_since'.tr(ref)} ${ref.watch(authStateProvider).valueOrNull?.createdAt != null ? DateTime.parse(ref.read(authStateProvider).valueOrNull!.createdAt).year : DateTime.now().year}',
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
            child: Center(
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
      label.toLowerCase().tr(ref).toUpperCase(),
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
          title: 'notifications'.tr(ref),
          subtitle: 'manage_alerts'.tr(ref),
          value: _notificationsOn,
          onChanged: (val) => setState(() => _notificationsOn = val),
        ),
        _buildRowDivider(),

        // Language navigation row
        _buildNavRow(
          icon: Icons.language_rounded,
          title: 'language'.tr(ref),
          subtitle: 'lang_display'.tr(ref),
          onTap: _showLanguageSelectionDialog,
        ),
        _buildRowDivider(),

        // Dark Mode toggle row
        _buildToggleRow(
          icon: Icons.dark_mode_outlined,
          title: 'dark_mode'.tr(ref),
          subtitle: ref.watch(themeModeProvider) == ThemeMode.dark ? 'always_on'.tr(ref) : 'always_off'.tr(ref),
          value: ref.watch(themeModeProvider) == ThemeMode.dark,
          onChanged: (val) {
            ref.read(themeModeProvider.notifier).state = val ? ThemeMode.dark : ThemeMode.light;
          },
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── ACCOUNT SECTION ───────────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildAccountSection() {
    const String privacyPolicyText = '''
Privacy Policy for Elite Cuts

Effective Date: June 6, 2026

At Elite Cuts, we are committed to maintaining the trust and confidence of our clients. This Privacy Policy describes how we collect, use, and protect your personal information when you use our mobile application.

1. Information We Collect
- Profile Information: When you create an account, we collect your full name, email address, and phone number.
- Booking History: We collect information about the services you book, the stylists chosen, and the dates and times of your appointments.
- App Usage Data: We collect analytics regarding how you interact with the app to continuously improve your experience.

2. How We Use Your Information
- To schedule and manage your styling appointments.
- To send you booking confirmations, updates, and concierge notifications.
- To personalize your styling profile and preferences.

3. Sharing of Information
We do not sell, rent, or trade your personal information. Your profile details are shared only with the specific barbers and concierges assigned to your bookings.

4. Data Security
We secure your personal data using industry-standard encryption protocols. All user authentication details are securely processed and protected by Supabase.
''';

    const String termsAndConditionsText = '''
Terms & Conditions for Elite Cuts

Welcome to Elite Cuts. By accessing or using our mobile application, you agree to be bound by these Terms & Conditions.

1. Account Registration
- You must provide accurate and complete details during account registration.
- You are responsible for keeping your password secure and for all actions taken under your account.

2. Booking Policy
- Appointments can be scheduled, rescheduled, or cancelled via the app.
- We request that you provide at least 24 hours notice for any cancellations.
- Repeated no-shows may result in booking restrictions on your account.

3. Pricing and Payments
- Prices listed in the app are subject to change. Any changes will not affect bookings already confirmed.
- Payments for services are settled directly at the salon concierge, unless otherwise specified.

4. Right to Refuse Service
- Our master barbers and staff reserve the right to refuse service to any individual exhibiting disrespectful or unsafe behaviour.
''';

    final isGuest = Supabase.instance.client.auth.currentUser == null;
    return Column(
      children: [
        _buildSimpleNavRow(
          icon: Icons.person_outline_rounded,
          title: 'edit_profile'.tr(ref),
          onTap: _showEditProfileDialog,
        ),
        _buildRowDivider(),
        _buildSimpleNavRow(
          icon: Icons.lock_reset_rounded,
          title: 'change_password'.tr(ref),
          onTap: _showChangePasswordDialog,
        ),
        if (!isGuest) ...[
          _buildRowDivider(),
          _buildDangerNavRow(
            icon: Icons.delete_forever_rounded,
            title: 'delete_account'.tr(ref),
            onTap: _confirmDeleteAccount,
          ),
        ],
        _buildRowDivider(),
        _buildSimpleNavRow(
          icon: Icons.policy_outlined,
          title: 'privacy_policy'.tr(ref),
          onTap: () => _showTextDialog('privacy_policy'.tr(ref), privacyPolicyText),
        ),
        _buildRowDivider(),
        _buildSimpleNavRow(
          icon: Icons.gavel_rounded,
          title: 'terms_conditions'.tr(ref),
          onTap: () => _showTextDialog('terms_conditions'.tr(ref), termsAndConditionsText),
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
                  Icon(
                    Icons.room_service_outlined,
                    color: AppColors.goldLight,
                    size: 22,
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'contact_concierge'.tr(ref),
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
          title: 'help_center'.tr(ref),
          trailingIcon: Icons.help_outline_rounded,
          onTap: () => _showSnackBar('Help Center is coming soon.'),
        ),
        _buildRowDivider(),

        // Report Issue row
        _buildIconRightNavRow(
          title: 'report_issue'.tr(ref),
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
          '${'version'.tr(ref)} 1.0.0',
          style: GoogleFonts.jost(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: AppColors.white60,
          ),
        ),
        const SizedBox(height: 4),

        // Tagline
        Text(
          'tagline'.tr(ref),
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
                  'logout'.tr(ref),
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
              color: AppColors.backgroundWarm,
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
                color: AppColors.backgroundWarm,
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
            Icon(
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
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.white60,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerNavRow({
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
            Icon(icon, color: AppColors.error.withValues(alpha: 0.8), size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.jost(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: AppColors.error,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.error.withValues(alpha: 0.6),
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
      color: AppColors.isDarkMode
          ? const Color(0xFF353534).withValues(alpha: 0.3)
          : const Color(0xFF141414).withValues(alpha: 0.12),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // ── BOTTOM NAVIGATION BAR ─────────────────────────────────────────────────
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildBottomNavigationBar() {
    return ClipRect(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundCard.withValues(alpha: 0.95),
          border: Border(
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
              ? AppColors.goldLight.withValues(alpha: AppColors.isDarkMode ? 0.35 : 0.45)
              : (AppColors.isDarkMode ? AppColors.white10 : Colors.black.withValues(alpha: 0.08)),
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
                  color: value
                      ? AppColors.goldLight
                      : (AppColors.isDarkMode ? const Color(0xFF888888) : Colors.white),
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
      painter: _AvatarPainter(isDarkMode: AppColors.isDarkMode),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  final bool isDarkMode;
  const _AvatarPainter({required this.isDarkMode});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Background gradient (warm dark or warm light)
    final bgPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.8,
        colors: [AppColors.goldSubtle, AppColors.backgroundDark],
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

    // Head circle — dark charcoal in dark mode, warm beige in light mode
    final headPaint = Paint()
      ..color = isDarkMode
          ? const Color(0xFF3A3020) // warm dark brown
          : const Color(0xFFD4C4A8) // warm beige skin tone
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy * 0.75), size.width * 0.22, headPaint);

    // Shoulders arc — very dark in dark mode, deeper beige in light mode
    final shoulderPaint = Paint()
      ..color = isDarkMode
          ? const Color(0xFF1E1A10) // deep brown
          : const Color(0xFFBBA88C) // medium warm beige
      ..style = PaintingStyle.fill;
    final shoulderPath = Path()
      ..moveTo(cx - size.width * 0.45, size.height)
      ..quadraticBezierTo(cx, cy * 1.3, cx + size.width * 0.45, size.height)
      ..close();
    canvas.drawPath(shoulderPath, shoulderPaint);

    // Gold rim highlight on head
    final rimLinePaint = Paint()
      ..color = AppColors.goldLight.withValues(alpha: isDarkMode ? 0.3 : 0.5)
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
  bool shouldRepaint(covariant _AvatarPainter old) => old.isDarkMode != isDarkMode;
}
