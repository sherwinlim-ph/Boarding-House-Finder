import 'package:material_ui/material_ui.dart';

import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';
import 'package:boarding_house_finder/features/map/data/osm_places_service.dart';

/// Search bar with clear button, optional filter trigger, and live suggestions.
class StaySearchBar extends StatelessWidget {
  const StaySearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    this.suggestions = const [],
    this.onSuggestionSelected,
    this.onFilterTap,
    this.activeFilterCount = 0,
    this.hintText = 'Search boarding house, school, or city...',
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final List<PlaceSuggestion> suggestions;
  final ValueChanged<PlaceSuggestion>? onSuggestionSelected;
  final VoidCallback? onFilterTap;
  final int activeFilterCount;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                  boxShadow: AppSpacing.cardShadow,
                ),
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  textInputAction: TextInputAction.search,
                  style: AppTypography.body,
                  decoration: InputDecoration(
                    hintText: hintText,
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: AppSpacing.iconMd,
                      color: AppColors.secondaryText,
                    ),
                    suffixIcon: controller.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: onClear,
                            icon: const Icon(
                              Icons.close_rounded,
                              size: AppSpacing.iconMd,
                              color: AppColors.secondaryText,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
            if (onFilterTap != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Semantics(
                button: true,
                label: activeFilterCount > 0
                    ? 'Open filters, $activeFilterCount active'
                    : 'Open filters',
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Material(
                      color: activeFilterCount > 0
                          ? AppColors.primaryGreen
                          : AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.buttonRadius,
                      ),
                      child: InkWell(
                        onTap: onFilterTap,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.buttonRadius,
                        ),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.buttonRadius,
                            ),
                            border: Border.all(
                              color: activeFilterCount > 0
                                  ? AppColors.primaryGreen
                                  : AppColors.border,
                            ),
                            boxShadow: AppSpacing.cardShadow,
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            size: AppSpacing.iconMd,
                            color: activeFilterCount > 0
                                ? AppColors.surfaceWhite
                                : AppColors.mainText,
                          ),
                        ),
                      ),
                    ),
                    if (activeFilterCount > 0)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentYellow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$activeFilterCount',
                            style: AppTypography.captionMedium.copyWith(
                              fontSize: 11,
                              color: AppColors.mainText,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
        if (suggestions.isNotEmpty && onSuggestionSelected != null)
          Container(
            margin: const EdgeInsets.only(top: AppSpacing.xs),
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              border: Border.all(color: AppColors.border),
              boxShadow: AppSpacing.floatingShadow,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: suggestions.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = suggestions[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.location_on_outlined,
                    size: AppSpacing.iconMd,
                    color: AppColors.primaryGreen,
                  ),
                  title: Text(
                    item.primaryText.isNotEmpty
                        ? item.primaryText
                        : item.description,
                    style: AppTypography.captionMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    item.description,
                    style: AppTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => onSuggestionSelected!(item),
                );
              },
            ),
          ),
      ],
    );
  }
}
