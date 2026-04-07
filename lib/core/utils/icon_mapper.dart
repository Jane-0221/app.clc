import 'package:flutter/material.dart';

IconData materialIcon(int codePoint) {
  return _materialIconMap[codePoint] ?? Icons.help_outline_rounded;
}

const Map<int, IconData> _materialIconMap = {
  0xe850: Icons.account_balance_wallet_rounded,
  0xe84f: Icons.account_balance_rounded,
  0xe870: Icons.credit_card_rounded,
  0xf8ff: Icons.wallet_rounded,
  0xe8a1: Icons.payments_rounded,
  0xf7d8: Icons.savings_rounded,
  0xe56c: Icons.restaurant_rounded,
  0xe571: Icons.local_taxi_rounded,
  0xf1cc: Icons.shopping_bag_rounded,
  0xe88a: Icons.home_rounded,
  0xe40f: Icons.movie_rounded,
  0xe548: Icons.local_hospital_rounded,
  0xe80c: Icons.school_rounded,
  0xe8f9: Icons.work_rounded,
  0xe8b8: Icons.trending_up_rounded,
  0xe227: Icons.attach_money_rounded,
};

final List<int> accountIconPresets = [
  Icons.account_balance_wallet_rounded.codePoint,
  Icons.account_balance_rounded.codePoint,
  Icons.credit_card_rounded.codePoint,
  Icons.wallet_rounded.codePoint,
  Icons.payments_rounded.codePoint,
  Icons.savings_rounded.codePoint,
];

final List<int> categoryIconPresets = [
  Icons.restaurant_rounded.codePoint,
  Icons.local_taxi_rounded.codePoint,
  Icons.shopping_bag_rounded.codePoint,
  Icons.home_rounded.codePoint,
  Icons.movie_rounded.codePoint,
  Icons.local_hospital_rounded.codePoint,
  Icons.school_rounded.codePoint,
  Icons.work_rounded.codePoint,
  Icons.trending_up_rounded.codePoint,
  Icons.attach_money_rounded.codePoint,
];

const List<int> colorPresets = [
  0xFF285A4A,
  0xFFE47E5E,
  0xFFF1C47A,
  0xFF547FA0,
  0xFF8C6D62,
  0xFF839C6D,
  0xFFB3664D,
  0xFF6F809A,
];
