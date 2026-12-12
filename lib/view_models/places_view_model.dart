import 'dart:async';

import 'package:get/get.dart';

import '../core/constants/ai_constants.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/routes/app_routes.dart';
import '../data/models/place_category.dart';
import '../data/models/study_place.dart';
import '../data/repositories/places_repository.dart';
import 'fake_mode.dart';

/// Nearby study places: location, Geoapify search, category filter,
/// text search, list/map toggle. Results are sorted nearest first.
class PlacesViewModel extends GetxController {
  PlacesViewModel(this._placesRepository);

  final PlacesRepository _placesRepository;

  final isLoading = false.obs;
  final error = RxnString();

  /// Lets the UI pick an action, e.g. "Open settings" for location errors.
  final errorType = Rxn<AppErrorType>();

  /// Places after the category filter and text search, nearest first.
  final places = <StudyPlace>[].obs;
  final selectedCategory = PlaceCategory.all.obs;
  final searchQuery = ''.obs;

  /// false = list, true = map.
  final isMapView = false.obs;

  /// The user's position (for the map's centre and "you are here" marker).
  final userLatitude = RxnDouble();
  final userLongitude = RxnDouble();

  /// True after the first successful search (to tell "empty" from "not yet").
  final hasLoaded = false.obs;

  List<StudyPlace> _allPlaces = <StudyPlace>[];

  List<PlaceCategory> get categories => PlaceCategory.values;

  bool get isEmpty =>
      hasLoaded.value &&
      !isLoading.value &&
      error.value == null &&
      places.isEmpty;

  String get emptyMessage => searchQuery.value.trim().isEmpty
      ? 'No ${selectedCategory.value.label.toLowerCase()} found within '
            '${AppConstants.placesSearchRadiusMeters ~/ 1000} km. '
            'Try another category.'
      : 'No places match "${searchQuery.value.trim()}".';

  /// Show an "Open settings" button for location problems.
  bool get canOpenSettings =>
      errorType.value == AppErrorType.locationDisabled ||
      errorType.value == AppErrorType.locationDeniedForever;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadNearby());
  }

  /// Gets the current location, then searches. Also use for "Retry".
  Future<void> loadNearby() async {
    isLoading.value = true;
    error.value = null;
    errorType.value = null;
    try {
      if (AiConstants.useFakeData) {
        await fakeResult(() => null);
        userLatitude.value = 34.0151;
        userLongitude.value = 71.5249;
      } else {
        final location = await _placesRepository.getCurrentLocation();
        userLatitude.value = location.latitude;
        userLongitude.value = location.longitude;
      }
      await _search();
    } catch (e) {
      _showError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectCategory(PlaceCategory category) async {
    if (category == selectedCategory.value && hasLoaded.value) return;
    selectedCategory.value = category;
    if (userLatitude.value == null || userLongitude.value == null) {
      await loadNearby();
      return;
    }
    isLoading.value = true;
    error.value = null;
    errorType.value = null;
    try {
      await _search();
    } catch (e) {
      _showError(e);
    } finally {
      isLoading.value = false;
    }
  }

  /// Filters the loaded places by name or address as the user types.
  void updateSearch(String query) {
    searchQuery.value = query;
    _applySearch();
  }

  void clearSearch() => updateSearch('');

  void toggleMapView() {
    isMapView.value = !isMapView.value;
  }

  /// Opens location settings (GPS off) or app settings (permission blocked).
  Future<void> openSettings() async {
    if (errorType.value == AppErrorType.locationDisabled) {
      await _placesRepository.openLocationSettings();
    } else {
      await _placesRepository.openAppSettings();
    }
  }

  Future<void> openPlace(StudyPlace place) async {
    await Get.toNamed<dynamic>(AppRoutes.placeDetails, arguments: place);
  }

  Future<void> _search() async {
    final latitude = userLatitude.value;
    final longitude = userLongitude.value;
    if (latitude == null || longitude == null) return;
    final category = selectedCategory.value;

    final List<StudyPlace> results;
    if (AiConstants.useFakeData) {
      results = await fakeResult(
        () => StudyPlace.fakeList()
            .where((p) => category == PlaceCategory.all || p.category == category)
            .toList(),
      );
    } else {
      results = await _placesRepository.fetchNearby(
        latitude: latitude,
        longitude: longitude,
        category: category,
      );
    }
    _allPlaces = results;
    _applySearch();
    hasLoaded.value = true;
  }

  void _applySearch() {
    places.assignAll(PlacesRepository.search(_allPlaces, searchQuery.value));
  }

  void _showError(Object e) {
    error.value = describeError(e);
    errorType.value = errorTypeOf(e);
    _allPlaces = <StudyPlace>[];
    places.clear();
  }
}
