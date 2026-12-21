import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/local_db.dart';
import '../../menu/domain/meal.dart';
import '../domain/cart_item.dart';

class CartController extends Notifier<List<CartItem>> {
  LocalDb get _db => ref.read(localDbProvider);

  @override
  List<CartItem> build() {
    _load();
    return [];
  }

  Future<void> _load() async {
    final rows = await _db.select(_db.cartLines).get();
    // The provider may have been disposed while we waited.
    if (!ref.mounted) return;
    // If the student already added something while we were loading,
    // keep their newer cart instead of the saved one.
    if (state.isNotEmpty) return;
    state = [
      for (final r in rows)
        CartItem(
          meal: Meal(
            id: r.mealId,
            vendorId: r.vendorId,
            name: r.name,
            description: '',
            price: r.price,
            category: 'Other',
            portionsLeft: r.portionsLeft,
          ),
          quantity: r.quantity,
        ),
    ];
  }

  Future<void> _save() async {
    // Read the cart and database now: ref cannot be used after the
    // provider is gone.
    final db = _db;
    final items = state;
    await db.transaction(() async {
      await db.delete(db.cartLines).go();
      await db.batch((b) {
        b.insertAll(db.cartLines, [
          for (final i in items)
            CartLinesCompanion.insert(
              mealId: i.meal.id,
              vendorId: i.meal.vendorId,
              name: i.meal.name,
              price: i.meal.price,
              portionsLeft: i.meal.portionsLeft,
              quantity: i.quantity,
            ),
        ]);
      });
    });
  }

  void add(Meal meal) {
    if (state.isNotEmpty && state.first.meal.vendorId != meal.vendorId) {
      return;
    }
    final index = state.indexWhere((i) => i.meal.id == meal.id);
    if (index == -1) {
      state = [...state, CartItem(meal: meal, quantity: 1)];
    } else if (state[index].quantity < meal.portionsLeft) {
      state = [
        for (final i in state)
          if (i.meal.id == meal.id)
            i.copyWith(quantity: i.quantity + 1)
          else
            i,
      ];
    }
    _save();
  }

  void remove(Meal meal) {
    state = [
      for (final i in state)
        if (i.meal.id != meal.id) i
        else if (i.quantity > 1) i.copyWith(quantity: i.quantity - 1),
    ];
    _save();
  }

  void clear() {
    state = [];
    _save();
  }
}

final cartProvider = NotifierProvider<CartController, List<CartItem>>(
  CartController.new,
);

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (sum, item) => sum + item.subtotal);
});

final cartCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (sum, item) => sum + item.quantity);
});
