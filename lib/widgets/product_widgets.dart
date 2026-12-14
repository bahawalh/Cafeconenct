import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

/// Shows the product image from assets/images/.
/// If the image file is missing, a friendly emoji placeholder is shown instead.
class ProductImage extends StatelessWidget {
  final Product product;
  final double? width;
  final double? height;
  final double radius;
  const ProductImage({
    super.key,
    required this.product,
    this.width,
    this.height,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          product.image,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.coffee,
            alignment: Alignment.center,
            child: const Icon(Icons.local_cafe_rounded, color: Colors.white70, size: 38),
          ),
        ),
      ),
    );
  }
}

class RatingRow extends StatelessWidget {
  final double rating;
  const RatingRow(this.rating, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 16, color: Color(0xFFE0A100)),
        const SizedBox(width: 2),
        Text('$rating',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

void quickAdd(BuildContext context, Product p) {
  AppState.instance.addToCart(CartItem.quick(p));
  showMsg(context, '${p.name} added to cart');
}

void openProduct(BuildContext context, Product p) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
  );
}

/// Horizontal card (Menu + Favorites lists).
class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return AppCard(
      onTap: () => openProduct(context, product),
      child: Row(
        children: [
          ProductImage(product: product, width: 90, height: 90),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Colors.black54)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('Rs. ${product.price}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.coffee)),
                    const SizedBox(width: 10),
                    RatingRow(product.rating),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => state.toggleFavorite(product),
                icon: Icon(
                  state.isFavorite(product)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: state.isFavorite(product)
                      ? Colors.redAccent
                      : Colors.black38,
                ),
              ),
              InkWell(
                onTap: () => quickAdd(context, product),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.coffee,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Vertical card (Home best sellers grid).
class ProductGridCard extends StatelessWidget {
  final Product product;
  const ProductGridCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: () => openProduct(context, product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ProductImage(product: product, width: double.infinity),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => state.toggleFavorite(product),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        state.isFavorite(product)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 18,
                        color: state.isFavorite(product)
                            ? Colors.redAccent
                            : Colors.black45,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          RatingRow(product.rating),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Rs. ${product.price}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: AppColors.coffee)),
              InkWell(
                onTap: () => quickAdd(context, product),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.coffee,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
