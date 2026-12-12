import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/home_view_model.dart';

class HomeView extends GetView<HomeViewModel> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Beat the Scroll')));
  }
}
