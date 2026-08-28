import 'dart:math';

import '../../onboarding/models/user_preferences.dart';
import '../data/dish_catalog.dart';
import '../models/food_recommendation.dart';

/// Scores the curated library against the diner profile. This is what keeps the
/// product usable with no API key, offline, or when the model misbehaves.
class CuratedRecommendationEngine {
  const CuratedRecommendationEngine();

  static const _resultCount = 5;
  static const _shortlistCount = 9;

  List<FoodRecommendation> suggestMeals(
    UserPreferences preferences, {
    List<String> exclude = const [],
    int variation = 0,
  }) {
    final scored =
        DishCatalog.dishes
            .where((dish) => _satisfiesDiet(dish, preferences.diet))
            .map((dish) => (dish: dish, score: _score(dish, preferences)))
            .toList()
          ..sort((a, b) => b.score.compareTo(a.score));

    final fresh = scored
        .where((entry) => !exclude.contains(entry.dish.name))
        .toList();
    final pool = fresh.length >= _resultCount ? fresh : scored;

    final shortlist = pool.take(_shortlistCount).toList();
    if (variation > 0) shortlist.shuffle(Random(variation));

    final picks = shortlist.take(_resultCount).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return picks
        .map((entry) => _toRecommendation(entry.dish, entry.score, preferences))
        .toList();
  }

  bool _satisfiesDiet(CatalogDish dish, String diet) => switch (diet) {
    'Vegetarian' =>
      dish.diets.contains('Vegetarian') || dish.diets.contains('Vegan'),
    'Vegan' => dish.diets.contains('Vegan'),
    _ => true,
  };

  int _score(CatalogDish dish, UserPreferences preferences) {
    var score = 46;

    final cuisineHits = dish.cuisineGroups
        .where(preferences.cuisines.contains)
        .length;
    score += min(cuisineHits, 2) * 13;

    final proteinHits = dish.proteins
        .where(preferences.proteins.contains)
        .length;
    score += min(proteinHits, 2) * 11;

    if (dish.diets.contains(preferences.diet)) score += 12;

    score += max(0, 12 - (dish.heat - preferences.spice.heat).abs() * 5);

    if (dish.mealTypes.contains(preferences.mealType)) score += 14;

    return score.clamp(61, 99);
  }

  FoodRecommendation _toRecommendation(
    CatalogDish dish,
    int score,
    UserPreferences preferences,
  ) {
    return FoodRecommendation(
      name: dish.name,
      description: dish.description,
      cuisine: dish.cuisine,
      matchScore: score,
      tags: dish.tags,
      ingredients: dish.ingredients,
      reason: _reason(dish, preferences),
      occasion: dish.occasion,
      heat: dish.heat,
      source: RecommendationSource.curated,
      image: dish.image,
    );
  }

  String _reason(CatalogDish dish, UserPreferences preferences) {
    final grounds = <String>[];

    final cuisines = dish.cuisineGroups.where(preferences.cuisines.contains);
    if (cuisines.isNotEmpty) {
      grounds.add('you lean towards ${_list(cuisines.toList())} food');
    }

    final proteins = dish.proteins.where(preferences.proteins.contains);
    if (proteins.isNotEmpty) {
      grounds.add(
        'it is built around ${_list(proteins.map((p) => p.toLowerCase()).toList())}',
      );
    }

    if (dish.diets.contains(preferences.diet)) {
      grounds.add('it fits a ${preferences.diet.toLowerCase()} plate');
    }

    if ((dish.heat - preferences.spice.heat).abs() <= 1) {
      grounds.add('the heat sits at ${preferences.spice.label.toLowerCase()}');
    }

    if (dish.mealTypes.contains(preferences.mealType)) {
      grounds.add('it works for ${preferences.mealType.toLowerCase()}');
    }

    if (grounds.isEmpty) {
      return 'A wildcard from the library to widen your palate.';
    }
    return 'Picked because ${_list(grounds.take(3).toList())}.';
  }

  String _list(List<String> items) => switch (items.length) {
    0 => '',
    1 => items.first,
    2 => '${items.first} and ${items.last}',
    _ => '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}',
  };
}
