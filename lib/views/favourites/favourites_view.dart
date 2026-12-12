import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../view_models/favourites_view_model.dart';
import '../widgets/place_card.dart';
import '../widgets/place_category_icon.dart';
import '../widgets/state_panels.dart';
import '../widgets/ui_format.dart';

/// Places the student saved. Survives logout/login (stored by Person A).
class FavouritesView extends GetView<FavouritesViewModel> {
  const FavouritesView({super.key});

  Future<void> _openDetails(Object place) async {
    await Get.toNamed(AppRoutes.placeDetail, arguments: place);
    // The favourite may have been removed on the details screen.
    await controller.loadFavourites();
  }

  Future<void> _remove(
    BuildContext context,
    String placeId,
    String placeName,
  ) async {
    await controller.removeFavourite(placeId);
    if (!context.mounted) return;
    final error = controller.error.value;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            error == null
                ? 'Removed $placeName from favourites'
                : "Couldn't remove it: $error",
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My favourites')),
      body: Obx(() {
        final error = controller.error.value;
        final favourites = controller.favourites.toList();

        if (controller.isLoading.value && favourites.isEmpty) {
          return const LoadingPanel(message: 'Loading your favourites…');
        }
        if (error != null && favourites.isEmpty) {
          return ErrorPanel(
            title: "Couldn't load favourites",
            message: error,
            icon: Icons.cloud_off_outlined,
            onRetry: controller.loadFavourites,
          );
        }
        if (favourites.isEmpty) {
          return EmptyPanel(
            icon: Icons.favorite_border_rounded,
            title: 'No favourites yet',
            message:
                'Tap the heart on any study place to save it here. '
                "They'll still be here next time you log in.",
            actionLabel: 'Find study places',
            onAction: () => Get.toNamed(AppRoutes.places),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadFavourites,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: favourites.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              if (index == 0) {
                return Text(
                  '${favourites.length} saved place'
                  '${favourites.length == 1 ? '' : 's'}',
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                );
              }
              final place = favourites[index - 1];
              return PlaceCard(
                name: place.name,
                address: place.address,
                categoryLabel: placeCategoryLabel(place.category),
                categoryIcon: placeCategoryIcon(place.category),
                distanceText: UiFormat.distance(place.distanceKm),
                rating: place.rating,
                onTap: () => _openDetails(place),
                trailing: IconButton(
                  tooltip: 'Remove from favourites',
                  onPressed: () => _remove(context, place.id, place.name),
                  icon: const Icon(Icons.favorite, color: Colors.redAccent),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
