import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/menu_data.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';

/// One place that holds ALL app data (cart, favorites, orders, rewards, user).
/// Screens listen to it with ListenableBuilder and rebuild automatically.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  // ---- user ----
  String userName = '';
  String userEmail = '';
  String _password = '';
  String userRole = 'customer';
  bool isLoggedIn = false;
  final Map<String, Map<String, String>> _users = {};
  final List<Product> menuItems = List<Product>.from(menuProducts);
  bool notificationsOn = true;

  // ---- shopping ----
  final List<CartItem> cart = [];
  final Set<int> favorites = {};
  final List<Order> orders = [];
  String? couponCode;

  // ---- rewards ----
  int points = 0;
  int stamps = 0; // total coffees ordered (5 = 1 free coffee)

  int _orderCounter = 1041;
  late SharedPreferences _prefs;

  static const percentCoupons = {'CAFE20': 20, 'COFFEE10': 10};
  static const flatCoupons = {'SWEET50': 50};
  static const deliveryFee = 150;

  // ------------------------------------------------------------------
  // Loading & saving (SharedPreferences)
  // ------------------------------------------------------------------
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    userName = _prefs.getString('userName') ?? '';
    userEmail = _prefs.getString('userEmail') ?? '';
    _password = _prefs.getString('password') ?? '';
    userRole = _prefs.getString('userRole') ?? 'customer';
    final usersJson = _prefs.getString('users');
    if (usersJson != null) {
      final decoded = jsonDecode(usersJson) as Map<String, dynamic>;
      _users.addAll(decoded.map((k, v) => MapEntry(k, Map<String, String>.from(v as Map))));
    } else if (userEmail.isNotEmpty && _password.isNotEmpty) {
      _users[userEmail.toLowerCase()] = {'name': userName, 'password': _password, 'role': 'customer'};
    }
    final savedMenu = _prefs.getString('menuItems');
    if (savedMenu != null) {
      menuItems..clear()..addAll((jsonDecode(savedMenu) as List).map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map))));
    }
    isLoggedIn = _prefs.getBool('isLoggedIn') ?? false;
    notificationsOn = _prefs.getBool('notificationsOn') ?? true;
    points = _prefs.getInt('points') ?? 0;
    stamps = _prefs.getInt('stamps') ?? 0;
    _orderCounter = _prefs.getInt('orderCounter') ?? 1041;
    couponCode = _prefs.getString('couponCode');

    favorites
      ..clear()
      ..addAll((_prefs.getStringList('favorites') ?? []).map(int.parse));

    cart.clear();
    final cartJson = _prefs.getString('cart');
    if (cartJson != null) {
      for (final m in jsonDecode(cartJson) as List) {
        final item = CartItem.fromJson(Map<String, dynamic>.from(m as Map));
        if (item != null) cart.add(item);
      }
    }

    orders.clear();
    final ordersJson = _prefs.getString('orders');
    if (ordersJson != null) {
      for (final m in jsonDecode(ordersJson) as List) {
        orders.add(Order.fromJson(Map<String, dynamic>.from(m as Map)));
      }
    }
  }

  Future<void> _save() async {
    await _prefs.setString('userName', userName);
    await _prefs.setString('userEmail', userEmail);
    await _prefs.setString('password', _password);
    await _prefs.setString('userRole', userRole);
    await _prefs.setString('users', jsonEncode(_users));
    await _prefs.setString('menuItems', jsonEncode(menuItems.map((p) => p.toJson()).toList()));
    await _prefs.setBool('isLoggedIn', isLoggedIn);
    await _prefs.setBool('notificationsOn', notificationsOn);
    await _prefs.setInt('points', points);
    await _prefs.setInt('stamps', stamps);
    await _prefs.setInt('orderCounter', _orderCounter);
    if (couponCode == null) {
      await _prefs.remove('couponCode');
    } else {
      await _prefs.setString('couponCode', couponCode!);
    }
    await _prefs.setStringList(
        'favorites', favorites.map((e) => e.toString()).toList());
    await _prefs.setString(
        'cart', jsonEncode(cart.map((e) => e.toJson()).toList()));
    await _prefs.setString(
        'orders', jsonEncode(orders.map((e) => e.toJson()).toList()));
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  // ------------------------------------------------------------------
  // Authentication (local only)
  // ------------------------------------------------------------------
  static const adminEmail = 'admin@cafe.com';
  static const adminPassword = 'admin123';
  bool customerAccountExists(String email) => _users.containsKey(email.trim().toLowerCase());
  bool get isAdmin => userRole == 'admin';

  void signUp(String name, String email, String password) {
    final key = email.trim().toLowerCase();
    _users[key] = {'name': name.trim(), 'password': password, 'role': 'customer'};
    userName = name.trim();
    userEmail = key;
    _password = password;
    userRole = 'customer';
    isLoggedIn = true;
    _changed();
  }

  String? login(String email, String password) {
    final key = email.trim().toLowerCase();
    if (key == adminEmail && password == adminPassword) {
      userName = 'Cafe Administrator';
      userEmail = adminEmail;
      _password = adminPassword;
      userRole = 'admin';
      isLoggedIn = true;
      _changed();
      return null;
    }
    final account = _users[key];
    if (account == null || account['password'] != password) {
      return 'Incorrect email or password. Please sign up if you are new.';
    }
    userName = account['name'] ?? 'Customer';
    userEmail = key;
    _password = password;
    userRole = 'customer';
    isLoggedIn = true;
    _changed();
    return null;
  }

  void loginAsGuest() {
    userName = 'Guest';
    userEmail = '';
    userRole = 'customer';
    isLoggedIn = true;
    _changed();
  }

  void logout() {
    isLoggedIn = false;
    userRole = 'customer';
    _changed();
  }

  void updateName(String name) {
    userName = name.trim();
    if (userEmail.isNotEmpty && _users.containsKey(userEmail.toLowerCase())) {
      _users[userEmail.toLowerCase()]!['name'] = userName;
    }
    _changed();
  }

  void setNotifications(bool v) {
    notificationsOn = v;
    _changed();
  }

  // ------------------------------------------------------------------
  // Admin menu management (local device only)
  // ------------------------------------------------------------------
  void addMenuItem(Product product) {
    if (!isAdmin) return;
    final nextId = menuItems.isEmpty ? 1 : menuItems.map((p) => p.id).reduce((a, b) => a > b ? a : b) + 1;
    menuItems.add(Product(id: nextId, name: product.name, category: product.category,
      description: product.description, price: product.price, image: product.image,
      rating: product.rating, isPopular: product.isPopular, prepTime: product.prepTime,
      ingredients: product.ingredients));
    _changed();
  }

  void updateMenuItem(Product product) {
    if (!isAdmin) return;
    final i = menuItems.indexWhere((p) => p.id == product.id);
    if (i >= 0) menuItems[i] = product;
    _changed();
  }

  void deleteMenuItem(int id) {
    if (!isAdmin) return;
    menuItems.removeWhere((p) => p.id == id);
    favorites.remove(id);
    _changed();
  }

  // ------------------------------------------------------------------
  // Favorites
  // ------------------------------------------------------------------
  bool isFavorite(Product p) => favorites.contains(p.id);

  void toggleFavorite(Product p) {
    if (!favorites.remove(p.id)) favorites.add(p.id);
    _changed();
  }

  List<Product> get favoriteProducts =>
      menuItems.where((p) => favorites.contains(p.id)).toList();

  // ------------------------------------------------------------------
  // Cart
  // ------------------------------------------------------------------
  int get cartCount => cart.fold(0, (sum, i) => sum + i.quantity);

  void addToCart(CartItem item) {
    final existing = cart.where((c) => c.key == item.key);
    if (existing.isNotEmpty) {
      existing.first.quantity += item.quantity;
    } else {
      cart.add(item);
    }
    _changed();
  }

  /// delta = +1 or -1. If the quantity reaches zero the item is removed.
  void changeQty(CartItem item, int delta) {
    item.quantity += delta;
    if (item.quantity <= 0) cart.remove(item);
    _changed();
  }

  void removeFromCart(CartItem item) {
    cart.remove(item);
    _changed();
  }

  // ------------------------------------------------------------------
  // Bill calculation + coupons
  // ------------------------------------------------------------------
  int get subtotal => cart.fold(0, (sum, i) => sum + i.total);

  int get discount {
    if (couponCode == null) return 0;
    if (percentCoupons.containsKey(couponCode)) {
      return (subtotal * percentCoupons[couponCode]! / 100).round();
    }
    final flat = flatCoupons[couponCode] ?? 0;
    return flat > subtotal ? subtotal : flat;
  }

  int deliveryFor(String orderType) =>
      (orderType == 'Delivery' && cart.isNotEmpty) ? deliveryFee : 0;

  int totalFor(String orderType) =>
      subtotal - discount + deliveryFor(orderType);

  /// Returns true if the coupon is valid.
  bool applyCoupon(String code) {
    final c = code.trim().toUpperCase();
    if (percentCoupons.containsKey(c) || flatCoupons.containsKey(c)) {
      couponCode = c;
      _changed();
      return true;
    }
    return false;
  }

  void removeCoupon() {
    couponCode = null;
    _changed();
  }

  // ------------------------------------------------------------------
  // Orders & rewards
  // ------------------------------------------------------------------
  Order placeOrder({
    required String orderType,
    required String address,
    required String paymentMethod,
  }) {
    final delivery = deliveryFor(orderType);
    final total = totalFor(orderType);
    final earned = (total ~/ 100) * 10; // Rs. 100 = 10 points
    _orderCounter++;

    final order = Order(
      id: 'CC$_orderCounter',
      ownerEmail: userEmail,
      items: cart
          .map((c) => {
                'name': c.product.name,
                'qty': c.quantity,
                'details': c.details,
                'total': c.total,
              })
          .toList(),
      subtotal: subtotal,
      delivery: delivery,
      discount: discount,
      total: total,
      paymentMethod: paymentMethod,
      orderType: orderType,
      address: orderType == 'Delivery' ? address : 'Pickup at café',
      date: DateTime.now(),
      pointsEarned: earned,
    );

    // stamp card: each coffee earns one stamp
    for (final c in cart) {
      if (c.product.category == 'Coffee') stamps += c.quantity;
    }
    points += earned;
    orders.insert(0, order);
    cart.clear();
    couponCode = null;
    _changed();
    return order;
  }

  List<Order> get visibleOrders => isAdmin ? orders : orders.where((o) => o.ownerEmail == userEmail || o.ownerEmail.isEmpty).toList();

  /// Demo: moves an order to the next step (Confirmed → Preparing → ...).
  void advanceStatus(Order order) {
    if (!isAdmin) return;
    if (order.status < Order.statuses.length - 1) {
      order.status++;
      _changed();
    }
  }
}
