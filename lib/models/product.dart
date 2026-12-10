class Product {
  final int id;
  final String name;
  final String category;
  final String description;
  final int price;
  final String image; // e.g. assets/images/latte.png
  final double rating;
  final bool isPopular;
  final String prepTime;
  final List<String> ingredients;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.image,
    required this.rating,
    required this.ingredients,
    this.isPopular = false,
    this.prepTime = '5-8 min',
  });

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'category': category,
        'description': description, 'price': price, 'image': image,
        'rating': rating, 'isPopular': isPopular, 'prepTime': prepTime,
        'ingredients': ingredients,
      };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as int,
        name: j['name'] as String,
        category: j['category'] as String,
        description: j['description'] as String,
        price: j['price'] as int,
        image: j['image'] as String,
        rating: (j['rating'] as num).toDouble(),
        isPopular: j['isPopular'] as bool? ?? false,
        prepTime: j['prepTime'] as String? ?? '5-8 min',
        ingredients: List<String>.from(j['ingredients'] as List? ?? const []),
      );

  /// Drinks can be customized (size, milk, sugar, extras).
  bool get isDrink =>
      ['Coffee', 'Tea', 'Cold Drinks', 'Shakes'].contains(category);

  /// Cold drinks and shakes are served iced only.
  List<String> get temps =>
      (category == 'Coffee' || category == 'Tea') ? ['Hot', 'Iced'] : ['Iced'];

  bool get hasMilk => category != 'Cold Drinks';

  String get emoji {
    switch (category) {
      case 'Coffee':
        return '☕';
      case 'Tea':
        return '🍵';
      case 'Cold Drinks':
        return '🍋';
      case 'Shakes':
        return '🥤';
      case 'Bakery':
        return '🥐';
      case 'Desserts':
        return '🍰';
      default:
        return '☕';
    }
  }
}
