const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatCurrency(double amount) => '\$${amount.toStringAsFixed(2)}';

String formatDate(DateTime date) => '${_months[date.month - 1]} ${date.day}, ${date.year}';
