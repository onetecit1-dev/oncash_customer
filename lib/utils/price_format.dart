import 'package:intl/intl.dart';

final NumberFormat _inr = NumberFormat.decimalPattern('en_IN');

/// Formats an amount in Indian style without decimals, e.g. 12590 -> "12,590".
String formatAmount(dynamic value) {
  if (value == null) return '0';
  final num? n = value is num ? value : num.tryParse(value.toString().trim());
  if (n == null) return value.toString();
  return _inr.format(n.round());
}

/// Same as [formatAmount] with the rupee sign, e.g. "₹12,590".
String formatRupees(dynamic value) => '₹${formatAmount(value)}';
