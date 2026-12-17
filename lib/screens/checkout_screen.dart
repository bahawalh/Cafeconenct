import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _otherCtrl = TextEditingController();
  String _orderType = 'Pickup';
  String _address = 'Home';
  String _payment = 'Cash at Pickup';

  List<String> get _paymentOptions => _orderType == 'Delivery'
      ? ['Cash on Delivery', 'Simulated Card Payment']
      : ['Cash at Pickup', 'Simulated Card Payment'];

  @override
  void dispose() {
    _otherCtrl.dispose();
    super.dispose();
  }

  void _placeOrder() {
    String address = _address;
    if (_orderType == 'Delivery' && _address == 'Other') {
      if (_otherCtrl.text.trim().isEmpty) {
        showMsg(context, 'Please enter your delivery address');
        return;
      }
      address = _otherCtrl.text.trim();
    }
    final order = AppState.instance.placeOrder(
      orderType: _orderType,
      address: address,
      paymentMethod: _payment,
    );
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order)),
      (route) => false,
    );
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 10),
        child: Text(t,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final delivery = state.deliveryFor(_orderType);
    final total = state.totalFor(_orderType);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          _title('1. Order type'),
          Wrap(
            spacing: 8,
            children: ['Pickup', 'Delivery']
                .map((t) => OptionChip(
                      label: t == 'Pickup' ? '🏪 Pickup' : '🛵 Delivery',
                      selected: _orderType == t,
                      onTap: () => setState(() {
                        _orderType = t;
                        _payment = _paymentOptions.first;
                      }),
                    ))
                .toList(),
          ),
          if (_orderType == 'Delivery') ...[
            _title('2. Address'),
            Wrap(
              spacing: 8,
              children: ['Home', 'University', 'Other']
                  .map((a) => OptionChip(
                        label: a,
                        selected: _address == a,
                        onTap: () => setState(() => _address = a),
                      ))
                  .toList(),
            ),
            if (_address == 'Other') ...[
              const SizedBox(height: 10),
              TextField(
                controller: _otherCtrl,
                decoration: inputDecoration('Enter address', Icons.location_on),
              ),
            ],
          ],
          _title(_orderType == 'Delivery' ? '3. Payment method' : '2. Payment method'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _paymentOptions
                .map((p) => OptionChip(
                      label: p,
                      selected: _payment == p,
                      onTap: () => setState(() => _payment = p),
                    ))
                .toList(),
          ),
          if (_payment == 'Simulated Card Payment')
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Demo only - no real payment is made.',
                  style: TextStyle(color: Colors.black54, fontSize: 12)),
            ),
          _title('Order summary'),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ...state.cart.map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${c.product.name} × ${c.quantity}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                if (c.details.isNotEmpty)
                                  Text(c.details,
                                      style: const TextStyle(
                                          fontSize: 11, color: Colors.black54)),
                              ],
                            ),
                          ),
                          Text('Rs. ${c.total}'),
                        ],
                      ),
                    )),
                const Divider(),
                _row('Subtotal', 'Rs. ${state.subtotal}'),
                _row('Delivery', 'Rs. $delivery'),
                _row('Discount', '- Rs. ${state.discount}'),
                const Divider(),
                _row('Total', 'Rs. $total', bold: true),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton(
            onPressed: _placeOrder,
            child: Text('Place Order • Rs. $total'),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.w800 : FontWeight.normal,
                    fontSize: bold ? 17 : 14)),
            Text(value,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                    fontSize: bold ? 17 : 14,
                    color: bold ? AppColors.coffee : AppColors.espresso)),
          ],
        ),
      );
}
