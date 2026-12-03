import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dining_table.dart';
import '../models/dish.dart';
import '../models/order.dart';
import '../models/staff_user.dart';
import '../services/api_service.dart';
import '../services/cloudinary_service.dart';

class RestaurantProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final CloudinaryService _cloudinary = CloudinaryService();

  List<DiningTable> tables = [];
  List<Dish> dishes = [];
  List<Order> orders = [];
  List<StaffUser> staffUsers = [];
  Map<String, String> dishImagesCache = {};

  final List<OrderItem> cartItems = [];
  bool isLoading = false;

  Future<void> loadAll(String token) async {
    isLoading = true;
    notifyListeners();
    try {
      await _loadImageCache();
      final results = await Future.wait([
        _api.getTables(token),
        _api.getDishes(token),
        _api.getOrders(token),
        _api.getStaffUsers(token),
      ]);
      tables = results[0] as List<DiningTable>;
      dishes = results[1] as List<Dish>;
      orders = results[2] as List<Order>;
      staffUsers = results[3] as List<StaffUser>;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String getTableLabel(int tableId) {
    final match = tables.where((t) => t.tableId == tableId);
    if (match.isNotEmpty) {
      return 'Mesa #${match.first.tableNumber}';
    }
    return 'Mesa #$tableId';
  }

  String getDishName(int dishId) {
    final match = dishes.where((d) => d.dishId == dishId);
    if (match.isNotEmpty) {
      return match.first.name;
    }
    return 'Platillo #$dishId';
  }

  String getStaffName(String userId) {
    final match = staffUsers.where((u) => u.id == userId);
    if (match.isNotEmpty) {
      return '${match.first.nombre} ${match.first.apellido}'.trim();
    }
    return userId;
  }

  Future<void> _loadImageCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('dish_images_cache');
    if (raw != null) {
      dishImagesCache = Map<String, String>.from(jsonDecode(raw));
    }
  }

  Future<void> _saveDishImage(String dishName, String url) async {
    dishImagesCache[dishName.toLowerCase()] = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('dish_images_cache', jsonEncode(dishImagesCache));
  }

  String? getDishImage(Dish dish) {
    return dish.imageUrl ?? dishImagesCache[dish.name.toLowerCase()];
  }

  // ==================== MESAS ====================

  Future<DiningTable> fetchTableDetail(String token, int id) =>
      _api.getTableById(token, id);

  Future<void> addTable(String token, DiningTable table) async {
    await _api.createTable(token, table);
    tables = await _api.getTables(token);
    notifyListeners();
  }

  Future<void> editTable(String token, int id, DiningTable table) async {
    await _api.updateTable(token, id, table);
    tables = await _api.getTables(token);
    notifyListeners();
  }

  Future<void> removeTable(String token, int id) async {
    await _api.deleteTable(token, id);
    tables = await _api.getTables(token);
    notifyListeners();
  }

  // ==================== PLATILLOS ====================

  Future<Dish> fetchDishDetail(String token, int id) =>
      _api.getDishById(token, id);

  Future<void> addDish(String token, Dish dish, File? imageFile) async {
    String? cloudUrl;
    if (imageFile != null) {
      cloudUrl = await _cloudinary.uploadImage(imageFile);
    }
    final dishToSend = Dish(
      name: dish.name,
      category: dish.category,
      price: dish.price,
      available: dish.available,
      imageUrl: cloudUrl,
    );
    final created = await _api.createDish(token, dishToSend);
    if (cloudUrl != null) {
      await _saveDishImage(created.name, cloudUrl);
    }
    dishes = await _api.getDishes(token);
    notifyListeners();
  }

  Future<void> editDish(
      String token, int id, Dish dish, File? imageFile) async {
    String? cloudUrl = getDishImage(dish);
    if (imageFile != null) {
      cloudUrl = await _cloudinary.uploadImage(imageFile);
    }
    final dishToSend = Dish(
      dishId: id,
      name: dish.name,
      category: dish.category,
      price: dish.price,
      available: dish.available,
      imageUrl: cloudUrl,
    );
    final updated = await _api.updateDish(token, id, dishToSend);
    if (cloudUrl != null) {
      await _saveDishImage(updated.name, cloudUrl);
    }
    dishes = await _api.getDishes(token);
    notifyListeners();
  }

  Future<void> removeDish(String token, int id) async {
    await _api.deleteDish(token, id);
    dishes = await _api.getDishes(token);
    notifyListeners();
  }

  // ==================== CARRITO Y COMANDAS ====================

  void addToCart(Dish dish, int quantity, String? notes) {
    if (dish.dishId == null) return;
    final idx = cartItems.indexWhere((i) => i.dishId == dish.dishId);
    if (idx >= 0) {
      final existing = cartItems[idx];
      cartItems[idx] = OrderItem(
        dishId: existing.dishId,
        quantity: existing.quantity + quantity,
        notes: (notes != null && notes.isNotEmpty) ? notes : existing.notes,
      );
    } else {
      cartItems.add(OrderItem(
        dishId: dish.dishId!,
        quantity: quantity,
        notes: notes,
      ));
    }
    notifyListeners();
  }

  void removeFromCart(int dishId) {
    cartItems.removeWhere((i) => i.dishId == dishId);
    notifyListeners();
  }

  void clearCart() {
    cartItems.clear();
    notifyListeners();
  }

  double get cartEstimatedTotal {
    double sum = 0;
    for (final item in cartItems) {
      final dish = dishes.firstWhere(
        (d) => d.dishId == item.dishId,
        orElse: () => Dish(name: '', category: '', price: 0, available: true),
      );
      sum += dish.price * item.quantity;
    }
    return sum;
  }

  Future<Order> fetchOrderDetail(String token, int id) =>
      _api.getOrderById(token, id);

  Future<void> submitOrder({
    required String token,
    required int tableId,
    required String userId,
    required String paymentMethod,
    required String comments,
  }) async {
    final newOrder = Order(
      tableId: tableId,
      userId: userId,
      paymentMethod: paymentMethod,
      comments: comments,
      items: List.from(cartItems),
    );
    await _api.createOrder(token, newOrder);
    clearCart();
    await loadAll(token);
  }

  Future<void> changeOrderStatus(
    String token,
    int orderId,
    String state,
    String paymentMethod,
  ) async {
    await _api.updateOrderStatus(token, orderId, state, paymentMethod);
    await loadAll(token);
  }

  Future<void> removeOrder(String token, int orderId) async {
    await _api.deleteOrder(token, orderId);
    await loadAll(token);
  }

  // ==================== EQUIPO / USUARIOS (ADMIN) ====================

  Future<void> editUser(
    String token,
    String id,
    Map<String, dynamic> payload,
  ) async {
    await _api.updateUser(token, id, payload);
    staffUsers = await _api.getStaffUsers(token);
    notifyListeners();
  }

  Future<void> removeUser(String token, String id) async {
    await _api.deleteUser(token, id);
    staffUsers = await _api.getStaffUsers(token);
    notifyListeners();
  }
}