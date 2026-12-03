import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/app.dart';
import 'package:sayarti/firebase_options.dart';

Future<void> main() async {
  // Firebase talks to platform channels, which need the binding first.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: SayartiApp()));
}
