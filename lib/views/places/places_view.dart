import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/errors/app_exception.dart';
import '../../core/routes/app_routes.dart';
import '../../data/models/place_category.dart';
import '../../data/services/map_launcher.dart';
import '../../view_models/places_view_model.dart';
import '../theme/app_visual_tokens.dart';
import '../widgets/icon_names.dart';
import '../widgets/place_card.dart';
import '../widgets/spatial_glass.dart';
import '../widgets/state_panels.dart';
import 'widgets/places_map.dart';

/// Nearby libraries, study centres and cafés, nearest first, as a list or a
/// map, with search and category filters.
class PlacesView extends StatefulWidget {
  const PlacesView({super.key});

  @override
  State<PlacesView> createState() => _PlacesViewState();
}

class _PlacesViewState extends State<PlacesView> with WidgetsBindingObserver {
  final PlacesViewModel controller = Get.find<PlacesViewModel>();
  late final TextEditingController _searchController = TextEditingController(
    text: controller.searchQuery.value,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !controller.isLoading.value &&
        (controller.errorType.value == AppErrorType.locationDeniedForever ||
            controller.errorType.value == AppErrorType.locationDisabled)) {
      unawaited(controller.loadNearby());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    controller.clearSearch();
    setState(() {});
  }

  Widget _buildError(AppErrorType? type, String message) {
    final settingsLabel = type == AppErrorType.locationDisabled
        ? 'Turn on location'
        : 'Open app settings';
    final secondaryLabel = controller.canOpenSettings ? settingsLabel : null;

    final (IconData icon, String title) = switch (type) {
      AppErrorType.locationDisabled => (
        Icons.location_off_outlined,
        'Location is turned off',
      ),
      AppErrorType.locationDenied => (
        Icons.location_disabled_outlined,
        'Location permission needed',
      ),
      AppErrorType.locationDeniedForever => (
        Icons.location_disabled_outlined,
        'Location permission blocked',
      ),
      AppErrorType.noInternet => (
        Icons.wifi_off_rounded,
        'No internet connection',
      ),
      AppErrorType.timeout => (
        Icons.hourglass_empty_rounded,
        'This is taking too long',
      ),
      _ => (Icons.cloud_off_outlined, "Couldn't load study places"),
    };

    return ErrorPanel(
      icon: icon,
      title: title,
      message: message,
      retryLabel: type == AppErrorType.locationDenied
          ? 'Allow location'
          : 'Try again',
      onRetry: controller.loadNearby,
      secondaryLabel: secondaryLabel,
      onSecondary: controller.openSettings,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Nearby study places'),
        actions: [
          Obx(() {
            final isMap = controller.isMapView.value;
            return IconButton(
              tooltip: isMap ? 'Show list' : 'Show map',
              onPressed: controller.toggleMapView,
              icon: Icon(
                isMap ? Icons.view_list_rounded : Icons.map_outlined,
                color: tokens.cyan,
              ),
            );
          }),
          IconButton(
            tooltip: 'My favourites',
            onPressed: () => Get.toNamed<dynamic>(AppRoutes.favourites),
            icon: const Icon(Icons.favorite_outline),
          ),
        ],
      ),
      body: SpatialBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.xxs,
                  AppSpacing.page,
                  AppSpacing.sm,
                ),
                child: GlassSurface(
                  useBlur: true,
                  borderRadius: AppRadii.lg,
                  borderColor: tokens.cyan.withValues(alpha: 0.25),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) {
                      controller.updateSearch(value);
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by name or address',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: tokens.cyan),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: _clearSearch,
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: Obx(() {
                  final selected = controller.selectedCategory.value;
                  final loading = controller.isLoading.value;
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.page,
                    ),
                    itemCount: controller.categories.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (_, index) {
                      final category = controller.categories[index];
                      return ChoiceChip(
                        avatar: Icon(
                          iconFromName(category.iconName),
                          size: 18,
                          color: selected == category
                              ? tokens.mint
                              : tokens.textSecondary,
                        ),
                        label: Text(category.label),
                        selected: selected == category,
                        onSelected: loading
                            ? null
                            : (_) => controller.selectCategory(category),
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Expanded(
                child: Obx(() {
                  final error = controller.error.value;
                  final errorType = controller.errorType.value;
                  final places = controller.places.toList();
                  final latitude = controller.userLatitude.value;
                  final longitude = controller.userLongitude.value;
                  final isMap = controller.isMapView.value;

                  if (controller.isLoading.value) {
                    return const LoadingPanel(
                      message: 'Finding study places near you…',
                    );
                  }
                  if (error != null) return _buildError(errorType, error);
                  if (!controller.hasLoaded.value) {
                    return const LoadingPanel(
                      message: 'Getting your location…',
                    );
                  }
                  if (controller.isEmpty) {
                    final searching = controller.searchQuery.value
                        .trim()
                        .isNotEmpty;
                    final filtered =
                        controller.selectedCategory.value != PlaceCategory.all;
                    return EmptyPanel(
                      icon: searching
                          ? Icons.search_off_rounded
                          : Icons.location_searching,
                      title: searching
                          ? 'No matching places'
                          : 'No study places nearby',
                      message: controller.emptyMessage,
                      actionLabel: searching
                          ? 'Clear search'
                          : filtered
                          ? 'Show all categories'
                          : 'Search again',
                      onAction: searching
                          ? _clearSearch
                          : filtered
                          ? () => controller.selectCategory(PlaceCategory.all)
                          : controller.loadNearby,
                    );
                  }

                  if (isMap && latitude != null && longitude != null) {
                    return ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadii.glass),
                      ),
                      child: PlacesMap(
                        userLatitude: latitude,
                        userLongitude: longitude,
                        places: places,
                        onOpenPlace: controller.openPlace,
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.loadNearby,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        AppSpacing.sm,
                        AppSpacing.page,
                        AppSpacing.section,
                      ),
                      itemCount: places.length + 1,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (_, index) {
                        if (index == 0) {
                          return Text(
                            '${places.length} place'
                            '${places.length == 1 ? '' : 's'} · nearest first',
                            style: textTheme.labelLarge?.copyWith(
                              color: tokens.textSecondary,
                            ),
                          );
                        }
                        final place = places[index - 1];
                        return PlaceCard(
                          name: place.name,
                          address: place.address,
                          categoryLabel: place.category.singularLabel,
                          categoryIcon: iconFromName(place.category.iconName),
                          distanceText: place.distanceLabel ?? '—',
                          onTap: () => controller.openPlace(place),
                          onOpenMaps: () => MapLauncher.openInMaps(
                            latitude: place.latitude,
                            longitude: place.longitude,
                            label: place.name,
                          ),
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
