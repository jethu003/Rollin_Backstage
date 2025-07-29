import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';

class LocationPickerDialog extends StatefulWidget {
  const LocationPickerDialog({super.key});

  @override
  State<LocationPickerDialog> createState() => _LocationPickerDialogState();
}

class _LocationPickerDialogState extends State<LocationPickerDialog> {
  GoogleMapController? _controller;
  LatLng? selectedLatLng;
  bool loading = false;

  void _onMapTap(LatLng latLng) async {
    setState(() {
      selectedLatLng = latLng;
      loading = true;
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final data = {
          'location': _buildFullAddress(place),
          'street': place.street ?? place.thoroughfare ?? '',
          'landmark': place.subLocality ?? '',
          'city': place.locality ?? '',
          'state': place.administrativeArea ?? '',
          'pin': int.tryParse(place.postalCode ?? '0') ?? 0,
          'latlng': {'lat': latLng.latitude, 'lng': latLng.longitude},
        };
        Navigator.pop(context, data);
      } else {
        _showError('No address found for this location');
      }
    } catch (e) {
      _showError('Failed to get location details');
      print('Geocoding error: $e');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  String _buildFullAddress(Placemark place) {
    return [
      place.street,
      place.subLocality,
      place.locality,
      place.administrativeArea,
      place.postalCode,
      place.country,
    ].where((part) => part != null && part.isNotEmpty).join(', ');
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(8),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: const Text('Pick Location'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Expanded(
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: const CameraPosition(
                      target: LatLng(9.9312, 76.2673),
                      zoom: 12.0,
                    ),
                    onTap: _onMapTap,
                    markers: selectedLatLng != null
                        ? {
                            Marker(
                              markerId: const MarkerId("selected"),
                              position: selectedLatLng!,
                            )
                          }
                        : {},
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                  ),
                  if (loading)
                    const Center(child: CircularProgressIndicator()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}