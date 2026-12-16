import 'package:flutter/material.dart';
import '../data/menu_data.dart';
import '../models/product.dart';
import 'admin_menu_screen.dart';
import '../services/app_state.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_widgets.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  /// Home screen sets this when a category is tapped.
  static final ValueNotifier<String> category = ValueNotifier('All');

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _query = '';
  String _sort = 'Default';

  List<Product> _filtered(String category) {
    var list = AppState.instance.menuItems.where((p) {
      final matchCat = category == 'All' || p.category == category;
      final matchSearch =
          p.name.toLowerCase().contains(_query.toLowerCase().trim());
      return matchCat && matchSearch;
    }).toList();

    switch (_sort) {
      case 'Price: Low to High':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price: High to Low':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Popularity':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) => ValueListenableBuilder<String>(
        valueListenable: MenuScreen.category,
        builder: (context, category, _) {
          final items = _filtered(category);
          return Scaffold(
            appBar: AppBar(
              title: const Text('Explore Menu'),
              actions: [
                if (AppState.instance.isAdmin) IconButton(tooltip: 'Manage menu', icon: const Icon(Icons.admin_panel_settings_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminMenuScreen()))),
                if (!AppState.instance.isAdmin) const CartButton(),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v), // instant search
                    decoration: inputDecoration(
                        'Search your favorite coffee...', Icons.search),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: menuCategories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => OptionChip(
                      label: menuCategories[i],
                      selected: category == menuCategories[i],
                      onTap: () => MenuScreen.category.value = menuCategories[i],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${items.length} items',
                          style: const TextStyle(color: Colors.black54)),
                      DropdownButton<String>(
                        value: _sort,
                        underline: const SizedBox(),
                        items: const [
                          'Default',
                          'Price: Low to High',
                          'Price: High to Low',
                          'Popularity',
                        ]
                            .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s,
                                    style: const TextStyle(fontSize: 13))))
                            .toList(),
                        onChanged: (v) => setState(() => _sort = v!),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: items.isEmpty
                      ? const Center(child: Text('No items found 😕'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, i) => ProductCard(product: items[i]),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
