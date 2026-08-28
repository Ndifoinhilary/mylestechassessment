import 'dart:convert';

enum SpiceLevel {
  mild('Mild', 1),
  medium('Medium', 2),
  spicy('Spicy', 3),
  verySpicy('Very Spicy', 4);

  const SpiceLevel(this.label, this.heat);

  final String label;
  final int heat;

  static SpiceLevel fromLabel(String? label) => values.firstWhere(
    (level) => level.label == label,
    orElse: () => SpiceLevel.medium,
  );
}

class UserPreferences {
  const UserPreferences({
    this.cuisines = const {},
    this.diet = 'No restrictions',
    this.proteins = const {},
    this.spice = SpiceLevel.medium,
    this.mealType = 'Dinner',
  });

  final Set<String> cuisines;
  final String diet;
  final Set<String> proteins;
  final SpiceLevel spice;
  final String mealType;

  bool get isComplete => cuisines.isNotEmpty && proteins.isNotEmpty;

  List<String> get headlineTags => [
    if (cuisines.isNotEmpty) cuisines.first,
    diet,
    spice.label,
    mealType,
  ];

  String get promptSummary => [
    'Cuisines: ${cuisines.join(', ')}',
    'Diet: $diet',
    'Proteins: ${proteins.join(', ')}',
    'Spice tolerance: ${spice.label}',
    'Meal: $mealType',
  ].join(' | ');

  UserPreferences copyWith({
    Set<String>? cuisines,
    String? diet,
    Set<String>? proteins,
    SpiceLevel? spice,
    String? mealType,
  }) {
    return UserPreferences(
      cuisines: cuisines ?? this.cuisines,
      diet: diet ?? this.diet,
      proteins: proteins ?? this.proteins,
      spice: spice ?? this.spice,
      mealType: mealType ?? this.mealType,
    );
  }

  Map<String, dynamic> toJson() => {
    'cuisines': cuisines.toList(),
    'diet': diet,
    'proteins': proteins.toList(),
    'spice': spice.label,
    'mealType': mealType,
  };

  static UserPreferences? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserPreferences(
        cuisines: (map['cuisines'] as List? ?? []).cast<String>().toSet(),
        diet: map['diet'] as String? ?? 'No restrictions',
        proteins: (map['proteins'] as List? ?? []).cast<String>().toSet(),
        spice: SpiceLevel.fromLabel(map['spice'] as String?),
        mealType: map['mealType'] as String? ?? 'Dinner',
      );
    } catch (_) {
      return null;
    }
  }

  String encode() => jsonEncode(toJson());
}
