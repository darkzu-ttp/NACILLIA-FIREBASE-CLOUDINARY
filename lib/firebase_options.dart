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
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBGToGXr0UOiOaxL8KU0LkOVQKpo4_Fh5M',
    appId: '1:120959232701:web:96cd9c7d633c5c2f74e5d4',
    messagingSenderId: '120959232701',
    projectId: 'fir-nacilla',
    authDomain: 'fir-nacilla.firebaseapp.com',
    storageBucket: 'fir-nacilla.firebasestorage.app',
    measurementId: 'G-3DWHS9L8BM',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDnJoV6FnRy5pni2sKR3NIXaGN_ZKIRyvg',
    appId: '1:120959232701:android:8dcd8eb911feec3874e5d4',
    messagingSenderId: '120959232701',
    projectId: 'fir-nacilla',
    storageBucket: 'fir-nacilla.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDnJoV6FnRy5pni2sKR3NIXaGN_ZKIRyvg',
    appId: '1:120959232701:ios:8dcd8eb911feec3874e5d4',
    messagingSenderId: '120959232701',
    projectId: 'fir-nacilla',
    storageBucket: 'fir-nacilla.firebasestorage.app',
    iosBundleId: 'com.example.firebaseCrud',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDnJoV6FnRy5pni2sKR3NIXaGN_ZKIRyvg',
    appId: '1:120959232701:macos:8dcd8eb911feec3874e5d4',
    messagingSenderId: '120959232701',
    projectId: 'fir-nacilla',
    storageBucket: 'fir-nacilla.firebasestorage.app',
    iosBundleId: 'com.example.firebaseCrud',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDnJoV6FnRy5pni2sKR3NIXaGN_ZKIRyvg',
    appId: '1:120959232701:windows:8dcd8eb911feec3874e5d4',
    messagingSenderId: '120959232701',
    projectId: 'fir-nacilla',
    storageBucket: 'fir-nacilla.firebasestorage.app',
  );
}
