import 'package:cite_hackathon/core/utils/day_key.dart';
import 'package:cite_hackathon/core/utils/geo_utils.dart';
import 'package:cite_hackathon/data/models/place_category.dart';
import 'package:cite_hackathon/data/models/study_place.dart';
import 'package:cite_hackathon/data/repositories/places_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeoUtils.haversineMeters', () {
    test('is zero for the same point', () {
      expect(GeoUtils.haversineMeters(34.0, 71.5, 34.0, 71.5), 0);
    });

    test('Peshawar to Islamabad is about 145 km', () {
      final meters = GeoUtils.haversineMeters(34.0151, 71.5249, 33.6844, 73.0479);
      expect(meters, closeTo(145000, 5000));
    });

    test('formats metres and kilometres', () {
      expect(GeoUtils.formatDistance(850.4), '850 m');
      expect(GeoUtils.formatDistance(1234), '1.2 km');
    });
  });

  group('PlacesRepository helpers', () {
    StudyPlace place(String id, String name, double lat, double lon) =>
        StudyPlace(
          id: id,
          name: name,
          address: 'Some road',
          category: PlaceCategory.cafe,
          latitude: lat,
          longitude: lon,
        );

    test('adds distances, removes duplicates and sorts nearest first', () {
      final result = PlacesRepository.withDistances(
        [
          place('far', 'Far Cafe', 34.10, 71.60),
          place('near', 'Near Cafe', 34.016, 71.525),
          place('near', 'Near Cafe', 34.016, 71.525),
        ],
        latitude: 34.0151,
        longitude: 71.5249,
      );
      expect(result.map((p) => p.id), ['near', 'far']);
      expect(result.first.distanceMeters, lessThan(result.last.distanceMeters!));
    });

    test('search matches name or address, case-insensitive', () {
      final places = [place('a', 'Bean There', 0, 0), place('b', 'Library', 0, 0)];
      expect(PlacesRepository.search(places, 'bean').single.id, 'a');
      expect(PlacesRepository.search(places, 'ROAD').length, 2);
      expect(PlacesRepository.search(places, '').length, 2);
      expect(PlacesRepository.search(places, 'zzz'), isEmpty);
    });
  });

  group('DayKey', () {
    test('uses UTC+5, so 19:00 UTC is already the next day', () {
      expect(DayKey.fromInstant(DateTime.utc(2026, 12, 12, 18, 59)), 20261212);
      expect(DayKey.fromInstant(DateTime.utc(2026, 12, 12, 19, 0)), 20261213);
    });

    test('previous day crosses month and year boundaries', () {
      expect(DayKey.previous(20261201), 20261130);
      expect(DayKey.previous(20270101), 20261231);
    });
  });
}
