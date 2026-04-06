import '../models/ledger_models.dart';

abstract class AccountRepository {
  Stream<List<AccountSnapshot>> watchAccounts();
  Future<void> saveAccount(AccountFormData input, {int? id});
  Future<void> archiveAccount(int id, bool archived);
}
