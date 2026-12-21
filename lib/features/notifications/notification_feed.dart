import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/presentation/auth_controller.dart';

typedef NotificationDoc = QueryDocumentSnapshot<Map<String, dynamic>>;

final unreadNotificationsProvider = StreamProvider<List<NotificationDoc>>(
  (ref) {
    final uid = ref.watch(authStateProvider).value?.uid;
    if (uid == null) return const Stream.empty();
    return FirebaseFirestore.instance
        .collection('users/$uid/notifications')
        .where('read', isEqualTo: false)
        .snapshots()
        .map((s) => s.docs);
  },
);

