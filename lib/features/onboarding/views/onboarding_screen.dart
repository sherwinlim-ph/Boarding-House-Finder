import 'package:material_ui/material_ui.dart';

import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';
import 'package:boarding_house_finder/shared/widgets/app_buttons.dart';
import 'package:boarding_house_finder/shared/widgets/stay_finder_logo.dart';

/// Welcome & Onboarding screen for Philippine students.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({
    super.key,
    required this.onFindBoardingHouse,
    required this.onSignIn,
  });

  final VoidCallback onFindBoardingHouse;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.md),
                  const Center(
                    child: StayFinderLogo(
                      size: 72,
                      showText: true,
                      showTagline: true,
                      stacked: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Built for Students Across the Philippines',
                    style: AppTypography.heading,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Easily find, compare, and locate trusted boarding houses and dorms near your school or university.',
                    style: AppTypography.bodySecondary,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _HowItWorksStep(
                    icon: Icons.map_outlined,
                    title: 'Explore Across the Philippines',
                    description:
                        'Search any school, university, or city on live OpenStreetMap and inspect nearby stays.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _HowItWorksStep(
                    icon: Icons.tune_rounded,
                    title: 'Filter by Budget & Amenities',
                    description:
                        'Narrow listings by monthly rent in ₱, distance, room type, Wi-Fi, study area, and more.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _HowItWorksStep(
                    icon: Icons.auto_awesome_outlined,
                    title: 'Ask the Gemini AI Assistant',
                    description:
                        'Get tailored boarding house recommendations and quick rent comparisons in seconds.',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    label: 'Find a Boarding House',
                    icon: Icons.search_rounded,
                    onPressed: onFindBoardingHouse,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: 'Sign In to Student Account',
                    onPressed: onSignIn,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  const _HowItWorksStep({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
        boxShadow: AppSpacing.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryGreenSoft,
              borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
            ),
            child: Icon(
              icon,
              size: AppSpacing.iconLg,
              color: AppColors.primaryGreen,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.bodyMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(description, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
