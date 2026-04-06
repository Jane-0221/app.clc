import 'package:drift/drift.dart';

import '../../domain/models/ledger_models.dart';
import '../../domain/repositories/category_repository.dart';
import '../database/app_database.dart';

class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<CategoryItem>> watchCategories({CategoryType? type}) {
    final query = _database.select(_database.ledgerCategories)
      ..where((table) => table.isArchived.equals(false));

    if (type != null) {
      query.where((table) => table.type.equalsValue(type));
    }

    query.orderBy([
      (table) => OrderingTerm.asc(table.sortOrder),
      (table) => OrderingTerm.asc(table.id),
    ]);

    return query.watch().map(
      (rows) => rows
          .map(
            (row) => CategoryItem(
              id: row.id,
              name: row.name,
              type: row.type,
              color: row.color,
              icon: row.icon,
              sortOrder: row.sortOrder,
              isDefault: row.isDefault,
              isArchived: row.isArchived,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> saveCategory(CategoryFormData input, {int? id}) async {
    final trimmedName = input.name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('分类名称不能为空');
    }

    final companion = LedgerCategoriesCompanion(
      name: Value(trimmedName),
      type: Value(input.type),
      color: Value(input.color),
      icon: Value(input.icon),
      sortOrder: Value(
        input.sortOrder ?? DateTime.now().millisecondsSinceEpoch,
      ),
      isDefault: Value(input.isDefault),
      isArchived: Value(input.isArchived),
    );

    if (id == null) {
      await _database.into(_database.ledgerCategories).insert(companion);
      return;
    }

    await (_database.update(
      _database.ledgerCategories,
    )..where((table) => table.id.equals(id))).write(companion);
  }

  @override
  Future<void> archiveCategory(int id, bool archived) async {
    await (_database.update(_database.ledgerCategories)
          ..where((table) => table.id.equals(id)))
        .write(LedgerCategoriesCompanion(isArchived: Value(archived)));
  }
}
