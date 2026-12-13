import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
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
import 'package:boarding_house_finder/features/map/data/location_service.dart';
import 'package:boarding_house_finder/features/map/view_models/map_view_model.dart';
import 'package:boarding_house_finder/shared/widgets/app_buttons.dart';
import 'package:boarding_house_finder/shared/widgets/listing_card.dart';
import 'package:boarding_house_finder/shared/widgets/stay_search_bar.dart';

/// Interactive OpenStreetMap home screen covering the entire Philippines.
class MapHomeScreen extends StatefulWidget {
  const MapHomeScreen({super.key});

  @override
  State<MapHomeScreen> createState() => _MapHomeScreenState();
}

class _MapHomeScreenState extends State<MapHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _carouselController = ScrollController();
  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();

  @override
  void dispose() {
    _searchController.dispose();
    _carouselController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _moveCamera(double lat, double lng, {double? zoom}) {
    _mapController.move(
      LatLng(lat, lng),
      zoom ?? AppConstants.citySearchZoom,
    );
  }

  Future<void> _requestCurrentLocation() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppConstants.locationRationaleTitle,
          style: AppTypography.subheading,
        ),
        content: Text(
          AppConstants.locationRationaleBody,
          style: AppTypography.bodySecondary,
        ),
        actions: [
          AppTextButton(
            label: 'Search Manually',
            onPressed: () => Navigator.of(context).pop(false),
          ),
          PrimaryButton(
            label: 'Continue',
            expand: false,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if (proceed != true || !mounted) return;

    final result = await _locationService.getCurrentLocation();
    if (!mounted) return;
    final mapVm = context.read<MapViewModel>();
    final listingsVm = context.read<ListingsViewModel>();

    if (result.status == LocationAccessStatus.granted &&
        result.latitude != null &&
        result.longitude != null) {
      mapVm.setLocationPermissionDenied(false);
      mapVm.setMapMoved(false);
      _moveCamera(result.latitude!, result.longitude!);
      await listingsVm.searchNearCoordinates(
        latitude: result.latitude!,
        longitude: result.longitude!,
        label: 'Your Current Location',
      );
    } else {
      mapVm.setLocationPermissionDenied(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Location permission unavailable. Enter any Philippine school or city in the search bar to search manually.',
          ),
        ),
      );
    }
  }

  void _openDetail(BoardingHouse listing) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailScreen(listing: listing),
      ),
    );
  }

  void _scrollToListing(List<BoardingHouse> listings, BoardingHouse target) {
    final idx = listings.indexWhere((e) => e.id == target.id);
    if (idx != -1 && _carouselController.hasClients) {
      _carouselController.animateTo(
        idx * 292.0,
        duration: AppSpacing.motionNormal,
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final listingsVm = context.watch<ListingsViewModel>();
    final mapVm = context.watch<MapViewModel>();
    final favoritesVm = context.watch<FavoritesViewModel>();

    final listings = listingsVm.filteredListings;
    final clusters = mapVm.buildClusters(listings);

    return Stack(
      children: [
        RepaintBoundary(
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(listingsVm.centerLat, listingsVm.centerLng),
              initialZoom: AppConstants.citySearchZoom,
              minZoom: 5.0,
              maxZoom: 18.5,
              onPositionChanged: (camera, hasGesture) {
                mapVm.updateZoom(camera.zoom);
                if (hasGesture) {
                  mapVm.setMapMoved(true);
                }
              },
              onTap: (_, _) {
                listingsVm.clearSuggestions();
                mapVm.selectListing(null);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.sherwinlim.stayfinder',
                maxZoom: 19,
                keepBuffer: 1,
                panBuffer: 1,
              ),
            MarkerLayer(
              markers: clusters.map((cluster) {
                if (cluster.isCluster) {
                  return Marker(
                    point: LatLng(cluster.latitude, cluster.longitude),
                    width: 48,
                    height: 48,
                    child: GestureDetector(
                      onTap: () {
                        _moveCamera(
                          cluster.latitude,
                          cluster.longitude,
                          zoom: (mapVm.currentZoom + 2.5).clamp(12.5, 16.0),
                        );
                      },
                      child: _ClusterMarkerBadge(
                        count: cluster.listings.length,
                      ),
                    ),
                  );
                }

                final listing = cluster.listings.first;
                final isSelected = mapVm.selectedListingId == listing.id;
                final isSaved = favoritesVm.isFavorite(listing.id);

                return Marker(
                  point: LatLng(listing.latitude, listing.longitude),
                  width: 46,
                  height: 46,
                  child: GestureDetector(
                    onTap: () {
                      mapVm.selectListing(listing.id);
                      _moveCamera(
                        listing.latitude,
                        listing.longitude,
                        zoom: mapVm.currentZoom < 15.0
                            ? 15.5
                            : mapVm.currentZoom,
                      );
                      _scrollToListing(listings, listing);
                    },
                    child: _BoardingHousePin(
                      isSelected: isSelected,
                      isSaved: isSaved,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        ),
        // Top search bar + Philippine university hub chips + Search this area
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StaySearchBar(
                  controller: _searchController,
                  suggestions: listingsVm.suggestions,
                  activeFilterCount: listingsVm.filter.activeFilterCount,
                  onChanged: (text) {
                    setState(() {});
                    listingsVm.updateSearchTextForSuggestions(text);
                  },
                  onSubmitted: (query) async {
                    mapVm.setMapMoved(false);
                    await listingsVm.searchByQuery(query);
                    _moveCamera(listingsVm.centerLat, listingsVm.centerLng);
                  },
                  onClear: () {
                    _searchController.clear();
                    listingsVm.clearSuggestions();
                    setState(() {});
                  },
                  onSuggestionSelected: (suggestion) async {
                    _searchController.text = suggestion.primaryText;
                    listingsVm.clearSuggestions();
                    mapVm.setMapMoved(false);
                    setState(() {});
                    await listingsVm.searchBySuggestion(suggestion);
                    _moveCamera(listingsVm.centerLat, listingsVm.centerLng);
                  },
                  onFilterTap: () => FilterBottomSheet.show(
                    context,
                    initialFilter: listingsVm.filter,
                    onApply: listingsVm.applyFilter,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppConstants.philippineStudentHubs.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final hub = AppConstants.philippineStudentHubs[index];
                      final isSelected = listingsVm.locationLabel == hub.name;
                      return ChoiceChip(
                        label: Text(hub.city),
                        selected: isSelected,
                        onSelected: (_) async {
                          _searchController.text = hub.name;
                          mapVm.setMapMoved(false);
                          setState(() {});
                          _moveCamera(hub.latitude, hub.longitude);
                          await listingsVm.searchByHub(hub);
                        },
                      );
                    },
                  ),
                ),
                if (mapVm.mapMoved && !listingsVm.isLoading) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: Material(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(20),
                      elevation: 3,
                      shadowColor: AppColors.shadow,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () async {
                          final center = _mapController.camera.center;
                          mapVm.setMapMoved(false);
                          await listingsVm.searchNearCoordinates(
                            latitude: center.latitude,
                            longitude: center.longitude,
                            label: 'This Map Area',
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.search_rounded,
                                size: AppSpacing.iconSm,
                                color: AppColors.primaryGreen,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                'Search this area',
                                style: AppTypography.captionMedium.copyWith(
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                if (listingsVm.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _MapStatusBanner(
                    message: listingsVm.errorMessage!,
                    onRetry: listingsVm.loadInitialPhilippinesHub,
                  ),
                ],
              ],
            ),
          ),
        ),
        // Right-side map controls (+, -, My Location, PH Overview)
        Positioned(
          right: AppSpacing.md,
          bottom: listings.isNotEmpty ? 256 : AppSpacing.lg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MapRoundControl(
                icon: Icons.public_rounded,
                tooltip: 'View whole Philippines',
                onPressed: () => _moveCamera(
                  AppConstants.philippinesCenterLat,
                  AppConstants.philippinesCenterLng,
                  zoom: AppConstants.philippinesOverviewZoom,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _MapRoundControl(
                icon: Icons.my_location_rounded,
                tooltip: 'Use my location',
                onPressed: _requestCurrentLocation,
              ),
              const SizedBox(height: AppSpacing.sm),
              _MapRoundControl(
                icon: Icons.add_rounded,
                tooltip: 'Zoom in',
                onPressed: () {
                  final cam = _mapController.camera;
                  _moveCamera(
                    cam.center.latitude,
                    cam.center.longitude,
                    zoom: (cam.zoom + 1).clamp(5.0, 18.5),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              _MapRoundControl(
                icon: Icons.remove_rounded,
                tooltip: 'Zoom out',
                onPressed: () {
                  final cam = _mapController.camera;
                  _moveCamera(
                    cam.center.latitude,
                    cam.center.longitude,
                    zoom: (cam.zoom - 1).clamp(5.0, 18.5),
                  );
                },
              ),
            ],
          ),
        ),
        // Bottom pin legend + OSM attribution + horizontal preview cards
        Positioned(
          left: 0,
          right: 0,
          bottom: AppSpacing.md,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          _PinLegendDot(
                            color: AppColors.mapPinDefault,
                            label: 'Available',
                          ),
                          SizedBox(width: AppSpacing.sm),
                          _PinLegendDot(
                            color: AppColors.mapPinSelected,
                            label: 'Selected',
                          ),
                          SizedBox(width: AppSpacing.sm),
                          _PinLegendDot(
                            color: AppColors.mapPinSaved,
                            label: 'Saved',
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '© OpenStreetMap',
                        style: AppTypography.caption.copyWith(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (listingsVm.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: LinearProgressIndicator(
                    color: AppColors.primaryGreen,
                    backgroundColor: AppColors.secondaryGreen,
                  ),
                )
              else if (listings.isNotEmpty)
                SizedBox(
                  height: 204,
                  child: ListView.separated(
                    controller: _carouselController,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    itemCount: listings.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final item = listings[index];
                      return CompactListingPreviewCard(
                        listing: item,
                        isSelected: mapVm.selectedListingId == item.id,
                        isFavorite: favoritesVm.isFavorite(item.id),
                        onTap: () {
                          mapVm.selectListing(item.id);
                          _moveCamera(
                            item.latitude,
                            item.longitude,
                            zoom: 16.0,
                          );
                          _openDetail(item);
                        },
                        onFavoriteToggle: () =>
                            favoritesVm.toggleFavorite(item),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BoardingHousePin extends StatelessWidget {
  const _BoardingHousePin({
    required this.isSelected,
    required this.isSaved,
  });

  final bool isSelected;
  final bool isSaved;

  @override
  Widget build(BuildContext context) {
    final pinColor = isSelected
        ? AppColors.mapPinSelected
        : isSaved
        ? AppColors.mapPinSaved
        : AppColors.mapPinDefault;

    return AnimatedScale(
      scale: isSelected ? 1.2 : 1.0,
      duration: AppSpacing.motionFast,
      child: Center(
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: pinColor,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.surfaceWhite, width: 2.5),
            boxShadow: AppSpacing.floatingShadow,
          ),
          child: Icon(
            isSaved ? Icons.favorite_rounded : Icons.home_rounded,
            size: 16,
            color: AppColors.surfaceWhite,
          ),
        ),
      ),
    );
  }
}

class _ClusterMarkerBadge extends StatelessWidget {
  const _ClusterMarkerBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surfaceWhite, width: 3),
        boxShadow: AppSpacing.floatingShadow,
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: AppTypography.buttonLabel.copyWith(fontSize: 13),
      ),
    );
  }
}

class _MapRoundControl extends StatelessWidget {
  const _MapRoundControl({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceWhite,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: AppColors.shadow,
      child: IconButton(
        tooltip: tooltip,
        constraints: const BoxConstraints(
          minWidth: AppSpacing.minTapTarget,
          minHeight: AppSpacing.minTapTarget,
        ),
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: AppSpacing.iconMd,
          color: AppColors.mainText,
        ),
      ),
    );
  }
}

class _PinLegendDot extends StatelessWidget {
  const _PinLegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.caption.copyWith(fontSize: 11)),
      ],
    );
  }
}

class _MapStatusBanner extends StatelessWidget {
  const _MapStatusBanner({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        border: Border.all(color: AppColors.warning),
        boxShadow: AppSpacing.cardShadow,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: AppSpacing.iconMd,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.caption.copyWith(color: AppColors.mainText),
            ),
          ),
          AppTextButton(label: 'Retry', onPressed: onRetry),
        ],
      ),
    );
  }
}
