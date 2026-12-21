import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/presentation/auth_controller.dart';
import 'review_providers.dart';

class VendorScreen extends ConsumerStatefulWidget {
  const VendorScreen({super.key, required this.vendorId});

  final String vendorId;

  @override
  ConsumerState<VendorScreen> createState() => _VendorScreenState();
}

class _VendorScreenState extends ConsumerState<VendorScreen> {
  final _comment = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final uid = ref.read(authStateProvider).value!.uid;
    await addReview(
      vendorId: widget.vendorId,
      customerId: uid,
      rating: _rating,
      comment: _comment.text.trim(),
    );
    _comment.clear();
  }

  @override
  Widget build(BuildContext context) {
    final reviews = ref.watch(reviewsProvider(widget.vendorId));
    return Scaffold(
      appBar: AppBar(title: const Text('Vendor reviews')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  icon: Icon(star <= _rating ? Icons.star : Icons.star_border),
                  onPressed: () => setState(() => _rating = star),
                ),
            ],
          ),
          TextField(
            controller: _comment,
            decoration: const InputDecoration(labelText: 'Your comment'),
          ),
          FilledButton(onPressed: _submit, child: const Text('Post review')),
          const Divider(),
          ...reviews.when(
            loading: () => [const LinearProgressIndicator()],
            error: (e, _) => [Text('$e')],
            data: (list) => [
              for (final r in list)
                ListTile(
                  leading: Text('${r.rating}/5'),
                  title: Text(r.comment),
                  trailing: r.pending
                      ? const Icon(Icons.schedule, size: 18)
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
