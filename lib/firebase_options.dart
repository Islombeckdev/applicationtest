// Replace this file by running: dart pub global activate flutterfire_cli && flutterfire configure
// Values below are placeholders so the project compiles before configuration.

import "package:firebase_core/firebase_core.dart" show FirebaseOptions;
import "package:flutter/foundation.dart"
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        // Desktop demo: iOS Firebase app config is reused until flutterfire adds macOS.
        return ios;
      default:
        throw UnsupportedError(
          "Bu loyiha Android, iOS va macOS uchun sozlangan.",
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "REPLACE_ME",
    appId: "1:000000000000:web:0000000000000000000000",
    messagingSenderId: "000000000000",
    projectId: "kahoot-mvp-demo",
    authDomain: "kahoot-mvp-demo.firebaseapp.com",
    storageBucket: "kahoot-mvp-demo.appspot.com",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "REPLACE_ME",
    appId: "1:000000000000:android:0000000000000000000000",
    messagingSenderId: "000000000000",
    projectId: "kahoot-mvp-demo",
    storageBucket: "kahoot-mvp-demo.appspot.com",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "REPLACE_ME",
    appId: "1:000000000000:ios:0000000000000000000000",
    messagingSenderId: "000000000000",
    projectId: "kahoot-mvp-demo",
    storageBucket: "kahoot-mvp-demo.appspot.com",
    iosBundleId: "com.example.kahoot_mvp",
  );
}
