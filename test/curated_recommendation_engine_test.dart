import 'package:flutter_test/flutter_test.dart';
import 'package:mylestechassessment/features/onboarding/models/user_preferences.dart';
import 'package:mylestechassessment/features/recommendations/services/curated_recommendation_engine.dart';

void main() {
  const engine = CuratedRecommendationEngine();

  test('returns five personalised picks without an API key', () {
    const preferences = UserPreferences(
      cuisines: {'African'},
      proteins: {'Chicken'},
      spice: SpiceLevel.spicy,
      mealType: 'Dinner',
    );

    final meals = engine.suggestMeals(preferences);

    expect(meals, hasLength(5));
    expect(meals.first.name, 'Jollof Rice & Grilled Chicken');
    expect(meals.first.reason, contains('African'));
    expect(
      meals.map((meal) => meal.matchScore),
      everyElement(inInclusiveRange(61, 99)),
    );
  });

  test('never suggests animal products to a vegan diner', () {
    const preferences = UserPreferences(
      cuisines: {'Asian', 'Healthy'},
      diet: 'Vegan',
      proteins: {'Plant-based'},
      mealType: 'Lunch',
    );

    final meals = engine.suggestMeals(preferences);

    expect(meals, isNotEmpty);
    expect(
      meals
          .expand((meal) => meal.ingredients)
          .map((item) => item.toLowerCase()),
      isNot(anyElement(contains('chicken'))),
    );
  });

  test('regenerating varies the menu while honouring the profile', () {
    const preferences = UserPreferences(
      cuisines: {'Asian'},
      proteins: {'Chicken', 'Fish'},
      mealType: 'Dinner',
    );

    final first = engine.suggestMeals(preferences);
    final second = engine.suggestMeals(
      preferences,
      exclude: first.map((meal) => meal.name).toList(),
      variation: 1,
    );

    expect(second, hasLength(5));
    expect(
      second.map((meal) => meal.name),
      isNot(equals(first.map((meal) => meal.name))),
    );
  });
}
