import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

const firebaseEmulatorHost = kDebugMode
    ? String.fromEnvironment('FIREBASE_EMULATOR_HOST')
    : '';

FirebaseOptions? studyMateFirebaseOptions() {
  if (firebaseEmulatorHost.isNotEmpty) {
    return const FirebaseOptions(
      apiKey: 'demo-api-key',
      appId: '1:1234567890:android:1234567890abcdef',
      messagingSenderId: '1234567890',
      projectId: 'demo-studymate',
    );
  }

  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  if ([projectId, appId, apiKey, senderId].any((value) => value.isEmpty)) {
    return switch (defaultTargetPlatform) {
      _ when kIsWeb => _web,
      TargetPlatform.android => _android,
      TargetPlatform.iOS => _ios,
      _ => null,
    };
  }
  return const FirebaseOptions(
    projectId: projectId,
    appId: appId,
    apiKey: apiKey,
    messagingSenderId: senderId,
    authDomain: '$projectId.firebaseapp.com',
  );
}

// Firebase client configuration identifies the project. Firestore Rules
// and Firebase Authentication provide user-level access control.
const _android = FirebaseOptions(
  projectId: 'studymate-ai-261209',
  appId: '1:174031041520:android:fa4fa02f43c271df98a335',
  apiKey: 'AIzaSyBnIOQG2A1p08dRe8YL09jbIMzypJw1tus',
  messagingSenderId: '174031041520',
);

const _web = FirebaseOptions(
  projectId: 'studymate-ai-261209',
  appId: '1:174031041520:web:fffd3bd10983c2ad98a335',
  apiKey: 'AIzaSyA9FRdM-AmUHWn5faMEJeIZAhuPTueb1cE',
  messagingSenderId: '174031041520',
  authDomain: 'studymate-ai-261209.firebaseapp.com',
);

const _ios = FirebaseOptions(
  projectId: 'studymate-ai-261209',
  appId: '1:174031041520:ios:50da8283af904e3298a335',
  apiKey: 'AIzaSyDMamj8J7SqTbVHYpZUW9XdT1PwZlhxo8U',
  messagingSenderId: '174031041520',
  iosBundleId: 'com.example.studymateAi',
);
