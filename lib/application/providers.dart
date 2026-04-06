import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/formatters.dart';
import '../data/database/app_database.dart';
import '../data/database/seed_data.dart';
import '../data/repositories/drift_account_repository.dart';
import '../data/repositories/drift_category_repository.dart';
import '../data/repositories/drift_transaction_repository.dart';
import '../data/repositories/local_stats_service.dart';
import '../domain/models/ledger_models.dart';
import '../domain/repositories/account_repository.dart';
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/transaction_repository.dart';
import '../domain/services/stats_service.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return DriftAccountRepository(ref.watch(databaseProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return DriftCategoryRepository(ref.watch(databaseProvider));
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return DriftTransactionRepository(ref.watch(databaseProvider));
});

final statsServiceProvider = Provider<StatsService>((ref) {
  return LocalStatsService(
    accountRepository: ref.watch(accountRepositoryProvider),
    transactionRepository: ref.watch(transactionRepositoryProvider),
  );
});

final bootstrapProvider = FutureProvider<void>((ref) async {
  await seedInitialData(ref.read(databaseProvider));
});

final accountsProvider = StreamProvider<List<AccountSnapshot>>((ref) {
  return ref.watch(accountRepositoryProvider).watchAccounts();
});

final categoriesProvider =
    StreamProvider.family<List<CategoryItem>, CategoryType?>((ref, type) {
      return ref.watch(categoryRepositoryProvider).watchCategories(type: type);
    });

class TransactionFilterNotifier extends Notifier<TransactionQuery> {
  @override
  TransactionQuery build() {
    return TransactionQuery(month: monthAnchor(DateTime.now()));
  }

  void setMonth(DateTime value) {
    state = state.copyWith(month: monthAnchor(value));
  }

  void clearMonth() {
    state = state.copyWith(clearMonth: true);
  }

  void setType(TransactionType? type) {
    state = type == null
        ? state.copyWith(clearType: true)
        : state.copyWith(type: type);
  }

  void setAccount(int? accountId) {
    state = accountId == null
        ? state.copyWith(clearAccount: true)
        : state.copyWith(accountId: accountId);
  }

  void setCategory(int? categoryId) {
    state = categoryId == null
        ? state.copyWith(clearCategory: true)
        : state.copyWith(categoryId: categoryId);
  }

  void setKeyword(String keyword) {
    state = state.copyWith(keyword: keyword);
  }

  void reset() {
    state = TransactionQuery(month: monthAnchor(DateTime.now()));
  }
}

final transactionFilterProvider =
    NotifierProvider<TransactionFilterNotifier, TransactionQuery>(
      TransactionFilterNotifier.new,
    );

final ledgerTransactionsProvider = StreamProvider<List<EnrichedTransaction>>((
  ref,
) {
  return ref
      .watch(transactionRepositoryProvider)
      .watchTransactions(ref.watch(transactionFilterProvider));
});

class StatsMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => monthAnchor(DateTime.now());

  void setMonth(DateTime value) {
    state = monthAnchor(value);
  }
}

final statsMonthProvider = NotifierProvider<StatsMonthNotifier, DateTime>(
  StatsMonthNotifier.new,
);

final monthlyStatsProvider = StreamProvider<MonthlySummary>((ref) {
  return ref
      .watch(statsServiceProvider)
      .watchMonthlySummary(ref.watch(statsMonthProvider));
});

final homeDashboardProvider = StreamProvider<DashboardSnapshot>((ref) {
  return ref.watch(statsServiceProvider).watchHomeDashboard();
});

class TransactionMutationController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> saveTransaction(TransactionEntryInput input, {int? id}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(transactionRepositoryProvider)
          .saveTransaction(input, id: id),
    );
  }

  Future<void> deleteTransaction(int id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(transactionRepositoryProvider).deleteTransaction(id),
    );
  }
}

final transactionMutationControllerProvider =
    AsyncNotifierProvider<TransactionMutationController, void>(
      TransactionMutationController.new,
    );

class AccountMutationController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> saveAccount(AccountFormData input, {int? id}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(accountRepositoryProvider).saveAccount(input, id: id),
    );
  }

  Future<void> archiveAccount(int id, bool archived) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(accountRepositoryProvider).archiveAccount(id, archived),
    );
  }
}

final accountMutationControllerProvider =
    AsyncNotifierProvider<AccountMutationController, void>(
      AccountMutationController.new,
    );

class CategoryMutationController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> saveCategory(CategoryFormData input, {int? id}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(categoryRepositoryProvider).saveCategory(input, id: id),
    );
  }

  Future<void> archiveCategory(int id, bool archived) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(categoryRepositoryProvider).archiveCategory(id, archived),
    );
  }
}

final categoryMutationControllerProvider =
    AsyncNotifierProvider<CategoryMutationController, void>(
      CategoryMutationController.new,
    );
