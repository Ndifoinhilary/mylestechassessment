import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mylestechassessment/app.dart';
import 'package:mylestechassessment/features/onboarding/state/taste_profile_controller.dart';
import 'package:mylestechassessment/features/recommendations/services/food_recommendation_service.dart';
import 'package:mylestechassessment/features/recommendations/services/gemini_ai_service.dart';
import 'package:mylestechassessment/features/recommendations/state/recommendations_controller.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  testWidgets('welcome through onboarding to recommendations and detail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => TasteProfileController(storage),
          ),
          ChangeNotifierProvider(
            create: (_) => RecommendationsController(
              FoodRecommendationService(aiService: GeminiAiService()),
            ),
          ),
        ],
        child: const DishlyApp(),
      ),
    );
    await _settle(tester);

    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await _settle(tester);

    expect(find.text('What kind of food do you enjoy?'), findsOneWidget);
    await tester.tap(find.text('African'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await _settle(tester);

    await tester.tap(find.text('High Protein'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await _settle(tester);

    await tester.tap(find.text('Chicken'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await _settle(tester);

    await tester.tap(find.text('Spicy'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await _settle(tester);

    await tester.tap(find.text('Dinner'));
    await tester.pump();
    await tester.tap(find.text('See my menu'));
    await _settle(tester);

    expect(find.text('MADE FOR YOUR TASTE'), findsOneWidget);
    expect(find.text('Jollof Rice & Grilled Chicken'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Surprise me'), 300);
    await _settle(tester);
    expect(find.text('Surprise me'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Jollof Rice & Grilled Chicken'),
      -300,
    );
    await _settle(tester);

    await tester.tap(find.text('Why this?').first);
    await _settle(tester);
    expect(find.textContaining('Picked because'), findsWidgets);

    await tester.tap(find.text('Jollof Rice & Grilled Chicken'));
    await _settle(tester);

    expect(find.text('WHY IT MATCHES YOU'), findsOneWidget);

    await tester.ensureVisible(find.text('Suggest another meal'));
    await _settle(tester);
    await tester.tap(find.text('Suggest another meal'));
    await _settle(tester);

    expect(find.text('A DIFFERENT ANGLE'), findsOneWidget);
  });
}
