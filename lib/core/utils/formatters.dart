import 'dart:math' as math;

import 'package:boarding_house_finder/core/constants/app_constants.dart';

/// Formatting & geographic utilities adhering to PH StayFinder standards.
abstract final class AppFormatters {
  /// Formats rent in Philippine Pesos (e.g., ₱4,500 or ₱4,500/mo).
  static String formatPeso(num? amount, {bool perMonth = false}) {
    if (amount == null || amount <= 0) {
      return 'Contact for rate';
    }
    final rounded = amount.round();
    final digits = rounded.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    final formatted = '${AppConstants.currencySymbol}$buffer';
    return perMonth ? '$formatted/mo' : formatted;
  }

  /// Formats distance in meters (m) below 1 km, otherwise kilometers (km).
  static String formatDistance(double? meters) {
    if (meters == null || meters < 0) return 'Distance unavailable';
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    final km = meters / 1000;
    return '${km.toStringAsFixed(km >= 10 ? 0 : 1)} km';
  }

  /// Formats date as DD/MM/YYYY (e.g., 13/12/2026).
  static String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  /// Calculates straight-line Haversine distance in meters.
  static double calculateDistanceMeters({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    const earthRadiusMeters = 6371000.0;
    final dLat = _toRadians(endLat - startLat);
    final dLng = _toRadians(endLng - startLng);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(startLat)) *
            math.cos(_toRadians(endLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
}
