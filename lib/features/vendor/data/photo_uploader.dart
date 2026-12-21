import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class PhotoUploader {
  final _picker = ImagePicker();

  Future<XFile?> pick(ImageSource source) {
    return _picker.pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 80,
    );
  }

  Stream<double> upload({
    required XFile file,
    required String vendorId,
    required String mealId,
  }) async* {
    final ref = FirebaseStorage.instance.ref('meals/$vendorId/$mealId.jpg');
    final task = ref.putFile(
      File(file.path),
      SettableMetadata(contentType: 'image/jpeg'),
    );
    await for (final snap in task.snapshotEvents) {
      if (snap.totalBytes > 0) yield snap.bytesTransferred / snap.totalBytes;
      if (snap.state == TaskState.success) break;
    }
    final url = await ref.getDownloadURL();
    await FirebaseFirestore.instance
        .doc('vendors/$vendorId/meals/$mealId')
        .update({'imageUrl': url});
    yield 1;
  }
}
