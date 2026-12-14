import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_widgets.dart';
import 'customize_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(product.name),
            actions: [
              IconButton(
                onPressed: () => state.toggleFavorite(product),
                icon: Icon(
                  state.isFavorite(product)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: state.isFavorite(product)
                      ? Colors.redAccent
                      : AppColors.espresso,
                ),
              ),
              const CartButton(),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              ProductImage(product: product, height: 260, radius: 28),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(product.name,
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w800)),
                  ),
                  Text('Rs. ${product.price}',
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.coffee)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  RatingRow(product.rating),
                  const SizedBox(width: 16),
                  const Icon(Icons.timer_outlined, size: 16, color: Colors.black54),
                  const SizedBox(width: 4),
                  Text(product.prepTime,
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
              const SizedBox(height: 16),
              Text(product.description,
                  style: const TextStyle(fontSize: 15, height: 1.5)),
              const SizedBox(height: 18),
              const Text('Ingredients',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: product.ingredients
                    .map((i) => Chip(
                          label: Text(i),
                          backgroundColor: Colors.white,
                          side: BorderSide.none,
                        ))
                    .toList(),
              ),
              const SizedBox(height: 28),
              if (product.isDrink) ...[
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => CustomizeScreen(product: product)),
                  ),
                  icon: const Icon(Icons.tune),
                  label: const Text('Customize your drink'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: AppColors.coffee,
                    side: const BorderSide(color: AppColors.coffee, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              ElevatedButton.icon(
                onPressed: () => quickAdd(context, product),
                icon: const Icon(Icons.add_shopping_cart),
                label: Text('Add to Cart • Rs. ${product.price}'),
              ),
            ],
          ),
        );
      },
    );
  }
}
