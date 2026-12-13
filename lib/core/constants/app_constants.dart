/// Brand, Philippine localization, and filter constants for StayFinder.
abstract final class AppConstants {
  static const String appName = 'StayFinder';
  static const String tagline = 'Find Your Place, Feel at Home.';
  static const String currencySymbol = '₱';

  // Standard states & copy
  static const String noSearchResultsMessage =
      'No boarding houses found. Try changing your filters.';
  static const String noFavoritesMessage =
      'You have no saved boarding houses yet. Tap the heart icon on any listing to save it here.';
  static const String noInternetMessage =
      'No internet connection. Please check your connection and try again.';
  static const String locationRationaleTitle = 'Allow Location Access';
  static const String locationRationaleBody =
      'StayFinder uses your location to find nearby boarding houses and calculate accurate distances to your school or university.';

  // Approved amenity tags
  static const List<String> amenities = [
    'Wi-Fi',
    'Air Conditioning',
    'Laundry',
    'Parking',
    'Study Area',
    'Water Supply',
  ];

  // Room types
  static const List<String> roomTypes = [
    'Bedspace',
    'Shared Room',
    'Solo Room',
    'Studio',
  ];

  // Gender accommodation preferences
  static const List<String> genderPreferences = [
    'All Students',
    'Female Only',
    'Male Only',
  ];

  // Availability statuses
  static const List<String> availabilityOptions = [
    'Available',
    'Limited Slots',
    'Full',
  ];

  // Price filter bounds (PHP / month)
  static const double minMonthlyRent = 1500;
  static const double maxMonthlyRent = 25000;

  // Distance filter bounds (km)
  static const double maxDistanceKm = 15;

  // Default map center (Philippines overview)
  static const double philippinesCenterLat = 12.8797;
  static const double philippinesCenterLng = 121.7740;
  static const double philippinesOverviewZoom = 5.8;
  static const double citySearchZoom = 14.0;

  /// Major Philippine university & student hub anchors for quick search.
  static const List<PhilippineHub> philippineStudentHubs = [
    PhilippineHub(
      name: 'University Belt, Manila',
      city: 'Manila',
      latitude: 14.6042,
      longitude: 120.9886,
    ),
    PhilippineHub(
      name: 'UP Diliman / Katipunan, QC',
      city: 'Quezon City',
      latitude: 14.6538,
      longitude: 121.0685,
    ),
    PhilippineHub(
      name: 'Cebu City University District',
      city: 'Cebu City',
      latitude: 10.3157,
      longitude: 123.8854,
    ),
    PhilippineHub(
      name: 'Davao City (AdDU / UM)',
      city: 'Davao City',
      latitude: 7.0731,
      longitude: 125.6128,
    ),
    PhilippineHub(
      name: 'Iloilo City (UPV / CPU)',
      city: 'Iloilo City',
      latitude: 10.7202,
      longitude: 122.5621,
    ),
    PhilippineHub(
      name: 'Baguio City (SLU / UB)',
      city: 'Baguio City',
      latitude: 16.4150,
      longitude: 120.5960,
    ),
    PhilippineHub(
      name: 'Cagayan de Oro (XU / USTP)',
      city: 'Cagayan de Oro',
      latitude: 8.4822,
      longitude: 124.6472,
    ),
    PhilippineHub(
      name: 'Zamboanga City (WMSU / AdZU)',
      city: 'Zamboanga City',
      latitude: 6.9135,
      longitude: 122.0616,
    ),
  ];
}

class PhilippineHub {
  const PhilippineHub({
    required this.name,
    required this.city,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String city;
  final double latitude;
  final double longitude;
}
