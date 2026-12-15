import 'package:flutter/material.dart';
import '../data/menu_data.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_widgets.dart';
import 'menu_screen.dart';
import 'rewards_screen.dart';
import 'admin_menu_screen.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int) onTab;
  const HomeScreen({super.key, required this.onTab});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final categories = menuCategories.where((c) => c != 'All').toList();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final popular = state.menuItems.where((p) => p.isPopular).toList();
        final firstName =
            state.userName.isEmpty ? 'there' : state.userName.split(' ').first;
        return Scaffold(
          appBar: AppBar(
            centerTitle: false,
            title: const Text('☕ CaféConnect'),
            actions: [
              if (!state.isAdmin) const CartButton(),
              if (state.isAdmin) IconButton(tooltip: 'Admin menu', icon: const Icon(Icons.admin_panel_settings_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminMenuScreen()))),
              IconButton(
                onPressed: () => onTab(4),
                icon: const Icon(Icons.account_circle_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text('${_greeting()}, $firstName ☕',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),

              // search bar (tapping opens the Menu tab)
              GestureDetector(
                onTap: () => onTab(1),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: AppColors.coffee),
                      SizedBox(width: 10),
                      Text('Search coffee, desserts, and more...',
                          style: TextStyle(color: Colors.black45)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // promo banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.coffee, AppColors.espresso],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('YOUR MORNING,\nMADE BETTER',
                              style: TextStyle(
                                  color: AppColors.cream,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          const Text('Get 20% off your first coffee.\nUse code CAFE20',
                              style: TextStyle(color: AppColors.caramel)),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => onTab(1),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.caramel,
                              minimumSize: const Size(130, 40),
                            ),
                            child: const Text('Order now'),
                          ),
                        ],
                      ),
                    ),
                    const Text('☕', style: TextStyle(fontSize: 64)),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // categories
              const Text('Categories',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              SizedBox(
                height: 86,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) {
                    final c = categories[i];
                    return GestureDetector(
                      onTap: () {
                        MenuScreen.category.value = c;
                        onTab(1);
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(categoryEmojis[c] ?? '☕',
                                style: const TextStyle(fontSize: 26)),
                          ),
                          const SizedBox(height: 6),
                          Text(c,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),

              // daily deal + rewards
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.sage,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('⏰ Happy Hour',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800)),
                          SizedBox(height: 4),
                          Text('Buy 2 coffees, get 1 free',
                              style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RewardsScreen()),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.caramel,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('⭐ My Rewards',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text('${state.points} points',
                                style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // best sellers
              const Text('Best Sellers',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: popular.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.74,
                ),
                itemBuilder: (_, i) => ProductGridCard(product: popular[i]),
              ),
            ],
          ),
        );
      },
    );
  }
}
