import 'package:boarding_house_finder/core/constants/app_constants.dart';

/// A student review for a boarding house.
class BoardingHouseReview {
  const BoardingHouseReview({
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.date,
    this.authorPhotoUrl,
  });

  final String authorName;
  final double rating;
  final String comment;
  final DateTime date;
  final String? authorPhotoUrl;

  factory BoardingHouseReview.fromMap(Map<String, dynamic> map) {
    DateTime parsedDate = DateTime.now();
    final rawDate = map['date'];
    if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else if (rawDate is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(rawDate);
    }
    return BoardingHouseReview(
      authorName: (map['authorName'] as String?)?.trim().isNotEmpty == true
          ? map['authorName'] as String
          : 'Student Reviewer',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      comment: (map['comment'] as String?) ?? '',
      date: parsedDate,
      authorPhotoUrl: map['authorPhotoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'authorName': authorName,
    'rating': rating,
    'comment': comment,
    'date': date.toIso8601String(),
    'authorPhotoUrl': authorPhotoUrl,
  };
}

/// Core boarding house entity hydrated from Google Places API and/or Firestore.
class BoardingHouse {
  const BoardingHouse({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.monthlyRent,
    this.nearbySchool = '',
    this.distanceMeters,
    this.roomType = 'Shared Room',
    this.genderPreference = 'All Students',
    this.availabilityStatus = 'Available',
    this.amenities = const [],
    this.rating = 0,
    this.reviewCount = 0,
    this.reviews = const [],
    this.photoUrls = const [],
    this.description = '',
    this.ownerName = '',
    this.ownerPhone = '',
    this.ownerEmail = '',
    this.googleMapsUrl = '',
    this.source = 'google_places',
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double? monthlyRent;
  final String nearbySchool;
  final double? distanceMeters;
  final String roomType;
  final String genderPreference;
  final String availabilityStatus;
  final List<String> amenities;
  final double rating;
  final int reviewCount;
  final List<BoardingHouseReview> reviews;
  final List<String> photoUrls;
  final String description;
  final String ownerName;
  final String ownerPhone;
  final String ownerEmail;
  final String googleMapsUrl;
  final String source;
  final bool isFeatured;

  double? get distanceKm =>
      distanceMeters != null ? distanceMeters! / 1000.0 : null;

  bool get isAvailable => availabilityStatus != 'Full';

  BoardingHouse copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    double? monthlyRent,
    String? nearbySchool,
    double? distanceMeters,
    String? roomType,
    String? genderPreference,
    String? availabilityStatus,
    List<String>? amenities,
    double? rating,
    int? reviewCount,
    List<BoardingHouseReview>? reviews,
    List<String>? photoUrls,
    String? description,
    String? ownerName,
    String? ownerPhone,
    String? ownerEmail,
    String? googleMapsUrl,
    String? source,
    bool? isFeatured,
  }) {
    return BoardingHouse(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      nearbySchool: nearbySchool ?? this.nearbySchool,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      roomType: roomType ?? this.roomType,
      genderPreference: genderPreference ?? this.genderPreference,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      amenities: amenities ?? this.amenities,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      reviews: reviews ?? this.reviews,
      photoUrls: photoUrls ?? this.photoUrls,
      description: description ?? this.description,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      googleMapsUrl: googleMapsUrl ?? this.googleMapsUrl,
      source: source ?? this.source,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }

  /// Merges Firestore rental details (rent, room type, amenities, owner contact)
  /// onto a live Google Places listing.
  BoardingHouse mergeWithFirestore(BoardingHouse firestoreRecord) {
    return copyWith(
      monthlyRent: firestoreRecord.monthlyRent ?? monthlyRent,
      nearbySchool: firestoreRecord.nearbySchool.isNotEmpty
          ? firestoreRecord.nearbySchool
          : nearbySchool,
      roomType: firestoreRecord.roomType.isNotEmpty
          ? firestoreRecord.roomType
          : roomType,
      genderPreference: firestoreRecord.genderPreference.isNotEmpty
          ? firestoreRecord.genderPreference
          : genderPreference,
      availabilityStatus: firestoreRecord.availabilityStatus.isNotEmpty
          ? firestoreRecord.availabilityStatus
          : availabilityStatus,
      amenities: firestoreRecord.amenities.isNotEmpty
          ? firestoreRecord.amenities
          : amenities,
      description: firestoreRecord.description.isNotEmpty
          ? firestoreRecord.description
          : description,
      ownerName: firestoreRecord.ownerName.isNotEmpty
          ? firestoreRecord.ownerName
          : ownerName,
      ownerPhone: firestoreRecord.ownerPhone.isNotEmpty
          ? firestoreRecord.ownerPhone
          : ownerPhone,
      ownerEmail: firestoreRecord.ownerEmail.isNotEmpty
          ? firestoreRecord.ownerEmail
          : ownerEmail,
      photoUrls: photoUrls.isNotEmpty ? photoUrls : firestoreRecord.photoUrls,
      isFeatured: firestoreRecord.isFeatured || isFeatured,
      source: 'merged',
    );
  }

  factory BoardingHouse.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawAmenities = (map['amenities'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((a) => AppConstants.amenities.contains(a) || a.isNotEmpty)
            .toList() ??
        const <String>[];
    final rawPhotos = (map['photoUrls'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList() ??
        const <String>[];
    final rawReviews = (map['reviews'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(BoardingHouseReview.fromMap)
            .toList() ??
        const <BoardingHouseReview>[];

    return BoardingHouse(
      id: id ?? (map['id'] as String? ?? ''),
      name: (map['name'] as String?) ?? 'Boarding House',
      address: (map['address'] as String?) ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      monthlyRent: (map['monthlyRent'] as num?)?.toDouble(),
      nearbySchool: (map['nearbySchool'] as String?) ?? '',
      distanceMeters: (map['distanceMeters'] as num?)?.toDouble(),
      roomType: (map['roomType'] as String?) ?? 'Shared Room',
      genderPreference: (map['genderPreference'] as String?) ?? 'All Students',
      availabilityStatus: (map['availabilityStatus'] as String?) ?? 'Available',
      amenities: rawAmenities,
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? rawReviews.length,
      reviews: rawReviews,
      photoUrls: rawPhotos,
      description: (map['description'] as String?) ?? '',
      ownerName: (map['ownerName'] as String?) ?? '',
      ownerPhone: (map['ownerPhone'] as String?) ?? '',
      ownerEmail: (map['ownerEmail'] as String?) ?? '',
      googleMapsUrl: (map['googleMapsUrl'] as String?) ?? '',
      source: (map['source'] as String?) ?? 'firestore',
      isFeatured: (map['isFeatured'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'monthlyRent': monthlyRent,
    'nearbySchool': nearbySchool,
    'distanceMeters': distanceMeters,
    'roomType': roomType,
    'genderPreference': genderPreference,
    'availabilityStatus': availabilityStatus,
    'amenities': amenities,
    'rating': rating,
    'reviewCount': reviewCount,
    'reviews': reviews.map((r) => r.toMap()).toList(),
    'photoUrls': photoUrls,
    'description': description,
    'ownerName': ownerName,
    'ownerPhone': ownerPhone,
    'ownerEmail': ownerEmail,
    'googleMapsUrl': googleMapsUrl,
    'source': source,
    'isFeatured': isFeatured,
  };
}
