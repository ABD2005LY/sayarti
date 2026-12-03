import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/time/calendar.dart';

/// A form field that shows a calendar day and opens the date picker.
///
/// Dates are picked, never typed, so they are always valid calendar days in
/// the user's language.
class DateField extends StatelessWidget {
  /// Creates the field.
  const new({
    required this.label,
    required this.value,
    required this.onPicked,
    required this.firstDate,
    required this.lastDate,
    this.errorText,
    super.key,
  });

  /// The field label.
  final String label;

  /// The chosen day, or null when none is chosen yet.
  final DateTime? value;

  /// Called with the picked day, time removed.
  final ValueChanged<DateTime> onPicked;

  /// The earliest day the picker offers.
  final DateTime firstDate;

  /// The latest day the picker offers.
  final DateTime lastDate;

  /// The validation message, if any.
  final String? errorText;

  Future<void> _pick(BuildContext context) async {
    final current = value;
    final initial = current == null || current.isAfter(lastDate)
        ? lastDate
        : current.isBefore(firstDate)
        ? firstDate
        : current;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onPicked(calendarDay(picked));
  }

  @override
  Widget build(BuildContext context) {
    final picked = value;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _pick(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(
          picked == null ? context.l10n.pickDate : context.fmt.date(picked),
        ),
      ),
    );
  }
}
