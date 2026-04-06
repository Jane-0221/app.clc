import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../entry/transaction_sheet.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: navigationShell,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showLedgerEntrySheet(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('记一笔'),
        ),
        bottomNavigationBar: BottomAppBar(
          height: 82,
          elevation: 0,
          color: Colors.white.withValues(alpha: 0.92),
          surfaceTintColor: Colors.transparent,
          notchMargin: 10,
          shape: const CircularNotchedRectangle(),
          child: Row(
            children: [
              _NavButton(
                icon: Icons.home_rounded,
                label: '首页',
                selected: navigationShell.currentIndex == 0,
                onTap: () => _goBranch(0),
              ),
              _NavButton(
                icon: Icons.receipt_long_rounded,
                label: '流水',
                selected: navigationShell.currentIndex == 1,
                onTap: () => _goBranch(1),
              ),
              const Spacer(),
              _NavButton(
                icon: Icons.pie_chart_rounded,
                label: '统计',
                selected: navigationShell.currentIndex == 2,
                onTap: () => _goBranch(2),
              ),
              _NavButton(
                icon: Icons.tune_rounded,
                label: '我的',
                selected: navigationShell.currentIndex == 3,
                onTap: () => _goBranch(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.pine : AppTheme.inkMuted;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
