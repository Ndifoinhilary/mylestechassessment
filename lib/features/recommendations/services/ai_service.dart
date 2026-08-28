import '../../onboarding/models/user_preferences.dart';
import '../models/food_recommendation.dart';

class AiUnavailable implements Exception {
  const AiUnavailable(this.reason);

  final String reason;

  @override
  String toString() => 'AiUnavailable: $reason';
}

abstract interface class AiService {
  bool get isConfigured;

  Future<List<FoodRecommendation>> suggestMeals(
    UserPreferences preferences, {
    required List<String> exclude,
    required int variation,
  });
}
