import 'package:sayarti/core/demo/demo_ids.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_author.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// The demo service history, dated relative to [today] like the demo cars.
List<ServiceEntry> demoServices(DateTime today) {
  const workshop = ServiceAuthor(
    kind: AuthorKind.workshop,
    id: DemoIds.hamza,
    name: 'Hamza Auto Service',
  );
  const salem = ServiceAuthor(
    kind: AuthorKind.owner,
    id: DemoIds.salem,
    name: 'Salem Ali',
  );
  const nour = ServiceAuthor(
    kind: AuthorKind.owner,
    id: DemoIds.nour,
    name: 'Nour Mohammed',
  );
  var sequence = 0;
  ServiceEntry entry(
    String carId,
    ServiceType type,
    int km,
    int daysAgo,
    double cost,
    ServiceAuthor by, [
    String notes = '',
  ]) => ServiceEntry(
    id: 's-${++sequence}',
    carId: carId,
    type: type,
    km: km,
    date: DateTime(today.year, today.month, today.day - daysAgo),
    cost: cost,
    addedBy: by,
    notes: notes,
  );

  return [
    entry(
      DemoIds.elantra,
      ServiceType.oil,
      139800,
      110,
      210,
      workshop,
      '5W-30 semi-synthetic, 4 L',
    ),
    entry(DemoIds.elantra, ServiceType.oilFilter, 139800, 110, 45, workshop),
    entry(
      DemoIds.elantra,
      ServiceType.brakes,
      137400,
      150,
      320,
      workshop,
      'Front pads',
    ),
    entry(DemoIds.elantra, ServiceType.airFilter, 138300, 135, 60, workshop),
    entry(DemoIds.elantra, ServiceType.battery, 134400, 200, 450, salem),
    entry(DemoIds.elantra, ServiceType.oil, 132600, 230, 195, workshop),
    entry(DemoIds.elantra, ServiceType.oilFilter, 132600, 230, 40, workshop),
    entry(
      DemoIds.elantra,
      ServiceType.tires,
      132000,
      240,
      1400,
      salem,
      '4 new tires',
    ),
    entry(DemoIds.elantra, ServiceType.oil, 126000, 340, 190, workshop),
    entry(
      DemoIds.corolla,
      ServiceType.oil,
      60000,
      70,
      260,
      workshop,
      '0W-20 synthetic',
    ),
    entry(DemoIds.corolla, ServiceType.oilFilter, 60000, 70, 50, workshop),
    entry(DemoIds.corolla, ServiceType.airFilter, 60000, 70, 55, workshop),
    entry(DemoIds.corolla, ServiceType.brakes, 53400, 260, 280, workshop),
    entry(DemoIds.corolla, ServiceType.oil, 48500, 400, 240, salem),
    entry(DemoIds.picanto, ServiceType.oil, 91200, 190, 150, workshop),
    entry(DemoIds.picanto, ServiceType.oilFilter, 91200, 190, 35, workshop),
    entry(DemoIds.picanto, ServiceType.tires, 88000, 300, 900, nour),
  ];
}
