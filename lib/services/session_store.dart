class SessionStore {
  SessionStore._();
  static final SessionStore instance = SessionStore._();

  String? profileId;
  String tradition = 'Hindu / Vedic';
  String fullName = 'Alex Rivera';
  Map<String, dynamic>? profilePayload;
  Map<String, dynamic>? lastPalmReading;
}

final session = SessionStore.instance;
