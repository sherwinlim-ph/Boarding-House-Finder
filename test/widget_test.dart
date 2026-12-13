import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boarding_house_finder/app.dart';
import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/core/utils/formatters.dart';
import 'package:boarding_house_finder/features/listings/models/boarding_house.dart';
import 'package:boarding_house_finder/features/listings/models/listing_filter.dart';

void main() {
  group('AppFormatters', () {
    test('formats Philippine Peso amounts cleanly', () {
      expect(AppFormatters.formatPeso(4500), '₱4,500');
      expect(AppFormatters.formatPeso(12500, perMonth: true), '₱12,500/mo');
      expect(AppFormatters.formatPeso(null), 'Contact for rate');
    });

    test('formats meters and kilometers cleanly', () {
      expect(AppFormatters.formatDistance(450), '450 m');
      expect(AppFormatters.formatDistance(1500), '1.5 km');
      expect(AppFormatters.formatDistance(1230), '1.2 km');
    });

    test('formats dates as DD/MM/YYYY', () {
      expect(AppFormatters.formatDate(DateTime(2026, 12, 13)), '13/12/2026');
    });
  });

  group('ListingFilter', () {
    const sample = BoardingHouse(
      id: 'place_1',
      name: 'Sampaguita Student Dorm',
      address: 'Espana Blvd, Manila',
      latitude: 14.609,
      longitude: 120.990,
      monthlyRent: 4800,
      nearbySchool: 'UST',
      distanceMeters: 600,
      roomType: 'Shared Room',
      genderPreference: 'Female Only',
      availabilityStatus: 'Available',
      amenities: ['Wi-Fi', 'Study Area', 'Water Supply'],
    );

    test('matches when listing satisfies price, room type, and amenities', () {
      const filter = ListingFilter(
        minPrice: 3000,
        maxPrice: 6000,
        maxDistanceKm: 2,
        roomTypes: {'Shared Room'},
        amenities: {'Wi-Fi', 'Study Area'},
        availability: 'Available',
        genderPreference: 'Female Only',
      );
      expect(filter.matches(sample), isTrue);
    });

    test('rejects listing exceeding budget or missing required amenity', () {
      const overBudget = ListingFilter(maxPrice: 4000);
      const missingAc = ListingFilter(amenities: {'Air Conditioning'});
      expect(overBudget.matches(sample), isFalse);
      expect(missingAc.matches(sample), isFalse);
    });
  });

  testWidgets('StayFinder renders splash then onboarding cleanly', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const BoardingHouseFinderApp(
        splashDuration: Duration(milliseconds: 50),
      ),
    );

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.tagline), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpAndSettle();

    expect(find.text('Find a Boarding House'), findsOneWidget);
    expect(find.text('Sign In to Student Account'), findsOneWidget);
  });
}
