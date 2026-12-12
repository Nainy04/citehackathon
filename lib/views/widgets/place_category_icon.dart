import 'package:flutter/material.dart';

import '../../data/models/study_place.dart';

/// Icon shown for each place category across Places, Details and Favourites.
IconData placeCategoryIcon(PlaceCategory category) {
  return switch (category) {
    PlaceCategory.library => Icons.local_library_outlined,
    PlaceCategory.studyCentre => Icons.school_outlined,
    PlaceCategory.cafe => Icons.local_cafe_outlined,
  };
}

/// Display label for a category (kept here so screens only need this import).
String placeCategoryLabel(PlaceCategory category) => category.label;
