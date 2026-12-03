import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';

void main() {
  test('Ok exposes its value and no failure', () {
    const Result<int> result = Ok(4);
    expect(result.valueOrNull, 4);
    expect(result.failureOrNull, isNull);
  });

  test('Err exposes its failure and no value', () {
    const Result<int> result = Err(OdometerLowerFailure(120));
    expect(result.valueOrNull, isNull);
    expect(
      result.failureOrNull,
      isA<OdometerLowerFailure>().having((f) => f.lastKm, 'lastKm', 120),
    );
  });
}
