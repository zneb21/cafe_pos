/// What someone may need to avoid. [words] are how staff write them, in
/// English and Tagalog.
enum Allergen {
  milk('Milk', ['milk', 'dairy', 'lactose', 'cream', 'cheese', 'gatas']),
  egg('Egg', ['egg', 'itlog']),
  wheat('Wheat', ['wheat', 'gluten', 'flour', 'bread', 'celiac', 'coeliac']),
  peanut('Peanuts', ['peanut', 'nuts', 'mani']),
  treeNut('Tree nuts', [
    'nut',
    'almond',
    'cashew',
    'hazelnut',
    'walnut',
    'pistachio',
    'pecan',
    'macadamia',
    'kasoy',
    'pili',
  ]),
  soy('Soy', ['soy', 'soya', 'toyo', 'tofu']),
  fish('Fish', ['fish', 'tuna', 'salmon', 'seafood', 'isda']),
  shellfish('Shellfish', [
    'shellfish',
    'shrimp',
    'prawn',
    'crab',
    'squid',
    'seafood',
    'hipon',
    'alimango',
    'crustacean',
  ]),
  sesame('Sesame', ['sesame', 'linga']);

  const Allergen(this.label, this.words);

  final String label;
  final List<String> words;

  /// The allergens named in [text], as staff typed it. "Nuts" means both
  /// kinds, to be on the safe side.
  static Set<Allergen> namedIn(String text) {
    final typed = text
        .toLowerCase()
        .split(RegExp('[^a-z]+'))
        .where((w) => w.isNotEmpty);
    return {
      for (final a in values)
        // The start of the word, so "eggs" and "shrimps" count too.
        if (typed.any((t) => a.words.any(t.startsWith))) a,
    };
  }
}

/// "milk, egg and wheat"
String allergenWords(Iterable<Allergen> all) {
  final names = [
    for (final a in Allergen.values)
      if (all.contains(a)) a.label.toLowerCase(),
  ];
  if (names.length < 2) return names.join();
  return '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
}
