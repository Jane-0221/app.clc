import 'package:drift/drift.dart';

import '../../core/utils/stream_combiner.dart';
import '../../domain/models/ledger_models.dart';
import '../../domain/repositories/account_repository.dart';
import '../database/app_database.dart';

class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<AccountSnapshot>> watchAccounts() {
    final accountsStream =
        (_database.select(_database.ledgerAccounts)..orderBy([
              (table) => OrderingTerm.asc(table.sortOrder),
              (table) => OrderingTerm.asc(table.id),
            ]))
            .watch();
    final transactionsStream = _database
        .select(_database.ledgerTransactions)
        .watch();

    return combineLatest2(accountsStream, transactionsStream, (
      accounts,
      transactions,
    ) {
      return accounts.map((account) {
        var balance = account.openingBalance;
        for (final transaction in transactions) {
          switch (transaction.type) {
            case TransactionType.expense:
              if (transaction.accountId == account.id) {
                balance -= transaction.amount;
              }
            case TransactionType.income:
              if (transaction.accountId == account.id) {
                balance += transaction.amount;
              }
            case TransactionType.transfer:
              if (transaction.accountId == account.id) {
                balance -= transaction.amount;
              }
              if (transaction.toAccountId == account.id) {
                balance += transaction.amount;
              }
          }
        }

        return AccountSnapshot(
          id: account.id,
          name: account.name,
          type: account.type,
          openingBalance: account.openingBalance,
          balance: balance,
          color: account.color,
          icon: account.icon,
          sortOrder: account.sortOrder,
          isArchived: account.isArchived,
        );
      }).toList();
    });
  }

  @override
  Future<void> saveAccount(AccountFormData input, {int? id}) async {
    final trimmedName = input.name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('账户名称不能为空');
    }

    final companion = LedgerAccountsCompanion(
      name: Value(trimmedName),
      type: Value(input.type),
      openingBalance: Value(input.openingBalance),
      color: Value(input.color),
      icon: Value(input.icon),
      sortOrder: Value(
        input.sortOrder ?? DateTime.now().millisecondsSinceEpoch,
      ),
      isArchived: Value(input.isArchived),
    );

    if (id == null) {
      await _database.into(_database.ledgerAccounts).insert(companion);
      return;
    }

    await (_database.update(
      _database.ledgerAccounts,
    )..where((table) => table.id.equals(id))).write(companion);
  }

  @override
  Future<void> archiveAccount(int id, bool archived) async {
    await (_database.update(_database.ledgerAccounts)
          ..where((table) => table.id.equals(id)))
        .write(LedgerAccountsCompanion(isArchived: Value(archived)));
  }
}
