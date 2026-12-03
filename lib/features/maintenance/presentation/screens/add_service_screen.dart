import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// Placeholder until the screen is built.
class AddServiceScreen extends StatelessWidget {
  /// Creates the screen.
  const new({required this.carId, this.initialType, this.token, super.key});

  /// The car the service is added to.
  final String carId;

  /// The type to preselect, such as when a reminder is marked done.
  final ServiceType? initialType;

  /// The redeemed QR token when a workshop adds the service (WS-02).
  final String? token;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(context.l10n.addServiceTitle)));
}
