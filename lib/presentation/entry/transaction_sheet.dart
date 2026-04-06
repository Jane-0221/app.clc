import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/ledger_models.dart';
import '../shared/section_card.dart';

Future<void> showLedgerEntrySheet(
  BuildContext context, {
  TransactionType initialType = TransactionType.expense,
  EnrichedTransaction? editing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) =>
        LedgerEntrySheet(initialType: initialType, editing: editing),
  );
}

class LedgerEntrySheet extends ConsumerStatefulWidget {
  const LedgerEntrySheet({
    super.key,
    this.initialType = TransactionType.expense,
    this.editing,
  });

  final TransactionType initialType;
  final EnrichedTransaction? editing;

  @override
  ConsumerState<LedgerEntrySheet> createState() => _LedgerEntrySheetState();
}

class _LedgerEntrySheetState extends ConsumerState<LedgerEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  DateTime _occurredAt = DateTime.now();
  int? _accountId;
  int? _toAccountId;
  int? _categoryId;

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    _type = editing?.type ?? widget.initialType;
    _amountController = TextEditingController(
      text: editing == null ? '' : formatAmountInput(editing.amount),
    );
    _noteController = TextEditingController(text: editing?.note ?? '');
    _occurredAt = editing?.occurredAt ?? DateTime.now();
    _accountId = editing?.accountId;
    _toAccountId = editing?.toAccountId;
    _categoryId = editing?.categoryId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('zh', 'CN'),
    );
    if (picked != null) {
      setState(() => _occurredAt = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = parseAmountToCents(_amountController.text);
    if (amount == null || amount <= 0 || _accountId == null) {
      return;
    }

    final input = TransactionEntryInput(
      type: _type,
      accountId: _accountId!,
      toAccountId: _type == TransactionType.transfer ? _toAccountId : null,
      categoryId: _type == TransactionType.transfer ? null : _categoryId,
      amount: amount,
      occurredAt: _occurredAt,
      note: _noteController.text,
    );

    await ref
        .read(transactionMutationControllerProvider.notifier)
        .saveTransaction(input, id: widget.editing?.id);

    final state = ref.read(transactionMutationControllerProvider);
    if (state.hasError) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.error.toString())));
      }
      return;
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    final editing = widget.editing;
    if (editing == null) {
      return;
    }
    await ref
        .read(transactionMutationControllerProvider.notifier)
        .deleteTransaction(editing.id);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(
      categoriesProvider(
        _type == TransactionType.expense
            ? CategoryType.expense
            : _type == TransactionType.income
            ? CategoryType.income
            : null,
      ),
    );
    final mutation = ref.watch(transactionMutationControllerProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SectionHeader(
                title: widget.editing == null ? '记一笔' : '编辑流水',
                subtitle: '3 步完成今天的收支记录',
                action: widget.editing == null
                    ? null
                    : TextButton(
                        onPressed: mutation.isLoading ? null : _delete,
                        child: const Text('删除'),
                      ),
              ),
              const SizedBox(height: 20),
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('支出'),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('收入'),
                  ),
                  ButtonSegment(
                    value: TransactionType.transfer,
                    label: Text('转账'),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) {
                  setState(() {
                    _type = selection.first;
                    if (_type == TransactionType.transfer) {
                      _categoryId = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('amountField'),
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: '金额',
                  hintText: '输入金额，如 48.50',
                ),
                validator: (value) {
                  final amount = parseAmountToCents(value ?? '');
                  if (amount == null || amount <= 0) {
                    return '请输入正确金额';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              accountsAsync.when(
                data: (accounts) {
                  final activeAccounts = accounts
                      .where((item) => !item.isArchived)
                      .toList();
                  final items = activeAccounts
                      .map(
                        (account) => DropdownMenuItem<int>(
                          value: account.id,
                          child: Text(account.name),
                        ),
                      )
                      .toList();

                  return Column(
                    children: [
                      DropdownButtonFormField<int>(
                        key: const Key('accountField'),
                        initialValue:
                            activeAccounts.any((item) => item.id == _accountId)
                            ? _accountId
                            : null,
                        decoration: InputDecoration(
                          labelText: _type == TransactionType.transfer
                              ? '转出账户'
                              : '账户',
                        ),
                        items: items,
                        onChanged: (value) =>
                            setState(() => _accountId = value),
                        validator: (value) => value == null ? '请选择账户' : null,
                      ),
                      if (_type == TransactionType.transfer) ...[
                        const SizedBox(height: 14),
                        DropdownButtonFormField<int>(
                          key: const Key('toAccountField'),
                          initialValue:
                              activeAccounts.any(
                                (item) => item.id == _toAccountId,
                              )
                              ? _toAccountId
                              : null,
                          decoration: const InputDecoration(labelText: '转入账户'),
                          items: items,
                          onChanged: (value) =>
                              setState(() => _toAccountId = value),
                          validator: (value) {
                            if (_type != TransactionType.transfer) {
                              return null;
                            }
                            if (value == null) {
                              return '请选择转入账户';
                            }
                            if (value == _accountId) {
                              return '转入账户不能与转出账户相同';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: LinearProgressIndicator(),
                ),
                error: (error, _) => Text(error.toString()),
              ),
              if (_type != TransactionType.transfer) ...[
                const SizedBox(height: 14),
                categoriesAsync.when(
                  data: (categories) => DropdownButtonFormField<int>(
                    key: const Key('categoryField'),
                    initialValue:
                        categories.any((item) => item.id == _categoryId)
                        ? _categoryId
                        : null,
                    decoration: const InputDecoration(labelText: '分类'),
                    items: categories
                        .map(
                          (category) => DropdownMenuItem<int>(
                            value: category.id,
                            child: Text(category.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _categoryId = value),
                    validator: (value) {
                      if (_type == TransactionType.transfer) {
                        return null;
                      }
                      return value == null ? '请选择分类' : null;
                    },
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: LinearProgressIndicator(),
                  ),
                  error: (error, _) => Text(error.toString()),
                ),
              ],
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(20),
                child: SectionCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded, color: AppTheme.pine),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '记账日期',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(formatDayLabel(_occurredAt)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: '备注',
                  hintText: '可选，补充记录细节',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('submitTransactionButton'),
                  onPressed: mutation.isLoading ? null : _submit,
                  child: Text(mutation.isLoading ? '保存中...' : '保存记录'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
