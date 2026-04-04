/// No-op stubs for Firebase packages removed from pubspec.yaml.
/// These exist solely to satisfy compile-time references in the Omi app
/// when building in BAVI_LOCAL_MODE. None of this code runs at runtime.
library;

// ---------------------------------------------------------------------------
// firebase_core
// ---------------------------------------------------------------------------

class FirebaseOptions {
  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;

  const FirebaseOptions({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
  });
}

class FirebaseApp {
  final String name;
  FirebaseApp._({this.name = '[DEFAULT]'});
}

class Firebase {
  static List<FirebaseApp> apps = [];
  static Future<FirebaseApp> initializeApp({FirebaseOptions? options}) async {
    return FirebaseApp._();
  }
}

// ---------------------------------------------------------------------------
// firebase_auth
// ---------------------------------------------------------------------------

class User {
  final String uid;
  final String? email;
  final String? displayName;
  final bool isAnonymous;

  User._({
    this.uid = '',
    this.email,
    this.displayName,
    this.isAnonymous = false,
  });

  Future<IdTokenResult?> getIdTokenResult([bool forceRefresh = false]) async => null;
  Future<String?> getIdToken([bool forceRefresh = false]) async => null;
  Future<void> updateProfile({String? displayName, String? photoURL}) async {}
  Future<void> reload() async {}
  Future<UserCredential> linkWithProvider(AuthProvider provider) async {
    return UserCredential._(user: this);
  }
  Future<UserCredential> linkWithCredential(AuthCredential credential) async {
    return UserCredential._(user: this);
  }
}

class IdTokenResult {
  final String? token;
  final DateTime? expirationTime;
  IdTokenResult({this.token, this.expirationTime});
}

class UserCredential {
  final User? user;
  final AdditionalUserInfo? additionalUserInfo;
  UserCredential._({this.user, this.additionalUserInfo});
}

class AdditionalUserInfo {
  final Map<String, dynamic>? profile;
  AdditionalUserInfo({this.profile});
}

class AuthCredential {
  final String providerId;
  AuthCredential({required this.providerId});
}

class FirebaseAuth {
  static final FirebaseAuth _instance = FirebaseAuth._();
  FirebaseAuth._();
  static FirebaseAuth get instance => _instance;

  User? currentUser;

  Stream<User?> authStateChanges() => const Stream.empty();
  Stream<User?> idTokenChanges() => const Stream.empty();
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    return UserCredential._(user: User._());
  }
  Future<UserCredential> signInWithCustomToken(String token) async {
    return UserCredential._(user: User._());
  }
  Future<void> signInAnonymously() async {}
  Future<void> signOut() async {}
}

class FirebaseAuthException implements Exception {
  final String code;
  final String? message;
  final AuthCredential? credential;
  FirebaseAuthException({required this.code, this.message, this.credential});
  @override
  String toString() => 'FirebaseAuthException($code, $message)';
}

class GoogleAuthProvider {
  static AuthCredential credential({String? accessToken, String? idToken}) {
    return AuthCredential(providerId: 'google.com');
  }
}

class AppleAuthProvider extends AuthProvider {
  AppleAuthProvider() : super(providerId: 'apple.com');
}

class AuthProvider {
  final String providerId;
  AuthProvider({required this.providerId});
}

class OAuthProvider {
  final String providerId;
  OAuthProvider(this.providerId);
  AuthCredential credential({String? idToken, String? rawNonce, String? accessToken}) {
    return AuthCredential(providerId: providerId);
  }
}

// ---------------------------------------------------------------------------
// firebase_crashlytics
// ---------------------------------------------------------------------------

class FirebaseCrashlytics {
  static final FirebaseCrashlytics _instance = FirebaseCrashlytics._();
  FirebaseCrashlytics._();
  static FirebaseCrashlytics get instance => _instance;

  Future<void> setCrashlyticsCollectionEnabled(bool enabled) async {}
  Future<void> setUserIdentifier(String identifier) async {}
  Future<void> setCustomKey(String key, dynamic value) async {}
  void log(String message) {}
  Future<void> recordError(dynamic exception, StackTrace? stack, {bool fatal = false, String? reason}) async {}
  Future<void> recordFlutterFatalError(dynamic details) async {}
}

// ---------------------------------------------------------------------------
// firebase_messaging
// ---------------------------------------------------------------------------

class RemoteMessage {
  final Map<String, dynamic> data;
  final RemoteNotification? notification;
  RemoteMessage({this.data = const {}, this.notification});
}

class RemoteNotification {
  final String? title;
  final String? body;
  RemoteNotification({this.title, this.body});
}

class FirebaseMessaging {
  static final FirebaseMessaging _instance = FirebaseMessaging._();
  FirebaseMessaging._();
  static FirebaseMessaging get instance => _instance;

  static Stream<RemoteMessage> get onMessage => const Stream.empty();
  static void onBackgroundMessage(Future<void> Function(RemoteMessage) handler) {}

  Future<String?> getAPNSToken() async => null;
  Future<String?> getToken() async => null;
  Stream<String> get onTokenRefresh => const Stream.empty();
  Future<NotificationSettings> requestPermission() async => NotificationSettings._();
}

class NotificationSettings {
  NotificationSettings._();
}
