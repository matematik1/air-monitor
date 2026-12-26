import 'package:air_monitor_core/air_monitor_core.dart';

/// Reads an amount typed by a person: `4500`, `4 500`, `120,50`, `120.5`.
/// Returns `null` for anything ambiguous or not positive.
Money? parseTypedAmount(String input, Currency currency) {
  final text = input.replaceAll(RegExp(r'[\s\u00A0\u202F]'), '').replaceAll(',', '.');
  if (!RegExp(r'^\d{1,9}(\.\d{1,2})?$').hasMatch(text)) return null;
  final amount = Money.parse(text, currency);
  return amount.isPositive ? amount : null;
}

/// Editable form of an amount, without grouping.
String typedAmount(Money amount) {
  final text = amount.toDecimalString();
  return text.endsWith('.00') ? text.substring(0, text.length - 3) : text;
}
