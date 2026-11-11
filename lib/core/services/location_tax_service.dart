// lib/core/services/location_tax_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class UserLocationData {
  final double latitude;
  final double longitude;
  final String city;
  final String state;
  final String country;
  final double estimatedStateTaxRate;

  const UserLocationData({
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.state,
    required this.country,
    required this.estimatedStateTaxRate,
  });
}

class LocationTaxService {
  /// Detects the user's US state code (e.g. 'CA')
  static Future<String?> detectCurrentStateCode() async {
    final location = await getCurrentTaxLocation();
    return location.state;
  }

  /// Full location resolution with coordinates and tax rate for the map card
  static Future<UserLocationData> getCurrentTaxLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return _fallbackLocation();

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return _fallbackLocation();
    }
    if (permission == LocationPermission.deniedForever) return _fallbackLocation();

    Position? position;
    try {
      position = await Geolocator.getLastKnownPosition();
      position ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
        ),
      );
    } catch (_) {}

    if (position == null) return _fallbackLocation();

    String state = 'CA';
    String city = 'Cupertino';
    String country = 'United States';

    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}&zoom=10&addressdetails=1',
      );
      final response = await http.get(uri, headers: {'User-Agent': 'TickrIQ/1.0'});

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final address = data['address'] as Map<String, dynamic>?;
        if (address != null) {
          final stateName = address['state'] as String?;
          final stateCode = address['ISO3166-2-lvl4'] as String?;
          if (stateCode != null && stateCode.contains('-')) {
            state = stateCode.split('-').last.toUpperCase();
          } else if (stateName != null) {
            state = _normalizeStateCode(stateName) ?? 'CA';
          }
          city = address['city'] ?? address['town'] ?? address['county'] ?? city;
          country = address['country'] ?? country;
        }
      }
    } catch (_) {}

    return UserLocationData(
      latitude: position.latitude,
      longitude: position.longitude,
      city: city,
      state: state,
      country: country,
      estimatedStateTaxRate: lookupStateTaxRate(state),
    );
  }

  static UserLocationData _fallbackLocation() {
    return const UserLocationData(
      latitude: 37.3349,
      longitude: -122.0090,
      city: 'Cupertino',
      state: 'CA',
      country: 'United States',
      estimatedStateTaxRate: 13.3,
    );
  }

  static double lookupStateTaxRate(String state) {
    const stateTaxRates = {
      'CA': 13.3,
      'NY': 10.9,
      'NJ': 10.75,
      'TX': 0.0,
      'FL': 0.0,
      'WA': 7.0,
      'IL': 4.95,
      'MA': 5.0,
    };
    return stateTaxRates[state.toUpperCase()] ?? 5.0;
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