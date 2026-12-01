/// Number formatting shared by the projection screens and onboarding.
library;

String _commas(int n) {
  final s = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// `formatCurrency` — compact axis/card label: -$12k, $1.2M.
String formatCurrency(double n) {
  final abs = n.abs();
  final sign = n < 0 ? '-' : '';
  if (abs >= 1000000) return '$sign\$${(abs / 1000000).toStringAsFixed(1)}M';
  if (abs >= 1000) return '$sign\$${(abs / 1000).round()}k';
  return '$sign\$${abs.round()}';
}

/// `formatDollar` — full precision with commas and a unicode minus.
String formatDollar(double v) {
  final abs = v.abs().round();
  final sign = v < 0 ? '−' : '';
  return '$sign\$${_commas(abs)}';
}

/// onboarding `formatDollars` — `$1,234.56`.
String formatDollars(double v) {
  final fixed = v.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final sign = v < 0 ? '-' : '';
  return '$sign\$${_commas(int.parse(parts[0]))}.${parts[1]}';
}

/// onboarding `formatPercent` — input is a fraction (0.015 → 1.50%).
String formatPercent(double v) => '${(v * 100).toStringAsFixed(2)}%';

String formatMonths(double v) => '${v.round()} mo';

/// JS-style number → string (drops a trailing `.0`), used where the React code
/// interpolates a raw number into text, e.g. `${growthRate}%`.
String num0(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();
