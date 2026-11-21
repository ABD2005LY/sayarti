import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const SayartiApp());
}

/// Root widget of the app.
///
/// A placeholder until the app shell (theme, localisation, router) lands in
/// T-012; it has no text so that no string bypasses the ARB files.
class SayartiApp extends StatelessWidget {
  /// Creates the root widget.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Icon(Icons.directions_car, size: 96))),
    );
  }
}
