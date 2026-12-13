import 'package:material_ui/material_ui.dart';

import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';
import 'package:boarding_house_finder/core/utils/formatters.dart';
import 'package:boarding_house_finder/features/listings/models/listing_filter.dart';
import 'package:boarding_house_finder/shared/widgets/app_buttons.dart';

/// StayFinder filter bottom sheet matching the approved design requirements
/// and reference mobile filter sheet (price histogram, room type, distance,
/// amenities, availability, gender preference, Reset / Apply).
class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    required this.initialFilter,
    required this.onApply,
  });

  final ListingFilter initialFilter;
  final ValueChanged<ListingFilter> onApply;

  static Future<void> show(
    BuildContext context, {
    required ListingFilter initialFilter,
    required ValueChanged<ListingFilter> onApply,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.bottomSheetRadius),
        ),
      ),
      builder: (_) => FilterBottomSheet(
        initialFilter: initialFilter,
        onApply: onApply,
      ),
    );
  }

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late double _minPrice;
  late double _maxPrice;
  late double _maxDistanceKm;
  late Set<String> _roomTypes;
  late Set<String> _amenities;
  String? _availability;
  String? _genderPreference;

  static const List<double> _histogramWeights = [
    0.35,
    0.55,
    0.72,
    0.95,
    1.0,
    0.84,
    0.66,
    0.58,
    0.76,
    0.88,
    0.45,
    0.30,
  ];

  @override
  void initState() {
    super.initState();
    _loadFromFilter(widget.initialFilter);
  }

  void _loadFromFilter(ListingFilter f) {
    _minPrice = f.minPrice;
    _maxPrice = f.maxPrice;
    _maxDistanceKm = f.maxDistanceKm;
    _roomTypes = Set<String>.from(f.roomTypes);
    _amenities = Set<String>.from(f.amenities);
    _availability = f.availability;
    _genderPreference = f.genderPreference;
  }

  void _reset() {
    setState(() {
      _loadFromFilter(widget.initialFilter.reset());
    });
  }

  void _apply() {
    widget.onApply(
      widget.initialFilter.copyWith(
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        maxDistanceKm: _maxDistanceKm,
        roomTypes: _roomTypes,
        amenities: _amenities,
        availability: _availability,
        clearAvailability: _availability == null,
        genderPreference: _genderPreference,
        clearGenderPreference: _genderPreference == null,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filter Boarding Houses', style: AppTypography.subheading),
                  IconButton(
                    tooltip: 'Close filters',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  _SectionTitle('Monthly Rent (${AppConstants.currencySymbol})'),
                  const SizedBox(height: AppSpacing.sm),
                  _PriceHistogramBar(
                    weights: _histogramWeights,
                    minPrice: _minPrice,
                    maxPrice: _maxPrice,
                  ),
                  RangeSlider(
                    values: RangeValues(_minPrice, _maxPrice),
                    min: AppConstants.minMonthlyRent,
                    max: AppConstants.maxMonthlyRent,
                    divisions: 47,
                    activeColor: AppColors.primaryGreen,
                    inactiveColor: AppColors.divider,
                    onChanged: (values) {
                      setState(() {
                        _minPrice = values.start;
                        _maxPrice = values.end;
                      });
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppFormatters.formatPeso(_minPrice),
                        style: AppTypography.captionMedium,
                      ),
                      Text(
                        AppFormatters.formatPeso(_maxPrice),
                        style: AppTypography.captionMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _SectionTitle('Distance from School'),
                      Text(
                        'Up to ${_maxDistanceKm.toStringAsFixed(1)} km',
                        style: AppTypography.captionMedium.copyWith(
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _maxDistanceKm,
                    min: 0.5,
                    max: AppConstants.maxDistanceKm,
                    divisions: 29,
                    activeColor: AppColors.primaryGreen,
                    inactiveColor: AppColors.divider,
                    onChanged: (value) => setState(() => _maxDistanceKm = value),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _SectionTitle('Room Type'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: AppConstants.roomTypes.map((type) {
                      final selected = _roomTypes.contains(type);
                      return FilterChip(
                        label: Text(type),
                        selected: selected,
                        checkmarkColor: AppColors.surfaceWhite,
                        onSelected: (isSelected) {
                          setState(() {
                            if (isSelected) {
                              _roomTypes.add(type);
                            } else {
                              _roomTypes.remove(type);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _SectionTitle('Amenities'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: AppConstants.amenities.map((amenity) {
                      final selected = _amenities.contains(amenity);
                      return FilterChip(
                        label: Text(amenity),
                        selected: selected,
                        checkmarkColor: AppColors.surfaceWhite,
                        onSelected: (isSelected) {
                          setState(() {
                            if (isSelected) {
                              _amenities.add(amenity);
                            } else {
                              _amenities.remove(amenity);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _SectionTitle('Availability'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: AppConstants.availabilityOptions.map((status) {
                      final selected = _availability == status;
                      return ChoiceChip(
                        label: Text(status),
                        selected: selected,
                        onSelected: (isSelected) {
                          setState(() {
                            _availability = isSelected ? status : null;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _SectionTitle('Gender Accommodation'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: AppConstants.genderPreferences.map((pref) {
                      final selected = (_genderPreference ?? 'All Students') ==
                          pref;
                      return ChoiceChip(
                        label: Text(pref),
                        selected: selected,
                        onSelected: (isSelected) {
                          setState(() {
                            _genderPreference =
                                isSelected && pref != 'All Students'
                                ? pref
                                : null;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Reset',
                      onPressed: _reset,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Apply Filters',
                      onPressed: _apply,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTypography.bodyMedium);
  }
}

class _PriceHistogramBar extends StatelessWidget {
  const _PriceHistogramBar({
    required this.weights,
    required this.minPrice,
    required this.maxPrice,
  });

  final List<double> weights;
  final double minPrice;
  final double maxPrice;

  @override
  Widget build(BuildContext context) {
    const totalRange =
        AppConstants.maxMonthlyRent - AppConstants.minMonthlyRent;
    return SizedBox(
      height: 56,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(weights.length, (i) {
          final bucketRatio = i / (weights.length - 1);
          final bucketPrice =
              AppConstants.minMonthlyRent + totalRange * bucketRatio;
          final inRange = bucketPrice >= minPrice && bucketPrice <= maxPrice;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: AnimatedContainer(
                duration: AppSpacing.motionFast,
                height: 52 * weights[i],
                decoration: BoxDecoration(
                  color: inRange
                      ? AppColors.primaryGreen
                      : AppColors.subtleSurface,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
