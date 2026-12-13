import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';
import 'package:boarding_house_finder/core/utils/formatters.dart';
import 'package:boarding_house_finder/features/favorites/view_models/favorites_view_model.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';
import 'package:boarding_house_finder/features/listings/view_models/listings_view_model.dart';
import 'package:boarding_house_finder/shared/widgets/app_buttons.dart';
import 'package:boarding_house_finder/shared/widgets/app_text_field.dart';
import 'package:boarding_house_finder/shared/widgets/state_views.dart';

/// Full boarding house detail view hydrated from Google Places & Firestore.
class ListingDetailScreen extends StatefulWidget {
  const ListingDetailScreen({
    super.key,
    required this.listing,
  });

  final BoardingHouse listing;

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  late BoardingHouse _listing;
  bool _hydrating = false;
  int _photoIndex = 0;

  @override
  void initState() {
    super.initState();
    _listing = widget.listing;
    _hydrateDetails();
  }

  Future<void> _hydrateDetails() async {
    setState(() => _hydrating = true);
    try {
      final hydrated = await context
          .read<ListingsViewModel>()
          .hydrateListingDetails(_listing);
      if (mounted) {
        setState(() => _listing = hydrated);
      }
    } finally {
      if (mounted) setState(() => _hydrating = false);
    }
  }

  Future<void> _contactOwner() async {
    if (_listing.ownerPhone.isNotEmpty) {
      final uri = Uri(scheme: 'tel', path: _listing.ownerPhone);
      if (await launchUrl(uri)) return;
    }
    if (_listing.ownerEmail.isNotEmpty) {
      final uri = Uri(
        scheme: 'mailto',
        path: _listing.ownerEmail,
        queryParameters: {'subject': 'StayFinder Inquiry: ${_listing.name}'},
      );
      if (await launchUrl(uri)) return;
    }
    final mapsUri = _listing.googleMapsUrl.isNotEmpty
        ? Uri.parse(_listing.googleMapsUrl)
        : Uri.parse(
            'https://www.openstreetmap.org/?mlat=${_listing.latitude}&mlon=${_listing.longitude}#map=17/${_listing.latitude}/${_listing.longitude}',
          );
    await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openRentalInfoSheet() async {
    final rentController = TextEditingController(
      text: _listing.monthlyRent?.round().toString() ?? '',
    );
    final ownerPhoneController = TextEditingController(
      text: _listing.ownerPhone,
    );
    var selectedRoomType = _listing.roomType;
    var selectedGender = _listing.genderPreference;
    var selectedAvailability = _listing.availabilityStatus;
    final selectedAmenities = Set<String>.from(_listing.amenities);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Update Boarding House Info (Firestore)',
                      style: AppTypography.subheading,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Save verified monthly rent, room details, and amenities to Cloud Firestore for all students.',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Monthly Rent (${AppConstants.currencySymbol})',
                      hintText: 'e.g., 4500',
                      controller: rentController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Landlord / Owner Contact Number',
                      hintText: '+63 9XX XXX XXXX',
                      controller: ownerPhoneController,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Room Type', style: AppTypography.captionMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: AppConstants.roomTypes.map((t) {
                        return ChoiceChip(
                          label: Text(t),
                          selected: selectedRoomType == t,
                          onSelected: (_) =>
                              setModalState(() => selectedRoomType = t),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Availability', style: AppTypography.captionMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      children: AppConstants.availabilityOptions.map((s) {
                        return ChoiceChip(
                          label: Text(s),
                          selected: selectedAvailability == s,
                          onSelected: (_) =>
                              setModalState(() => selectedAvailability = s),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Gender Preference', style: AppTypography.captionMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      children: AppConstants.genderPreferences.map((g) {
                        return ChoiceChip(
                          label: Text(g),
                          selected: selectedGender == g,
                          onSelected: (_) =>
                              setModalState(() => selectedGender = g),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Amenities', style: AppTypography.captionMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: AppConstants.amenities.map((a) {
                        return FilterChip(
                          label: Text(a),
                          selected: selectedAmenities.contains(a),
                          checkmarkColor: AppColors.surfaceWhite,
                          onSelected: (selected) {
                            setModalState(() {
                              if (selected) {
                                selectedAmenities.add(a);
                              } else {
                                selectedAmenities.remove(a);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: 'Save to Firestore',
                      onPressed: () async {
                        final listingsVm = this.context.read<ListingsViewModel>();
                        final messenger = ScaffoldMessenger.of(this.context);
                        final navigator = Navigator.of(sheetContext);
                        final parsedRent = double.tryParse(
                          rentController.text.replaceAll(',', '').trim(),
                        );
                        final updated = _listing.copyWith(
                          monthlyRent: parsedRent,
                          ownerPhone: ownerPhoneController.text.trim(),
                          roomType: selectedRoomType,
                          genderPreference: selectedGender,
                          availabilityStatus: selectedAvailability,
                          amenities: selectedAmenities.toList(),
                        );
                        try {
                          await listingsVm.saveBoardingHouseToFirestore(updated);
                          if (!mounted) return;
                          setState(() => _listing = updated);
                          if (navigator.mounted) {
                            navigator.pop();
                          }
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Boarding house details saved to Firestore.',
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                e.toString().replaceFirst('Bad state: ', ''),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    rentController.dispose();
    ownerPhoneController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final favoritesVm = context.watch<FavoritesViewModel>();
    final isFavorite = favoritesVm.isFavorite(_listing.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _listing.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Save to favorites',
            onPressed: () async {
              final saved = await favoritesVm.toggleFavorite(_listing);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    saved
                        ? 'Saved "${_listing.name}" to favorites.'
                        : 'Removed "${_listing.name}" from favorites.',
                  ),
                ),
              );
            },
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? AppColors.mapPinSaved : AppColors.mainText,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          // 16:9 photo carousel
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _listing.photoUrls.isEmpty
                ? const ColoredBox(
                    color: AppColors.subtleSurface,
                    child: Center(
                      child: Icon(
                        Icons.home_outlined,
                        size: 48,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  )
                : Stack(
                    children: [
                      PageView.builder(
                        itemCount: _listing.photoUrls.length,
                        onPageChanged: (index) =>
                            setState(() => _photoIndex = index),
                        itemBuilder: (_, index) {
                          return Image.network(
                            _listing.photoUrls[index],
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const ColoredBox(
                              color: AppColors.subtleSurface,
                              child: Center(
                                child: Text('Photo could not be loaded'),
                              ),
                            ),
                          );
                        },
                      ),
                      if (_listing.photoUrls.length > 1)
                        Positioned(
                          bottom: AppSpacing.sm,
                          right: AppSpacing.sm,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mainText.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_photoIndex + 1} / ${_listing.photoUrls.length}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.surfaceWhite,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          if (_hydrating)
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.primaryGreen,
              backgroundColor: AppColors.secondaryGreen,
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
                      child: Text(_listing.name, style: AppTypography.heading),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    RatingBadge(
                      rating: _listing.rating,
                      reviewCount: _listing.reviewCount,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppFormatters.formatPeso(
                    _listing.monthlyRent,
                    perMonth: true,
                  ),
                  style: AppTypography.subheading.copyWith(
                    color: AppColors.primaryGreen,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _DetailInfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Complete Address',
                  value: _listing.address,
                ),
                if (_listing.distanceMeters != null ||
                    _listing.nearbySchool.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _DetailInfoRow(
                    icon: Icons.school_outlined,
                    label: 'Distance from School',
                    value: _listing.distanceMeters != null
                        ? '${AppFormatters.formatDistance(_listing.distanceMeters)}'
                              '${_listing.nearbySchool.isNotEmpty ? ' from ${_listing.nearbySchool}' : ''}'
                        : _listing.nearbySchool,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.md),
                Text('Room Details', style: AppTypography.subheading),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    AmenityTag(label: _listing.roomType),
                    AmenityTag(label: _listing.genderPreference),
                    AmenityTag(label: _listing.availabilityStatus),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Description', style: AppTypography.subheading),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _listing.description.isNotEmpty
                      ? _listing.description
                      : 'Student boarding house located near ${_listing.nearbySchool.isNotEmpty ? _listing.nearbySchool : 'nearby campuses'}.',
                  style: AppTypography.bodySecondary,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Amenities', style: AppTypography.subheading),
                    AppTextButton(
                      label: 'Update Info',
                      icon: Icons.edit_outlined,
                      onPressed: _openRentalInfoSheet,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                if (_listing.amenities.isEmpty)
                  Text(
                    'No amenities recorded yet. Tap "Update Info" to add verified student amenities to Firestore.',
                    style: AppTypography.caption,
                  )
                else
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: _listing.amenities
                        .map((a) => AmenityTag(label: a))
                        .toList(),
                  ),
                const SizedBox(height: AppSpacing.lg),
                const Divider(),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Ratings & Reviews (${_listing.reviews.length})',
                  style: AppTypography.subheading,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (_listing.reviews.isEmpty)
                  Text(
                    'No student reviews recorded yet for this boarding house.',
                    style: AppTypography.caption,
                  )
                else
                  ..._listing.reviews.map(
                    (review) => Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.cardRadius,
                        ),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  review.authorName,
                                  style: AppTypography.captionMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                AppFormatters.formatDate(review.date),
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          RatingBadge(rating: review.rating),
                          if (review.comment.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(review.comment, style: AppTypography.caption),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.surfaceWhite,
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: isFavorite ? 'Saved' : 'Save',
                  icon: isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  onPressed: () => favoritesVm.toggleFavorite(_listing),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: _listing.ownerPhone.isNotEmpty
                      ? 'Contact Owner'
                      : 'Open in Map',
                  icon: _listing.ownerPhone.isNotEmpty
                      ? Icons.call_outlined
                      : Icons.directions_outlined,
                  onPressed: _contactOwner,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: AppSpacing.iconMd, color: AppColors.primaryGreen),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.caption),
              const SizedBox(height: 2),
              Text(value, style: AppTypography.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
