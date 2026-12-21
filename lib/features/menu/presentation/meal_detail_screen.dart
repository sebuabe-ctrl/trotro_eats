import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../cart/presentation/cart_controller.dart';
import '../domain/meal.dart';
import 'menu_providers.dart';
import '../../../l10n/app_localizations.dart';

class MealDetailScreen extends ConsumerWidget {
  const MealDetailScreen({
    super.key,
    required this.vendorId,
    required this.mealId,
    this.initial,
  });

  final String vendorId;
  final String mealId;

  /// The meal tapped on the menu, shown while the full meal loads, so
  /// that the Hero finds its partner on the first frame.
  final Meal? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(mealByIdProvider((vendorId, mealId)));
    final meal = loaded.isLoading && initial != null
        ? AsyncValue<Meal?>.data(initial)
        : loaded;
    return Scaffold(
      appBar: AppBar(title: const Text('Meal')),
      body: meal.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (m) {
          if (m == null) {
            return Center(child: Text('No meal with ID "$mealId".'));
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Hero(
                    tag: 'meal-${m.id}',
                    child: m.imageUrl == null
                        ? const Icon(Icons.rice_bowl, size: 120)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              m.imageUrl!,
                              height: 220,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                  Text(
                    m.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(m.description),
                  const SizedBox(height: 8),
                  Text('GHS ${m.price.toStringAsFixed(2)}'),
                  TextButton.icon(
                    icon: const Icon(Icons.storefront),
                    label: const Text('See vendor and reviews'),
                    onPressed: () => context.go('/menu/vendor/${m.vendorId}'),
                  ),
                  Text('${m.portionsLeft} portions left'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: m.isSoldOut
                        ? null
                        : () => ref.read(cartProvider.notifier).add(m),
                    child: Text(AppLocalizations.of(context).addToCart),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
