import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../cart/presentation/cart_controller.dart';
import '../domain/meal.dart';
import 'meal_list_controller.dart';
import 'meal_skeleton.dart';
import '../../../l10n/app_localizations.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  static const _categories = ['Rice', 'Local', 'Snacks', 'Drinks', 'Breakfast'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(mealListProvider);
    final controller = ref.read(mealListProvider.notifier);
    final count = ref.watch(cartCountProvider);
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.menuTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () => context.go('/menu/map'),
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            onPressed: () => context.push('/cart'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search meals',
              ),
              onSubmitted: (text) =>
                  controller.setFilters(category: list.category, search: text),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final c in _categories)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(c),
                      selected: list.category == c,
                      onSelected: (on) =>
                          controller.setFilters(category: on ? c : null),
                    ),
                  ),
              ],
            ),
          ),
          if (list.error != null)
            ListTile(
              title: Text(list.error!),
              trailing: TextButton(
                onPressed: controller.loadMore,
                child: const Text('Retry'),
              ),
            ),
          Expanded(
            child: list.loading && list.meals.isEmpty
                ? const MealSkeletonList()
                : NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      if (n.metrics.extentAfter < 200) controller.loadMore();
                      return false;
                    },
                    child: ListView.builder(
                      itemCount: list.meals.length + 1,
                      itemBuilder: (context, i) {
                        if (i < list.meals.length) {
                          return _MealTile(meal: list.meals[i]);
                        }
                        if (list.loading) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return list.meals.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(child: Text('No meals found.')),
                              )
                            : const SizedBox(height: 24);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MealTile extends ConsumerWidget {
  const _MealTile({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final price = 'GHS ${meal.price.toStringAsFixed(2)}';
    return ListTile(
      leading: Hero(
        tag: 'meal-${meal.id}',
        child: meal.imageUrl == null
            ? const CircleAvatar(child: Icon(Icons.restaurant))
            : CircleAvatar(
                backgroundImage: ResizeImage(
                  NetworkImage(meal.imageUrl!),
                  width: 120,
                ),
              ),
      ),
      title: Text(meal.name),
      subtitle: Text(meal.isSoldOut ? 'Sold out' : price),
      onTap: () => context.go(
        '/menu/meal/${meal.vendorId}/${meal.id}',
        extra: meal,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.add_circle_outline),
        onPressed: meal.isSoldOut
            ? null
            : () => ref.read(cartProvider.notifier).add(meal),
      ),
    );
  }
}
