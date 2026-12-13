import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';
import 'package:boarding_house_finder/core/utils/env_config.dart';
import 'package:boarding_house_finder/core/utils/formatters.dart';
import 'package:boarding_house_finder/core/utils/validators.dart';
import 'package:boarding_house_finder/features/auth/view_models/auth_view_model.dart';
import 'package:boarding_house_finder/features/auth/views/sign_in_screen.dart';
import 'package:boarding_house_finder/features/profile/models/student_profile.dart';
import 'package:boarding_house_finder/shared/widgets/app_buttons.dart';
import 'package:boarding_house_finder/shared/widgets/app_text_field.dart';

/// Student Profile and Settings screen backed by Firebase Auth & Firestore.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _openEditProfileSheet(
    BuildContext context,
    StudentProfile profile,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: profile.fullName);
    final schoolController = TextEditingController(text: profile.schoolName);
    final cityController = TextEditingController(text: profile.preferredCity);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.md,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Edit Student Profile', style: AppTypography.subheading),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Full Name',
                    controller: nameController,
                    validator: (v) =>
                        AppValidators.requiredField(v, 'full name'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'School / University',
                    hintText: 'e.g., UP Diliman, USC, WMSU',
                    controller: schoolController,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Preferred Philippine City',
                    hintText: 'e.g., Manila, Cebu City, Davao City',
                    controller: cityController,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Save Changes',
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final updated = profile.copyWith(
                        fullName: nameController.text.trim(),
                        schoolName: schoolController.text.trim(),
                        preferredCity: cityController.text.trim(),
                      );
                      final ok = await context
                          .read<AuthViewModel>()
                          .updateProfile(updated);
                      if (!context.mounted) return;
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Profile updated successfully.'
                                : (context.read<AuthViewModel>().errorMessage ??
                                      'Could not update profile.'),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    nameController.dispose();
    schoolController.dispose();
    cityController.dispose();
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Sign Out', style: AppTypography.subheading),
        content: Text(
          'Are you sure you want to sign out of your StayFinder student account?',
          style: AppTypography.bodySecondary,
        ),
        actions: [
          AppTextButton(
            label: 'Cancel',
            onPressed: () => Navigator.of(context).pop(false),
          ),
          PrimaryButton(
            label: 'Sign Out',
            expand: false,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AuthViewModel>().signOut();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signed out of StayFinder.')),
      );
    }
  }

  void _showLegalDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: AppTypography.subheading),
        content: SingleChildScrollView(
          child: Text(body, style: AppTypography.caption),
        ),
        actions: [
          PrimaryButton(
            label: 'Close',
            expand: false,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final profile = auth.profile;
    final padding = AppSpacing.screenPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Profile & Settings', style: AppTypography.heading),
      ),
      body: ListView(
        padding: padding.copyWith(top: AppSpacing.md, bottom: AppSpacing.xl),
        children: [
          // Student card
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              border: Border.all(color: AppColors.border),
              boxShadow: AppSpacing.cardShadow,
            ),
            child: profile == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreenSoft,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.cardRadius,
                              ),
                            ),
                            child: const Icon(
                              Icons.person_outline_rounded,
                              size: 28,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Student Guest Mode',
                                  style: AppTypography.subheading,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Sign in with Firebase to sync your profile and saved boarding houses.',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PrimaryButton(
                        label: 'Sign In / Create Account',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SignInScreen(),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          // 1:1 profile avatar
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.cardRadius,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              profile.initials,
                              style: AppTypography.subheading.copyWith(
                                color: AppColors.surfaceWhite,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.fullName,
                                  style: AppTypography.subheading,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  profile.email,
                                  style: AppTypography.caption,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (profile.schoolName.isNotEmpty)
                                  Text(
                                    profile.schoolName,
                                    style: AppTypography.captionMedium.copyWith(
                                      color: AppColors.primaryGreen,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (profile.createdAt != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Member since ${AppFormatters.formatDate(profile.createdAt!)}',
                          style: AppTypography.caption,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      SecondaryButton(
                        label: 'Edit Profile',
                        icon: Icons.edit_outlined,
                        onPressed: () =>
                            _openEditProfileSheet(context, profile),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Connected Services', style: AppTypography.captionMedium),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              _ServiceStatusTile(
                title: 'Firebase Auth & Cloud Firestore',
                connected: auth.isFirebaseReady,
              ),
              const Divider(height: 1),
              _ServiceStatusTile(
                title: 'OpenStreetMap & Overpass API',
                connected: true,
              ),
              const Divider(height: 1),
              _ServiceStatusTile(
                title: 'Gemini AI Assistant API',
                connected: EnvConfig.hasGeminiApiKey,
              ),
            ],
          ),
          if (profile != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text('Notification Preferences', style: AppTypography.captionMedium),
            const SizedBox(height: AppSpacing.sm),
            _SettingsCard(
              children: [
                SwitchListTile(
                  title: Text(
                    'Boarding House Alerts',
                    style: AppTypography.bodyMedium,
                  ),
                  subtitle: Text(
                    'Receive updates on saved boarding houses',
                    style: AppTypography.caption,
                  ),
                  activeThumbColor: AppColors.primaryGreen,
                  value: profile.notificationsEnabled,
                  onChanged: (value) => auth.updateProfile(
                    profile.copyWith(notificationsEnabled: value),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(
                    'Price & Availability Updates',
                    style: AppTypography.bodyMedium,
                  ),
                  subtitle: Text(
                    'Notify when monthly rent or slot status changes',
                    style: AppTypography.caption,
                  ),
                  activeThumbColor: AppColors.primaryGreen,
                  value: profile.priceAlertsEnabled,
                  onChanged: (value) => auth.updateProfile(
                    profile.copyWith(priceAlertsEnabled: value),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text('Account & Legal', style: AppTypography.captionMedium),
          const SizedBox(height: AppSpacing.sm),
          _SettingsCard(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.privacy_tip_outlined,
                  color: AppColors.primaryGreen,
                ),
                title: Text('Privacy Policy', style: AppTypography.bodyMedium),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showLegalDialog(
                  context,
                  title: 'Privacy Policy',
                  body:
                      'StayFinder collects only the information needed to help students find boarding houses across the Philippines: your student profile details in Firebase, your saved favorites, and temporary location lookups when you request nearby searches. We never sell student personal information.',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.description_outlined,
                  color: AppColors.primaryGreen,
                ),
                title: Text(
                  'Terms and Conditions',
                  style: AppTypography.bodyMedium,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showLegalDialog(
                  context,
                  title: 'Terms and Conditions',
                  body:
                      'StayFinder displays live location data from OpenStreetMap and student/landlord-submitted rental details stored in Firestore. Always inspect a boarding house in person and confirm monthly rent, inclusions, and house rules directly with the landlord before paying deposits.',
                ),
              ),
            ],
          ),
          if (profile != null) ...[
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              onPressed: () => _confirmSignOut(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign Out'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _ServiceStatusTile extends StatelessWidget {
  const _ServiceStatusTile({
    required this.title,
    required this.connected,
  });

  final String title;
  final bool connected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(
        connected
            ? Icons.check_circle_outline_rounded
            : Icons.pending_outlined,
        color: connected ? AppColors.success : AppColors.warning,
      ),
      title: Text(title, style: AppTypography.bodyMedium),
      trailing: Text(
        connected ? 'Connected' : 'Pending Key',
        style: AppTypography.captionMedium.copyWith(
          color: connected ? AppColors.success : AppColors.warning,
        ),
      ),
    );
  }
}
