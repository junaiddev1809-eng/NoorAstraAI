import 'api_client.dart';

class AstraVedaApi {
  AstraVedaApi({ApiClient? client}) : client = client ?? apiClient;

  final ApiClient client;

  Future<Map<String, dynamic>> health() => client.get('/api/health');

  Future<Map<String, dynamic>> createProfile({
    required String fullName,
    required String dateOfBirth,
    required String placeOfBirth,
    String? birthTime,
    bool unknownBirthTime = false,
    String tradition = 'Hindu / Vedic',
    double? latitude,
    double? longitude,
  }) {
    return client.postJson('/api/profile', {
      'fullName': fullName,
      'dateOfBirth': dateOfBirth,
      'birthTime': birthTime,
      'unknownBirthTime': unknownBirthTime,
      'placeOfBirth': placeOfBirth,
      'tradition': tradition,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    });
  }

  Future<Map<String, dynamic>> getCosmicMap(String profileId, {String? tradition}) {
    return client.get(
      '/api/chart/$profileId',
      query: {
        if (tradition != null) 'tradition': tradition,
      },
    );
  }

  Future<Map<String, dynamic>> chatGuide({
    required String message,
    String? profileId,
    List<Map<String, String>> history = const [],
    Map<String, dynamic>? profile,
  }) {
    return client.postJson('/api/guide/chat', {
      'message': message,
      if (profileId != null) 'profileId': profileId,
      if (history.isNotEmpty) 'history': history,
      if (profile != null) 'profile': profile,
    });
  }

  Future<Map<String, dynamic>> analyzePalm({
    required List<int> imageBytes,
    String filename = 'palm.jpg',
    String hand = 'left',
    String tradition = 'Hindu / Vedic',
    String? profileId,
  }) {
    return client.postMultipart(
      path: '/api/palm/analyze',
      bytes: imageBytes,
      filename: filename,
      fields: {
        'hand': hand,
        'tradition': tradition,
        if (profileId != null) 'profileId': profileId,
      },
    );
  }
}
