/// No-op stubs for Mixpanel, Intercom, and Crashlytics packages
/// removed from pubspec.yaml. Compile-only, never executes at runtime.
library;

// ---------------------------------------------------------------------------
// mixpanel_flutter
// ---------------------------------------------------------------------------

class Mixpanel {
  static Future<Mixpanel> init(
    String token, {
    bool optOutTrackingDefault = false,
    bool trackAutomaticEvents = true,
  }) async {
    return Mixpanel._();
  }

  Mixpanel._();

  void setLoggingEnabled(bool enabled) {}
  void optInTracking() {}
  void optOutTracking() {}
  void identify(String distinctId) {}
  void track(String eventName, {Map<String, dynamic>? properties}) {}
  void reset() {}
  void alias(String alias, String distinctId) {}
  void timeEvent(String eventName) {}
  MixpanelPeople getPeople() => MixpanelPeople._();
  void registerSuperProperties(Map<String, dynamic> properties) {}
  void flush() {}
}

class MixpanelPeople {
  MixpanelPeople._();
  void set(String key, dynamic value) {}
  void deleteUser() {}
}

// ---------------------------------------------------------------------------
// mixpanel_analytics
// ---------------------------------------------------------------------------

class MixpanelAnalytics {
  MixpanelAnalytics._();

  String? userId;

  factory MixpanelAnalytics.batch({
    required String token,
    Duration? uploadInterval,
    Stream<String>? userId$,
    bool useIp = true,
    bool verbose = false,
  }) {
    return MixpanelAnalytics._();
  }

  Future<bool> engage({
    required MixpanelUpdateOperations operation,
    required Map<String, dynamic> value,
  }) async {
    return true;
  }

  Future<bool> track({
    required String event,
    Map<String, dynamic>? properties,
  }) async {
    return true;
  }
}

enum MixpanelUpdateOperations {
  $set,
  $delete,
}

// ---------------------------------------------------------------------------
// intercom_flutter
// ---------------------------------------------------------------------------

class Intercom {
  static final Intercom _instance = Intercom._();
  Intercom._();
  static Intercom get instance => _instance;

  Future<void> initialize(String appId, {String? iosApiKey, String? androidApiKey}) async {}
  Future<void> loginIdentifiedUser({String? userId}) async {}
  Future<void> loginUnidentifiedUser() async {}
  Future<void> displayArticle(String articleId) async {}
  Future<void> displayMessenger() async {}
  Future<void> logEvent(String eventName, [Map<String, dynamic>? metaData]) async {}
  Future<void> updateUser({
    String? email,
    String? name,
    String? userId,
    Map<String, dynamic>? customAttributes,
  }) async {}
  Future<void> sendTokenToIntercom(String token) async {}
}
