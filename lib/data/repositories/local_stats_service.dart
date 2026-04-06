import '../../core/utils/formatters.dart';
import '../../core/utils/stream_combiner.dart';
import '../../domain/models/ledger_models.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/services/stats_service.dart';

class LocalStatsService implements StatsService {
  LocalStatsService({
    required AccountRepository accountRepository,
    required TransactionRepository transactionRepository,
  }) : _accountRepository = accountRepository,
       _transactionRepository = transactionRepository;

  final AccountRepository _accountRepository;
  final TransactionRepository _transactionRepository;

  @override
  Stream<DashboardSnapshot> watchHomeDashboard() {
    final currentMonth = monthAnchor(DateTime.now());
    return combineLatest3(
      _accountRepository.watchAccounts(),
      _transactionRepository.watchTransactions(
        TransactionQuery(month: currentMonth),
      ),
      _transactionRepository.watchTransactions(const TransactionQuery()),
      (accounts, currentMonthTransactions, allTransactions) {
        return DashboardSnapshot(
          summary: buildMonthlySummary(
            month: currentMonth,
            transactions: currentMonthTransactions,
          ),
          accounts: accounts.where((account) => !account.isArchived).toList(),
          recentTransactions: allTransactions.take(6).toList(),
        );
      },
    );
  }

  @override
  Stream<MonthlySummary> watchMonthlySummary(DateTime month) {
    final normalizedMonth = monthAnchor(month);
    return _transactionRepository
        .watchTransactions(TransactionQuery(month: normalizedMonth))
        .map(
          (transactions) => buildMonthlySummary(
            month: normalizedMonth,
            transactions: transactions,
          ),
        );
  }
}
