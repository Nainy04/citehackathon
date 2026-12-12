import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/timer_view_model.dart';

class TimerView extends GetView<TimerViewModel> {
  const TimerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Focus Timer')));
  }
}
