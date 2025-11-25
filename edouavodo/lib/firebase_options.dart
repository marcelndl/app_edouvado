import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError('macOS non configuré');
      default:
        throw UnsupportedError('Cette plateforme n’est pas configurée');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIza....",
    appId: "1:1234567890:web:abcdef123456",
    messagingSenderId: "1234567890",
    projectId: "monprojet",
    storageBucket: "monprojet.appspot.com",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIza....",
    appId: "1:1234567890:web:abcdef123456",
    messagingSenderId: "1234567890",
    projectId: "monprojet",
    storageBucket: "monprojet.appspot.com",
    iosBundleId: "com.example.monapp", // mets ton bundle id ici
  );
}