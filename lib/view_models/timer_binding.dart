import 'package:get/get.dart';

import 'timer_view_model.dart';

class TimerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TimerViewModel>(() => TimerViewModel(Get.find()));
  }
}
