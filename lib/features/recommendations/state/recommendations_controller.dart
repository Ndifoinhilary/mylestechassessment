import 'package:flutter/foundation.dart';

import '../../onboarding/models/user_preferences.dart';
import '../models/food_recommendation.dart';
import '../services/food_recommendation_service.dart';

enum FeedStatus { idle, loading, ready, empty, failed }

class RecommendationsController extends ChangeNotifier {
  RecommendationsController(this._service);

  final FoodRecommendationService _service;

  FeedStatus _status = FeedStatus.idle;
  List<FoodRecommendation> _meals = const [];
  RecommendationSource _source = RecommendationSource.curated;
  String? _notice;
  String? _error;
  int _round = 0;
  int _requestToken = 0;

  FeedStatus get status => _status;
  List<FoodRecommendation> get meals => _meals;
  RecommendationSource get source => _source;
  String? get notice => _notice;
  String? get error => _error;
  bool get aiEnabled => _service.aiEnabled;
  int get round => _round;

  Future<void> load(
    UserPreferences preferences, {
    bool regenerate = false,
  }) async {
    final token = ++_requestToken;
    _status = FeedStatus.loading;
    _error = null;
    _notice = null;
    if (regenerate) _round++;
    notifyListeners();

    try {
      final batch = await _service.generate(
        preferences,
        exclude: regenerate
            ? _meals.map((meal) => meal.name).toList()
            : const [],
        variation: _round,
      );
      if (token != _requestToken) return;

      _meals = batch.meals;
      _source = batch.source;
      _notice = batch.notice;
      _status = batch.meals.isEmpty ? FeedStatus.empty : FeedStatus.ready;
    } catch (error) {
      if (token != _requestToken) return;
      _error = 'We could not put a menu together just now.';
      _status = FeedStatus.failed;
    }
    notifyListeners();
  }

  void reset() {
    _requestToken++;
    _meals = const [];
    _round = 0;
    _status = FeedStatus.idle;
    _notice = null;
    _error = null;
    notifyListeners();
  }
}
