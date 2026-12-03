import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/maintenance/domain/usecases/latest_by_type.dart';

import '../../../helpers/fixtures.dart';

void main() {
  const latest = LatestByType();

  test('keeps the latest record of each type', () {
    final result = latest([
      testService(id: 'a', type: ServiceType.oil, km: 1000, daysAgo: 300),
      testService(id: 'b', type: ServiceType.oil, km: 5000, daysAgo: 100),
      testService(id: 'c', type: ServiceType.brakes, km: 4000, daysAgo: 150),
    ]);
    expect(result[ServiceType.oil]?.id, 'b');
    expect(result[ServiceType.brakes]?.id, 'c');
    expect(result.containsKey(ServiceType.tires), isFalse);
  });

  test('on the same day the higher reading wins', () {
    final result = latest([
      testService(id: 'low', type: ServiceType.oil, km: 1000, daysAgo: 5),
      testService(id: 'high', type: ServiceType.oil, km: 1200, daysAgo: 5),
    ]);
    expect(result[ServiceType.oil]?.id, 'high');
  });
}
