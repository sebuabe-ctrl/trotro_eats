import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../menu/domain/meal.dart';
import '../../domain/cart_item.dart';

class CartCubit extends Cubit<List<CartItem>> {
  CartCubit() : super(const []);

  void add(Meal meal) {
    final index = state.indexWhere((i) => i.meal.id == meal.id);
    if (index == -1) {
      emit([...state, CartItem(meal: meal, quantity: 1)]);
      return;
    }
    if (state[index].quantity >= meal.portionsLeft) return;
    emit([
      for (final i in state)
        if (i.meal.id == meal.id) i.copyWith(quantity: i.quantity + 1) else i,
    ]);
  }

  void remove(Meal meal) {
    emit([
      for (final i in state)
        if (i.meal.id != meal.id) i
        else if (i.quantity > 1) i.copyWith(quantity: i.quantity - 1),
    ]);
  }

  double get total => state.fold(0, (sum, i) => sum + i.subtotal);

  int get count => state.fold(0, (sum, i) => sum + i.quantity);
}
