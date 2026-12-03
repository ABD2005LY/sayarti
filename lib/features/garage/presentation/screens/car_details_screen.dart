import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';

/// Placeholder until the screen is built.
class CarDetailsScreen extends StatelessWidget {
  /// Creates the screen.
  const new({required this.carId, super.key});

  /// The car shown.
  final String carId;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(context.l10n.carHistory)));
}
