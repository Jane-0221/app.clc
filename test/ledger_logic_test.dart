import 'package:flutter_test/flutter_test.dart';
import 'package:qingzhang/core/utils/formatters.dart';
import 'package:qingzhang/domain/models/ledger_models.dart';
import 'package:qingzhang/domain/services/stats_service.dart';

void main() {
  test('parseAmountToCents keeps money precision', () {
    expect(parseAmountToCents('18.90'), 1890);
    expect(parseAmountToCents('0.05'), 5);
    expect(parseAmountToCents('12.345'), isNull);
  });

  test('buildMonthlySummary aggregates income expense and transfer', () {
    final month = DateTime(2026, 4);
    final summary = buildMonthlySummary(
      month: month,
      transactions: [
        _transaction(
          id: 1,
          type: TransactionType.expense,
          amount: 3200,
          occurredAt: DateTime(2026, 4, 3),
          categoryId: 1,
          categoryName: '餐饮',
        ),
        _transaction(
          id: 2,
          type: TransactionType.income,
          amount: 100000,
          occurredAt: DateTime(2026, 4, 4),
          categoryId: 2,
          categoryName: '工资',
        ),
        _transaction(
          id: 3,
          type: TransactionType.transfer,
          amount: 20000,
          occurredAt: DateTime(2026, 4, 5),
        ),
      ],
    );

    expect(summary.income, 100000);
    expect(summary.expense, 3200);
    expect(summary.transfer, 20000);
    expect(summary.net, 96800);
    expect(summary.topCategories.single.name, '餐饮');
  });

  test('matchesTransactionQuery filters by month keyword and category', () {
    final transaction = _transaction(
      id: 4,
      type: TransactionType.expense,
      amount: 1880,
      occurredAt: DateTime(2026, 4, 8),
      categoryId: 1,
      categoryName: '餐饮',
      note: '公司楼下咖啡',
    );

    expect(
      matchesTransactionQuery(
        transaction,
        TransactionQuery(
          month: DateTime(2026, 4),
          keyword: '咖啡',
          categoryId: 1,
        ),
      ),
      isTrue,
    );
    expect(
      matchesTransactionQuery(
        transaction,
        TransactionQuery(month: DateTime(2026, 5), keyword: '咖啡'),
      ),
      isFalse,
    );
  });

  test('editing and deleting transactions recalculates summary', () {
    final month = DateTime(2026, 4);
    final original = buildMonthlySummary(
      month: month,
      transactions: [
        _transaction(
          id: 5,
          type: TransactionType.expense,
          amount: 5000,
          occurredAt: DateTime(2026, 4, 10),
          categoryId: 1,
          categoryName: '餐饮',
        ),
      ],
    );
    final edited = buildMonthlySummary(
      month: month,
      transactions: [
        _transaction(
          id: 5,
          type: TransactionType.expense,
          amount: 6800,
          occurredAt: DateTime(2026, 4, 10),
          categoryId: 1,
          categoryName: '餐饮',
        ),
      ],
    );
    final deleted = buildMonthlySummary(month: month, transactions: const []);

    expect(original.expense, 5000);
    expect(edited.expense, 6800);
    expect(deleted.expense, 0);
  });
}

EnrichedTransaction _transaction({
  required int id,
  required TransactionType type,
  required int amount,
  required DateTime occurredAt,
  int? categoryId,
  String? categoryName,
  String? note,
}) {
  return EnrichedTransaction(
    id: id,
    type: type,
    accountId: 1,
    accountName: '现金',
    accountColor: 0xFF285A4A,
    accountIcon: 0xe25c,
    amount: amount,
    occurredAt: occurredAt,
    createdAt: occurredAt,
    updatedAt: occurredAt,
    categoryId: categoryId,
    categoryName: categoryName,
    categoryColor: 0xFFE47E5E,
    categoryIcon: 0xe56c,
    note: note,
  );
}
