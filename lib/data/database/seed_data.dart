import 'package:drift/drift.dart';
import 'package:flutter/material.dart';

import '../../core/utils/icon_mapper.dart';
import '../../domain/models/ledger_models.dart';
import 'app_database.dart';

Future<void> seedInitialData(AppDatabase database) async {
  final categoryCount = await database.select(database.ledgerCategories).get();
  if (categoryCount.isEmpty) {
    await database.batch((batch) {
      batch.insertAll(database.ledgerCategories, [
        ..._defaultExpenseCategories.indexed.map(
          (entry) => LedgerCategoriesCompanion.insert(
            name: entry.$2.name,
            type: entry.$2.type,
            color: entry.$2.color,
            icon: entry.$2.icon,
            sortOrder: Value(entry.$1),
            isDefault: const Value(true),
          ),
        ),
        ..._defaultIncomeCategories.indexed.map(
          (entry) => LedgerCategoriesCompanion.insert(
            name: entry.$2.name,
            type: entry.$2.type,
            color: entry.$2.color,
            icon: entry.$2.icon,
            sortOrder: Value(entry.$1 + _defaultExpenseCategories.length),
            isDefault: const Value(true),
          ),
        ),
      ]);
    });
  }

  final accountCount = await database.select(database.ledgerAccounts).get();
  if (accountCount.isEmpty) {
    await database.batch((batch) {
      batch.insertAll(database.ledgerAccounts, [
        LedgerAccountsCompanion.insert(
          name: '现金',
          type: AccountType.cash,
          color: colorPresets[0],
          icon: Icons.account_balance_wallet_rounded.codePoint,
          sortOrder: const Value(0),
        ),
        LedgerAccountsCompanion.insert(
          name: '银行卡',
          type: AccountType.bankCard,
          color: colorPresets[3],
          icon: Icons.account_balance_rounded.codePoint,
          sortOrder: const Value(1),
        ),
        LedgerAccountsCompanion.insert(
          name: '支付宝',
          type: AccountType.alipay,
          color: colorPresets[1],
          icon: Icons.payments_rounded.codePoint,
          sortOrder: const Value(2),
        ),
        LedgerAccountsCompanion.insert(
          name: '微信钱包',
          type: AccountType.wechat,
          color: colorPresets[5],
          icon: Icons.wallet_rounded.codePoint,
          sortOrder: const Value(3),
        ),
      ]);
    });
  }
}

typedef _SeedCategory = ({String name, CategoryType type, int color, int icon});

final List<_SeedCategory> _defaultExpenseCategories = [
  (
    name: '餐饮',
    type: CategoryType.expense,
    color: 0xFFE47E5E,
    icon: Icons.restaurant_rounded.codePoint,
  ),
  (
    name: '交通',
    type: CategoryType.expense,
    color: 0xFF547FA0,
    icon: Icons.local_taxi_rounded.codePoint,
  ),
  (
    name: '购物',
    type: CategoryType.expense,
    color: 0xFFB3664D,
    icon: Icons.shopping_bag_rounded.codePoint,
  ),
  (
    name: '住房',
    type: CategoryType.expense,
    color: 0xFF8C6D62,
    icon: Icons.home_rounded.codePoint,
  ),
  (
    name: '娱乐',
    type: CategoryType.expense,
    color: 0xFFF1C47A,
    icon: Icons.movie_rounded.codePoint,
  ),
  (
    name: '医疗',
    type: CategoryType.expense,
    color: 0xFF6F809A,
    icon: Icons.local_hospital_rounded.codePoint,
  ),
  (
    name: '学习',
    type: CategoryType.expense,
    color: 0xFF839C6D,
    icon: Icons.school_rounded.codePoint,
  ),
];

final List<_SeedCategory> _defaultIncomeCategories = [
  (
    name: '工资',
    type: CategoryType.income,
    color: 0xFF285A4A,
    icon: Icons.work_rounded.codePoint,
  ),
  (
    name: '兼职',
    type: CategoryType.income,
    color: 0xFF547FA0,
    icon: Icons.wallet_rounded.codePoint,
  ),
  (
    name: '理财收益',
    type: CategoryType.income,
    color: 0xFFF1C47A,
    icon: Icons.trending_up_rounded.codePoint,
  ),
  (
    name: '奖金',
    type: CategoryType.income,
    color: 0xFFE47E5E,
    icon: Icons.attach_money_rounded.codePoint,
  ),
];
