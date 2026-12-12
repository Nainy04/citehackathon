import 'package:get/get.dart';

import 'favourites_view_model.dart';

class FavouritesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FavouritesViewModel>(() => FavouritesViewModel(Get.find()));
  }
}
