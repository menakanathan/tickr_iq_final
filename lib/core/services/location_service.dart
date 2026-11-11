import 'dart:convert';
import 'dart:io';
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

class LocationService {
  Future<UserLocationData> getCurrentTaxLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled on this device.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied. Please enable them in settings.');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    String state = 'California';
    String city = 'Cupertino';
    String country = 'United States';

    try {
      final client = HttpClient();
      client.userAgent = 'TickrIQ/1.0';
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=${position.latitude}&lon=${position.longitude}&format=json',
      );
      final request = await client.getUrl(uri);
      final response = await request.close();

      if (response.statusCode == 200) {
        final responseBody = await response.transform(utf8.decoder).join();
        final data = jsonDecode(responseBody) as Map<String, dynamic>;
        final address = data['address'] as Map<String, dynamic>?;

        if (address != null) {
          state = address['state'] ?? address['region'] ?? state;
          city = address['city'] ?? address['town'] ?? address['village'] ?? address['county'] ?? city;
          country = address['country'] ?? country;
        }
      }
      client.close();
    } catch (_) {
      // Safe fallback
    }

    return UserLocationData(
      latitude: position.latitude,
      longitude: position.longitude,
      city: city,
      state: state,
      country: country,
      estimatedStateTaxRate: _lookupStateTaxRate(state),
    );
  }

  double _lookupStateTaxRate(String state) {
    const stateTaxRates = {
      'California': 13.3,
      'CA': 13.3,
      'New York': 10.9,
      'NY': 10.9,
      'New Jersey': 10.75,
      'NJ': 10.75,
      'Texas': 0.0,
      'TX': 0.0,
      'Florida': 0.0,
      'FL': 0.0,
      'Washington': 7.0,
      'WA': 7.0,
      'Illinois': 4.95,
      'IL': 4.95,
      'Massachusetts': 5.0,
      'MA': 5.0,
    };
    return stateTaxRates[state] ?? 5.0;
  }
}