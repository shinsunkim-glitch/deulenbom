import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return web;
      case TargetPlatform.android:
        return web;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBrHO7-_hHdqRb1TptYWTWFIGCf8P_f7yY',
    authDomain: 'deulenbom.firebaseapp.com',
    projectId: 'deulenbom',
    storageBucket: 'deulenbom.firebasestorage.app',
    messagingSenderId: '114613032737',
    appId: '1:114613032737:web:c2f90e333c938459405060',
  );
}
