import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/icon_mapper.dart';
import '../../domain/models/ledger_models.dart';
import '../entry/transaction_sheet.dart';
import '../shared/section_card.dart';

class LedgerPage extends ConsumerStatefulWidget {
  const LedgerPage({super.key});

  @override
  ConsumerState<LedgerPage> createState() => _LedgerPageState();
}

class _LedgerPageState extends ConsumerState<LedgerPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(transactionFilterProvider).keyword,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickMonth(DateTime initialValue) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialValue,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('zh', 'CN'),
      helpText: '选择想查看的月份',
    );
    if (picked != null) {
      ref.read(transactionFilterProvider.notifier).setMonth(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(transactionFilterProvider);
    final transactionsAsync = ref.watch(ledgerTransactionsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final categoryType = switch (query.type) {
      TransactionType.expense => CategoryType.expense,
      TransactionType.income => CategoryType.income,
      _ => null,
    };
    final categoriesAsync = ref.watch(categoriesProvider(categoryType));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          Text('流水', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            '按月份、类型、账户和关键词快速筛选',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppTheme.inkMuted),
          ),
          const SizedBox(height: 20),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: '筛选器', subtitle: '输入关键词后会实时过滤当前列表'),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: '搜索备注、账户或分类',
                  ),
                  onChanged: ref
                      .read(transactionFilterProvider.notifier)
                      .setKeyword,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      avatar: const Icon(
                        Icons.calendar_month_rounded,
                        size: 18,
                      ),
                      label: Text(
                        query.month == null
                            ? '全部月份'
                            : formatMonthLabel(query.month!),
                      ),
                      onPressed: () =>
                          _pickMonth(query.month ?? DateTime.now()),
                    ),
                    ActionChip(
                      label: const Text('重置筛选'),
                      onPressed: () {
                        ref.read(transactionFilterProvider.notifier).reset();
                        _searchController.clear();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('全部'),
                      selected: query.type == null,
                      onSelected: (_) => ref
                          .read(transactionFilterProvider.notifier)
                          .setType(null),
                    ),
                    ...TransactionType.values.map(
                      (type) => FilterChip(
                        label: Text(type.label),
                        selected: query.type == type,
                        onSelected: (_) => ref
                            .read(transactionFilterProvider.notifier)
                            .setType(type),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                accountsAsync.when(
                  data: (accounts) => DropdownButtonFormField<int>(
                    initialValue:
                        accounts.any((account) => account.id == query.accountId)
                        ? query.accountId
                        : null,
                    decoration: const InputDecoration(labelText: '按账户筛选'),
                    items: [
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text('全部账户'),
                      ),
                      ...accounts
                          .where((account) => !account.isArchived)
                          .map(
                            (account) => DropdownMenuItem<int>(
                              value: account.id,
                              child: Text(account.name),
                            ),
                          ),
                    ],
                    onChanged: ref
                        .read(transactionFilterProvider.notifier)
                        .setAccount,
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (error, _) => Text(error.toString()),
                ),
                if (query.type != TransactionType.transfer) ...[
                  const SizedBox(height: 14),
                  categoriesAsync.when(
                    data: (categories) => DropdownButtonFormField<int>(
                      initialValue:
                          categories.any((item) => item.id == query.categoryId)
                          ? query.categoryId
                          : null,
                      decoration: const InputDecoration(labelText: '按分类筛选'),
                      items: [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text('全部分类'),
                        ),
                        ...categories.map(
                          (category) => DropdownMenuItem<int>(
                            value: category.id,
                            child: Text(category.name),
                          ),
                        ),
                      ],
                      onChanged: ref
                          .read(transactionFilterProvider.notifier)
                          .setCategory,
                    ),
                    loading: () => const LinearProgressIndicator(),
                    error: (error, _) => Text(error.toString()),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          transactionsAsync.when(
            data: (transactions) => SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: '结果',
                    subtitle: '共 ${transactions.length} 条记录',
                  ),
                  const SizedBox(height: 16),
                  if (transactions.isEmpty)
                    const Text('没有符合当前条件的流水。')
                  else
                    ...transactions.map(
                      (transaction) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _LedgerTransactionTile(
                          transaction: transaction,
                          onTap: () => showLedgerEntrySheet(
                            context,
                            editing: transaction,
                            initialType: transaction.type,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text(error.toString()),
          ),
        ],
      ),
    );
  }
}

class _LedgerTransactionTile extends StatelessWidget {
  const _LedgerTransactionTile({
    required this.transaction,
    required this.onTap,
  });

  final EnrichedTransaction transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = switch (transaction.type) {
      TransactionType.expense => AppTheme.coral,
      TransactionType.income => AppTheme.pine,
      TransactionType.transfer => const Color(0xFF6F809A),
    };

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: accent.withValues(alpha: 0.16)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: accent.withValues(alpha: 0.14),
              child: Icon(
                transaction.categoryIcon != null
                    ? materialIcon(transaction.categoryIcon!)
                    : transaction.type == TransactionType.transfer
                    ? Icons.sync_alt_rounded
                    : materialIcon(transaction.accountIcon),
                color: accent,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.categoryName ??
                        (transaction.type == TransactionType.transfer
                            ? '账户转账'
                            : transaction.accountName),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    transaction.type == TransactionType.transfer
                        ? '${transaction.accountName} → ${transaction.toAccountName ?? ''}'
                        : '${transaction.accountName} · ${transaction.note?.isNotEmpty == true ? transaction.note! : '无备注'}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${transaction.type == TransactionType.income ? '+' : '-'}${formatCurrency(transaction.amount)}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: accent),
                ),
                const SizedBox(height: 4),
                Text(
                  formatDateTimeLabel(transaction.occurredAt),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
