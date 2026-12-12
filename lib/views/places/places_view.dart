import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../data/models/places_error_type.dart';
import '../../data/models/study_place.dart';
import '../../view_models/places_view_model.dart';
import '../widgets/place_card.dart';
import '../widgets/place_category_icon.dart';
import '../widgets/state_panels.dart';
import '../widgets/ui_format.dart';

/// Nearby libraries, study centres and cafés, nearest first,
/// with search and category filters.
class PlacesView extends StatefulWidget {
  const PlacesView({super.key});

  @override
  State<PlacesView> createState() => _PlacesViewState();
}

class _PlacesViewState extends State<PlacesView> {
  final PlacesViewModel controller = Get.find<PlacesViewModel>();
  late final TextEditingController _searchController = TextEditingController(
    text: controller.searchQuery.value,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    controller.updateSearch('');
    controller.selectCategory(null);
  }

  Widget _buildError(PlacesErrorType? type, String message) {
    switch (type) {
      case PlacesErrorType.permissionDenied:
        return ErrorPanel(
          icon: Icons.location_disabled_outlined,
          title: 'Location permission needed',
          message: message,
          retryLabel: 'Allow location',
          onRetry: controller.loadNearby,
          secondaryLabel: 'Open settings',
          onSecondary: controller.openLocationSettings,
        );
      case PlacesErrorType.serviceDisabled:
        return ErrorPanel(
          icon: Icons.location_off_outlined,
          title: 'Location is turned off',
          message: message,
          retryLabel: 'Try again',
          onRetry: controller.loadNearby,
          secondaryLabel: 'Turn on location',
          onSecondary: controller.openLocationSettings,
        );
      case PlacesErrorType.noInternet:
        return ErrorPanel(
          icon: Icons.wifi_off_rounded,
          title: 'No internet connection',
          message: message,
          onRetry: controller.loadNearby,
        );
      case PlacesErrorType.apiFailure:
      case null:
        return ErrorPanel(
          icon: Icons.cloud_off_outlined,
          title: "Couldn't load study places",
          message: message,
          onRetry: controller.loadNearby,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby study places'),
        actions: [
          IconButton(
            tooltip: 'My favourites',
            onPressed: () => Get.toNamed(AppRoutes.favourites),
            icon: const Icon(Icons.favorite_outline),
          ),
          Obx(
            () => IconButton(
              tooltip: 'Refresh',
              onPressed: controller.isLoading.value
                  ? null
                  : controller.loadNearby,
              icon: const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                controller.updateSearch(value);
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Search by name or address',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          controller.updateSearch('');
                          setState(() {});
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: Obx(() {
              final selected = controller.selectedCategory.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: selected == null,
                    onSelected: (_) => controller.selectCategory(null),
                  ),
                  for (final category in PlaceCategory.values) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      avatar: Icon(placeCategoryIcon(category), size: 18),
                      label: Text(placeCategoryLabel(category)),
                      selected: selected == category,
                      onSelected: (_) => controller.selectCategory(category),
                    ),
                  ],
                ],
              );
            }),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Obx(() {
              final error = controller.error.value;
              final errorType = controller.errorType.value;
              final places = controller.visiblePlaces.toList();
              final filtering =
                  controller.searchQuery.value.trim().isNotEmpty ||
                  controller.selectedCategory.value != null;

              if (controller.isLoading.value) {
                return const LoadingPanel(
                  message: 'Finding study places near you…',
                );
              }
              if (error != null || errorType != null) {
                return _buildError(
                  errorType,
                  error ?? 'Please try again in a moment.',
                );
              }
              if (places.isEmpty) {
                return filtering
                    ? EmptyPanel(
                        icon: Icons.search_off_rounded,
                        title: 'No matching places',
                        message: 'Try a different search or category.',
                        actionLabel: 'Clear filters',
                        onAction: _clearFilters,
                      )
                    : EmptyPanel(
                        icon: Icons.location_searching,
                        title: 'No study places nearby',
                        message:
                            "We couldn't find libraries, study centres or "
                            'cafés around you. Try again from another spot.',
                        actionLabel: 'Search again',
                        onAction: controller.loadNearby,
                      );
              }

              return RefreshIndicator(
                onRefresh: controller.loadNearby,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: places.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Text(
                        '${places.length} place${places.length == 1 ? '' : 's'}'
                        ' · nearest first',
                        style: textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      );
                    }
                    final place = places[index - 1];
                    return PlaceCard(
                      name: place.name,
                      address: place.address,
                      categoryLabel: placeCategoryLabel(place.category),
                      categoryIcon: placeCategoryIcon(place.category),
                      distanceText: UiFormat.distance(place.distanceKm),
                      rating: place.rating,
                      isOpenNow: place.isOpenNow,
                      onTap: () =>
                          Get.toNamed(AppRoutes.placeDetail, arguments: place),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
