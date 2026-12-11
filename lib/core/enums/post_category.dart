enum PostCategory {
  health,
  food,
  training,
  grooming,
  activities,
  travel,
  adoption,
  stories;

  /// The id the API uses for this category (1-based).
  int get id => index + 1;

  static PostCategory fromId(int id) {
    return PostCategory.values.firstWhere(
      (e) => e.id == id,
      orElse: () => PostCategory.health,
    );
  }
}

extension PostCategoryApi on PostCategory {
  /// Request field name the backend expects for this category.
  String get requestFlag => switch (this) {
    PostCategory.health => 'isHealthAndCare',
    PostCategory.food => 'isNutritionAndFood',
    PostCategory.training => 'isTrainingAndBehavior',
    PostCategory.grooming => 'isGroomingAndAppearances',
    PostCategory.activities => 'isUpbringingAndParenting',
    PostCategory.travel => 'isTravelAndTransport',
    PostCategory.adoption => 'isAdoptionAndRescue',
    PostCategory.stories => 'isStoriesAndExperiences',
  };
}

extension PostCategoryFlags on Iterable<PostCategory> {
  /// Builds the full flags map for Post/create and Post/update.
  Map<String, bool> toRequestFlags() => {
    for (final c in PostCategory.values) c.requestFlag: contains(c),
  };
}
