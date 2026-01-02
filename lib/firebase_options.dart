import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAuhd3DOTHdrMx8YOEjS0hU1Ax5tMOju68',
    appId: '1:204415229392:web:783f9b2d8d85f7e6b56dd5', // Masked/Guessed but using the same project number
    messagingSenderId: '204415229392',
    projectId: 'openalfred-security-cam',
    authDomain: 'openalfred-security-cam.firebaseapp.com',
    storageBucket: 'openalfred-security-cam.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAuhd3DOTHdrMx8YOEjS0hU1Ax5tMOju68',
    appId: '1:204415229392:android:331558476d011b9cb56dd5',
    messagingSenderId: '204415229392',
    projectId: 'openalfred-security-cam',
    storageBucket: 'openalfred-security-cam.firebasestorage.app',
  );
}
