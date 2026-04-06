import '../models/ledger_models.dart';

abstract class TransactionRepository {
  Stream<List<EnrichedTransaction>> watchTransactions(TransactionQuery query);
  Future<void> saveTransaction(TransactionEntryInput input, {int? id});
  Future<void> deleteTransaction(int id);
}
