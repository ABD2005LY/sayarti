import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';

/// Placeholder until the screen is built.
class ScanQrScreen extends StatelessWidget {
  /// Creates the screen.
  const new({this.initialCode, super.key});

  /// A code to fill in, such as one passed from the owner's QR screen.
  final String? initialCode;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(context.l10n.workshopScan)));
}
