import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mylestechassessment/features/onboarding/models/user_preferences.dart';
import 'package:mylestechassessment/features/recommendations/services/ai_service.dart';
import 'package:mylestechassessment/features/recommendations/services/gemini_ai_service.dart';

String _payload() => jsonEncode({
  'candidates': [
    {
      'content': {
        'parts': [
          {
            'text': jsonEncode({
              'meals': [
                {
                  'name': 'Peri-Peri Chicken',
                  'description': 'Flame-grilled and fiery.',
                  'cuisine': 'Mozambican',
                  'matchScore': 98,
                  'heat': 4,
                  'occasion': 'Dinner',
                  'reason': 'You like spicy chicken.',
                  'tags': ['Spicy'],
                  'ingredients': ['Chicken', 'Bird\'s eye chilli'],
                },
              ],
            }),
          },
        ],
      },
    },
  ],
});

void main() {
  const preferences = UserPreferences(
    cuisines: {'African'},
    proteins: {'Chicken'},
    mealType: 'Dinner',
  );

  test('retries once when the model reports high demand', () async {
    var calls = 0;
    final service = GeminiAiService(
      apiKey: 'test-key',
      client: MockClient((request) async {
        calls++;
        return calls == 1
            ? http.Response('{"error":{"code":503}}', 503)
            : http.Response(_payload(), 200);
      }),
    );

    final meals = await service.suggestMeals(
      preferences,
      exclude: const [],
      variation: 0,
    );

    expect(calls, 2);
    expect(meals.single.name, 'Peri-Peri Chicken');
  });

  test('gives up after the retry so the curated library can answer', () async {
    var calls = 0;
    final service = GeminiAiService(
      apiKey: 'test-key',
      client: MockClient((request) async {
        calls++;
        return http.Response('{"error":{"code":503}}', 503);
      }),
    );

    await expectLater(
      service.suggestMeals(preferences, exclude: const [], variation: 0),
      throwsA(isA<AiUnavailable>()),
    );
    expect(calls, 2);
  });

  test('asks for a low thinking level to keep latency usable', () async {
    Map<String, dynamic>? sent;
    final service = GeminiAiService(
      apiKey: 'test-key',
      client: MockClient((request) async {
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(_payload(), 200);
      }),
    );

    await service.suggestMeals(preferences, exclude: const [], variation: 0);

    final config = sent!['generationConfig'] as Map<String, dynamic>;
    expect(config['thinkingConfig'], {'thinkingLevel': 'low'});
  });
}
