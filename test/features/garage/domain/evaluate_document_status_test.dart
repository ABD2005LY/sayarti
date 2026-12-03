import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/features/garage/domain/usecases/evaluate_document_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const evaluate = EvaluateDocumentStatus();

  test('warns in the last 30 days and is overdue once expired (REM-02)', () {
    expect(evaluate(dayFromToday(31), testToday).level, DueLevel.onTrack);
    expect(evaluate(dayFromToday(30), testToday).level, DueLevel.dueSoon);
    expect(evaluate(testToday, testToday).level, DueLevel.dueSoon);
    final expired = evaluate(dayFromToday(-3), testToday);
    expect(expired.level, DueLevel.overdue);
    expect(expired.daysLeft, -3);
  });
}
