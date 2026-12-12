import 'package:get/get.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/coach_repository.dart';
import '../data/repositories/favourites_repository.dart';
import '../data/repositories/places_repository.dart';
import '../data/repositories/reviews_repository.dart';
import '../data/repositories/study_repository.dart';
import '../data/services/device_id_service.dart';
import '../data/services/firebase_ai_service.dart';
import '../data/services/geoapify_places_service.dart';
import '../data/services/location_service.dart';

/// App-wide services and repositories, registered once at startup
/// (`GetMaterialApp.initialBinding`). Screen bindings only add view models.
class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<DeviceIdService>(DeviceIdService(), permanent: true);
    Get.put<AuthRepository>(AuthRepository(), permanent: true);
    Get.put<LocationService>(LocationService(), permanent: true);
    Get.put<GeoapifyPlacesService>(GeoapifyPlacesService(), permanent: true);
    Get.put<StudyRepository>(
      StudyRepository(Get.find(), Get.find()),
      permanent: true,
    );
    Get.put<PlacesRepository>(
      PlacesRepository(Get.find(), Get.find()),
      permanent: true,
    );
    Get.put<FavouritesRepository>(
      FavouritesRepository(Get.find()),
      permanent: true,
    );
    Get.put<ReviewsRepository>(ReviewsRepository(Get.find()), permanent: true);
    // A separate AI service instance so the coach never mixes with chat history.
    Get.put<CoachRepository>(
      CoachRepository(FirebaseAiService()),
      permanent: true,
    );
  }
}
