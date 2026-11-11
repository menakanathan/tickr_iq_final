import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/services/location_service.dart';

class LocationTaxMapCard extends StatefulWidget {
  final void Function(UserLocationData location)? onLocationUpdated;

  const LocationTaxMapCard({super.key, this.onLocationUpdated});

  @override
  State<LocationTaxMapCard> createState() => _LocationTaxMapCardState();
}

class _LocationTaxMapCardState extends State<LocationTaxMapCard> {
  final LocationService _locationService = LocationService();
  GoogleMapController? _mapController;

  bool _isLoading = false;
  UserLocationData? _currentLocation;
  Set<Marker> _markers = {};

  // Default initial camera position (e.g. Cupertino / Silicon Valley)
  static const CameraPosition _initialCamera = CameraPosition(
    target: LatLng(37.3349, -122.0090),
    zoom: 11,
  );

  Future<void> _detectLocation() async {
    setState(() => _isLoading = true);
    try {
      final loc = await _locationService.getCurrentTaxLocation();
      final target = LatLng(loc.latitude, loc.longitude);

      setState(() {
        _currentLocation = loc;
        _markers = {
          Marker(
            markerId: const MarkerId('user_tax_jurisdiction'),
            position: target,
            infoWindow: InfoWindow(
              title: '${loc.city}, ${loc.state}',
              snippet: 'Est. State Tax: ${loc.estimatedStateTaxRate}%',
            ),
          ),
        };
      });

      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(target: target, zoom: 12)),
      );

      widget.onLocationUpdated?.call(loc);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const brandGreen = Color(0xFF14532D);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Google Map Viewfinder (170px height)
          SizedBox(
            height: 170,
            child: GoogleMap(
              initialCameraPosition: _initialCamera,
              onMapCreated: (controller) => _mapController = controller,
              markers: _markers,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            ),
          ),

          // 2. Location Info & Auto-detect Action
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tax Jurisdiction',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentLocation != null
                              ? '${_currentLocation!.city}, ${_currentLocation!.state} (${_currentLocation!.country})'
                              : 'Location not set',
                          style: const TextStyle(color: Colors.black54, fontSize: 13),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _detectLocation,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.my_location, size: 16),
                      label: Text(_isLoading ? 'Locating...' : 'Detect GPS'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brandGreen,
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                    ),
                  ],
                ),
                if (_currentLocation != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F8F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Auto-applied State Capital Gains Bracket: ${_currentLocation!.estimatedStateTaxRate}%',
                      style: const TextStyle(color: brandGreen, fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}