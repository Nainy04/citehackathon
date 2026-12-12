import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../models/place_category.dart';
import '../models/study_place.dart';

/// Calls the Geoapify Places API: https://apidocs.geoapify.com/docs/places/
class GeoapifyPlacesService {
  GeoapifyPlacesService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<StudyPlace>> fetchNearby({
    required double latitude,
    required double longitude,
    required PlaceCategory category,
    int radiusMeters = AppConstants.placesSearchRadiusMeters,
    int limit = AppConstants.placesResultLimit,
  }) async {
    if (AppConstants.geoapifyApiKey.isEmpty) {
      throw const AppException(
        AppErrorType.apiFailure,
        'The Places API key is missing. Run the app with '
        '--dart-define-from-file=dart_defines.json.',
      );
    }

    final uri = Uri.https('api.geoapify.com', '/v2/places', <String, String>{
      'categories': category.geoapifyCategories,
      'filter': 'circle:$longitude,$latitude,$radiusMeters',
      'bias': 'proximity:$longitude,$latitude',
      'limit': '$limit',
      'apiKey': AppConstants.geoapifyApiKey,
    });

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(AppConstants.networkTimeout);
    } on TimeoutException {
      throw const AppException(
        AppErrorType.timeout,
        'The places search took too long. Check your internet and try again.',
      );
    } on SocketException {
      throw const AppException(
        AppErrorType.noInternet,
        'No internet connection. Connect to the internet to find study places.',
      );
    } on http.ClientException {
      throw const AppException(
        AppErrorType.noInternet,
        'Could not reach the places service. Check your internet connection.',
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const AppException(
        AppErrorType.apiFailure,
        'The Places API rejected the app key. Check GEOAPIFY_API_KEY.',
      );
    }
    if (response.statusCode == 429) {
      throw const AppException(
        AppErrorType.apiFailure,
        'Too many place searches right now. Wait a minute and try again.',
      );
    }
    if (response.statusCode != 200) {
      throw AppException(
        AppErrorType.apiFailure,
        'The places service is unavailable (error ${response.statusCode}). '
        'Please try again later.',
      );
    }

    return parsePlaces(response.body);
  }

  /// Parses a Geoapify GeoJSON FeatureCollection. Skips incomplete places.
  static List<StudyPlace> parsePlaces(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw const AppException(
        AppErrorType.apiFailure,
        'The places service sent an unexpected response. Please try again.',
      );
    }
    if (decoded is! Map || decoded['features'] is! List) {
      throw const AppException(
        AppErrorType.apiFailure,
        'The places service sent an unexpected response. Please try again.',
      );
    }

    final features = decoded['features'] as List;
    return features
        .whereType<Map>()
        .map((f) => StudyPlace.fromGeoapifyFeature(Map<String, dynamic>.from(f)))
        .whereType<StudyPlace>()
        .toList();
  }
}
