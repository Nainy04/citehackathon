import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/place_details_view_model.dart';

class PlaceDetailsView extends GetView<PlaceDetailsViewModel> {
  const PlaceDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Place Details')));
  }
}
