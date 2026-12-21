import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/result.dart';
import 'location_service.dart';

final vendorPinsProvider = StreamProvider<List<(String, String, LatLng)>>(
  (ref) => FirebaseFirestore.instance.collection('vendors').snapshots().map(
        (s) => [
          for (final d in s.docs)
            if (d.data()['lat'] != null)
              (
                d.id,
                d['name'] as String,
                LatLng(
                  (d['lat'] as num).toDouble(),
                  (d['lng'] as num).toDouble(),
                ),
              ),
        ],
      ),
);

class VendorMapScreen extends ConsumerStatefulWidget {
  const VendorMapScreen({super.key});

  @override
  ConsumerState<VendorMapScreen> createState() => _VendorMapState();
}

class _VendorMapState extends ConsumerState<VendorMapScreen> {
  final _map = MapController();
  LatLng? _me;

  Future<void> _findMe() async {
    try {
      final p = await ref.read(locationServiceProvider).current();
      final here = LatLng(p.latitude, p.longitude);
      setState(() => _me = here);
      _map.move(here, 17);
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pins = ref.watch(vendorPinsProvider).value ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('Vendors near you')),
      floatingActionButton: FloatingActionButton(
        onPressed: _findMe,
        child: const Icon(Icons.my_location),
      ),
      body: FlutterMap(
        mapController: _map,
        options: const MapOptions(
          initialCenter: LatLng(5.6050, -0.1860),
          initialZoom: 16,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.trotroeats.trotro_eats',
          ),
          MarkerLayer(
            markers: [
              for (final (id, name, point) in pins)
                Marker(
                  point: point,
                  width: 120,
                  height: 56,
                  child: GestureDetector(
                    onTap: () => context.go('/menu/vendor/$id'),
                    child: Column(
                      children: [
                        const Icon(Icons.storefront, size: 32),
                        Text(name, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ),
              if (_me != null)
                Marker(
                  point: _me!,
                  child: const Icon(Icons.person_pin_circle, size: 36),
                ),
            ],
          ),
          SimpleAttributionLayer.singleLink(
            text: '© OpenStreetMap contributors',
          ),
        ],
      ),
    );
  }
}
