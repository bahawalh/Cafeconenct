class Order {
  static const statuses = ['Confirmed', 'Preparing', 'Ready', 'Completed'];
  static const statusInfo = [
    'Your order has been received.',
    'Our barista is making your order.',
    'Your order is ready to collect.',
    'Enjoy your order! ☕',
  ];

  final String id;
  final String ownerEmail;
  final List<Map<String, dynamic>> items; // name, qty, details, total
  final int subtotal;
  final int delivery;
  final int discount;
  final int total;
  final String paymentMethod;
  final String orderType;
  final String address;
  final DateTime date;
  final int pointsEarned;
  int status; // index into statuses

  Order({
    required this.id,
    this.ownerEmail = '',
    required this.items,
    required this.subtotal,
    required this.delivery,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    required this.orderType,
    required this.address,
    required this.date,
    required this.pointsEarned,
    this.status = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerEmail': ownerEmail,
        'items': items,
        'subtotal': subtotal,
        'delivery': delivery,
        'discount': discount,
        'total': total,
        'paymentMethod': paymentMethod,
        'orderType': orderType,
        'address': address,
        'date': date.toIso8601String(),
        'pointsEarned': pointsEarned,
        'status': status,
      };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as String,
        ownerEmail: j['ownerEmail'] as String? ?? '',
        items: (j['items'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        subtotal: j['subtotal'] as int,
        delivery: j['delivery'] as int,
        discount: j['discount'] as int,
        total: j['total'] as int,
        paymentMethod: j['paymentMethod'] as String,
        orderType: j['orderType'] as String,
        address: j['address'] as String,
        date: DateTime.parse(j['date'] as String),
        pointsEarned: j['pointsEarned'] as int,
        status: j['status'] as int,
      );
}
