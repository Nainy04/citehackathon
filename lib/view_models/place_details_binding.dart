import 'package:get/get.dart';

import 'place_details_view_model.dart';

class PlaceDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlaceDetailsViewModel>(
      () => PlaceDetailsViewModel(Get.find(), Get.find(), Get.find()),
    );
  }
}
