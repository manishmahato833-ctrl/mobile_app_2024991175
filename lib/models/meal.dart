class Meal {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final items = <String>[];
    for (var i = 1; i <= 20; i++) {
      final ingredient = (json['strIngredient' + i.toString()] ?? '').toString().trim();
      final measure = (json['strMeasure' + i.toString()] ?? '').toString().trim();
      if (ingredient.isNotEmpty) {
        items.add(measure.isEmpty ? ingredient : measure + ' ' + ingredient);
      }
    }
    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? 'Untitled recipe').toString(),
      imageUrl: (json['strMealThumb'] ?? '').toString(),
      category: (json['strCategory'] ?? '').toString(),
      area: (json['strArea'] ?? '').toString(),
      instructions: (json['strInstructions'] ?? '').toString(),
      ingredients: items,
    );
  }
}
