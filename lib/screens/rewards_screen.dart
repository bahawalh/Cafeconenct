import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  static const _tiers = [
    {'points': 500, 'reward': 'Free regular coffee ☕'},
    {'points': 1000, 'reward': 'Free dessert 🍰'},
    {'points': 1500, 'reward': 'Free premium drink ⭐'},
  ];

  static const _offers = [
    '20% off your first order',
    'Buy 2 coffees, get 1 free',
    'Free brownie with a large latte',
    'Weekend special',
  ];

  static const _coupons = [
    {'code': 'CAFE20', 'desc': '20% off'},
    {'code': 'COFFEE10', 'desc': '10% off'},
    {'code': 'SWEET50', 'desc': 'Rs. 50 off'},
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final stampsOnCard = state.stamps % 5;
        final freeCoffees = state.stamps ~/ 5;
        return Scaffold(
          appBar: AppBar(title: const Text('Rewards & Offers')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              // points card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppColors.coffee, AppColors.espresso]),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Your points',
                        style: TextStyle(color: AppColors.caramel)),
                    Text('${state.points} ⭐',
                        style: const TextStyle(
                            color: AppColors.cream,
                            fontSize: 36,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    const Text('Spend Rs. 100 = earn 10 points',
                        style: TextStyle(color: AppColors.cream)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text('Redeem tiers',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ..._tiers.map((t) {
                final need = t['points'] as int;
                final unlocked = state.points >= need;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: Row(
                      children: [
                        Icon(unlocked ? Icons.lock_open : Icons.lock_outline,
                            color: unlocked ? AppColors.sage : Colors.black38),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$need points',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              Text(t['reward'] as String),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: (state.points / need).clamp(0.0, 1.0),
                                  minHeight: 6,
                                  color: AppColors.caramel,
                                  backgroundColor: AppColors.cream,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 14),

              // stamp card
              const Text('Coffee stamp card',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Buy 5 coffees, get 1 free!',
                  style: TextStyle(color: Colors.black54)),
              const SizedBox(height: 10),
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        5,
                        (i) => CircleAvatar(
                          radius: 22,
                          backgroundColor: i < stampsOnCard
                              ? AppColors.caramel
                              : AppColors.cream,
                          child: Text(i < stampsOnCard ? '☕' : '',
                              style: const TextStyle(fontSize: 20)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                        freeCoffees > 0
                            ? '🎉 You have earned $freeCoffees free coffee(s) so far!'
                            : '$stampsOnCard / 5 stamps',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // offers
              const Text('Offers',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ..._offers.map((o) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.sage.withAlpha(70),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          const Text('🎁', style: TextStyle(fontSize: 22)),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(o,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700))),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: 12),

              // coupons
              const Text('Coupon codes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ..._coupons.map((c) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c['code']!,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16)),
                                Text(c['desc']!),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: c['code']!));
                              showMsg(context, '${c['code']} copied!');
                            },
                            icon: const Icon(Icons.copy, size: 16),
                            label: const Text('Copy'),
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          ),
        );
      },
    );
  }
}
