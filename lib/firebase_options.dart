// File: lib/firebase_options.dart
// Firebase configuration for Restaurant App - 1771020158
// Sinh viên: Dương Ngọc Đông - MSV: 1771020158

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
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Web configuration from Firebase Console
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDdoQXqpPcYeTHG0q7l3vNHkdlL1qTElLs',
    appId: '1:152907586831:web:15f83b28d83453ab8cb27a',
    messagingSenderId: '152907586831',
    projectId: 'restaurant-1771020158',
    authDomain: 'restaurant-1771020158.firebaseapp.com',
    storageBucket: 'restaurant-1771020158.firebasestorage.app',
    measurementId: 'G-J8GRH7HXVD',
  );

  // Android configuration from google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCXDQfMavTcwIWt-wrKUyfCW7yQHPK3gbU',
    appId: '1:152907586831:android:27469a5ea3e38a838cb27a',
    messagingSenderId: '152907586831',
    projectId: 'restaurant-1771020158',
    storageBucket: 'restaurant-1771020158.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCXDQfMavTcwIWt-wrKUyfCW7yQHPK3gbU',
    appId: '1:152907586831:ios:27469a5ea3e38a838cb27a',
    messagingSenderId: '152907586831',
    projectId: 'restaurant-1771020158',
    storageBucket: 'restaurant-1771020158.firebasestorage.app',
    iosBundleId: 'com.example.flutter_app_1771020158',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCXDQfMavTcwIWt-wrKUyfCW7yQHPK3gbU',
    appId: '1:152907586831:macos:27469a5ea3e38a838cb27a',
    messagingSenderId: '152907586831',
    projectId: 'restaurant-1771020158',
    storageBucket: 'restaurant-1771020158.firebasestorage.app',
    iosBundleId: 'com.example.flutter_app_1771020158',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCXDQfMavTcwIWt-wrKUyfCW7yQHPK3gbU',
    appId: '1:152907586831:windows:27469a5ea3e38a838cb27a',
    messagingSenderId: '152907586831',
    projectId: 'restaurant-1771020158',
    storageBucket: 'restaurant-1771020158.firebasestorage.app',
  );
}
