import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/core/utils/formatters.dart';
import 'package:boarding_house_finder/features/listings/data/firestore_listings_repository.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';
import 'package:boarding_house_finder/features/listings/models/listing_filter.dart';
import 'package:boarding_house_finder/features/map/data/osm_places_service.dart';

/// Shared MVVM ViewModel coordinating live OpenStreetMap (Nominatim + Overpass)
/// and Cloud Firestore boarding house listings across the entire Philippines.
class ListingsViewModel extends ChangeNotifier {
  ListingsViewModel({
    OsmPlacesService? placesService,
    FirestoreListingsRepository? firestoreRepository,
  }) : _placesService = placesService ?? OsmPlacesService(),
       _firestoreRepository =
           firestoreRepository ?? FirestoreListingsRepository();

  final OsmPlacesService _placesService;
  final FirestoreListingsRepository _firestoreRepository;

  List<BoardingHouse> _allListings = const [];
  List<BoardingHouse>? _filteredListingsCache;
  ListingFilter _filter = const ListingFilter();
  List<PlaceSuggestion> _suggestions = const [];

  double _centerLat = AppConstants.philippineStudentHubs.first.latitude;
  double _centerLng = AppConstants.philippineStudentHubs.first.longitude;
  String _locationLabel = AppConstants.philippineStudentHubs.first.name;

  bool _isLoading = false;
  bool _isOffline = false;
  String? _errorMessage;
  Timer? _autocompleteDebounce;

  List<BoardingHouse> get allListings => _allListings;
  List<BoardingHouse> get filteredListings =>
      _filteredListingsCache ??= _allListings
          .where(_filter.matches)
          .toList(growable: false);
  ListingFilter get filter => _filter;
  List<PlaceSuggestion> get suggestions => _suggestions;

  double get centerLat => _centerLat;
  double get centerLng => _centerLng;
  String get locationLabel => _locationLabel;

  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;

  Future<void> loadInitialPhilippinesHub() async {
    final defaultHub = AppConstants.philippineStudentHubs.first;
    await searchByHub(defaultHub);
  }

  Future<void> searchByHub(PhilippineHub hub) async {
    _centerLat = hub.latitude;
    _centerLng = hub.longitude;
    _locationLabel = hub.name;
    _filter = _filter.copyWith(query: '');
    await _fetchRealListingsNear(
      centerLat: hub.latitude,
      centerLng: hub.longitude,
      nearbySchoolLabel: hub.name,
    );
  }

  Future<void> searchBySuggestion(PlaceSuggestion suggestion) async {
    _suggestions = const [];
    if (suggestion.latitude != null && suggestion.longitude != null) {
      _centerLat = suggestion.latitude!;
      _centerLng = suggestion.longitude!;
      _locationLabel = suggestion.primaryText.isNotEmpty
          ? suggestion.primaryText
          : suggestion.description;
      _filter = _filter.copyWith(query: '');
      await _fetchRealListingsNear(
        centerLat: _centerLat,
        centerLng: _centerLng,
        nearbySchoolLabel: _locationLabel,
      );
    } else {
      await searchByQuery(suggestion.description);
    }
  }

  Future<void> searchByQuery(String query) async {
    _suggestions = const [];
    _isLoading = true;
    _isOffline = false;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _placesService.searchBoardingHousesByQuery(query);
      _centerLat = result.lat;
      _centerLng = result.lng;
      _locationLabel = result.label;
      _filter = _filter.copyWith(query: '');
      await _mergeAndPublish(result.listings);
    } on OsmApiException catch (e) {
      _isOffline = e.isOffline;
      _errorMessage = e.message;
      await _mergeAndPublish(const []);
    } catch (e) {
      _errorMessage = 'Could not load boarding houses right now.';
      debugPrint('ListingsViewModel query error: $e');
      await _mergeAndPublish(const []);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchNearCoordinates({
    required double latitude,
    required double longitude,
    String label = 'Selected Area',
  }) async {
    _centerLat = latitude;
    _centerLng = longitude;
    _locationLabel = label;
    await _fetchRealListingsNear(
      centerLat: latitude,
      centerLng: longitude,
      nearbySchoolLabel: label,
    );
  }

  void updateSearchTextForSuggestions(String text) {
    _autocompleteDebounce?.cancel();
    if (text.trim().length < 2) {
      _suggestions = const [];
      notifyListeners();
      return;
    }
    _autocompleteDebounce = Timer(const Duration(milliseconds: 350), () async {
      final fetched = await _placesService.fetchAutocomplete(text);
      _suggestions = fetched;
      notifyListeners();
    });
  }

  void clearSuggestions() {
    if (_suggestions.isNotEmpty) {
      _suggestions = const [];
      notifyListeners();
    }
  }

  void applyFilter(ListingFilter updated) {
    _filter = updated;
    _filteredListingsCache = null;
    notifyListeners();
  }

  void resetFilters() {
    _filter = const ListingFilter();
    _filteredListingsCache = null;
    notifyListeners();
  }

  Future<BoardingHouse> hydrateListingDetails(BoardingHouse listing) async {
    // Re-check Firestore for any newly saved student/landlord rental details
    try {
      final firestoreMap = await _firestoreRepository.fetchListingsById();
      final match = firestoreMap[listing.id];
      if (match != null) {
        final enriched = listing.mergeWithFirestore(match);
        final index = _allListings.indexWhere((e) => e.id == listing.id);
        if (index != -1) {
          final copy = List<BoardingHouse>.from(_allListings);
          copy[index] = enriched;
          _allListings = copy;
          _filteredListingsCache = null;
          notifyListeners();
        }
        return enriched;
      }
    } catch (_) {}
    return listing;
  }

  Future<void> saveBoardingHouseToFirestore(BoardingHouse listing) async {
    await _firestoreRepository.saveListing(listing);
    final existingIdx = _allListings.indexWhere((e) => e.id == listing.id);
    if (existingIdx != -1) {
      final updated = List<BoardingHouse>.from(_allListings);
      updated[existingIdx] = updated[existingIdx].mergeWithFirestore(listing);
      _allListings = updated;
    } else {
      _allListings = [listing, ..._allListings];
    }
    _filteredListingsCache = null;
    notifyListeners();
  }

  Future<void> _fetchRealListingsNear({
    required double centerLat,
    required double centerLng,
    required String nearbySchoolLabel,
  }) async {
    _isLoading = true;
    _isOffline = false;
    _errorMessage = null;
    notifyListeners();

    List<BoardingHouse> osmListings = const [];
    try {
      osmListings = await _placesService.searchBoardingHousesNear(
        centerLat: centerLat,
        centerLng: centerLng,
        nearbySchoolLabel: nearbySchoolLabel,
      );
    } on OsmApiException catch (e) {
      _isOffline = e.isOffline;
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Could not load OpenStreetMap boarding houses right now.';
      debugPrint('ListingsViewModel error: $e');
    }

    await _mergeAndPublish(osmListings);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _mergeAndPublish(List<BoardingHouse> osmListings) async {
    Map<String, BoardingHouse> firestoreById = const {};
    try {
      firestoreById = await _firestoreRepository.fetchListingsById();
    } catch (e) {
      debugPrint('Firestore fetch skipped: $e');
    }

    final merged = <BoardingHouse>[];
    final seenIds = <String>{};

    for (final osmItem in osmListings) {
      seenIds.add(osmItem.id);
      final enrichment = firestoreById[osmItem.id];
      merged.add(
        enrichment != null ? osmItem.mergeWithFirestore(enrichment) : osmItem,
      );
    }

    for (final fsItem in firestoreById.values) {
      if (!seenIds.contains(fsItem.id)) {
        final dist = AppFormatters.calculateDistanceMeters(
          startLat: _centerLat,
          startLng: _centerLng,
          endLat: fsItem.latitude,
          endLng: fsItem.longitude,
        );
        merged.add(fsItem.copyWith(distanceMeters: dist));
      }
    }

    _allListings = merged;
    _filteredListingsCache = null;
  }

  @override
  void dispose() {
    _autocompleteDebounce?.cancel();
    super.dispose();
  }
}
