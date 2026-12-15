import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_widgets.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _couponCtrl = TextEditingController();

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmRemove(item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove item?'),
        content: Text('Remove ${item.product.name} from your cart?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Remove')),
        ],
      ),
    );
    if (ok == true) AppState.instance.removeFromCart(item);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        if (state.cart.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('My Cart')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🛒', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 12),
                  const Text('Your cart is empty',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 220,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Browse Menu'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('My Cart')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...state.cart.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Row(
                        children: [
                          ProductImage(
                              product: item.product, width: 70, height: 70),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.product.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15)),
                                if (item.details.isNotEmpty)
                                  Text(item.details,
                                      style: const TextStyle(
                                          fontSize: 11, color: Colors.black54)),
                                const SizedBox(height: 6),
                                Text('Rs. ${item.total}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.coffee)),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              InkWell(
                                onTap: () => _confirmRemove(item),
                                child: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent, size: 22),
                              ),
                              const SizedBox(height: 8),
                              QtyButtons(
                                qty: item.quantity,
                                onMinus: () => state.changeQty(item, -1),
                                onPlus: () => state.changeQty(item, 1),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: 4),

              // coupon
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _couponCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration:
                          inputDecoration('Coupon code', Icons.local_offer),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 100,
                    child: ElevatedButton(
                      onPressed: () {
                        final ok = state.applyCoupon(_couponCtrl.text);
                        showMsg(
                            context,
                            ok
                                ? 'Coupon ${state.couponCode} applied!'
                                : 'Invalid coupon code');
                        if (ok) _couponCtrl.clear();
                      },
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
              if (state.couponCode != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Chip(
                    label: Text('${state.couponCode} applied'),
                    onDeleted: state.removeCoupon,
                    backgroundColor: AppColors.sage.withAlpha(60),
                  ),
                ),
              const SizedBox(height: 16),

              // bill
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _row('Subtotal', 'Rs. ${state.subtotal}'),
                    _row('Discount', '- Rs. ${state.discount}'),
                    _row('Delivery', 'Calculated at checkout'),
                    const Divider(height: 24),
                    _row('Total', 'Rs. ${state.subtotal - state.discount}',
                        bold: true),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: AppColors.coffee,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Continue Shopping'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CheckoutScreen()),
                      ),
                      child: const Text('Checkout'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _row(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: bold ? 17 : 14,
                    fontWeight: bold ? FontWeight.w800 : FontWeight.normal)),
            Text(value,
                style: TextStyle(
                    fontSize: bold ? 17 : 14,
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                    color: bold ? AppColors.coffee : AppColors.espresso)),
          ],
        ),
      );
}
