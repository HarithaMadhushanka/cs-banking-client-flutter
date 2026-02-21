import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPickerScreen extends StatefulWidget {
  final LatLng initial;
  final LatLng? preselected;

  const MapPickerScreen({super.key, required this.initial, this.preselected});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  GoogleMapController? _controller;
  LatLng? _picked;

  @override
  void initState() {
    super.initState();
    _picked = widget.preselected;
  }

  Set<Marker> get _markers {
    final p = _picked;
    if (p == null) return {};
    return {
      Marker(
        markerId: const MarkerId('picked'),
        position: p,
        infoWindow: const InfoWindow(title: 'Login location'),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick login location'),
        actions: [
          TextButton(
            onPressed: picked == null
                ? null
                : () => Navigator.pop(context, picked),
            child: const Text('Done'),
          ),
        ],
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: widget.initial, zoom: 12),
        onMapCreated: (c) => _controller = c,
        zoomGesturesEnabled: true,

        markers: _markers,
        onTap: (latLng) {
          setState(() => _picked = latLng);
        },
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE7EEF6)),
            ),
            child: Text(
              picked == null
                  ? 'Tap the map to drop a pin.'
                  : 'Selected: ${picked.latitude.toStringAsFixed(5)}, ${picked.longitude.toStringAsFixed(5)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
