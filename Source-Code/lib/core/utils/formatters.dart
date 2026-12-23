class Formatters {
  Formatters._();

  static String currency(num amount) => '₹${amount.toStringAsFixed(2)}';
}
