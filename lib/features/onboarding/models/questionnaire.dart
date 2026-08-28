import 'package:flutter/material.dart';

import 'user_preferences.dart';

enum QuestionMode { multi, single }

class QuestionOption {
  const QuestionOption(this.label, this.icon);

  final String label;
  final IconData icon;
}

class Question {
  const Question({
    required this.eyebrow,
    required this.prompt,
    required this.helper,
    required this.mode,
    required this.options,
  });

  final String eyebrow;
  final String prompt;
  final String helper;
  final QuestionMode mode;
  final List<QuestionOption> options;
}

abstract final class Questionnaire {
  static const steps = <Question>[
    Question(
      eyebrow: 'TASTE',
      prompt: 'What kind of food do you enjoy?',
      helper: 'Pick as many as you like.',
      mode: QuestionMode.multi,
      options: [
        QuestionOption('African', Icons.local_fire_department_rounded),
        QuestionOption('Asian', Icons.ramen_dining_rounded),
        QuestionOption('European', Icons.dinner_dining_rounded),
        QuestionOption('American', Icons.lunch_dining_rounded),
        QuestionOption('Fast Food', Icons.fastfood_rounded),
        QuestionOption('Healthy', Icons.spa_rounded),
        QuestionOption('Local Favorites', Icons.storefront_rounded),
      ],
    ),
    Question(
      eyebrow: 'LIFESTYLE',
      prompt: 'What fits your lifestyle?',
      helper: 'We will respect this on every suggestion.',
      mode: QuestionMode.single,
      options: [
        QuestionOption('No restrictions', Icons.restaurant_rounded),
        QuestionOption('Vegetarian', Icons.eco_rounded),
        QuestionOption('Vegan', Icons.grass_rounded),
        QuestionOption('High Protein', Icons.fitness_center_rounded),
        QuestionOption('Low Carb', Icons.monitor_heart_rounded),
      ],
    ),
    Question(
      eyebrow: 'PROTEIN',
      prompt: 'What do you usually enjoy?',
      helper: 'Choose the ones you reach for most.',
      mode: QuestionMode.multi,
      options: [
        QuestionOption('Chicken', Icons.egg_alt_rounded),
        QuestionOption('Beef', Icons.kebab_dining_rounded),
        QuestionOption('Fish', Icons.set_meal_rounded),
        QuestionOption('Eggs', Icons.egg_rounded),
        QuestionOption('Seafood', Icons.phishing_rounded),
        QuestionOption('Plant-based', Icons.local_florist_rounded),
      ],
    ),
    Question(
      eyebrow: 'HEAT',
      prompt: 'How adventurous are your taste buds?',
      helper: 'This tunes how bold the seasoning gets.',
      mode: QuestionMode.single,
      options: [
        QuestionOption('Mild', Icons.water_drop_rounded),
        QuestionOption('Medium', Icons.whatshot_rounded),
        QuestionOption('Spicy', Icons.local_fire_department_rounded),
        QuestionOption('Very Spicy', Icons.bolt_rounded),
      ],
    ),
    Question(
      eyebrow: 'OCCASION',
      prompt: 'What are you looking for?',
      helper: 'We will plate suggestions for this moment.',
      mode: QuestionMode.single,
      options: [
        QuestionOption('Breakfast', Icons.free_breakfast_rounded),
        QuestionOption('Lunch', Icons.lunch_dining_rounded),
        QuestionOption('Dinner', Icons.dinner_dining_rounded),
        QuestionOption('Snack', Icons.cookie_rounded),
      ],
    ),
  ];

  static Set<String> selectionsFor(int index, UserPreferences prefs) =>
      switch (index) {
        0 => prefs.cuisines,
        1 => {prefs.diet},
        2 => prefs.proteins,
        3 => {prefs.spice.label},
        _ => {prefs.mealType},
      };

  static UserPreferences apply(int index, UserPreferences prefs, String label) {
    switch (index) {
      case 0:
        return prefs.copyWith(cuisines: _toggled(prefs.cuisines, label));
      case 1:
        return prefs.copyWith(diet: label);
      case 2:
        return prefs.copyWith(proteins: _toggled(prefs.proteins, label));
      case 3:
        return prefs.copyWith(spice: SpiceLevel.fromLabel(label));
      default:
        return prefs.copyWith(mealType: label);
    }
  }

  static bool isAnswered(int index, UserPreferences prefs) =>
      selectionsFor(index, prefs).isNotEmpty;

  static Set<String> _toggled(Set<String> current, String label) {
    final next = {...current};
    next.contains(label) ? next.remove(label) : next.add(label);
    return next;
  }
}
