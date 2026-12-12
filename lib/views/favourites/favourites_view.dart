import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../view_models/favourites_view_model.dart';
import '../theme/app_visual_tokens.dart';
import '../widgets/icon_names.dart';
import '../widgets/place_card.dart';
import '../widgets/snack_listener.dart';
import '../widgets/spatial_glass.dart';
import '../widgets/state_panels.dart';

/// Places the student saved. Stored per account, so they are still here
/// after logging out and back in.
class FavouritesView extends GetView<FavouritesViewModel> {
  const FavouritesView({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppSpatialTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return SnackListener(
      messages: [controller.message],
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(title: const Text('My favourites')),
        body: SpatialBackground(
          child: SafeArea(
            child: Obx(() {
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
                  onRetry: controller.load,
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
                  onAction: () => Get.toNamed<dynamic>(AppRoutes.places),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.load,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.sm,
                    AppSpacing.page,
                    AppSpacing.section,
                  ),
                  itemCount: favourites.length + 1,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, index) {
                    if (index == 0) {
                      return Text(
                        '${favourites.length} saved place'
                        '${favourites.length == 1 ? '' : 's'}',
                        style: textTheme.labelLarge?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      );
                    }
                    final place = favourites[index - 1];
                    return PlaceCard(
                      name: place.name,
                      address: place.address,
                      categoryLabel: place.category.singularLabel,
                      categoryIcon: iconFromName(place.category.iconName),
                      distanceText: place.distanceLabel ?? 'Saved',
                      onTap: () => controller.openPlace(place),
                      trailing: IconButton(
                        tooltip: 'Remove from favourites',
                        onPressed: () => controller.removeFavourite(place),
                        icon: Icon(Icons.favorite, color: tokens.error),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
