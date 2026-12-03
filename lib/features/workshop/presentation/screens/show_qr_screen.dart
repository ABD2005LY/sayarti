import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';

/// Placeholder until the screen is built.
class ShowQrScreen extends StatelessWidget {
  /// Creates the screen.
  const new({required this.carId, super.key});

  /// The car the code unlocks.
  final String carId;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(context.l10n.qrTitle)));
}
