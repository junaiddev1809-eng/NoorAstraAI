import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

class SessionStore {
  SessionStore._();
  static final SessionStore instance = SessionStore._();

  String? profileId;
  String tradition = 'Hindu / Vedic';
  String fullName = '';
  bool onboardingComplete = false;
  Map<String, dynamic>? profilePayload;
  Map<String, dynamic>? lastPalmReading;

  String? _loadedUid;

  String get _uid =>
      AuthService.instance.currentUser?.uid ?? 'local';

  String _k(String key) => '${_uid}_$key';

  Future<void> load() async {
    final uid = _uid;
    if (_loadedUid == uid) return;

    final prefs = await SharedPreferences.getInstance();
    tradition = prefs.getString(_k('tradition')) ?? 'Hindu / Vedic';
    onboardingComplete = prefs.getBool(_k('onboarding_complete')) ?? false;
    fullName = prefs.getString(_k('full_name')) ?? '';
    profileId = prefs.getString(_k('profile_id'));

    final dob = prefs.getString(_k('date_of_birth'));
    final place = prefs.getString(_k('place_of_birth'));
    if (fullName.isNotEmpty && dob != null && place != null) {
      profilePayload = {
        'fullName': fullName,
        'dateOfBirth': dob,
        'birthTime': prefs.getString(_k('birth_time')),
        'unknownBirthTime': prefs.getBool(_k('unknown_birth_time')) ?? false,
        'placeOfBirth': place,
        'tradition': tradition,
      };
    } else {
      profilePayload = null;
    }

    _loadedUid = uid;
  }

  Future<void> setTradition(String value) async {
    tradition = value;
    if (profilePayload != null) {
      profilePayload = {...profilePayload!, 'tradition': value};
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_k('tradition'), value);
  }

  Future<void> completeOnboarding({
    required String name,
    required String dateOfBirth,
    required String placeOfBirth,
    String? birthTime,
    bool unknownBirthTime = false,
    String? newProfileId,
  }) async {
    fullName = name;
    onboardingComplete = true;
    if (newProfileId != null) profileId = newProfileId;
    profilePayload = {
      'fullName': name,
      'dateOfBirth': dateOfBirth,
      'birthTime': birthTime,
      'unknownBirthTime': unknownBirthTime,
      'placeOfBirth': placeOfBirth,
      'tradition': tradition,
    };

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_k('onboarding_complete'), true);
    await prefs.setString(_k('tradition'), tradition);
    await prefs.setString(_k('full_name'), name);
    await prefs.setString(_k('date_of_birth'), dateOfBirth);
    await prefs.setString(_k('place_of_birth'), placeOfBirth);
    if (birthTime != null) {
      await prefs.setString(_k('birth_time'), birthTime);
    }
    await prefs.setBool(_k('unknown_birth_time'), unknownBirthTime);
    if (profileId != null) {
      await prefs.setString(_k('profile_id'), profileId!);
    }
    _loadedUid = _uid;
  }

  /// Call after sign-out so next account loads its own prefs.
  void resetMemory() {
    profileId = null;
    fullName = '';
    onboardingComplete = false;
    profilePayload = null;
    lastPalmReading = null;
    tradition = 'Hindu / Vedic';
    _loadedUid = null;
  }
}

final session = SessionStore.instance;
