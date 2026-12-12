import '../../core/utils/geo_utils.dart';
import 'model_utils.dart';
import 'place_category.dart';

/// A nearby place to study, from the Geoapify Places API or saved favourites.
class StudyPlace {
  const StudyPlace({
    required this.id,
    required this.name,
    required this.address,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.distanceMeters,
    this.openingHours,
    this.website,
    this.phone,
  });

  final String id;
  final String name;
  final String address;
  final PlaceCategory category;
  final double latitude;
  final double longitude;

  /// Haversine distance from the user's current location, if known.
  final double? distanceMeters;
  final String? openingHours;
  final String? website;
  final String? phone;

  /// "850 m" / "1.2 km", or null when the distance is unknown.
  String? get distanceLabel {
    final meters = distanceMeters;
    return meters == null ? null : GeoUtils.formatDistance(meters);
  }

  StudyPlace copyWith({double? distanceMeters}) => StudyPlace(
    id: id,
    name: name,
    address: address,
    category: category,
    latitude: latitude,
    longitude: longitude,
    distanceMeters: distanceMeters ?? this.distanceMeters,
    openingHours: openingHours,
    website: website,
    phone: phone,
  );

  /// Parses one GeoJSON feature from the Geoapify Places API.
  /// Returns null for places without an id, a name or coordinates.
  static StudyPlace? fromGeoapifyFeature(Map<String, dynamic> feature) {
    final rawProperties = feature['properties'];
    if (rawProperties is! Map) return null;
    final p = Map<String, dynamic>.from(rawProperties);

    final id = p['place_id'] as String?;
    final name = (p['name'] as String?)?.trim();
    var latitude = parseDouble(p['lat']);
    var longitude = parseDouble(p['lon']);

    final geometry = feature['geometry'];
    if ((latitude == null || longitude == null) && geometry is Map) {
      final coordinates = geometry['coordinates'];
      if (coordinates is List && coordinates.length >= 2) {
        longitude = parseDouble(coordinates[0]);
        latitude = parseDouble(coordinates[1]);
      }
    }

    if (id == null || id.isEmpty || name == null || name.isEmpty) return null;
    if (latitude == null || longitude == null) return null;

    final line1 = p['address_line1'] as String?;
    final line2 = p['address_line2'] as String?;
    final formatted = p['formatted'] as String?;
    final address = (line1 != null && line1.trim() == name && line2 != null)
        ? line2
        : (formatted ?? line2 ?? '');

    final categories =
        (p['categories'] as List?)?.whereType<String>().toList() ??
        const <String>[];
    final contact = p['contact'];

    return StudyPlace(
      id: id,
      name: name,
      address: address,
      category: PlaceCategory.fromGeoapify(categories),
      latitude: latitude,
      longitude: longitude,
      openingHours: p['opening_hours'] as String?,
      website: p['website'] as String?,
      phone: contact is Map ? contact['phone'] as String? : null,
    );
  }

  /// For saving a favourite. Distance is not saved because it changes.
  Map<String, dynamic> toMap() => <String, dynamic>{
    'placeId': id,
    'name': name,
    'address': address,
    'category': category.name,
    'latitude': latitude,
    'longitude': longitude,
    'openingHours': openingHours,
    'website': website,
    'phone': phone,
  };

  factory StudyPlace.fromMap(Map<String, dynamic> map) => StudyPlace(
    id: map['placeId'] as String? ?? '',
    name: map['name'] as String? ?? 'Unnamed place',
    address: map['address'] as String? ?? '',
    category: PlaceCategory.fromName(map['category'] as String?),
    latitude: parseDouble(map['latitude']) ?? 0,
    longitude: parseDouble(map['longitude']) ?? 0,
    openingHours: map['openingHours'] as String?,
    website: map['website'] as String?,
    phone: map['phone'] as String?,
  );

  static List<StudyPlace> fakeList() => const <StudyPlace>[
    StudyPlace(
      id: 'fake-library-1',
      name: 'Peshawar Public Library',
      address: 'Saddar Road, Peshawar',
      category: PlaceCategory.library,
      latitude: 34.0048,
      longitude: 71.5434,
      distanceMeters: 650,
      openingHours: 'Mo-Sa 09:00-17:00',
    ),
    StudyPlace(
      id: 'fake-cafe-1',
      name: 'Chai Khana Study Cafe',
      address: 'University Road, Peshawar',
      category: PlaceCategory.cafe,
      latitude: 34.0092,
      longitude: 71.5110,
      distanceMeters: 1400,
      openingHours: 'Mo-Su 10:00-23:00',
      phone: '+92 91 0000000',
    ),
    StudyPlace(
      id: 'fake-centre-1',
      name: 'City Learning Centre',
      address: 'Hayatabad Phase 3, Peshawar',
      category: PlaceCategory.studyCentre,
      latitude: 33.9930,
      longitude: 71.4520,
      distanceMeters: 3200,
      website: 'https://example.com',
    ),
    StudyPlace(
      id: 'fake-cafe-2',
      name: 'Bean There Coffee',
      address: 'Khyber Bazaar, Peshawar',
      category: PlaceCategory.cafe,
      latitude: 34.0101,
      longitude: 71.5602,
      distanceMeters: 4100,
    ),
  ];

  static StudyPlace fake() => fakeList().first;
}
