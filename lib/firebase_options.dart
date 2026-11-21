// Firebase configuration for the apps registered in project sayarti-6161.
//
// Written from `firebase apps:sdkconfig` output in the same shape that
// `flutterfire configure` produces. These values identify the project; they
// are not secrets. Access is controlled by Security Rules and App Check.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// [FirebaseOptions] for the platform the app is running on.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Sayarti is not configured for the web.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'Sayarti is configured for Android and iOS only.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAsGxww3IG7wcKqo4YZi4Y9W2URL8uFeCA',
    appId: '1:820022548666:android:e8f6dd9c23faec1bbc4a83',
    messagingSenderId: '820022548666',
    projectId: 'sayarti-6161',
    storageBucket: 'sayarti-6161.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAFIxEIHDFO-jA_pLwAqI5Heitsoha_r1o',
    appId: '1:820022548666:ios:2254a1d8a828c6e1bc4a83',
    messagingSenderId: '820022548666',
    projectId: 'sayarti-6161',
    storageBucket: 'sayarti-6161.firebasestorage.app',
    iosBundleId: 'com.abd2005ly.sayarti',
  );
}
