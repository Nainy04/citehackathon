import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/study_place.dart';

/// Map of nearby places centred on the student, one marker per place.
class PlacesMap extends StatelessWidget {
  const PlacesMap({
    super.key,
    required this.userLatitude,
    required this.userLongitude,
    required this.places,
    required this.onOpenPlace,
  });

  final double userLatitude;
  final double userLongitude;
  final List<StudyPlace> places;
  final ValueChanged<StudyPlace> onOpenPlace;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final me = LatLng(userLatitude, userLongitude);

    return FlutterMap(
      options: MapOptions(
        initialCenter: me,
        initialZoom: AppConstants.mapInitialZoom,
      ),
      children: [
        TileLayer(
          urlTemplate: AppConstants.mapTileUrlTemplate,
          userAgentPackageName: AppConstants.mapUserAgentPackageName,
        ),
        MarkerLayer(
          markers: [
            for (final place in places)
              Marker(
                point: LatLng(place.latitude, place.longitude),
                width: 44,
                height: 44,
                alignment: Alignment.topCenter,
                child: GestureDetector(
                  onTap: () => onOpenPlace(place),
                  child: Tooltip(
                    message: place.name,
                    child: Icon(
                      Icons.location_on,
                      size: 44,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ),
            Marker(
              point: me,
              width: 22,
              height: 22,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
              ),
            ),
          ],
        ),
        // ignore: prefer_const_constructors
        SimpleAttributionWidget(
          source: const Text('OpenStreetMap contributors'),
        ),
      ],
    );
  }
}
