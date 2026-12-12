import 'dart:async';

import 'package:get/get.dart';

import '../core/constants/ai_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/routes/app_routes.dart';
import '../data/models/study_place.dart';
import '../data/repositories/favourites_repository.dart';
import 'fake_mode.dart';

/// My Favourites: saved places, stored per account in Firestore.
class FavouritesViewModel extends GetxController {
  FavouritesViewModel(this._favouritesRepository);

  final FavouritesRepository _favouritesRepository;

  final isLoading = false.obs;
  final error = RxnString();
  final favourites = <StudyPlace>[].obs;

  /// One-off feedback for a SnackBar, e.g. "Removed from favourites".
  final message = RxnString();

  bool get isEmpty =>
      !isLoading.value && error.value == null && favourites.isEmpty;

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      favourites.assignAll(
        AiConstants.useFakeData
            ? await fakeResult(() => StudyPlace.fakeList().take(2).toList())
            : await _favouritesRepository.fetchFavourites(),
      );
    } catch (e) {
      error.value = describeError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeFavourite(StudyPlace place) async {
    final index = favourites.indexWhere((p) => p.id == place.id);
    if (index < 0) return;
    favourites.removeAt(index);
    try {
      if (AiConstants.useFakeData) {
        await fakeResult(() => null);
      } else {
        await _favouritesRepository.removeFavourite(place.id);
      }
      message.value = 'Removed from favourites';
    } catch (e) {
      favourites.insert(index, place);
      message.value = describeError(e);
    }
  }

  /// Opens the place, then reloads in case it was un-favourited there.
  Future<void> openPlace(StudyPlace place) async {
    await Get.toNamed<dynamic>(AppRoutes.placeDetails, arguments: place);
    await load();
  }
}
