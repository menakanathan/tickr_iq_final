// lib/core/services/location_tax_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class LocationTaxService {
  /// Detects the user's US state code (e.g., 'CA', 'NY', 'WA')
  static Future<String?> detectCurrentStateCode() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    // 1. Fetch current GPS position
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 10),
      ),
    );

    // 2. Reverse geocode via HTTP request (OSM Nominatim - free, no API key required)
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}&zoom=10&addressdetails=1',
      );

      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'TickrIQ/1.0 (finance-tax-app)',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final address = data['address'] as Map<String, dynamic>?;
        if (address != null) {
          final state = address['state'] as String?;
          final stateCode = address['ISO3166-2-lvl4'] as String?; // e.g. "US-CA"

          if (stateCode != null && stateCode.contains('-')) {
            return stateCode.split('-').last.toUpperCase();
          }

          return _normalizeStateCode(state);
        }
      }
    } catch (_) {
      // Fallback if network lookup times out
    }

    return null;
  }

  static String? _normalizeStateCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final clean = raw.trim().toUpperCase();
    if (clean.length == 2) return clean;

    const stateMap = {
      'CALIFORNIA': 'CA',
      'NEW YORK': 'NY',
      'WASHINGTON': 'WA',
      'TEXAS': 'TX',
      'FLORIDA': 'FL',
      'MASSACHUSETTS': 'MA',
      'NEW JERSEY': 'NJ',
      'ILLINOIS': 'IL',
      'PENNSYLVANIA': 'PA',
      'COLORADO': 'CO',
      'ARIZONA': 'AZ',
      'NEVADA': 'NV',
      'OREGON': 'OR',
      'VIRGINIA': 'VA',
    };

    return stateMap[clean] ?? clean;
  }
}