import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/app_config.dart';
import '../../onboarding/models/user_preferences.dart';
import '../models/food_recommendation.dart';
import 'ai_service.dart';

class GeminiAiService implements AiService {
  GeminiAiService({http.Client? client, String? apiKey, String? model})
    : _client = client ?? http.Client(),
      _apiKey = (apiKey ?? AppConfig.geminiApiKey).trim(),
      _model = model ?? AppConfig.geminiModel;

  final http.Client _client;
  final String _apiKey;
  final String _model;

  static const _timeout = Duration(seconds: 40);
  static const _retryDelay = Duration(milliseconds: 1500);
  static const _transientCodes = {429, 500, 502, 503, 504};

  @override
  bool get isConfigured => _apiKey.isNotEmpty;

  @override
  Future<List<FoodRecommendation>> suggestMeals(
    UserPreferences preferences, {
    required List<String> exclude,
    required int variation,
  }) async {
    if (!isConfigured) {
      throw const AiUnavailable('No GEMINI_API_KEY configured.');
    }

    final body = jsonEncode(_requestBody(preferences, exclude, variation));

    http.Response response;
    try {
      response = await _send(body);
      if (_transientCodes.contains(response.statusCode)) {
        await Future<void>.delayed(_retryDelay);
        response = await _send(body);
      }
    } catch (error) {
      throw AiUnavailable('Could not reach the recommendation model. $error');
    }

    if (response.statusCode != 200) {
      throw AiUnavailable('Model responded with ${response.statusCode}.');
    }

    final meals = _decodeMeals(response.body);
    if (meals.isEmpty) {
      throw const AiUnavailable('The model returned no usable meals.');
    }
    return meals;
  }

  Future<http.Response> _send(String body) {
    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$_model:generateContent',
    );

    return _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey,
          },
          body: body,
        )
        .timeout(_timeout);
  }

  Map<String, dynamic> _requestBody(
    UserPreferences preferences,
    List<String> exclude,
    int variation,
  ) {
    return {
      'systemInstruction': {
        'parts': [
          {
            'text':
                'You are the head chef behind Dishly, a food discovery app. '
                'Recommend real, recognisable dishes people can actually order or cook. '
                'Honour dietary restrictions strictly: vegetarian means no meat or fish, '
                'vegan means no animal products at all. Match the heat level to the '
                'diner tolerance. Keep descriptions to one appetising sentence and write '
                'the reason in second person, naming the specific preferences it satisfies.',
          },
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {
              'text':
                  'Diner profile: ${preferences.promptSummary}.\n'
                  'Suggest 5 dishes for their ${preferences.mealType.toLowerCase()}.\n'
                  '${exclude.isEmpty ? '' : 'Do not repeat: ${exclude.join(', ')}.\n'}'
                  'Serving idea $variation: vary the cuisines and cooking methods from '
                  'previous rounds while staying inside the profile.',
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.9,
        'thinkingConfig': {'thinkingLevel': 'low'},
        'responseMimeType': 'application/json',
        'responseSchema': _schema,
      },
    };
  }

  static const _schema = {
    'type': 'OBJECT',
    'properties': {
      'meals': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'properties': {
            'name': {'type': 'STRING'},
            'description': {'type': 'STRING'},
            'cuisine': {'type': 'STRING'},
            'matchScore': {'type': 'INTEGER'},
            'heat': {'type': 'INTEGER'},
            'occasion': {'type': 'STRING'},
            'reason': {'type': 'STRING'},
            'tags': {
              'type': 'ARRAY',
              'items': {'type': 'STRING'},
            },
            'ingredients': {
              'type': 'ARRAY',
              'items': {'type': 'STRING'},
            },
          },
          'required': [
            'name',
            'description',
            'cuisine',
            'matchScore',
            'heat',
            'occasion',
            'reason',
            'tags',
            'ingredients',
          ],
        },
      },
    },
    'required': ['meals'],
  };

  List<FoodRecommendation> _decodeMeals(String body) {
    try {
      final envelope = jsonDecode(body) as Map<String, dynamic>;
      final candidates = envelope['candidates'] as List?;
      final parts =
          ((candidates?.firstOrNull as Map?)?['content'] as Map?)?['parts']
              as List?;
      final text = (parts?.firstOrNull as Map?)?['text'] as String?;
      if (text == null) return const [];

      final payload = jsonDecode(text) as Map<String, dynamic>;
      final meals = payload['meals'] as List? ?? const [];
      return meals
          .whereType<Map<String, dynamic>>()
          .map(FoodRecommendation.tryParse)
          .whereType<FoodRecommendation>()
          .take(5)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
