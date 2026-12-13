import 'package:flutter/foundation.dart';

import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';

/// Represents either a single boarding house pin or a spatial cluster of nearby pins.
class MapPinCluster {
  const MapPinCluster({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.listings,
  });

  final String id;
  final double latitude;
  final double longitude;
  final List<BoardingHouse> listings;

  bool get isCluster => listings.length > 1;
}

/// MVVM ViewModel for OpenStreetMap camera zoom, selection, and pin clustering.
class MapViewModel extends ChangeNotifier {
  String? _selectedListingId;
  double _currentZoom = AppConstants.citySearchZoom;
  bool _locationPermissionDenied = false;
  bool _mapMoved = false;

  String? get selectedListingId => _selectedListingId;
  double get currentZoom => _currentZoom;
  bool get locationPermissionDenied => _locationPermissionDenied;
  bool get mapMoved => _mapMoved;

  void selectListing(String? listingId) {
    if (_selectedListingId == listingId) return;
    _selectedListingId = listingId;
    notifyListeners();
  }

  void updateZoom(double zoom) {
    final crossedClusterThreshold =
        (_currentZoom < 12.0 && zoom >= 12.0) ||
        (_currentZoom >= 12.0 && zoom < 12.0);
    _currentZoom = zoom;
    if (crossedClusterThreshold) {
      notifyListeners();
    }
  }

  void setMapMoved(bool moved) {
    if (_mapMoved != moved) {
      _mapMoved = moved;
      notifyListeners();
    }
  }

  void setLocationPermissionDenied(bool denied) {
    if (_locationPermissionDenied != denied) {
      _locationPermissionDenied = denied;
      notifyListeners();
    }
  }

  List<BoardingHouse>? _lastClusterSource;
  int _lastZoomBucket = -1;
  List<MapPinCluster> _cachedClusters = const [];

  int get _zoomBucket => _currentZoom >= 12.0
      ? 2
      : (_currentZoom < 8.0 ? 0 : 1);

  /// Groups nearby pins into clusters when zoomed out (< 12.0),
  /// otherwise shows individual Green / Orange / Red markers.
  List<MapPinCluster> buildClusters(List<BoardingHouse> listings) {
    if (listings.isEmpty) return const [];
    final bucket = _zoomBucket;
    if (identical(_lastClusterSource, listings) && _lastZoomBucket == bucket) {
      return _cachedClusters;
    }

    late final List<MapPinCluster> computed;
    if (_currentZoom >= 12.0) {
      computed = listings
          .map(
            (item) => MapPinCluster(
              id: item.id,
              latitude: item.latitude,
              longitude: item.longitude,
              listings: [item],
            ),
          )
          .toList(growable: false);
    } else {
      final cellSize = _currentZoom < 8.0 ? 0.5 : 0.08;
      final buckets = <String, List<BoardingHouse>>{};

      for (final item in listings) {
        final latKey = (item.latitude / cellSize).floor();
        final lngKey = (item.longitude / cellSize).floor();
        final key = '${latKey}_$lngKey';
        buckets.putIfAbsent(key, () => []).add(item);
      }

      computed = buckets.entries.map((entry) {
        final group = entry.value;
        final avgLat =
            group.map((e) => e.latitude).reduce((a, b) => a + b) / group.length;
        final avgLng =
            group.map((e) => e.longitude).reduce((a, b) => a + b) / group.length;
        return MapPinCluster(
          id: 'cluster_${entry.key}',
          latitude: avgLat,
          longitude: avgLng,
          listings: group,
        );
      }).toList(growable: false);
    }

    _lastClusterSource = listings;
    _lastZoomBucket = bucket;
    _cachedClusters = computed;
    return computed;
  }
}
