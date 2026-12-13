import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/core/theme/app_colors.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_typography.dart';
import 'package:boarding_house_finder/features/favorites/view_models/favorites_view_model.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';
import 'package:boarding_house_finder/features/listings/view_models/listings_view_model.dart';
import 'package:boarding_house_finder/features/listings/views/filter_bottom_sheet.dart';
import 'package:boarding_house_finder/features/listings/views/listing_detail_screen.dart';
import 'package:boarding_house_finder/shared/widgets/app_buttons.dart';
import 'package:boarding_house_finder/shared/widgets/listing_card.dart';
import 'package:boarding_house_finder/shared/widgets/state_views.dart';
import 'package:boarding_house_finder/shared/widgets/stay_search_bar.dart';

/// Explore, Search & Filter screen matching StayFinder's mobile-first design.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(BoardingHouse listing) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailScreen(listing: listing),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listingsVm = context.watch<ListingsViewModel>();
    final favoritesVm = context.watch<FavoritesViewModel>();
    final listings = listingsVm.filteredListings;
    final padding = AppSpacing.screenPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryGreen,
          onRefresh: () => listingsVm.searchByQuery(listingsVm.locationLabel),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: padding.copyWith(
                    top: AppSpacing.md,
                    bottom: AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Find Your Student Stay',
                        style: AppTypography.heading,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Showing live results near ${listingsVm.locationLabel}',
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      StaySearchBar(
                        controller: _searchController,
                        suggestions: listingsVm.suggestions,
                        activeFilterCount: listingsVm.filter.activeFilterCount,
                        onChanged: (text) {
                          setState(() {});
                          listingsVm.updateSearchTextForSuggestions(text);
                        },
                        onSubmitted: (q) => listingsVm.searchByQuery(q),
                        onClear: () {
                          _searchController.clear();
                          listingsVm.clearSuggestions();
                          setState(() {});
                        },
                        onSuggestionSelected: (s) {
                          _searchController.text = s.primaryText;
                          listingsVm.clearSuggestions();
                          setState(() {});
                          listingsVm.searchBySuggestion(s);
                        },
                        onFilterTap: () => FilterBottomSheet.show(
                          context,
                          initialFilter: listingsVm.filter,
                          onApply: listingsVm.applyFilter,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount:
                              AppConstants.philippineStudentHubs.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final hub =
                                AppConstants.philippineStudentHubs[index];
                            final selected =
                                listingsVm.locationLabel == hub.name;
                            return ChoiceChip(
                              label: Text(hub.city),
                              selected: selected,
                              onSelected: (_) {
                                _searchController.text = hub.name;
                                setState(() {});
                                listingsVm.searchByHub(hub);
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${listings.length} boarding ${listings.length == 1 ? 'house' : 'houses'} found',
                            style: AppTypography.captionMedium,
                          ),
                          if (listingsVm.filter.hasActiveFilters)
                            AppTextButton(
                              label: 'Reset Filters',
                              onPressed: listingsVm.resetFilters,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (listingsVm.isLoading)
                SliverPadding(
                  padding: padding.copyWith(bottom: AppSpacing.lg),
                  sliver: SliverList.separated(
                    itemCount: 3,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, _) => const LoadingSkeletonCard(),
                  ),
                )
              else if (listingsVm.errorMessage != null && listings.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorStateView(
                    message: listingsVm.errorMessage!,
                    isOffline: listingsVm.isOffline,
                    onRetry: listingsVm.loadInitialPhilippinesHub,
                  ),
                )
              else if (listings.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'No Matching Stays',
                    message: AppConstants.noSearchResultsMessage,
                    actionLabel: listingsVm.filter.hasActiveFilters
                        ? 'Reset Filters'
                        : 'Reload Philippines Hubs',
                    onAction: listingsVm.filter.hasActiveFilters
                        ? listingsVm.resetFilters
                        : listingsVm.loadInitialPhilippinesHub,
                  ),
                )
              else
                SliverPadding(
                  padding: padding.copyWith(bottom: AppSpacing.xl),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final isWide =
                          constraints.crossAxisExtent >=
                          AppSpacing.tabletBreakpoint;
                      if (!isWide) {
                        return SliverList.separated(
                          itemCount: listings.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final item = listings[index];
                            return ListingCard(
                              listing: item,
                              isFavorite: favoritesVm.isFavorite(item.id),
                              onTap: () => _openDetail(item),
                              onFavoriteToggle: () =>
                                  favoritesVm.toggleFavorite(item),
                            );
                          },
                        );
                      }
                      return SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: AppSpacing.md,
                              mainAxisSpacing: AppSpacing.md,
                              childAspectRatio: 0.86,
                            ),
                        itemCount: listings.length,
                        itemBuilder: (context, index) {
                          final item = listings[index];
                          return ListingCard(
                            listing: item,
                            isFavorite: favoritesVm.isFavorite(item.id),
                            onTap: () => _openDetail(item),
                            onFavoriteToggle: () =>
                                favoritesVm.toggleFavorite(item),
                          );
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
