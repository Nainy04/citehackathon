import '../../core/utils/geo_utils.dart';
import '../models/place_category.dart';
import '../models/study_place.dart';
import '../services/geoapify_places_service.dart';
import '../services/location_service.dart';

/// Current location + nearby study places, sorted by Haversine distance.
class PlacesRepository {
  PlacesRepository(this._locationService, this._placesService);

  final LocationService _locationService;
  final GeoapifyPlacesService _placesService;

  Future<({double latitude, double longitude})> getCurrentLocation() =>
      _locationService.getCurrentCoordinates();

  Future<List<StudyPlace>> fetchNearby({
    required double latitude,
    required double longitude,
    required PlaceCategory category,
  }) async {
    final places = await _placesService.fetchNearby(
      latitude: latitude,
      longitude: longitude,
      category: category,
    );
    return withDistances(places, latitude: latitude, longitude: longitude);
  }

  /// Adds the distance from the user to each place, removes duplicates,
  /// and sorts nearest first.
  static List<StudyPlace> withDistances(
    List<StudyPlace> places, {
    required double latitude,
    required double longitude,
  }) {
    final seen = <String>{};
    final result = <StudyPlace>[];
    for (final place in places) {
      if (!seen.add(place.id)) continue;
      result.add(
        place.copyWith(
          distanceMeters: GeoUtils.haversineMeters(
            latitude,
            longitude,
            place.latitude,
            place.longitude,
          ),
        ),
      );
    }
    result.sort((a, b) => a.distanceMeters!.compareTo(b.distanceMeters!));
    return result;
  }

  /// Case-insensitive search on name and address.
  static List<StudyPlace> search(List<StudyPlace> places, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List<StudyPlace>.of(places);
    return places
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.address.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<bool> openLocationSettings() =>
      _locationService.openLocationSettings();

  Future<bool> openAppSettings() => _locationService.openAppSettings();
}
