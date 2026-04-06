import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/icon_mapper.dart';
import '../../domain/models/ledger_models.dart';
import '../entry/transaction_sheet.dart';
import '../shared/section_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(homeDashboardProvider);

    return SafeArea(
      child: dashboardAsync.when(
        data: (dashboard) => _HomeContent(dashboard: dashboard),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.dashboard});

  final DashboardSnapshot dashboard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        Text('青账', style: theme.textTheme.displaySmall?.copyWith(fontSize: 42)),
        const SizedBox(height: 8),
        Text(
          '${formatMonthLabel(DateTime.now())} · 把每一笔花费记得清楚一点',
          style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.inkMuted),
        ),
        const SizedBox(height: 20),
        HomeSummaryCard(summary: dashboard.summary),
        const SizedBox(height: 20),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: '快捷操作', subtitle: '用最少的点击，完成今天的记录'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionButton(
                      label: '记支出',
                      color: AppTheme.coral,
                      icon: Icons.south_west_rounded,
                      onTap: () => showLedgerEntrySheet(
                        context,
                        initialType: TransactionType.expense,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionButton(
                      label: '记收入',
                      color: AppTheme.pine,
                      icon: Icons.north_east_rounded,
                      onTap: () => showLedgerEntrySheet(
                        context,
                        initialType: TransactionType.income,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionButton(
                      label: '去转账',
                      color: const Color(0xFF6F809A),
                      icon: Icons.sync_alt_rounded,
                      onTap: () => showLedgerEntrySheet(
                        context,
                        initialType: TransactionType.transfer,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: '账户总览', subtitle: '余额实时聚合计算，不做冗余存储'),
              const SizedBox(height: 16),
              if (dashboard.accounts.isEmpty)
                const Text('还没有账户，去“我的”里添加一个吧。')
              else
                SizedBox(
                  height: 116,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final account = dashboard.accounts[index];
                      return _AccountOverviewChip(account: account);
                    },
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemCount: dashboard.accounts.length,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: '最近流水', subtitle: '最近 6 笔交易会优先显示在这里'),
              const SizedBox(height: 16),
              if (dashboard.recentTransactions.isEmpty)
                const Text('还没有流水，先记录今天的第一笔吧。')
              else
                ...dashboard.recentTransactions.map(
                  (transaction) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _TransactionPreviewTile(transaction: transaction),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class HomeSummaryCard extends StatelessWidget {
  const HomeSummaryCard({super.key, required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF234E41), Color(0xFF2E6453), Color(0xFF365F54)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A173027),
            blurRadius: 28,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '本月结余',
            style: theme.textTheme.labelLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            formatCurrency(summary.net, withSign: true),
            style: theme.textTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontSize: 40,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: '收入',
                  value: formatCurrency(summary.income),
                  accent: const Color(0xFF7BD6A7),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetric(
                  label: '支出',
                  value: formatCurrency(summary.expense),
                  accent: const Color(0xFFFFB79A),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetric(
                  label: '转账',
                  value: formatCurrency(summary.transfer),
                  accent: const Color(0xFFF0D28C),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountOverviewChip extends StatelessWidget {
  const _AccountOverviewChip({required this.account});

  final AccountSnapshot account;

  @override
  Widget build(BuildContext context) {
    final color = colorFromInt(account.color);

    return Container(
      width: 160,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(materialIcon(account.icon), color: color),
          ),
          const Spacer(),
          Text(account.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            formatCurrency(account.balance),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppTheme.ink),
          ),
        ],
      ),
    );
  }
}

class _TransactionPreviewTile extends StatelessWidget {
  const _TransactionPreviewTile({required this.transaction});

  final EnrichedTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final accent = switch (transaction.type) {
      TransactionType.expense => AppTheme.coral,
      TransactionType.income => AppTheme.pine,
      TransactionType.transfer => const Color(0xFF6F809A),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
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
          const SizedBox(width: 12),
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
                const SizedBox(height: 3),
                Text(
                  transaction.note?.isNotEmpty == true
                      ? transaction.note!
                      : transaction.type == TransactionType.transfer
                      ? '${transaction.accountName} → ${transaction.toAccountName ?? ''}'
                      : transaction.accountName,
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
              const SizedBox(height: 2),
              Text(
                formatShortDate(transaction.occurredAt),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
