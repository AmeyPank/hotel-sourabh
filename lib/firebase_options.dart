// Firebase configuration generated for project hotel-sourabh-nanded.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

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
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCqPFDzN8N7eNhHZ7JeAGgHlci8l8PZoAQ',
    appId: '1:459056377967:web:587aaaf962f44da6779d9a',
    messagingSenderId: '459056377967',
    projectId: 'hotel-sourabh-nanded',
    authDomain: 'hotel-sourabh-nanded.firebaseapp.com',
    storageBucket: 'hotel-sourabh-nanded.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDQHFAhXsq4EW8V8VksXNmOg4YWNmVb8tY',
    appId: '1:459056377967:android:d43ce6fefdee8460779d9a',
    messagingSenderId: '459056377967',
    projectId: 'hotel-sourabh-nanded',
    storageBucket: 'hotel-sourabh-nanded.firebasestorage.app',
  );
}
