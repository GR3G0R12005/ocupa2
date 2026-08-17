import 'package:intl/intl.dart';

/// Utilidades de formato para fechas y montos.
class Fmt {
  Fmt._();

  static final _dateFmt = DateFormat('dd/MM/yyyy');
  static final _dateTimeFmt = DateFormat('dd/MM/yyyy hh:mm a');
  static final _apiDate = DateFormat('yyyy-MM-dd');

  static DateTime? tryParse(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  /// Fecha corta: 17/08/2026. Acepta String ISO o DateTime.
  static String date(dynamic value) {
    final d = tryParse(value);
    return d == null ? '—' : _dateFmt.format(d.toLocal());
  }

  /// Fecha con hora.
  static String dateTime(dynamic value) {
    final d = tryParse(value);
    return d == null ? '—' : _dateTimeFmt.format(d.toLocal());
  }

  /// Convierte un DateTime al formato que espera el API (yyyy-MM-dd).
  static String apiDate(DateTime d) => _apiDate.format(d);

  /// Monto con moneda: "RD$ 1,500.00".
  static String money(num? amount, {String currency = 'DOP'}) {
    if (amount == null) return '—';
    final symbol = currency == 'USD' ? 'US\$' : 'RD\$';
    final f = NumberFormat.currency(symbol: '$symbol ', decimalDigits: 2);
    return f.format(amount);
  }
}
