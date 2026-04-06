import '../../core/utils/formatters.dart';
import '../models/ledger_models.dart';

abstract class StatsService {
  Stream<DashboardSnapshot> watchHomeDashboard();
  Stream<MonthlySummary> watchMonthlySummary(DateTime month);
}

MonthlySummary buildMonthlySummary({
  required DateTime month,
  required List<EnrichedTransaction> transactions,
}) {
  final normalizedMonth = DateTime(month.year, month.month);
  var income = 0;
  var expense = 0;
  var transfer = 0;
  final expenseMap = <int, int>{};
  final categoryNames = <int, String>{};
  final categoryColors = <int, int>{};
  final categoryIcons = <int, int>{};
  final dailyIncome = <int, int>{};
  final dailyExpense = <int, int>{};

  for (final transaction in transactions) {
    if (!isSameMonth(transaction.occurredAt, normalizedMonth)) {
      continue;
    }
    final day = transaction.occurredAt.day;
    switch (transaction.type) {
      case TransactionType.expense:
        expense += transaction.amount;
        dailyExpense.update(
          day,
          (value) => value + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
        if (transaction.categoryId != null &&
            transaction.categoryName != null &&
            transaction.categoryColor != null &&
            transaction.categoryIcon != null) {
          expenseMap.update(
            transaction.categoryId!,
            (value) => value + transaction.amount,
            ifAbsent: () => transaction.amount,
          );
          categoryNames[transaction.categoryId!] = transaction.categoryName!;
          categoryColors[transaction.categoryId!] = transaction.categoryColor!;
          categoryIcons[transaction.categoryId!] = transaction.categoryIcon!;
        }
      case TransactionType.income:
        income += transaction.amount;
        dailyIncome.update(
          day,
          (value) => value + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
      case TransactionType.transfer:
        transfer += transaction.amount;
    }
  }

  final topCategories =
      expenseMap.entries
          .map(
            (entry) => CategoryBreakdown(
              categoryId: entry.key,
              name: categoryNames[entry.key] ?? '未分类',
              color: categoryColors[entry.key] ?? 0xFF285A4A,
              icon: categoryIcons[entry.key] ?? 0xe227,
              amount: entry.value,
              share: expense == 0 ? 0 : entry.value / expense,
            ),
          )
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));

  final dayCount = DateTime(month.year, month.month + 1, 0).day;
  final trendPoints = List<TrendPoint>.generate(dayCount, (index) {
    final day = index + 1;
    return TrendPoint(
      day: DateTime(month.year, month.month, day),
      income: dailyIncome[day] ?? 0,
      expense: dailyExpense[day] ?? 0,
    );
  });

  return MonthlySummary(
    month: normalizedMonth,
    income: income,
    expense: expense,
    transfer: transfer,
    topCategories: topCategories.take(5).toList(),
    trendPoints: trendPoints,
  );
}
