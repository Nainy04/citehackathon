enum PlaceCategory {
  all,
  library,
  cafe,
  studyCentre;

  /// Label for filter chips.
  String get label => switch (this) {
    PlaceCategory.all => 'All',
    PlaceCategory.library => 'Libraries',
    PlaceCategory.cafe => 'Cafes',
    PlaceCategory.studyCentre => 'Study centres',
  };

  /// Label for one place, e.g. on a details screen.
  String get singularLabel => switch (this) {
    PlaceCategory.all => 'Study place',
    PlaceCategory.library => 'Library',
    PlaceCategory.cafe => 'Cafe',
    PlaceCategory.studyCentre => 'Study centre',
  };

  /// Suggested Material icon name: 'place', 'local_library', 'local_cafe', 'school'.
  String get iconName => switch (this) {
    PlaceCategory.all => 'place',
    PlaceCategory.library => 'local_library',
    PlaceCategory.cafe => 'local_cafe',
    PlaceCategory.studyCentre => 'school',
  };

  /// Category list sent to the Geoapify Places API.
  String get geoapifyCategories => switch (this) {
    PlaceCategory.all =>
      'education.library,catering.cafe,education.college,education.university',
    PlaceCategory.library => 'education.library',
    PlaceCategory.cafe => 'catering.cafe',
    PlaceCategory.studyCentre => 'education.college,education.university',
  };

  /// Maps Geoapify categories of one place back to our category.
  static PlaceCategory fromGeoapify(List<String> categories) {
    if (categories.contains('education.library')) return PlaceCategory.library;
    if (categories.contains('catering.cafe')) return PlaceCategory.cafe;
    if (categories.any(
      (c) => c.startsWith('education.college') || c.startsWith('education.university'),
    )) {
      return PlaceCategory.studyCentre;
    }
    return PlaceCategory.all;
  }

  static PlaceCategory fromName(String? name) => PlaceCategory.values
      .firstWhere((c) => c.name == name, orElse: () => PlaceCategory.all);
}
