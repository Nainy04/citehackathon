import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/progress_view_model.dart';

class ProgressView extends GetView<ProgressViewModel> {
  const ProgressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Progress & Rewards')));
  }
}
