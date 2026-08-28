import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mylestechassessment/features/onboarding/models/user_preferences.dart';
import 'package:mylestechassessment/features/recommendations/data/dish_catalog.dart';
import 'package:mylestechassessment/features/recommendations/data/dish_imagery.dart';
import 'package:mylestechassessment/features/recommendations/models/food_recommendation.dart';
import 'package:mylestechassessment/features/recommendations/services/ai_service.dart';
import 'package:mylestechassessment/features/recommendations/services/food_recommendation_service.dart';

class _StubAiService implements AiService {
  const _StubAiService(this.meals);

  final List<FoodRecommendation> meals;

  @override
  bool get isConfigured => true;

  @override
  Future<List<FoodRecommendation>> suggestMeals(
    UserPreferences preferences, {
    required List<String> exclude,
    required int variation,
  }) async => meals;
}

FoodRecommendation _aiMeal(String name, String cuisine) => FoodRecommendation(
  name: name,
  description: 'Invented by the model.',
  cuisine: cuisine,
  matchScore: 90,
  tags: const [],
  ingredients: const [],
  reason: 'Because.',
  occasion: 'Dinner',
  heat: 2,
  source: RecommendationSource.ai,
);

void main() {
  test('every curated dish points at a bundled asset that exists', () {
    for (final dish in DishCatalog.dishes) {
      expect(
        dish.image,
        startsWith('assets/images/'),
        reason: '${dish.name} must use a local photograph',
      );
      expect(
        File(dish.image).existsSync(),
        isTrue,
        reason: '${dish.name} points at a missing asset',
      );
    }
  });

  test('invented dishes resolve to the closest local plate', () {
    expect(
      DishCatalog.imageFor('Jollof Rice', 'Nigerian'),
      DishImagery.jollofRice,
    );
    expect(
      DishCatalog.imageFor('Salmon Sashimi', 'Japanese'),
      DishImagery.sushi,
    );
    expect(
      DishCatalog.imageFor('Butter Chicken', 'Indian'),
      DishImagery.chickenTikka,
    );
    expect(
      DishCatalog.imageFor('Mushroom Ravioli', 'Italian'),
      DishImagery.pasta,
    );
    expect(
      DishCatalog.imageFor('Lentil Stew', 'Ethiopian'),
      DishImagery.vegetableCurry,
    );
    expect(
      DishCatalog.imageFor('Blueberry Pancakes', 'American'),
      DishImagery.avocadoToast,
    );
  });

  test('an unrecognisable dish still gets a plate', () {
    expect(DishCatalog.imageFor('Zzz', 'Xyz'), DishImagery.fallback);
  });

  test('AI recommendations are always given a local image', () async {
    final service = FoodRecommendationService(
      aiService: _StubAiService([
        _aiMeal('Pepper Soup', 'Cameroonian'),
        _aiMeal('Quantum Surprise', ''),
      ]),
    );

    final batch = await service.generate(
      const UserPreferences(cuisines: {'African'}, mealType: 'Dinner'),
    );

    expect(batch.source, RecommendationSource.ai);
    for (final meal in batch.meals) {
      expect(meal.image, isNotNull);
      expect(File(meal.image!).existsSync(), isTrue);
    }
  });
}
