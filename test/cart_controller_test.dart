import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trotro_eats/core/local/local_db.dart';
import 'package:trotro_eats/features/cart/presentation/cart_controller.dart';
import 'package:trotro_eats/features/menu/domain/meal.dart';

const kelewele = Meal(
  id: 'm6',
  vendorId: 'v1',
  name: 'Kelewele',
  description: '',
  price: 15,
  category: 'Snacks',
  portionsLeft: 2,
);

const banku = Meal(
  id: 'm9',
  vendorId: 'v2',
  name: 'Banku and Tilapia',
  description: '',
  price: 55,
  category: 'Local',
  portionsLeft: 10,
);

void main() {
  // Every test opens its own in-memory database on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        localDbProvider.overrideWithValue(
          LocalDb(NativeDatabase.memory()),
        ),
      ],
    );
  });

  tearDown(() => container.dispose());

  CartController cart() => container.read(cartProvider.notifier);

  test('adding the same meal twice increases the quantity', () {
    cart().add(kelewele);
    cart().add(kelewele);
    expect(container.read(cartProvider).single.quantity, 2);
    expect(container.read(cartTotalProvider), 30);
  });

  test('cannot add more than the portions left', () {
    cart().add(kelewele);
    cart().add(kelewele);
    cart().add(kelewele);
    expect(container.read(cartCountProvider), 2);
  });

  test('refuses a meal from a second vendor', () {
    cart().add(kelewele);
    cart().add(banku);
    expect(container.read(cartProvider).length, 1);
  });

  test('removing the last one empties the cart', () {
    cart().add(kelewele);
    cart().remove(kelewele);
    expect(container.read(cartProvider), isEmpty);
  });
}
