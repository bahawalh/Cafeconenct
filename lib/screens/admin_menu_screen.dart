import 'package:flutter/material.dart';
import '../data/menu_data.dart';
import '../models/product.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/product_widgets.dart';

class AdminMenuScreen extends StatelessWidget {
  const AdminMenuScreen({super.key});

  /// Opens the add/edit dialog. The dialog owns (and disposes) its own text
  /// controllers, so nothing is destroyed while it is still animating out.
  Future<void> _edit(BuildContext context, {Product? product}) async {
    final result = await showDialog<Product>(
      context: context,
      builder: (_) => _MenuItemDialog(product: product),
    );
    if (result == null) return;
    if (product == null) {
      AppState.instance.addMenuItem(result);
    } else {
      AppState.instance.updateMenuItem(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppState.instance.isAdmin) return const Scaffold(body: Center(child: Text('Admin access only')));
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Menu Management')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _edit(context), backgroundColor: AppColors.coffee,
          foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('Add item')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          children: [
            Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.espresso, AppColors.coffee]),
              borderRadius: BorderRadius.circular(22)),
              child: Row(children: [
                const Icon(Icons.admin_panel_settings, color: AppColors.caramel, size: 36),
                const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Administrator workspace', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                  Text('${AppState.instance.menuItems.length} menu items • Changes saved on this device', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ])),
              ]),
            ),
            const SizedBox(height: 16),
            ...AppState.instance.menuItems.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(elevation: 0, color: Colors.white, child: Padding(
                padding: const EdgeInsets.all(10), child: Row(children: [
                  ProductImage(product: p, width: 76, height: 76, radius: 14),
                  const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(p.category, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    Text('Rs. ${p.price}', style: const TextStyle(color: AppColors.coffee, fontWeight: FontWeight.w800)),
                  ])),
                  IconButton(tooltip: 'Edit item', onPressed: () => _edit(context, product: p), icon: const Icon(Icons.edit_outlined, color: AppColors.coffee)),
                  IconButton(tooltip: 'Delete item', onPressed: () async {
                    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
                      title: const Text('Delete menu item?'), content: Text('Remove ${p.name} from the menu?'),
                      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete'))]));
                    if (ok == true) AppState.instance.deleteMenuItem(p.id);
                  }, icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
                ]),
              )),
            )),
          ],
        ),
      ),
    );
  }
}

/// Add / edit menu item dialog. A StatefulWidget so the controllers live exactly
/// as long as the dialog's widgets do (created in initState, freed in dispose).
class _MenuItemDialog extends StatefulWidget {
  final Product? product;
  const _MenuItemDialog({this.product});

  @override
  State<_MenuItemDialog> createState() => _MenuItemDialogState();
}

class _MenuItemDialogState extends State<_MenuItemDialog> {
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _price;
  late final TextEditingController _ingredients;
  late String _category;
  late String _image;
  late bool _popular;
  String? _error;

  static const _images = [
    'assets/images/cappuccino.png','assets/images/latte.png','assets/images/mocha.png','assets/images/americano.png',
    'assets/images/espresso.png','assets/images/vanilla_latte.png','assets/images/chai.png','assets/images/green_tea.png',
    'assets/images/lemonade.png','assets/images/mint_margarita.png','assets/images/chocolate_shake.png','assets/images/strawberry_shake.png',
    'assets/images/croissant.png','assets/images/brownie.png','assets/images/cheesecake.png','assets/images/lava_cake.png',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _price = TextEditingController(text: p?.price.toString() ?? '');
    _ingredients = TextEditingController(text: p?.ingredients.join(', ') ?? '');
    _category = p?.category ?? 'Coffee';
    _image = p?.image ?? 'assets/images/cappuccino.png';
    _popular = p?.isPopular ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _ingredients.dispose();
    super.dispose();
  }

  void _save() {
    final price = int.tryParse(_price.text.trim());
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Please enter an item name.');
      return;
    }
    if (price == null || price < 1) {
      setState(() => _error = 'Please enter a valid price (whole number, Rs.).');
      return;
    }
    final p = widget.product;
    Navigator.pop(
      context,
      Product(
        id: p?.id ?? 0,
        name: _name.text.trim(),
        category: _category,
        description: _description.text.trim(),
        price: price,
        image: _image,
        rating: p?.rating ?? 4.5,
        isPopular: _popular,
        prepTime: p?.prepTime ?? '5-8 min',
        ingredients: _ingredients.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Add menu item' : 'Edit menu item'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Item name'),
            ),
            TextField(
              controller: _description,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price (Rs.)'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: menuCategories
                  .where((e) => e != 'All')
                  .map((e) => DropdownMenuItem<String>(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            DropdownButtonFormField<String>(
              initialValue: _image,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Product photo'),
              items: _images
                  .map((e) => DropdownMenuItem<String>(
                        value: e,
                        child: Text(e.split('/').last.replaceAll('.png', '').replaceAll('_', ' ')),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _image = v!),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Show in Best Sellers'),
              value: _popular,
              onChanged: (v) => setState(() => _popular = v),
            ),
            TextField(
              controller: _ingredients,
              decoration: const InputDecoration(labelText: 'Ingredients (comma separated)'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
              ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
