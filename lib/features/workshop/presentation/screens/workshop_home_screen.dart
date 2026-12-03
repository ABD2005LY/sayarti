import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';

/// Placeholder until the screen is built.
class WorkshopHomeScreen extends StatelessWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(context.l10n.workshopCustomers)));
}
