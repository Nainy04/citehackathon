import 'package:get/get.dart';

import 'places_view_model.dart';

class PlacesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlacesViewModel>(() => PlacesViewModel(Get.find()));
  }
}
