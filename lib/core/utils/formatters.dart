import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

DateTime monthAnchor(DateTime value) => DateTime(value.year, value.month);

bool isSameMonth(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month;
}

String formatCurrency(
  int amountInCents, {
  bool withSign = false,
  bool withSymbol = true,
}) {
  final format = NumberFormat.currency(
    locale: 'zh_CN',
    symbol: withSymbol ? '¥' : '',
    decimalDigits: 2,
  );
  final absoluteValue = amountInCents.abs() / 100;
  final rendered = format.format(absoluteValue).trim();
  final prefix = withSign
      ? amountInCents > 0
            ? '+'
            : amountInCents < 0
            ? '-'
            : ''
      : amountInCents < 0
      ? '-'
      : '';
  return '$prefix$rendered';
}

String formatMonthLabel(DateTime date) {
  return DateFormat('yyyy年M月', 'zh_CN').format(date);
}

String formatShortDate(DateTime date) {
  return DateFormat('M月d日', 'zh_CN').format(date);
}

String formatDayLabel(DateTime date) {
  return DateFormat('M月d日 EEE', 'zh_CN').format(date);
}

String formatDateTimeLabel(DateTime date) {
  return DateFormat('yyyy年M月d日 HH:mm', 'zh_CN').format(date);
}

int? parseAmountToCents(String raw) {
  final normalized = raw.trim().replaceAll(',', '');
  if (normalized.isEmpty) {
    return null;
  }
  final match = RegExp(r'^\d+(\.\d{0,2})?$').firstMatch(normalized);
  if (match == null) {
    return null;
  }

  final parts = normalized.split('.');
  final whole = int.tryParse(parts.first);
  if (whole == null) {
    return null;
  }
  final fraction = parts.length == 2 ? parts.last.padRight(2, '0') : '00';
  final decimal = int.tryParse(fraction.substring(0, 2));
  if (decimal == null) {
    return null;
  }
  return whole * 100 + decimal;
}

String formatAmountInput(int amountInCents) {
  return (amountInCents / 100).toStringAsFixed(2);
}

String compactPercent(double value) {
  return NumberFormat.decimalPercentPattern(
    locale: 'zh_CN',
    decimalDigits: 0,
  ).format(value);
}

Color colorFromInt(int value) => Color(value);
