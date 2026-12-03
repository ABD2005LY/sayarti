import 'package:sayarti/core/demo/demo_ids.dart';
import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';

/// The demo cars, dated relative to [today] so the demo always shows the same
/// mix of on-track, due-soon and overdue items.
List<Car> demoCars(DateTime today) {
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);
  return [
    Car(
      id: DemoIds.elantra,
      ownerId: DemoIds.salem,
      make: 'Hyundai',
      model: 'Elantra',
      year: 2013,
      plate: '5-482913',
      lastKm: 145200,
      lastKmDate: day(-20),
      avgDailyKm: 60,
      oilType: OilType.semiSynthetic,
      insuranceExpiry: day(12),
      registrationExpiry: day(160),
    ),
    Car(
      id: DemoIds.corolla,
      ownerId: DemoIds.salem,
      make: 'Toyota',
      model: 'Corolla',
      year: 2018,
      plate: '8-120577',
      lastKm: 62300,
      lastKmDate: day(-5),
      avgDailyKm: 35,
      oilType: OilType.synthetic,
      insuranceExpiry: day(200),
      registrationExpiry: day(-3),
    ),
    Car(
      id: DemoIds.picanto,
      ownerId: DemoIds.nour,
      make: 'Kia',
      model: 'Picanto',
      year: 2016,
      plate: '5-339104',
      lastKm: 98400,
      lastKmDate: day(-30),
      avgDailyKm: 45,
      oilType: OilType.mineral,
      insuranceExpiry: day(90),
      registrationExpiry: day(45),
    ),
  ];
}
