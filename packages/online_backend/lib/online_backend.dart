/// Online play backend, default copy without Firebase.
///
/// The app talks to online play only through this API. Builds use this
/// empty copy unless `pubspec_overrides.yaml` points `online_backend` at
/// `packages/online_backend_firebase`, which has the same API backed by
/// Firebase. Leaving the Firebase SDKs out of the app makes the download
/// about 1.5 MB smaller on Android and far more on iOS. See
/// docs/FIREBASE_SETUP.md, "Turning online play on".
library;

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
  OnlineBackend._();

  /// Whether this build contains the Firebase backend at all.
  static const bool included = false;

  /// Whether online play can be used: the backend is included and the
  /// build has Firebase settings. Always false in this copy.
  static bool get isConfigured => false;

  /// Signs in and returns the shared backend.
  static Future<OnlineBackend> connect() async =>
      throw BackendException('not-configured');

  /// The signed-in player's id.
  String get uid => throw UnimplementedError();

  /// Calls a server function and returns its result.
  Future<Map<String, dynamic>> call(String name, Map<String, dynamic> data) =>
      throw UnimplementedError();

  /// Live data of the document at [path] (collection, id, collection,
  /// id, ...). Emits only while the document exists.
  Stream<Map<String, dynamic>> watchDocument(List<String> path) =>
      throw UnimplementedError();
}
