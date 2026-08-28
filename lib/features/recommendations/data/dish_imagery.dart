/// The bundled photography library. Every dish shown in the product — curated
/// or invented by the model — resolves to one of these files, so the feed never
/// waits on a network image.
abstract final class DishImagery {
  static const avocadoToast = 'assets/images/avocado_toast.jpg';
  static const beefStirFry = 'assets/images/beef_stir_fry.jpg';
  static const chickenTikka = 'assets/images/chicken_tikka.jpg';
  static const grilledChicken = 'assets/images/grilled_chicken.jpg';
  static const grilledFish = 'assets/images/grilled_fish.jpg';
  static const jollofRice = 'assets/images/jollof_rice.jpg';
  static const pasta = 'assets/images/pasta.jpg';
  static const salad = 'assets/images/salad.jpg';
  static const sushi = 'assets/images/sushi.jpg';
  static const vegetableCurry = 'assets/images/vegetable_curry.jpg';

  static const hero = jollofRice;
  static const fallback = vegetableCurry;

  /// Closest plate for a dish that has no explicit photograph, scored on
  /// cuisine and category words. Ordered most specific first so ties resolve
  /// towards the more descriptive shelf.
  static const _shelves = <_Shelf>[
    _Shelf(sushi, {
      'sushi',
      'sashimi',
      'nigiri',
      'maki',
      'nori',
      'wasabi',
      'japanese',
      'raw',
    }),
    _Shelf(chickenTikka, {
      'tikka',
      'masala',
      'tandoori',
      'korma',
      'biryani',
      'butter',
      'indian',
      'punjabi',
      'curry',
      'chicken',
    }),
    _Shelf(jollofRice, {
      'jollof',
      'rice',
      'pilau',
      'pilaf',
      'paella',
      'african',
      'nigerian',
      'ghanaian',
      'senegalese',
      'cameroonian',
      'egusi',
      'plantain',
    }),
    _Shelf(grilledFish, {
      'fish',
      'tilapia',
      'salmon',
      'cod',
      'tuna',
      'snapper',
      'mackerel',
      'prawn',
      'prawns',
      'shrimp',
      'seafood',
      'grilled',
    }),
    _Shelf(beefStirFry, {
      'beef',
      'steak',
      'lamb',
      'pork',
      'mutton',
      'goat',
      'suya',
      'skewers',
      'kebab',
      'burger',
      'mince',
      'brisket',
      'stir',
      'wok',
    }),
    _Shelf(grilledChicken, {
      'chicken',
      'poultry',
      'wings',
      'shawarma',
      'roast',
      'roasted',
      'barbecue',
      'grilled',
      'fried',
      'turkey',
    }),
    _Shelf(pasta, {
      'pasta',
      'spaghetti',
      'linguine',
      'penne',
      'macaroni',
      'lasagne',
      'lasagna',
      'carbonara',
      'noodle',
      'noodles',
      'ramen',
      'pizza',
      'risotto',
      'italian',
    }),
    _Shelf(avocadoToast, {
      'avocado',
      'toast',
      'breakfast',
      'brunch',
      'pancake',
      'pancakes',
      'waffle',
      'egg',
      'eggs',
      'omelette',
      'shakshuka',
      'porridge',
      'oats',
      'granola',
      'smoothie',
      'sandwich',
      'bread',
    }),
    _Shelf(salad, {
      'salad',
      'bowl',
      'greens',
      'quinoa',
      'kale',
      'slaw',
      'wrap',
      'poke',
      'caesar',
      'healthy',
      'fresh',
      'snack',
      'nuts',
    }),
    _Shelf(vegetableCurry, {
      'vegetable',
      'vegetables',
      'veg',
      'vegan',
      'vegetarian',
      'plant',
      'curry',
      'stew',
      'soup',
      'lentil',
      'lentils',
      'bean',
      'beans',
      'chickpea',
      'tofu',
      'dal',
      'coconut',
      'thai',
      'koshari',
      'tagine',
    }),
  ];

  static String forDish(String name, String cuisine) {
    final words = tokenize('$name $cuisine');
    if (words.isEmpty) return fallback;

    var best = fallback;
    var bestScore = 0;
    for (final shelf in _shelves) {
      final score = words.where(shelf.keywords.contains).length;
      if (score > bestScore) {
        bestScore = score;
        best = shelf.image;
      }
    }
    return best;
  }

  static const _stopWords = {'and', 'with', 'the', 'of', 'in', 'a'};

  static Set<String> tokenize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z ]'), ' ')
      .split(RegExp(r'\s+'))
      .where((token) => token.length > 2 && !_stopWords.contains(token))
      .toSet();
}

class _Shelf {
  const _Shelf(this.image, this.keywords);

  final String image;
  final Set<String> keywords;
}
