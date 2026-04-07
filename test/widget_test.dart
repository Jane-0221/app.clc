import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qingzhang/application/providers.dart';
import 'package:qingzhang/core/theme/app_theme.dart';
import 'package:qingzhang/domain/models/ledger_models.dart';
import 'package:qingzhang/domain/repositories/account_repository.dart';
import 'package:qingzhang/domain/repositories/category_repository.dart';
import 'package:qingzhang/domain/repositories/transaction_repository.dart';
import 'package:qingzhang/presentation/entry/transaction_sheet.dart';
import 'package:qingzhang/presentation/home/home_page.dart';

void main() {
  testWidgets('HomeSummaryCard renders Chinese summary content', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        HomeSummaryCard(
          summary: MonthlySummary(
            month: DateTime(2026, 4),
            income: 680000,
            expense: 200000,
            transfer: 35000,
            topCategories: [],
            trendPoints: [],
          ),
        ),
      ),
    );

    expect(find.text('本月结余'), findsOneWidget);
    expect(find.text('收入'), findsOneWidget);
    expect(find.text('支出'), findsOneWidget);
    expect(find.textContaining('¥4,800.00'), findsOneWidget);
  });

  testWidgets('LedgerEntrySheet validates and submits an expense', (
    tester,
  ) async {
    final accountRepository = FakeAccountRepository();
    final categoryRepository = FakeCategoryRepository();
    final transactionRepository = FakeTransactionRepository();

    await tester.pumpWidget(
      _providerApp(
        accountRepository: accountRepository,
        categoryRepository: categoryRepository,
        transactionRepository: transactionRepository,
        child: const Scaffold(body: LedgerEntrySheet()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('submitTransactionButton')));
    await tester.pumpAndSettle();

    expect(find.text('请输入正确金额'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('amountField')), '25.50');
    await tester.tap(find.byKey(const Key('accountField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('现金').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('categoryField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('餐饮').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('submitTransactionButton')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('submitTransactionButton')));
    await tester.pumpAndSettle();

    expect(transactionRepository.savedInput, isNotNull);
    expect(transactionRepository.savedInput?.amount, 2550);
    expect(transactionRepository.savedInput?.type, TransactionType.expense);
  });

  testWidgets('LedgerEntrySheet shows transfer destination selector', (
    tester,
  ) async {
    await tester.pumpWidget(
      _providerApp(
        accountRepository: FakeAccountRepository(),
        categoryRepository: FakeCategoryRepository(),
        transactionRepository: FakeTransactionRepository(),
        child: const Scaffold(
          body: LedgerEntrySheet(initialType: TransactionType.transfer),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('toAccountField')), findsOneWidget);
    expect(find.byKey(const Key('categoryField')), findsNothing);
  });
}

Widget _testApp(Widget child) {
  return MaterialApp(
    locale: const Locale('zh', 'CN'),
    supportedLocales: const [Locale('zh', 'CN')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: AppTheme.lightTheme,
    home: Scaffold(body: child),
  );
}

Widget _providerApp({
  required AccountRepository accountRepository,
  required CategoryRepository categoryRepository,
  required TransactionRepository transactionRepository,
  required Widget child,
}) {
  return ProviderScope(
    overrides: [
      accountRepositoryProvider.overrideWithValue(accountRepository),
      categoryRepositoryProvider.overrideWithValue(categoryRepository),
      transactionRepositoryProvider.overrideWithValue(transactionRepository),
    ],
    child: _testApp(child),
  );
}

class FakeAccountRepository implements AccountRepository {
  @override
  Future<void> archiveAccount(int id, bool archived) async {}

  @override
  Future<void> saveAccount(AccountFormData input, {int? id}) async {}

  @override
  Stream<List<AccountSnapshot>> watchAccounts() {
    return Stream.value(const [
      AccountSnapshot(
        id: 1,
        name: '现金',
        type: AccountType.cash,
        openingBalance: 0,
        balance: 120000,
        color: 0xFF285A4A,
        icon: 0xe25c,
        sortOrder: 0,
        isArchived: false,
      ),
      AccountSnapshot(
        id: 2,
        name: '银行卡',
        type: AccountType.bankCard,
        openingBalance: 0,
        balance: 800000,
        color: 0xFF547FA0,
        icon: 0xe851,
        sortOrder: 1,
        isArchived: false,
      ),
    ]);
  }
}

class FakeCategoryRepository implements CategoryRepository {
  static const _categories = [
    CategoryItem(
      id: 1,
      name: '餐饮',
      type: CategoryType.expense,
      color: 0xFFE47E5E,
      icon: 0xe56c,
      sortOrder: 0,
      isDefault: true,
      isArchived: false,
    ),
    CategoryItem(
      id: 2,
      name: '工资',
      type: CategoryType.income,
      color: 0xFF285A4A,
      icon: 0xe8f9,
      sortOrder: 1,
      isDefault: true,
      isArchived: false,
    ),
  ];

  @override
  Future<void> archiveCategory(int id, bool archived) async {}

  @override
  Future<void> saveCategory(CategoryFormData input, {int? id}) async {}

  @override
  Stream<List<CategoryItem>> watchCategories({CategoryType? type}) {
    final filtered = type == null
        ? _categories
        : _categories.where((item) => item.type == type).toList();
    return Stream.value(filtered);
  }
}

class FakeTransactionRepository implements TransactionRepository {
  TransactionEntryInput? savedInput;

  @override
  Future<void> deleteTransaction(int id) async {}

  @override
  Future<void> saveTransaction(TransactionEntryInput input, {int? id}) async {
    savedInput = input;
  }

  @override
  Stream<List<EnrichedTransaction>> watchTransactions(TransactionQuery query) {
    return const Stream.empty();
  }
}
