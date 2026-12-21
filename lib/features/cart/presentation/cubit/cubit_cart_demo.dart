import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../menu/data/fake_menu_repository.dart';
import '../../../menu/domain/meal.dart';
import '../../domain/cart_item.dart';
import 'cart_cubit.dart';

class CubitCartDemo extends StatelessWidget {
  const CubitCartDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CartCubit(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Cart with Cubit')),
        body: FutureBuilder<Result<List<Meal>>>(
          future: FakeMenuRepository().fetchMeals(),
          builder: (context, snapshot) {
            final result = snapshot.data;
            final meals =
                result is Success<List<Meal>> ? result.value : const <Meal>[];
            return ListView(
              children: [
                for (final meal in meals)
                  ListTile(
                    title: Text(meal.name),
                    trailing: IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: meal.isSoldOut
                          ? null
                          : () => context.read<CartCubit>().add(meal),
                    ),
                  ),
              ],
            );
          },
        ),
        bottomNavigationBar: BlocBuilder<CartCubit, List<CartItem>>(
          builder: (context, items) {
            final total = context.read<CartCubit>().total;
            final count = context.read<CartCubit>().count;
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '$count meals, GHS ${total.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          },
        ),
      ),
    );
  }
}
