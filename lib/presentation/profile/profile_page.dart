import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/icon_mapper.dart';
import '../../domain/models/ledger_models.dart';
import '../shared/section_card.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(categoriesProvider(null));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          Text('我的', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            '管理账户、分类和本地账本设置',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppTheme.inkMuted),
          ),
          const SizedBox(height: 20),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SectionHeader(title: '设置', subtitle: '首版只做本地账本，默认币种固定为人民币'),
                SizedBox(height: 16),
                _SettingTile(title: '默认币种', value: 'CNY / 人民币'),
                SizedBox(height: 10),
                _SettingTile(title: '数据存储', value: '本地 SQLite'),
                SizedBox(height: 10),
                _SettingTile(title: '应用锁', value: '首版暂未开启'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          accountsAsync.when(
            data: (accounts) => SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: '账户管理',
                    subtitle: '点击条目可编辑名称、初始余额和样式',
                    action: FilledButton.tonal(
                      onPressed: () => showAccountEditorSheet(context),
                      child: const Text('新增账户'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (accounts.isEmpty)
                    const Text('还没有账户。')
                  else
                    ...accounts.map(
                      (account) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ProfileAccountTile(account: account),
                      ),
                    ),
                ],
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text(error.toString()),
          ),
          const SizedBox(height: 20),
          categoriesAsync.when(
            data: (categories) {
              final expenseCategories = categories
                  .where((category) => category.type == CategoryType.expense)
                  .toList();
              final incomeCategories = categories
                  .where((category) => category.type == CategoryType.income)
                  .toList();
              return SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: '分类管理',
                      subtitle: '支持新增中文分类，自定义图标和颜色',
                      action: FilledButton.tonal(
                        onPressed: () => showCategoryEditorSheet(context),
                        child: const Text('新增分类'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('支出分类'),
                    const SizedBox(height: 12),
                    ...expenseCategories.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ProfileCategoryTile(category: category),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    const Text('收入分类'),
                    const SizedBox(height: 12),
                    ...incomeCategories.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ProfileCategoryTile(category: category),
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text(error.toString()),
          ),
        ],
      ),
    );
  }
}

Future<void> showAccountEditorSheet(
  BuildContext context, {
  AccountSnapshot? account,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => AccountEditorSheet(account: account),
  );
}

Future<void> showCategoryEditorSheet(
  BuildContext context, {
  CategoryItem? category,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => CategoryEditorSheet(category: category),
  );
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppTheme.inkMuted),
        ),
      ],
    );
  }
}

class _ProfileAccountTile extends StatelessWidget {
  const _ProfileAccountTile({required this.account});

  final AccountSnapshot account;

  @override
  Widget build(BuildContext context) {
    final color = colorFromInt(account.color);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => showAccountEditorSheet(context, account: account),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.76),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(materialIcon(account.icon), color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    account.type.label,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
                  ),
                ],
              ),
            ),
            Text(
              formatCurrency(account.balance),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCategoryTile extends StatelessWidget {
  const _ProfileCategoryTile({required this.category});

  final CategoryItem category;

  @override
  Widget build(BuildContext context) {
    final color = colorFromInt(category.color);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => showCategoryEditorSheet(context, category: category),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.76),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(materialIcon(category.icon), color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                category.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (category.isDefault)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.pine.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '预置',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: AppTheme.pine),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AccountEditorSheet extends ConsumerStatefulWidget {
  const AccountEditorSheet({super.key, this.account});

  final AccountSnapshot? account;

  @override
  ConsumerState<AccountEditorSheet> createState() => _AccountEditorSheetState();
}

class _AccountEditorSheetState extends ConsumerState<AccountEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _openingBalanceController;
  late AccountType _type;
  late int _selectedColor;
  late int _selectedIcon;

  @override
  void initState() {
    super.initState();
    final account = widget.account;
    _nameController = TextEditingController(text: account?.name ?? '');
    _openingBalanceController = TextEditingController(
      text: account == null ? '' : formatAmountInput(account.openingBalance),
    );
    _type = account?.type ?? AccountType.cash;
    _selectedColor = account?.color ?? colorPresets.first;
    _selectedIcon = account?.icon ?? accountIconPresets.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _openingBalanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ref
        .read(accountMutationControllerProvider.notifier)
        .saveAccount(
          AccountFormData(
            name: _nameController.text,
            type: _type,
            openingBalance:
                parseAmountToCents(_openingBalanceController.text) ?? 0,
            color: _selectedColor,
            icon: _selectedIcon,
          ),
          id: widget.account?.id,
        );

    final state = ref.read(accountMutationControllerProvider);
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

  Future<void> _archive() async {
    final account = widget.account;
    if (account == null) {
      return;
    }
    await ref
        .read(accountMutationControllerProvider.notifier)
        .archiveAccount(account.id, !account.isArchived);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mutation = ref.watch(accountMutationControllerProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: widget.account == null ? '新增账户' : '编辑账户',
                subtitle: '账户余额由初始余额和流水实时计算',
                action: widget.account == null
                    ? null
                    : TextButton(
                        onPressed: _archive,
                        child: Text(widget.account!.isArchived ? '恢复' : '归档'),
                      ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: '账户名称'),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? '请输入账户名称' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<AccountType>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: '账户类型'),
                items: AccountType.values
                    .map(
                      (type) => DropdownMenuItem<AccountType>(
                        value: type,
                        child: Text(type.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _type = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _openingBalanceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: '初始余额',
                  hintText: '不填默认为 0',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return null;
                  }
                  return parseAmountToCents(value) == null ? '请输入正确金额' : null;
                },
              ),
              const SizedBox(height: 16),
              Text('账户颜色', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: colorPresets
                    .map(
                      (color) => ChoiceChip(
                        label: const Text(''),
                        selected: _selectedColor == color,
                        onSelected: (_) =>
                            setState(() => _selectedColor = color),
                        avatar: CircleAvatar(
                          backgroundColor: colorFromInt(color),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              Text('账户图标', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: accountIconPresets
                    .map(
                      (icon) => ChoiceChip(
                        label: Icon(materialIcon(icon)),
                        selected: _selectedIcon == icon,
                        onSelected: (_) => setState(() => _selectedIcon = icon),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: mutation.isLoading ? null : _save,
                  child: Text(mutation.isLoading ? '保存中...' : '保存账户'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryEditorSheet extends ConsumerStatefulWidget {
  const CategoryEditorSheet({super.key, this.category});

  final CategoryItem? category;

  @override
  ConsumerState<CategoryEditorSheet> createState() =>
      _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends ConsumerState<CategoryEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late CategoryType _type;
  late int _selectedColor;
  late int _selectedIcon;

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _nameController = TextEditingController(text: category?.name ?? '');
    _type = category?.type ?? CategoryType.expense;
    _selectedColor = category?.color ?? colorPresets.first;
    _selectedIcon = category?.icon ?? categoryIconPresets.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ref
        .read(categoryMutationControllerProvider.notifier)
        .saveCategory(
          CategoryFormData(
            name: _nameController.text,
            type: _type,
            color: _selectedColor,
            icon: _selectedIcon,
            isDefault: widget.category?.isDefault ?? false,
          ),
          id: widget.category?.id,
        );

    final state = ref.read(categoryMutationControllerProvider);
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

  Future<void> _archive() async {
    final category = widget.category;
    if (category == null) {
      return;
    }
    await ref
        .read(categoryMutationControllerProvider.notifier)
        .archiveCategory(category.id, !category.isArchived);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mutation = ref.watch(categoryMutationControllerProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: widget.category == null ? '新增分类' : '编辑分类',
                subtitle: '首版只支持收入和支出分类',
                action: widget.category == null
                    ? null
                    : TextButton(
                        onPressed: _archive,
                        child: Text(widget.category!.isArchived ? '恢复' : '归档'),
                      ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: '分类名称'),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? '请输入分类名称' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<CategoryType>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: '分类类型'),
                items: CategoryType.values
                    .map(
                      (type) => DropdownMenuItem<CategoryType>(
                        value: type,
                        child: Text(type.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _type = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              Text('分类颜色', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: colorPresets
                    .map(
                      (color) => ChoiceChip(
                        label: const Text(''),
                        selected: _selectedColor == color,
                        onSelected: (_) =>
                            setState(() => _selectedColor = color),
                        avatar: CircleAvatar(
                          backgroundColor: colorFromInt(color),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              Text('分类图标', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: categoryIconPresets
                    .map(
                      (icon) => ChoiceChip(
                        label: Icon(materialIcon(icon)),
                        selected: _selectedIcon == icon,
                        onSelected: (_) => setState(() => _selectedIcon = icon),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: mutation.isLoading ? null : _save,
                  child: Text(mutation.isLoading ? '保存中...' : '保存分类'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
