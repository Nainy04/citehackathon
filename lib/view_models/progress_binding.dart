import 'package:get/get.dart';

import 'progress_view_model.dart';

class ProgressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProgressViewModel>(() => ProgressViewModel(Get.find()));
  }
}
