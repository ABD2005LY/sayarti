import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Number and date formatting for the current language.
///
/// Digits stay Latin (0-9) in Arabic too: odometers, plates and receipts in
/// Libya are written that way, and the prototype tested well with them.
class AppFormat {
  /// Creates the formatter for a language code such as `ar` or `en`.
  new(this.languageCode);

  /// The language the dates are written in.
  final String languageCode;

  static final NumberFormat _grouped = NumberFormat.decimalPattern('en');
  static final NumberFormat _money = NumberFormat('#,##0.##', 'en');

  DateFormat _date(String pattern) =>
      DateFormat(pattern, languageCode)..useNativeDigits = false;

  /// Whole kilometres with thousands separators: `145,200`.
  String km(int value) => _grouped.format(value);

  /// Any whole number with thousands separators.
  String number(num value) => _grouped.format(value.round());

  /// An amount of money without the currency: `1,400` or `12.5`.
  String money(num value) => _money.format(value);

  /// A calendar day such as `3 Dec 2026`.
  String date(DateTime day) => _date('d MMM y').format(day);

  /// A short month name such as `Dec`.
  String monthShort(DateTime day) => _date('MMM').format(day);

  /// A month and year such as `December 2026`.
  String monthYear(DateTime day) => _date('MMMM y').format(day);

  /// A time of day such as `09:41`.
  String time(DateTime moment) => _date('HH:mm').format(moment);
}

/// Access to [AppFormat] for the locale of a widget.
extension AppFormatContext on BuildContext {
  /// The formatter for the current locale.
  AppFormat get fmt => AppFormat(Localizations.localeOf(this).languageCode);
}
