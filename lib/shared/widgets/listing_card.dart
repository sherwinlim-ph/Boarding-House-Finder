import 'package:material_ui/material_ui.dart';

import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';
import 'package:boarding_house_finder/core/utils/formatters.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';
import 'package:boarding_house_finder/shared/widgets/state_views.dart';

/// Standard StayFinder boarding house card with 16:9 image, PHP price,
/// school distance, amenities, rating, availability status, and favorite button.
class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.listing,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  final BoardingHouse listing;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.border),
        boxShadow: AppSpacing.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: _ListingPhoto(
                    photoUrl: listing.photoUrls.isNotEmpty
                        ? listing.photoUrls.first
                        : null,
                  ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: Row(
                    children: [
                      _AvailabilityPill(status: listing.availabilityStatus),
                      if (listing.isFeatured) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentYellow,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Featured',
                            style: AppTypography.captionMedium.copyWith(
                              fontSize: 11,
                              color: AppColors.mainText,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned(
                  top: AppSpacing.xs,
                  right: AppSpacing.xs,
                  child: _FavoriteCircleButton(
                    isFavorite: isFavorite,
                    onPressed: onFavoriteToggle,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          listing.name,
                          style: AppTypography.subheading,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      RatingBadge(
                        rating: listing.rating,
                        reviewCount: listing.reviewCount,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppFormatters.formatPeso(
                      listing.monthlyRent,
                      perMonth: true,
                    ),
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: AppSpacing.iconSm,
                        color: AppColors.secondaryText,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          listing.address,
                          style: AppTypography.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (listing.distanceMeters != null ||
                      listing.nearbySchool.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.school_outlined,
                          size: AppSpacing.iconSm,
                          color: AppColors.primaryGreen,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            _distanceLine(),
                            style: AppTypography.captionMedium.copyWith(
                              color: AppColors.primaryGreen,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (listing.amenities.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: listing.amenities
                          .take(3)
                          .map((a) => AmenityTag(label: a, compact: true))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _distanceLine() {
    final dist = listing.distanceMeters != null
        ? AppFormatters.formatDistance(listing.distanceMeters)
        : null;
    if (dist != null && listing.nearbySchool.isNotEmpty) {
      return '$dist from ${listing.nearbySchool}';
    }
    return dist ?? listing.nearbySchool;
  }
}

/// Compact map preview card for horizontal bottom carousel on Map Home.
class CompactListingPreviewCard extends StatelessWidget {
  const CompactListingPreviewCard({
    super.key,
    required this.listing,
    required this.isSelected,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  final BoardingHouse listing;
  final bool isSelected;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppSpacing.motionFast,
      width: 280,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
          color: isSelected ? AppColors.primaryGreen : AppColors.border,
          width: isSelected ? 1.8 : 1,
        ),
        boxShadow: AppSpacing.floatingShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 112,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ListingPhoto(
                    photoUrl: listing.photoUrls.isNotEmpty
                        ? listing.photoUrls.first
                        : null,
                  ),
                  Positioned(
                    top: AppSpacing.xs,
                    left: AppSpacing.xs,
                    child: _AvailabilityPill(status: listing.availabilityStatus),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: _FavoriteCircleButton(
                      isFavorite: isFavorite,
                      onPressed: onFavoriteToggle,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          listing.name,
                          style: AppTypography.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      RatingBadge(rating: listing.rating),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    listing.address,
                    style: AppTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppFormatters.formatPeso(
                          listing.monthlyRent,
                          perMonth: true,
                        ),
                        style: AppTypography.captionMedium.copyWith(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (listing.distanceMeters != null)
                        Text(
                          AppFormatters.formatDistance(listing.distanceMeters),
                          style: AppTypography.caption,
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
}

class _ListingPhoto extends StatelessWidget {
  const _ListingPhoto({required this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    if (photoUrl == null || photoUrl!.isEmpty) {
      return const _PhotoPlaceholder();
    }
    return Image.network(
      photoUrl!,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const ColoredBox(
          color: AppColors.subtleSurface,
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryGreen,
              ),
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) => const _PhotoPlaceholder(showErrorLabel: true),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({this.showErrorLabel = false});

  final bool showErrorLabel;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.subtleSurface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.home_outlined,
              size: 36,
              color: AppColors.secondaryText,
            ),
            if (showErrorLabel) ...[
              const SizedBox(height: 4),
              Text(
                'Photo unavailable',
                style: AppTypography.caption,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AvailabilityPill extends StatelessWidget {
  const _AvailabilityPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (status) {
      'Full' => (AppColors.error, AppColors.surfaceWhite, Icons.block_rounded),
      'Limited Slots' => (
        AppColors.warning,
        AppColors.mainText,
        Icons.schedule_rounded,
      ),
      _ => (
        AppColors.success,
        AppColors.surfaceWhite,
        Icons.check_circle_outline_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            status,
            style: AppTypography.captionMedium.copyWith(
              fontSize: 11,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteCircleButton extends StatelessWidget {
  const _FavoriteCircleButton({
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceWhite.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: isFavorite ? 'Remove from favorites' : 'Save to favorites',
        constraints: const BoxConstraints(
          minWidth: AppSpacing.minTapTarget,
          minHeight: AppSpacing.minTapTarget,
        ),
        onPressed: onPressed,
        icon: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: AppSpacing.iconMd,
          color: isFavorite ? AppColors.mapPinSaved : AppColors.mainText,
        ),
      ),
    );
  }
}
