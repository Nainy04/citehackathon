import 'package:cite_hackathon/core/errors/app_exception.dart';
import 'package:cite_hackathon/data/models/place_category.dart';
import 'package:cite_hackathon/data/services/geoapify_places_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const body = '''
{
  "type": "FeatureCollection",
  "features": [
    {
      "type": "Feature",
      "properties": {
        "name": "Central Library",
        "address_line1": "Central Library",
        "address_line2": "Saddar Road, Peshawar, Pakistan",
        "formatted": "Central Library, Saddar Road, Peshawar, Pakistan",
        "categories": ["education", "education.library"],
        "lat": 34.0048,
        "lon": 71.5434,
        "place_id": "abc123",
        "opening_hours": "Mo-Sa 09:00-17:00"
      },
      "geometry": {"type": "Point", "coordinates": [71.5434, 34.0048]}
    },
    {
      "type": "Feature",
      "properties": {
        "categories": ["catering.cafe"],
        "place_id": "no-name",
        "lat": 34.0,
        "lon": 71.5
      },
      "geometry": {"type": "Point", "coordinates": [71.5, 34.0]}
    },
    {
      "type": "Feature",
      "properties": {
        "name": "Chai Spot",
        "formatted": "Chai Spot, University Road",
        "categories": ["catering", "catering.cafe"],
        "place_id": "cafe1",
        "contact": {"phone": "+92 300 0000000"}
      },
      "geometry": {"type": "Point", "coordinates": [71.51, 34.01]}
    }
  ]
}
''';

  test('parses named places and skips places without a name', () {
    final places = GeoapifyPlacesService.parsePlaces(body);
    expect(places.length, 2);

    final library = places.first;
    expect(library.id, 'abc123');
    expect(library.name, 'Central Library');
    expect(library.address, 'Saddar Road, Peshawar, Pakistan');
    expect(library.category, PlaceCategory.library);
    expect(library.openingHours, 'Mo-Sa 09:00-17:00');

    final cafe = places.last;
    expect(cafe.category, PlaceCategory.cafe);
    expect(cafe.latitude, 34.01);
    expect(cafe.longitude, 71.51);
    expect(cafe.phone, '+92 300 0000000');
  });

  test('invalid JSON becomes a readable API error', () {
    expect(
      () => GeoapifyPlacesService.parsePlaces('<html>oops</html>'),
      throwsA(
        isA<AppException>().having((e) => e.type, 'type', AppErrorType.apiFailure),
      ),
    );
  });

  test('an empty result is an empty list, not an error', () {
    expect(
      GeoapifyPlacesService.parsePlaces('{"type":"FeatureCollection","features":[]}'),
      isEmpty,
    );
  });
}
