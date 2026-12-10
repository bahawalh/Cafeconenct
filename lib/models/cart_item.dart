import 'product.dart';
import '../services/app_state.dart';

/// Prices for every customization option.
class Custom {
  static const sizes = {'Small': 0, 'Medium': 100, 'Large': 180};
  static const milks = {'Regular': 0, 'Oat': 100, 'Almond': 120};
  static const sugars = [0, 25, 50, 75, 100];
  static const extras = {
    'Extra espresso shot': 150,
    'Caramel syrup': 80,
    'Chocolate syrup': 80,
    'Whipped cream': 100,
  };
}

class CartItem {
  final Product product;
  int quantity;
  final String size;
  final String temperature;
  final String milk;
  final int sugar; // -1 means "not applicable" (food items)
  final List<String> extras;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.size = 'Regular',
    this.temperature = '',
    this.milk = '',
    this.sugar = -1,
    this.extras = const [],
  });

  /// Default options used by the quick "Add" button.
  factory CartItem.quick(Product p) => CartItem(
        product: p,
        size: p.isDrink ? 'Small' : 'Regular',
        temperature: p.isDrink ? p.temps.first : '',
        milk: (p.isDrink && p.hasMilk) ? 'Regular' : '',
        sugar: p.isDrink ? 50 : -1,
      );

  int get unitPrice {
    int price = product.price;
    price += Custom.sizes[size] ?? 0;
    price += Custom.milks[milk] ?? 0;
    for (final e in extras) {
      price += Custom.extras[e] ?? 0;
    }
    return price;
  }

  int get total => unitPrice * quantity;

  String get details {
    if (!product.isDrink) return '';
    final parts = <String>[size, temperature];
    if (milk.isNotEmpty) parts.add('$milk milk');
    if (sugar >= 0) parts.add('$sugar% sugar');
    parts.addAll(extras);
    return parts.join(' • ');
  }

  /// Two cart lines with the same key are merged together.
  String get key {
    final sorted = List<String>.from(extras)..sort();
    return '${product.id}|$size|$temperature|$milk|$sugar|${sorted.join(',')}';
  }

  Map<String, dynamic> toJson() => {
        'productId': product.id,
        'quantity': quantity,
        'size': size,
        'temperature': temperature,
        'milk': milk,
        'sugar': sugar,
        'extras': extras,
      };

  static CartItem? fromJson(Map<String, dynamic> json) {
    final matches = AppState.instance.menuItems.where((p) => p.id == json['productId']);
    if (matches.isEmpty) return null;
    return CartItem(
      product: matches.first,
      quantity: json['quantity'] as int,
      size: json['size'] as String,
      temperature: json['temperature'] as String,
      milk: json['milk'] as String,
      sugar: json['sugar'] as int,
      extras: List<String>.from(json['extras'] as List),
    );
  }
}
