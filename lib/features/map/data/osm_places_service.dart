import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/core/utils/formatters.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';

/// Geocoded Philippine place suggestion returned by OpenStreetMap Nominatim.
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.description,
    this.primaryText = '',
    this.latitude,
    this.longitude,
  });

  final String placeId;
  final String description;
  final String primaryText;
  final double? latitude;
  final double? longitude;
}

class OsmApiException implements Exception {
  const OsmApiException(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  String toString() => message;
}

/// Live OpenStreetMap service (Nominatim + Overpass API) scoped to the entire
/// Philippines. 100% free with zero API key or billing account required.
class OsmPlacesService {
  OsmPlacesService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Map<String, String> _headers = {
    'User-Agent': 'StayFinderPH/1.0 (Philippine Student Boarding House Finder)',
    'Accept': 'application/json',
  };

  static final List<Uri> _overpassEndpoints = [
    Uri.parse('https://overpass-api.de/api/interpreter'),
    Uri.parse('https://overpass.kumi.systems/api/interpreter'),
  ];

  /// Live Nominatim autocomplete scoped to the Philippines (`countrycodes=ph`).
  Future<List<PlaceSuggestion>> fetchAutocomplete(String input) async {
    final trimmed = input.trim();
    if (trimmed.length < 2) return const [];

    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': trimmed,
        'countrycodes': 'ph',
        'format': 'jsonv2',
        'addressdetails': '1',
        'limit': '6',
      });
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return const [];

      final items = jsonDecode(response.body) as List<dynamic>;
      return items.whereType<Map<String, dynamic>>().map((item) {
        final displayName = (item['display_name'] as String?) ?? '';
        final name = (item['name'] as String?)?.trim() ?? '';
        final primary = name.isNotEmpty
            ? name
            : displayName.split(',').first.trim();
        return PlaceSuggestion(
          placeId: (item['place_id'] ?? '').toString(),
          description: displayName,
          primaryText: primary,
          latitude: double.tryParse((item['lat'] ?? '').toString()),
          longitude: double.tryParse((item['lon'] ?? '').toString()),
        );
      }).where((s) => s.description.isNotEmpty).toList();
    } catch (_) {
      return const [];
    }
  }

  /// Geocodes a Philippine school, university, barangay, or city into coordinates.
  Future<PlaceSuggestion?> geocodePhilippinesPlace(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;

    try {
      final results = await fetchAutocomplete(trimmed);
      if (results.isNotEmpty) return results.first;
      return null;
    } on SocketException {
      throw const OsmApiException(
        'No internet connection. Please check your connection and try again.',
        isOffline: true,
      );
    }
  }

  /// Searches real boarding houses, dormitories, hostels, guest houses, and
  /// named student accommodations around any coordinate in the Philippines via Overpass API.
  Future<List<BoardingHouse>> searchBoardingHousesNear({
    required double centerLat,
    required double centerLng,
    String nearbySchoolLabel = '',
    int radiusMeters = 5000,
  }) async {
    try {
      var results = await _runOverpassQuery(
        centerLat: centerLat,
        centerLng: centerLng,
        radiusMeters: radiusMeters,
        nearbySchoolLabel: nearbySchoolLabel,
      );

      // Automatically widen radius once to 12 km for less densely mapped PH towns
      if (results.length < 3 && radiusMeters < 12000) {
        final widened = await _runOverpassQuery(
          centerLat: centerLat,
          centerLng: centerLng,
          radiusMeters: 12000,
          nearbySchoolLabel: nearbySchoolLabel,
          allowEmptyOnFailure: results.isNotEmpty,
        );
        if (widened.length > results.length) {
          results = widened;
        }
      }

      // Live Nominatim fallback when public Overpass mirrors are overloaded
      if (results.isEmpty) {
        results = await _searchViaNominatimFallback(
          centerLat: centerLat,
          centerLng: centerLng,
          radiusMeters: radiusMeters < 12000 ? 12000 : radiusMeters,
          nearbySchoolLabel: nearbySchoolLabel,
        );
      }

      results.sort(
        (a, b) => (a.distanceMeters ?? 999999).compareTo(
          b.distanceMeters ?? 999999,
        ),
      );
      return results;
    } on SocketException {
      throw const OsmApiException(
        'No internet connection. Please check your connection and try again.',
        isOffline: true,
      );
    }
  }

  /// Searches across the Philippines by text query (geocodes school/city first,
  /// then fetches nearby boarding houses + direct Nominatim boarding house matches).
  Future<({List<BoardingHouse> listings, double lat, double lng, String label})>
  searchBoardingHousesByQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      final hub = AppConstants.philippineStudentHubs.first;
      final list = await searchBoardingHousesNear(
        centerLat: hub.latitude,
        centerLng: hub.longitude,
        nearbySchoolLabel: hub.name,
      );
      return (
        listings: list,
        lat: hub.latitude,
        lng: hub.longitude,
        label: hub.name,
      );
    }

    final place = await geocodePhilippinesPlace(trimmed);
    final lat = place?.latitude ?? AppConstants.philippinesCenterLat;
    final lng = place?.longitude ?? AppConstants.philippinesCenterLng;
    final label = place?.primaryText.isNotEmpty == true
        ? place!.primaryText
        : trimmed;

    final listings = await searchBoardingHousesNear(
      centerLat: lat,
      centerLng: lng,
      nearbySchoolLabel: label,
    );

    return (listings: listings, lat: lat, lng: lng, label: label);
  }

  Future<List<BoardingHouse>> _runOverpassQuery({
    required double centerLat,
    required double centerLng,
    required int radiusMeters,
    required String nearbySchoolLabel,
    bool allowEmptyOnFailure = false,
  }) async {
    final query =
        '''
[out:json][timeout:10];
(
  nwr["building"="dormitory"](around:$radiusMeters,$centerLat,$centerLng);
  nwr["amenity"="student_accommodation"](around:$radiusMeters,$centerLat,$centerLng);
  nwr["tourism"~"^(hostel|guest_house)\$"](around:$radiusMeters,$centerLat,$centerLng);
  nwr["name"~"boarding|dorm|dormitory|bedspace|student.*house|ladies.*home|men'?s.*dorm",i](around:$radiusMeters,$centerLat,$centerLng);
);
out center tags 40;
''';

    Map<String, dynamic>? decoded;

    for (final endpoint in _overpassEndpoints) {
      try {
        final response = await _client
            .post(
              endpoint,
              headers: {
                ..._headers,
                'Content-Type': 'application/x-www-form-urlencoded',
              },
              body: {'data': query},
            )
            .timeout(const Duration(seconds: 10));
        final body = response.body.trimLeft();
        if (response.statusCode == 200 && body.startsWith('{')) {
          final parsed = jsonDecode(body);
          if (parsed is Map<String, dynamic> && parsed['elements'] is List) {
            decoded = parsed;
            break;
          }
        }
      } on SocketException {
        rethrow;
      } catch (_) {
        // Try next mirror cleanly
      }
    }

    if (decoded == null) {
      if (allowEmptyOnFailure) return const [];
      return const [];
    }

    final elements = (decoded['elements'] as List<dynamic>?) ?? const [];
    final results = <BoardingHouse>[];
    final seenNames = <String>{};

    for (final raw in elements.whereType<Map<String, dynamic>>()) {
      final tags = (raw['tags'] as Map<String, dynamic>?) ?? const {};
      final name = (tags['name'] as String?)?.trim() ?? '';
      if (name.isEmpty) continue;

      final lat =
          (raw['lat'] as num?)?.toDouble() ??
          ((raw['center'] as Map<String, dynamic>?)?['lat'] as num?)
              ?.toDouble();
      final lng =
          (raw['lon'] as num?)?.toDouble() ??
          ((raw['center'] as Map<String, dynamic>?)?['lon'] as num?)
              ?.toDouble();
      if (lat == null || lng == null) continue;

      final dedupKey = '${name.toLowerCase()}_${lat.toStringAsFixed(4)}';
      if (!seenNames.add(dedupKey)) continue;

      final type = (raw['type'] as String?) ?? 'node';
      final osmId = (raw['id'] ?? '').toString();
      final address = _buildAddress(tags, nearbySchoolLabel);
      final amenities = _extractAmenities(tags);
      final roomType = _inferRoomType(name, tags);
      final genderPref = _inferGenderPreference(name, tags);
      final phone =
          (tags['phone'] as String?) ??
          (tags['contact:phone'] as String?) ??
          (tags['contact:mobile'] as String?) ??
          '';
      final email =
          (tags['email'] as String?) ?? (tags['contact:email'] as String?) ?? '';
      final description =
          (tags['description'] as String?) ??
          'Mapped student accommodation near ${nearbySchoolLabel.isNotEmpty ? nearbySchoolLabel : 'this area'} via OpenStreetMap.';
      final distanceMeters = AppFormatters.calculateDistanceMeters(
        startLat: centerLat,
        startLng: centerLng,
        endLat: lat,
        endLng: lng,
      );

      results.add(
        BoardingHouse(
          id: 'osm_${type}_$osmId',
          name: name,
          address: address,
          latitude: lat,
          longitude: lng,
          nearbySchool: nearbySchoolLabel,
          distanceMeters: distanceMeters,
          roomType: roomType,
          genderPreference: genderPref,
          availabilityStatus: 'Available',
          amenities: amenities,
          description: description,
          ownerName: (tags['operator'] as String?) ?? '',
          ownerPhone: phone,
          ownerEmail: email,
          googleMapsUrl:
              'https://www.openstreetmap.org/?mlat=$lat&mlon=$lng#map=17/$lat/$lng',
          source: 'openstreetmap',
        ),
      );
    }

    return results;
  }

  /// Fast Nominatim viewbox fallback when public Overpass mirrors time out or return HTML errors.
  Future<List<BoardingHouse>> _searchViaNominatimFallback({
    required double centerLat,
    required double centerLng,
    required int radiusMeters,
    required String nearbySchoolLabel,
  }) async {
    final delta = (radiusMeters / 111000.0).clamp(0.05, 0.25);
    final viewbox =
        '${(centerLng - delta).toStringAsFixed(5)},${(centerLat + delta).toStringAsFixed(5)},${(centerLng + delta).toStringAsFixed(5)},${(centerLat - delta).toStringAsFixed(5)}';

    final results = <BoardingHouse>[];
    final seenNames = <String>{};
    const queries = <String>['boarding house', 'dormitory', 'hostel'];

    for (final term in queries) {
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
          'q': term,
          'countrycodes': 'ph',
          'viewbox': viewbox,
          'bounded': '1',
          'format': 'jsonv2',
          'addressdetails': '1',
          'limit': '12',
        });
        final response = await _client
            .get(uri, headers: _headers)
            .timeout(const Duration(seconds: 10));
        if (response.statusCode != 200) continue;

        final items = jsonDecode(response.body);
        if (items is! List) continue;

        for (final item in items.whereType<Map<String, dynamic>>()) {
          final lat = double.tryParse((item['lat'] ?? '').toString());
          final lng = double.tryParse((item['lon'] ?? '').toString());
          if (lat == null || lng == null) continue;

          final displayName = (item['display_name'] as String?)?.trim() ?? '';
          final rawName = (item['name'] as String?)?.trim() ?? '';
          final name = rawName.isNotEmpty
              ? rawName
              : displayName.split(',').first.trim();
          if (name.isEmpty) continue;

          final dedupKey = '${name.toLowerCase()}_${lat.toStringAsFixed(4)}';
          if (!seenNames.add(dedupKey)) continue;

          final placeId = (item['place_id'] ?? '').toString();
          final distanceMeters = AppFormatters.calculateDistanceMeters(
            startLat: centerLat,
            startLng: centerLng,
            endLat: lat,
            endLng: lng,
          );

          results.add(
            BoardingHouse(
              id: 'osm_nom_$placeId',
              name: name,
              address: displayName.isNotEmpty
                  ? displayName
                  : (nearbySchoolLabel.isNotEmpty
                        ? '$nearbySchoolLabel, Philippines'
                        : 'Philippines'),
              latitude: lat,
              longitude: lng,
              nearbySchool: nearbySchoolLabel,
              distanceMeters: distanceMeters,
              roomType: _inferRoomType(name, const {}),
              genderPreference: _inferGenderPreference(name, const {}),
              availabilityStatus: 'Available',
              amenities: const [],
              description:
                  'Mapped student accommodation near ${nearbySchoolLabel.isNotEmpty ? nearbySchoolLabel : 'this area'} via OpenStreetMap.',
              googleMapsUrl:
                  'https://www.openstreetmap.org/?mlat=$lat&mlon=$lng#map=17/$lat/$lng',
              source: 'openstreetmap',
            ),
          );
        }
        if (results.length >= 10) break;
      } on SocketException {
        rethrow;
      } catch (_) {
        // Continue to next query term
      }
    }

    return results;
  }

  String _buildAddress(Map<String, dynamic> tags, String fallbackArea) {
    final full = (tags['addr:full'] as String?)?.trim() ?? '';
    if (full.isNotEmpty) return full;

    final parts = <String>[
      (tags['addr:housenumber'] as String?)?.trim() ?? '',
      (tags['addr:street'] as String?)?.trim() ?? '',
      (tags['addr:suburb'] as String?)?.trim() ??
          (tags['addr:barangay'] as String?)?.trim() ??
          '',
      (tags['addr:city'] as String?)?.trim() ??
          (tags['addr:municipality'] as String?)?.trim() ??
          '',
      (tags['addr:province'] as String?)?.trim() ?? '',
    ].where((p) => p.isNotEmpty).toList();

    if (parts.isNotEmpty) return parts.join(', ');
    if (fallbackArea.isNotEmpty) return '$fallbackArea, Philippines';
    return 'Philippines';
  }

  List<String> _extractAmenities(Map<String, dynamic> tags) {
    final amenities = <String>[];
    final internet = (tags['internet_access'] as String?)?.toLowerCase() ?? '';
    if (internet == 'wlan' || internet == 'yes' || internet == 'wifi') {
      amenities.add('Wi-Fi');
    }
    final ac = (tags['air_conditioning'] as String?)?.toLowerCase() ?? '';
    if (ac == 'yes') {
      amenities.add('Air Conditioning');
    }
    final parking = (tags['parking'] as String?)?.toLowerCase() ?? '';
    if (parking.isNotEmpty && parking != 'no') {
      amenities.add('Parking');
    }
    final laundry = (tags['laundry'] as String?)?.toLowerCase() ?? '';
    if (laundry == 'yes') {
      amenities.add('Laundry');
    }
    return amenities;
  }

  String _inferRoomType(String name, Map<String, dynamic> tags) {
    final lower = name.toLowerCase();
    if (lower.contains('bedspace')) return 'Bedspace';
    if (lower.contains('studio')) return 'Studio';
    if (lower.contains('solo')) return 'Solo Room';
    if (tags['building'] == 'dormitory' || lower.contains('dorm')) {
      return 'Shared Room';
    }
    return 'Shared Room';
  }

  String _inferGenderPreference(String name, Map<String, dynamic> tags) {
    final lower = name.toLowerCase();
    if (lower.contains('ladies') ||
        lower.contains('female') ||
        lower.contains('women') ||
        lower.contains('girls')) {
      return 'Female Only';
    }
    if (lower.contains('men\'s') ||
        lower.contains('mens ') ||
        lower.contains('male') ||
        lower.contains('boys')) {
      return 'Male Only';
    }
    return 'All Students';
  }
}
