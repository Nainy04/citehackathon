import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../view_models/favourites_view_model.dart';

class FavouritesView extends GetView<FavouritesViewModel> {
  const FavouritesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('My Favourites')));
  }
}
