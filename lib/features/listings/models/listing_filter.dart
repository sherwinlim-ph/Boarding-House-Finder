import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';

/// Filter criteria for searching and refining boarding house listings.
class ListingFilter {
  const ListingFilter({
    this.query = '',
    this.minPrice = AppConstants.minMonthlyRent,
    this.maxPrice = AppConstants.maxMonthlyRent,
    this.maxDistanceKm = AppConstants.maxDistanceKm,
    this.roomTypes = const {},
    this.amenities = const {},
    this.availability,
    this.genderPreference,
  });

  final String query;
  final double minPrice;
  final double maxPrice;
  final double maxDistanceKm;
  final Set<String> roomTypes;
  final Set<String> amenities;
  final String? availability;
  final String? genderPreference;

  bool get hasActiveFilters => activeFilterCount > 0;

  int get activeFilterCount {
    var count = 0;
    if (minPrice > AppConstants.minMonthlyRent ||
        maxPrice < AppConstants.maxMonthlyRent) {
      count++;
    }
    if (maxDistanceKm < AppConstants.maxDistanceKm) count++;
    if (roomTypes.isNotEmpty) count++;
    if (amenities.isNotEmpty) count++;
    if (availability != null && availability!.isNotEmpty) count++;
    if (genderPreference != null &&
        genderPreference!.isNotEmpty &&
        genderPreference != 'All Students') {
      count++;
    }
    return count;
  }

  ListingFilter copyWith({
    String? query,
    double? minPrice,
    double? maxPrice,
    double? maxDistanceKm,
    Set<String>? roomTypes,
    Set<String>? amenities,
    String? availability,
    bool clearAvailability = false,
    String? genderPreference,
    bool clearGenderPreference = false,
  }) {
    return ListingFilter(
      query: query ?? this.query,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      roomTypes: roomTypes ?? this.roomTypes,
      amenities: amenities ?? this.amenities,
      availability: clearAvailability
          ? null
          : (availability ?? this.availability),
      genderPreference: clearGenderPreference
          ? null
          : (genderPreference ?? this.genderPreference),
    );
  }

  ListingFilter reset() => ListingFilter(query: query);

  bool matches(BoardingHouse listing) {
    final trimmedQuery = query.trim().toLowerCase();
    if (trimmedQuery.isNotEmpty) {
      final matchesText =
          listing.name.toLowerCase().contains(trimmedQuery) ||
          listing.address.toLowerCase().contains(trimmedQuery) ||
          listing.nearbySchool.toLowerCase().contains(trimmedQuery);
      if (!matchesText) return false;
    }

    // Only enforce price range when user actively narrowed bounds and listing has a price
    final priceFiltered =
        minPrice > AppConstants.minMonthlyRent ||
        maxPrice < AppConstants.maxMonthlyRent;
    if (priceFiltered && listing.monthlyRent != null) {
      if (listing.monthlyRent! < minPrice || listing.monthlyRent! > maxPrice) {
        return false;
      }
    }

    if (maxDistanceKm < AppConstants.maxDistanceKm &&
        listing.distanceKm != null &&
        listing.distanceKm! > maxDistanceKm) {
      return false;
    }

    if (roomTypes.isNotEmpty && !roomTypes.contains(listing.roomType)) {
      return false;
    }

    if (amenities.isNotEmpty) {
      final lowerAmenities = listing.amenities
          .map((e) => e.toLowerCase())
          .toSet();
      for (final requiredAmenity in amenities) {
        if (!lowerAmenities.contains(requiredAmenity.toLowerCase())) {
          return false;
        }
      }
    }

    if (availability != null &&
        availability!.isNotEmpty &&
        listing.availabilityStatus != availability) {
      return false;
    }

    if (genderPreference != null &&
        genderPreference!.isNotEmpty &&
        genderPreference != 'All Students' &&
        listing.genderPreference != genderPreference &&
        listing.genderPreference != 'All Students') {
      return false;
    }

    return true;
  }
}
