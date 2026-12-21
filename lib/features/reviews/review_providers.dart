import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Review {
  const Review(this.rating, this.comment, {this.pending = false});
  final int rating;
  final String comment;
  final bool pending;
}

final reviewsProvider = StreamProvider.family<List<Review>, String>(
  (ref, vendorId) => FirebaseFirestore.instance
      .collection('vendors/$vendorId/reviews')
      .snapshots(includeMetadataChanges: true)
      .map(
        (s) => [
          for (final d in s.docs)
            Review(
              d['rating'] as int,
              d['comment'] as String,
              pending: d.metadata.hasPendingWrites,
            ),
        ],
      ),
);

Future<void> addReview({
  required String vendorId,
  required String customerId,
  required int rating,
  required String comment,
}) {
  return FirebaseFirestore.instance
      .collection('vendors/$vendorId/reviews')
      .add({
    'customerId': customerId,
    'rating': rating,
    'comment': comment,
    'createdAt': FieldValue.serverTimestamp(),
  });
}
