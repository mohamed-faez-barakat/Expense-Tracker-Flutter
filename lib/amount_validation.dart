double? parsePositiveAmount(String value) {
  final amount = double.tryParse(value.trim());
  return amount != null && amount.isFinite && amount > 0 ? amount : null;
}
