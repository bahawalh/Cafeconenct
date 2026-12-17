import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../widgets/product_widgets.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final favs = AppState.instance.favoriteProducts;
        return Scaffold(
          appBar: AppBar(title: const Text('My Favorites')),
          body: favs.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      '💔\nNo favorites yet.\nTap the heart on any drink to save it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: favs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => ProductCard(product: favs[i]),
                ),
        );
      },
    );
  }
}
