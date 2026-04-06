import 'package:flutter/foundation.dart';

import '../../core/utils/formatters.dart';

enum AccountType {
  cash('现金'),
  bankCard('银行卡'),
  alipay('支付宝'),
  wechat('微信钱包'),
  creditCard('信用卡'),
  eWallet('电子钱包'),
  other('其他');

  const AccountType(this.label);
  final String label;
}

enum CategoryType {
  expense('支出'),
  income('收入');

  const CategoryType(this.label);
  final String label;
}

enum TransactionType {
  expense('支出'),
  income('收入'),
  transfer('转账');

  const TransactionType(this.label);
  final String label;
}

@immutable
class AccountSnapshot {
  const AccountSnapshot({
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalance,
    required this.balance,
    required this.color,
    required this.icon,
    required this.sortOrder,
    required this.isArchived,
  });

  final int id;
  final String name;
  final AccountType type;
  final int openingBalance;
  final int balance;
  final int color;
  final int icon;
  final int sortOrder;
  final bool isArchived;
}

@immutable
class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.type,
    required this.color,
    required this.icon,
    required this.sortOrder,
    required this.isDefault,
    required this.isArchived,
  });

  final int id;
  final String name;
  final CategoryType type;
  final int color;
  final int icon;
  final int sortOrder;
  final bool isDefault;
  final bool isArchived;
}

@immutable
class EnrichedTransaction {
  const EnrichedTransaction({
    required this.id,
    required this.type,
    required this.accountId,
    required this.accountName,
    required this.accountColor,
    required this.accountIcon,
    required this.amount,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    this.toAccountId,
    this.toAccountName,
    this.toAccountColor,
    this.toAccountIcon,
    this.categoryId,
    this.categoryName,
    this.categoryColor,
    this.categoryIcon,
    this.note,
  });

  final int id;
  final TransactionType type;
  final int accountId;
  final String accountName;
  final int accountColor;
  final int accountIcon;
  final int amount;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? toAccountId;
  final String? toAccountName;
  final int? toAccountColor;
  final int? toAccountIcon;
  final int? categoryId;
  final String? categoryName;
  final int? categoryColor;
  final int? categoryIcon;
  final String? note;
}

@immutable
class TransactionQuery {
  const TransactionQuery({
    this.month,
    this.type,
    this.accountId,
    this.categoryId,
    this.keyword = '',
  });

  final DateTime? month;
  final TransactionType? type;
  final int? accountId;
  final int? categoryId;
  final String keyword;

  TransactionQuery copyWith({
    DateTime? month,
    bool clearMonth = false,
    TransactionType? type,
    bool clearType = false,
    int? accountId,
    bool clearAccount = false,
    int? categoryId,
    bool clearCategory = false,
    String? keyword,
  }) {
    return TransactionQuery(
      month: clearMonth ? null : month ?? this.month,
      type: clearType ? null : type ?? this.type,
      accountId: clearAccount ? null : accountId ?? this.accountId,
      categoryId: clearCategory ? null : categoryId ?? this.categoryId,
      keyword: keyword ?? this.keyword,
    );
  }
}

bool matchesTransactionQuery(
  EnrichedTransaction transaction,
  TransactionQuery query,
) {
  if (query.month != null &&
      !isSameMonth(transaction.occurredAt, query.month!)) {
    return false;
  }
  if (query.type != null && transaction.type != query.type) {
    return false;
  }
  if (query.accountId != null &&
      transaction.accountId != query.accountId &&
      transaction.toAccountId != query.accountId) {
    return false;
  }
  if (query.categoryId != null && transaction.categoryId != query.categoryId) {
    return false;
  }
  final keyword = query.keyword.trim().toLowerCase();
  if (keyword.isEmpty) {
    return true;
  }
  final haystack = [
    transaction.accountName,
    transaction.toAccountName,
    transaction.categoryName,
    transaction.note,
  ].whereType<String>().join(' ').toLowerCase();
  return haystack.contains(keyword);
}

@immutable
class CategoryBreakdown {
  const CategoryBreakdown({
    required this.categoryId,
    required this.name,
    required this.color,
    required this.icon,
    required this.amount,
    required this.share,
  });

  final int categoryId;
  final String name;
  final int color;
  final int icon;
  final int amount;
  final double share;
}

@immutable
class TrendPoint {
  const TrendPoint({
    required this.day,
    required this.income,
    required this.expense,
  });

  final DateTime day;
  final int income;
  final int expense;

  int get net => income - expense;
}

@immutable
class MonthlySummary {
  const MonthlySummary({
    required this.month,
    required this.income,
    required this.expense,
    required this.transfer,
    required this.topCategories,
    required this.trendPoints,
  });

  final DateTime month;
  final int income;
  final int expense;
  final int transfer;
  final List<CategoryBreakdown> topCategories;
  final List<TrendPoint> trendPoints;

  int get net => income - expense;
}

@immutable
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.summary,
    required this.accounts,
    required this.recentTransactions,
  });

  final MonthlySummary summary;
  final List<AccountSnapshot> accounts;
  final List<EnrichedTransaction> recentTransactions;
}

@immutable
class AccountFormData {
  const AccountFormData({
    required this.name,
    required this.type,
    required this.openingBalance,
    required this.color,
    required this.icon,
    this.sortOrder,
    this.isArchived = false,
  });

  final String name;
  final AccountType type;
  final int openingBalance;
  final int color;
  final int icon;
  final int? sortOrder;
  final bool isArchived;
}

@immutable
class CategoryFormData {
  const CategoryFormData({
    required this.name,
    required this.type,
    required this.color,
    required this.icon,
    this.sortOrder,
    this.isDefault = false,
    this.isArchived = false,
  });

  final String name;
  final CategoryType type;
  final int color;
  final int icon;
  final int? sortOrder;
  final bool isDefault;
  final bool isArchived;
}

@immutable
class TransactionEntryInput {
  const TransactionEntryInput({
    required this.type,
    required this.accountId,
    required this.amount,
    required this.occurredAt,
    this.toAccountId,
    this.categoryId,
    this.note,
  });

  final TransactionType type;
  final int accountId;
  final int amount;
  final DateTime occurredAt;
  final int? toAccountId;
  final int? categoryId;
  final String? note;
}
