import 'package:flutter/material.dart';
import '../models/order.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

/// Order history + tracking (Confirmed → Preparing → Ready → Completed).
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  String _date(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final ap = d.hour >= 12 ? 'PM' : 'AM';
    return '${d.day}/${d.month}/${d.year}  $h:$m $ap';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: Text(state.isAdmin ? 'Manage Orders' : 'My Orders')),
          body: state.visibleOrders.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('🧾\nNo orders yet.\nYour orders will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.black54)),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.visibleOrders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, i) {
                    final o = state.visibleOrders[i];
                    return AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Order #${o.id}',
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w800)),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: o.status == 3
                                      ? AppColors.sage.withAlpha(70)
                                      : AppColors.caramel.withAlpha(70),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(Order.statuses[o.status],
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                          Text(_date(o.date),
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black54)),
                          const SizedBox(height: 14),
                          _StatusSteps(current: o.status),
                          const SizedBox(height: 8),
                          Text(Order.statusInfo[o.status],
                              style: const TextStyle(color: Colors.black54)),
                          const Divider(height: 24),
                          ...o.items.map((it) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                        child: Text(
                                            '${it['name']} × ${it['qty']}')),
                                    Text('Rs. ${it['total']}'),
                                  ],
                                ),
                              )),
                          const SizedBox(height: 6),
                          Text('${o.orderType} • ${o.paymentMethod}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black54)),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total',
                                  style: TextStyle(fontWeight: FontWeight.w800)),
                              Text('Rs. ${o.total}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.coffee)),
                            ],
                          ),
                          if (state.isAdmin && o.status < 3) ...[
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () {
                                state.advanceStatus(o);
                                showMsg(context,
                                    'Order is now ${Order.statuses[o.status]}');
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.coffee,
                                minimumSize: const Size.fromHeight(44),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                              child: const Text('Next status (demo)'),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _StatusSteps extends StatelessWidget {
  final int current;
  const _StatusSteps({required this.current});

  @override
  Widget build(BuildContext context) {
    const steps = Order.statuses;
    return Row(
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          final done = (i ~/ 2) < current;
          return Expanded(
            child: Container(
              height: 3,
              color: done ? AppColors.sage : Colors.black12,
            ),
          );
        }
        final idx = i ~/ 2;
        final done = idx <= current;
        return Column(
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: done ? AppColors.sage : Colors.black12,
              child: Icon(done ? Icons.check : Icons.circle,
                  size: done ? 15 : 6, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(steps[idx], style: const TextStyle(fontSize: 10)),
          ],
        );
      }),
    );
  }
}
