String? requiredText(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'This field is required.';
  }
  return null;
}

String? positiveQuantity(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter a quantity.';
  }
  final quantity = double.tryParse(value.trim());
  if (quantity == null || !quantity.isFinite || quantity <= 0) {
    return 'Enter a positive number.';
  }
  return null;
}
