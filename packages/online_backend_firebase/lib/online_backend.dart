/// Online play backend backed by Firebase: anonymous Auth, Firestore
/// listeners and callable Cloud Functions. Same API as the empty copy in
/// packages/online_backend.
///
/// Firebase options are supplied at build time so no project credentials
/// live in the repository:
///
///     flutter build apk --dart-define-from-file=.env
///
/// See `.env.example` and docs/FIREBASE_SETUP.md. When the values are
/// missing, online play reports "not configured" and everything else works.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// A failed backend call. [code] is the server's reason when it gave one
/// (for example a rule error name), otherwise a transport error code.
class BackendException implements Exception {
  BackendException(this.code, [this.message]);
  final String code;
  final String? message;

  @override
  String toString() => 'BackendException($code: $message)';
}

class OnlineBackend {
  OnlineBackend._(this._auth, this._db, this._functions);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final FirebaseFunctions _functions;

  static OnlineBackend? _instance;

  /// Whether this build contains the Firebase backend at all.
  static const bool included = true;

  /// Whether online play can be used: the build has Firebase settings.
  static bool get isConfigured => _Config.isConfigured;

  /// Signs in anonymously and returns the shared backend.
  static Future<OnlineBackend> connect() async {
    if (_instance != null) return _instance!;
    if (!_Config.isConfigured) {
      throw BackendException('not-configured');
    }
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: _Config.options);
    }
    final auth = FirebaseAuth.instance;
    final db = FirebaseFirestore.instance;
    final functions = FirebaseFunctions.instanceFor(
      region: _Config.functionsRegion,
    );
    const emulator = _Config.emulatorHost;
    if (emulator.isNotEmpty) {
      await auth.useAuthEmulator(emulator, 9099);
      db.useFirestoreEmulator(emulator, 8080);
      functions.useFunctionsEmulator(emulator, 5001);
    }
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
    return _instance = OnlineBackend._(auth, db, functions);
  }

  /// The signed-in player's id.
  String get uid => _auth.currentUser!.uid;

  /// Calls a server function and returns its result.
  Future<Map<String, dynamic>> call(
    String name,
    Map<String, dynamic> data,
  ) async {
    try {
      final r = await _functions
          .httpsCallable(
            name,
            options: HttpsCallableOptions(timeout: const Duration(seconds: 20)),
          )
          .call<Map<String, dynamic>>(data);
      return Map<String, dynamic>.from(r.data);
    } on FirebaseFunctionsException catch (e) {
      final details = e.details;
      final reason = details is Map ? details['reason'] as String? : null;
      throw BackendException(reason ?? e.code, e.message);
    }
  }

  /// Live data of the document at [path] (collection, id, collection,
  /// id, ...). Emits only while the document exists.
  Stream<Map<String, dynamic>> watchDocument(List<String> path) => _db
      .doc(path.join('/'))
      .snapshots()
      .where((s) => s.exists)
      .map((s) => s.data() ?? const <String, dynamic>{});
}

class _Config {
  const _Config._();

  static const apiKey = String.fromEnvironment('FIREBASE_API_KEY');

  /// Each platform is registered as its own app in the Firebase console,
  /// with its own app id. FIREBASE_APP_ID is the fallback for all of them.
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _androidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const _iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const _webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
  static const iosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
    defaultValue: 'com.bipulmgr.chuchula',
  );

  static String get appId {
    final specific = kIsWeb
        ? _webAppId
        : switch (defaultTargetPlatform) {
            TargetPlatform.android => _androidAppId,
            TargetPlatform.iOS || TargetPlatform.macOS => _iosAppId,
            _ => _webAppId,
          };
    return specific.isNotEmpty ? specific : _appId;
  }

  static const messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );

  /// Cloud Functions region (must match functions/src/index.ts).
  static const _functionsRegion = String.fromEnvironment(
    'FIREBASE_FUNCTIONS_REGION',
  );
  static String get functionsRegion =>
      _functionsRegion.isEmpty ? 'us-central1' : _functionsRegion;

  /// Use the local Firebase Emulator Suite (host:port base, e.g. 10.0.2.2).
  static const emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');

  static bool get isConfigured =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      projectId.isNotEmpty &&
      messagingSenderId.isNotEmpty;

  static FirebaseOptions get options => FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    storageBucket: storageBucket.isEmpty ? null : storageBucket,
    iosBundleId: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
        ? iosBundleId
        : null,
  );
}
