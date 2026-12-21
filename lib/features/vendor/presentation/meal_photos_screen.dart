import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/photo_uploader.dart';

class MealPhotosScreen extends ConsumerStatefulWidget {
  const MealPhotosScreen({super.key});

  @override
  ConsumerState<MealPhotosScreen> createState() => _MealPhotosState();
}

class _MealPhotosState extends ConsumerState<MealPhotosScreen> {
  final _uploader = PhotoUploader();
  final _progress = <String, double>{};

  Future<void> _choose(String vendorId, String mealId) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: const Text('Take a photo'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    );
    if (source == null) return;
    final file = await _uploader.pick(source);
    if (file == null) return;
    final stream = _uploader.upload(
      file: file,
      vendorId: vendorId,
      mealId: mealId,
    );
    await for (final p in stream) {
      setState(() => _progress[mealId] = p);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vendorId = ref.watch(authStateProvider).value!.vendorId!;
    return Scaffold(
      appBar: AppBar(title: const Text('Meal photos')),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('vendors/$vendorId/meals')
            .snapshots(),
        builder: (context, snap) {
          final docs = snap.data?.docs ?? [];
          return ListView(
            children: [
              for (final d in docs)
                ListTile(
                  leading: d.data()['imageUrl'] == null
                      ? const Icon(Icons.image_not_supported)
                      : Image.network(d['imageUrl'] as String, width: 56),
                  title: Text(d['name'] as String),
                  subtitle: _progress[d.id] == null || _progress[d.id] == 1
                      ? null
                      : LinearProgressIndicator(value: _progress[d.id]),
                  onTap: () => _choose(vendorId, d.id),
                ),
            ],
          );
        },
      ),
    );
  }
}
