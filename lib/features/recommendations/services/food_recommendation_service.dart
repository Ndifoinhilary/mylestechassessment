import '../../onboarding/models/user_preferences.dart';
import '../data/dish_catalog.dart';
import '../models/food_recommendation.dart';
import 'ai_service.dart';
import 'curated_recommendation_engine.dart';

class RecommendationBatch {
  const RecommendationBatch({
    required this.meals,
    required this.source,
    this.notice,
  });

  final List<FoodRecommendation> meals;
  final RecommendationSource source;

  /// Set when the AI path was attempted but the curated library answered instead.
  final String? notice;
}

/// Single entry point for the UI: tries the model, always returns something.
class FoodRecommendationService {
  const FoodRecommendationService({
    required this.aiService,
    this.engine = const CuratedRecommendationEngine(),
  });

  final AiService aiService;
  final CuratedRecommendationEngine engine;

  bool get aiEnabled => aiService.isConfigured;

  Future<RecommendationBatch> generate(
    UserPreferences preferences, {
    List<String> exclude = const [],
    int variation = 0,
  }) async {
    if (aiService.isConfigured) {
      try {
        final meals = await aiService.suggestMeals(
          preferences,
          exclude: exclude,
          variation: variation,
        );
        return RecommendationBatch(
          meals: meals.map(_withPhotography).toList(),
          source: RecommendationSource.ai,
        );
      } on AiUnavailable catch (error) {
        return _curated(preferences, exclude, variation, error.reason);
      } catch (error) {
        return _curated(preferences, exclude, variation, '$error');
      }
    }

    return _curated(preferences, exclude, variation, null);
  }

  RecommendationBatch _curated(
    UserPreferences preferences,
    List<String> exclude,
    int variation,
    String? failure,
  ) {
    final meals = engine.suggestMeals(
      preferences,
      exclude: exclude,
      variation: variation,
    );
    return RecommendationBatch(
      meals: meals,
      source: RecommendationSource.curated,
      notice: failure == null
          ? null
          : 'Live AI is unreachable right now, so these come from the curated library.',
    );
  }

  FoodRecommendation _withPhotography(FoodRecommendation meal) =>
      meal.withImage(DishCatalog.imageFor(meal.name, meal.cuisine));
}
