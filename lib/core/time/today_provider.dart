import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayarti/core/time/calendar.dart';

/// Today's calendar day.
///
/// Read through a provider rather than `DateTime.now()` in widgets so widget
/// tests can pin the date.
final todayProvider = Provider<DateTime>((ref) => calendarDay(DateTime.now()));
