import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

const emulatorHost = '10.0.2.2';

const demoOptions = FirebaseOptions(
  // Not a real key. Android checks only its shape: 'A' + 38 characters.
  apiKey: 'AIza-demo-key-for-the-local-emulators00',
  appId: '1:1234567890:android:0123456789abcdef',
  messagingSenderId: '1234567890',
  projectId: 'demo-trotro-eats',
  storageBucket: 'demo-trotro-eats.appspot.com',
);

Future<void> setupFirebase() async {
  await Firebase.initializeApp(options: demoOptions);
  await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
  // Skips Play Integrity and reCAPTCHA checks for phone sign-in.
  await FirebaseAuth.instance.setSettings(
    appVerificationDisabledForTesting: true,
  );
  FirebaseFunctions.instance.useFunctionsEmulator(emulatorHost, 5001);
  await FirebaseStorage.instance.useStorageEmulator(emulatorHost, 9199);
}
