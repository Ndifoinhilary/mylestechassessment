import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'features/onboarding/state/taste_profile_controller.dart';
import 'features/recommendations/services/food_recommendation_service.dart';
import 'features/recommendations/services/gemini_ai_service.dart';
import 'features/recommendations/state/recommendations_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await AppConfig.load();

  final storage = await SharedPreferences.getInstance();
  final profile = TasteProfileController(storage)..restore();
  final service = FoodRecommendationService(aiService: GeminiAiService());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: profile),
        ChangeNotifierProvider(
          create: (_) => RecommendationsController(service),
        ),
      ],
      child: const DishlyApp(),
    ),
  );
}
