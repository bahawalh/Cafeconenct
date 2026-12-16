import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// The standout feature: size, temperature, milk, sugar, extras + live price.
class CustomizeScreen extends StatefulWidget {
  final Product product;
  const CustomizeScreen({super.key, required this.product});

  @override
  State<CustomizeScreen> createState() => _CustomizeScreenState();
}

class _CustomizeScreenState extends State<CustomizeScreen> {
  String _size = 'Small';
  late String _temp = widget.product.temps.first;
  String _milk = 'Regular';
  int _sugar = 50;
  final Set<String> _extras = {};
  int _qty = 1;

  // Builds a CartItem from the current choices. The price is calculated inside.
  CartItem get _item => CartItem(
        product: widget.product,
        quantity: _qty,
        size: _size,
        temperature: _temp,
        milk: widget.product.hasMilk ? _milk : '',
        sugar: _sugar,
        extras: _extras.toList(),
      );

  Widget _section(String title, Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            child,
          ],
        ),
      );

  String _priceLabel(String name, int price) =>
      price > 0 ? '$name (+Rs. $price)' : name;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(title: Text('Customize ${p.name}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _section(
            'A. Choose size',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Custom.sizes.entries
                  .map((e) => OptionChip(
                        label: _priceLabel(e.key, e.value),
                        selected: _size == e.key,
                        onTap: () => setState(() => _size = e.key),
                      ))
                  .toList(),
            ),
          ),
          _section(
            'B. Choose temperature',
            Wrap(
              spacing: 8,
              children: p.temps
                  .map((t) => OptionChip(
                        label: t == 'Hot' ? '🔥 Hot' : '🧊 Iced',
                        selected: _temp == t,
                        onTap: () => setState(() => _temp = t),
                      ))
                  .toList(),
            ),
          ),
          if (p.hasMilk)
            _section(
              'C. Choose milk',
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Custom.milks.entries
                    .map((e) => OptionChip(
                          label: _priceLabel('${e.key} milk', e.value),
                          selected: _milk == e.key,
                          onTap: () => setState(() => _milk = e.key),
                        ))
                    .toList(),
              ),
            ),
          _section(
            'D. Sugar level',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Custom.sugars
                  .map((s) => OptionChip(
                        label: '$s%',
                        selected: _sugar == s,
                        onTap: () => setState(() => _sugar = s),
                      ))
                  .toList(),
            ),
          ),
          _section(
            'E. Add extras',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Custom.extras.entries
                  .map((e) => OptionChip(
                        label: _priceLabel(e.key, e.value),
                        selected: _extras.contains(e.key),
                        onTap: () => setState(() {
                          if (!_extras.remove(e.key)) _extras.add(e.key);
                        }),
                      ))
                  .toList(),
            ),
          ),
          _section(
            'F. Quantity',
            QtyButtons(
              qty: _qty,
              onMinus: () => setState(() {
                if (_qty > 1) _qty--;
              }),
              onPlus: () => setState(() => _qty++),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(color: Colors.white),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total', style: TextStyle(color: Colors.black54)),
                  Text('Rs. ${_item.total}',
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.coffee)),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    AppState.instance.addToCart(_item);
                    showMsg(context, '${p.name} added to cart');
                    Navigator.pop(context);
                  },
                  child: const Text('Add to Cart'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
