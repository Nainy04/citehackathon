import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/study_place.dart';
import '../../theme/app_visual_tokens.dart';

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
    final tokens = AppSpatialTokens.of(context);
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
                width: 46,
                height: 46,
                alignment: Alignment.topCenter,
                child: GestureDetector(
                  onTap: () => onOpenPlace(place),
                  child: Tooltip(
                    message: place.name,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: MidnightPalette.obsidianBackground.withValues(
                          alpha: 0.85,
                        ),
                        border: Border.all(
                          color: MidnightPalette.electricMint,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.location_on,
                        size: 24,
                        color: MidnightPalette.electricMint,
                      ),
                    ),
                  ),
                ),
              ),
            Marker(
              point: me,
              width: 24,
              height: 24,
              child: Container(
                decoration: BoxDecoration(
                  color: tokens.cyan,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: tokens.cyan.withValues(alpha: 0.5),
                      blurRadius: 10,
                    ),
                  ],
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
