enum RecommendationSource { ai, curated }

class FoodRecommendation {
  const FoodRecommendation({
    required this.name,
    required this.description,
    required this.cuisine,
    required this.matchScore,
    required this.tags,
    required this.ingredients,
    required this.reason,
    required this.occasion,
    required this.heat,
    required this.source,
    this.image,
  });

  final String name;
  final String description;
  final String cuisine;
  final int matchScore;
  final List<String> tags;
  final List<String> ingredients;
  final String reason;
  final String occasion;
  final int heat;
  final RecommendationSource source;
  final String? image;

  FoodRecommendation withImage(String asset) => FoodRecommendation(
    name: name,
    description: description,
    cuisine: cuisine,
    matchScore: matchScore,
    tags: tags,
    ingredients: ingredients,
    reason: reason,
    occasion: occasion,
    heat: heat,
    source: source,
    image: asset,
  );

  static FoodRecommendation? tryParse(Map<String, dynamic> json) {
    final name = (json['name'] as String?)?.trim();
    if (name == null || name.isEmpty) return null;

    return FoodRecommendation(
      name: name,
      description: _string(
        json['description'],
        'A dish picked for your profile.',
      ),
      cuisine: _string(json['cuisine'], 'Global'),
      matchScore: _score(json['matchScore']),
      tags: _stringList(json['tags']),
      ingredients: _stringList(json['ingredients']),
      reason: _string(
        json['reason'],
        'It lines up with the tastes you selected.',
      ),
      occasion: _string(json['occasion'], 'Anytime'),
      heat: (json['heat'] as num?)?.clamp(1, 4).toInt() ?? 2,
      source: RecommendationSource.ai,
    );
  }

  static String _string(Object? value, String fallback) {
    final text = value is String ? value.trim() : '';
    return text.isEmpty ? fallback : text;
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Object>()
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .take(10)
        .toList();
  }

  static int _score(Object? value) {
    final raw = value is num ? value.toInt() : int.tryParse('$value') ?? 88;
    return raw.clamp(60, 99);
  }
}
