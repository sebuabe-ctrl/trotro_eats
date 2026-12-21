import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'local_db.g.dart';

class CartLines extends Table {
  TextColumn get mealId => text()();
  TextColumn get vendorId => text()();
  TextColumn get name => text()();
  RealColumn get price => real()();
  IntColumn get portionsLeft => integer()();
  IntColumn get quantity => integer()();

  @override
  Set<Column> get primaryKey => {mealId};
}

class PendingOrders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  TextColumn get lastError => text().nullable()();
}

@DriftDatabase(tables: [CartLines, PendingOrders])
class LocalDb extends _$LocalDb {
  LocalDb([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'trotro_local'));

  @override
  int get schemaVersion => 1;
}

final localDbProvider = Provider<LocalDb>((ref) {
  final db = LocalDb();
  ref.onDispose(db.close);
  return db;
});
