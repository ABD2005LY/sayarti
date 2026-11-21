import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/firebase_options.dart';

Future<void> main() async {
  // Firebase talks to platform channels, which need the binding first.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
