import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';
import 'package:boarding_house_finder/features/favorites/view_models/favorites_view_model.dart';
import 'package:boarding_house_finder/features/listings/views/listing_detail_screen.dart';
import 'package:boarding_house_finder/shared/widgets/listing_card.dart';
import 'package:boarding_house_finder/shared/widgets/state_views.dart';

/// Saved boarding houses screen synced with Firestore + local storage.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.onExploreTap,
  });

  final VoidCallback onExploreTap;

  @override
  Widget build(BuildContext context) {
    final favoritesVm = context.watch<FavoritesViewModel>();
    final favorites = favoritesVm.favorites;
    final padding = AppSpacing.screenPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Favorites', style: AppTypography.heading),
      ),
      body: favoritesVm.isLoading
          ? ListView.separated(
              padding: padding.copyWith(top: AppSpacing.md),
              itemCount: 2,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, _) => const LoadingSkeletonCard(),
            )
          : favorites.isEmpty
          ? EmptyStateView(
              icon: Icons.favorite_border_rounded,
              title: 'No Saved Boarding Houses',
              message: AppConstants.noFavoritesMessage,
              actionLabel: 'Explore Boarding Houses',
              onAction: onExploreTap,
            )
          : ListView.separated(
              padding: padding.copyWith(
                top: AppSpacing.md,
                bottom: AppSpacing.xl,
              ),
              itemCount: favorites.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final item = favorites[index];
                return ListingCard(
                  listing: item,
                  isFavorite: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ListingDetailScreen(listing: item),
                    ),
                  ),
                  onFavoriteToggle: () async {
                    await favoritesVm.toggleFavorite(item);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Removed "${item.name}" from favorites.'),
                        action: SnackBarAction(
                          label: 'Undo',
                          textColor: AppColors.accentYellow,
                          onPressed: () => favoritesVm.toggleFavorite(item),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
