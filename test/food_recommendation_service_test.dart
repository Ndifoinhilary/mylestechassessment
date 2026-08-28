import 'package:flutter_test/flutter_test.dart';
import 'package:mylestechassessment/features/onboarding/models/user_preferences.dart';
import 'package:mylestechassessment/features/recommendations/models/food_recommendation.dart';
import 'package:mylestechassessment/features/recommendations/services/ai_service.dart';
import 'package:mylestechassessment/features/recommendations/services/food_recommendation_service.dart';

class _FailingAiService implements AiService {
  const _FailingAiService();

  @override
  bool get isConfigured => true;

  @override
  Future<List<FoodRecommendation>> suggestMeals(
    UserPreferences preferences, {
    required List<String> exclude,
    required int variation,
  }) async => throw const AiUnavailable('Model responded with 503.');
}

void main() {
  const preferences = UserPreferences(
    cuisines: {'African'},
    proteins: {'Chicken'},
    mealType: 'Dinner',
  );

  test('falls back to the curated library when the model fails', () async {
    const service = FoodRecommendationService(aiService: _FailingAiService());

    final batch = await service.generate(preferences);

    expect(batch.meals, hasLength(5));
    expect(batch.source, RecommendationSource.curated);
    expect(batch.notice, isNotNull);
  });
}
