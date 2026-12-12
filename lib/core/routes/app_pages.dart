import 'package:get/get.dart';

import '../../view_models/auth_binding.dart';
import '../../view_models/chat_binding.dart';
import '../../view_models/favourites_binding.dart';
import '../../view_models/home_binding.dart';
import '../../view_models/place_details_binding.dart';
import '../../view_models/places_binding.dart';
import '../../view_models/progress_binding.dart';
import '../../view_models/timer_binding.dart';
import '../../views/auth/auth_view.dart';
import '../../views/chat/chat_view.dart';
import '../../views/favourites/favourites_view.dart';
import '../../views/home/home_view.dart';
import '../../views/place_details/place_details_view.dart';
import '../../views/places/places_view.dart';
import '../../views/progress/progress_view.dart';
import '../../views/timer/timer_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final List<GetPage<dynamic>> pages = [
    GetPage<dynamic>(
      name: AppRoutes.auth,
      page: () => const AuthView(),
      binding: AuthBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.timer,
      page: () => const TimerView(),
      binding: TimerBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.progress,
      page: () => const ProgressView(),
      binding: ProgressBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.places,
      page: () => const PlacesView(),
      binding: PlacesBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.placeDetails,
      page: () => const PlaceDetailsView(),
      binding: PlaceDetailsBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.favourites,
      page: () => const FavouritesView(),
      binding: FavouritesBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.chat,
      page: () => const ChatView(),
      binding: ChatBinding(),
    ),
  ];
}
