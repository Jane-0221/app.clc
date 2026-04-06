import 'package:flutter/material.dart';

IconData materialIcon(int codePoint) {
  return IconData(codePoint, fontFamily: 'MaterialIcons');
}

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
