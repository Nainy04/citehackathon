import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/places_view_model.dart';

class PlacesView extends GetView<PlacesViewModel> {
  const PlacesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Nearby Study Places')));
  }
}
