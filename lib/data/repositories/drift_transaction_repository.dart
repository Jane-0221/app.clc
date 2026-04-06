import 'package:drift/drift.dart';

import '../../core/utils/stream_combiner.dart';
import '../../domain/models/ledger_models.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../database/app_database.dart';

class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<EnrichedTransaction>> watchTransactions(TransactionQuery query) {
    final transactionStream =
        (_database.select(_database.ledgerTransactions)..orderBy([
              (table) => OrderingTerm.desc(table.occurredAt),
              (table) => OrderingTerm.desc(table.createdAt),
            ]))
            .watch();
    final accountsStream = _database.select(_database.ledgerAccounts).watch();
    final categoriesStream = _database
        .select(_database.ledgerCategories)
        .watch();

    return combineLatest3(transactionStream, accountsStream, categoriesStream, (
      transactions,
      accounts,
      categories,
    ) {
      final accountById = {for (final account in accounts) account.id: account};
      final categoryById = {
        for (final category in categories) category.id: category,
      };

      return transactions
          .map((row) {
            final account = accountById[row.accountId];
            if (account == null) {
              return null;
            }
            final toAccount = row.toAccountId == null
                ? null
                : accountById[row.toAccountId!];
            final category = row.categoryId == null
                ? null
                : categoryById[row.categoryId!];

            return EnrichedTransaction(
              id: row.id,
              type: row.type,
              accountId: account.id,
              accountName: account.name,
              accountColor: account.color,
              accountIcon: account.icon,
              amount: row.amount,
              occurredAt: row.occurredAt,
              createdAt: row.createdAt,
              updatedAt: row.updatedAt,
              toAccountId: toAccount?.id,
              toAccountName: toAccount?.name,
              toAccountColor: toAccount?.color,
              toAccountIcon: toAccount?.icon,
              categoryId: category?.id,
              categoryName: category?.name,
              categoryColor: category?.color,
              categoryIcon: category?.icon,
              note: row.note,
            );
          })
          .whereType<EnrichedTransaction>()
          .where((transaction) => matchesTransactionQuery(transaction, query))
          .toList();
    });
  }

  @override
  Future<void> saveTransaction(TransactionEntryInput input, {int? id}) async {
    if (input.amount <= 0) {
      throw ArgumentError('金额必须大于 0');
    }
    if (input.type == TransactionType.transfer) {
      if (input.toAccountId == null) {
        throw ArgumentError('转账必须选择转入账户');
      }
      if (input.toAccountId == input.accountId) {
        throw ArgumentError('转出账户和转入账户不能相同');
      }
    } else if (input.categoryId == null) {
      throw ArgumentError('支出和收入必须选择分类');
    }

    final note = input.note?.trim();
    final now = DateTime.now();
    final companion = LedgerTransactionsCompanion(
      type: Value(input.type),
      accountId: Value(input.accountId),
      toAccountId: Value(
        input.type == TransactionType.transfer ? input.toAccountId : null,
      ),
      categoryId: Value(
        input.type == TransactionType.transfer ? null : input.categoryId,
      ),
      amount: Value(input.amount),
      note: Value(note == null || note.isEmpty ? null : note),
      occurredAt: Value(input.occurredAt),
      createdAt: id == null ? Value(now) : const Value.absent(),
      updatedAt: Value(now),
    );

    if (id == null) {
      await _database.into(_database.ledgerTransactions).insert(companion);
      return;
    }

    await (_database.update(
      _database.ledgerTransactions,
    )..where((table) => table.id.equals(id))).write(companion);
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await (_database.delete(
      _database.ledgerTransactions,
    )..where((table) => table.id.equals(id))).go();
  }
}
