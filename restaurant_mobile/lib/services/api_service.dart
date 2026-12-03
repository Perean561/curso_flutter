import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/api_constants.dart';
import '../models/dining_table.dart';
import '../models/dish.dart';
import '../models/order.dart';
import '../models/staff_user.dart';

typedef JsonMap = Map<String, dynamic>;

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'Error $statusCode: $message';
}

class ApiService {
  Map<String, String> _headers(String? token) => {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  void _checkResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;

    String detail = 'Error en la operación (${response.statusCode})';
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['detail'] != null) {
          detail = decoded['detail'];
        } else {
          detail = response.body;
        }
      } catch (_) {
        detail = response.body;
      }
    }
    throw ApiException(response.statusCode, detail);
  }

  // ==================== AUTH (/auth) ====================

  Future<JsonMap> login(String username, String password) async {
    final response = await http.post(
      Uri.parse(ApiConstants.login),
      headers: _headers(null),
      body: jsonEncode({'username': username, 'password': password}),
    );
    _checkResponse(response);
    return jsonDecode(response.body) as JsonMap;
  }

  Future<String> register({
    required String id,
    required String nombre,
    required String apellido,
    required String telefono,
    required String rol,
    required String correoElectronico,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConstants.register),
      headers: _headers(null),
      body: jsonEncode({
        'id': id,
        'nombre': nombre,
        'apellido': apellido,
        'telefono': telefono,
        'rol': rol,
        'correoElectronico': correoElectronico,
        'password': password,
      }),
    );
    _checkResponse(response);
    return response.body;
  }

  Future<List<StaffUser>> getStaffUsers(String token) async {
    final response = await http.get(
      Uri.parse(ApiConstants.users),
      headers: _headers(token),
    );
    _checkResponse(response);
    final List<dynamic> list = jsonDecode(response.body);
    return list.map((e) => StaffUser.fromJson(e)).toList();
  }

  Future<StaffUser> updateUser(
    String token,
    String id,
    JsonMap payload,
  ) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.users}/$id'),
      headers: _headers(token),
      body: jsonEncode(payload),
    );
    _checkResponse(response);
    return StaffUser.fromJson(jsonDecode(response.body));
  }

  Future<void> deleteUser(String token, String id) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.users}/$id'),
      headers: _headers(token),
    );
    _checkResponse(response);
  }

  // ==================== TABLES (/tables) ====================

  Future<List<DiningTable>> getTables(String token) async {
    final response = await http.get(
      Uri.parse(ApiConstants.tables),
      headers: _headers(token),
    );
    _checkResponse(response);
    final List<dynamic> list = jsonDecode(response.body);
    return list.map((e) => DiningTable.fromJson(e)).toList();
  }

  Future<DiningTable> getTableById(String token, int id) async {
    final response = await http.get(
      Uri.parse('${ApiConstants.tables}/$id'),
      headers: _headers(token),
    );
    _checkResponse(response);
    return DiningTable.fromJson(jsonDecode(response.body));
  }

  Future<DiningTable> createTable(String token, DiningTable table) async {
    final response = await http.post(
      Uri.parse(ApiConstants.tables),
      headers: _headers(token),
      body: jsonEncode(table.toJson()),
    );
    _checkResponse(response);
    return DiningTable.fromJson(jsonDecode(response.body));
  }

  Future<DiningTable> updateTable(String token, int id, DiningTable table) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.tables}/$id'),
      headers: _headers(token),
      body: jsonEncode(table.toJson()),
    );
    _checkResponse(response);
    return DiningTable.fromJson(jsonDecode(response.body));
  }

  Future<void> deleteTable(String token, int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.tables}/$id'),
      headers: _headers(token),
    );
    _checkResponse(response);
  }

  // ==================== DISHES (/dishes) ====================

  Future<List<Dish>> getDishes(String token) async {
    final response = await http.get(
      Uri.parse(ApiConstants.dishes),
      headers: _headers(token),
    );
    _checkResponse(response);
    final List<dynamic> list = jsonDecode(response.body);
    return list.map((e) => Dish.fromJson(e)).toList();
  }

  Future<Dish> getDishById(String token, int id) async {
    final response = await http.get(
      Uri.parse('${ApiConstants.dishes}/$id'),
      headers: _headers(token),
    );
    _checkResponse(response);
    return Dish.fromJson(jsonDecode(response.body));
  }

  Future<Dish> createDish(String token, Dish dish) async {
    final response = await http.post(
      Uri.parse(ApiConstants.dishes),
      headers: _headers(token),
      body: jsonEncode(dish.toJson()),
    );
    _checkResponse(response);
    return Dish.fromJson(jsonDecode(response.body));
  }

  Future<Dish> updateDish(String token, int id, Dish dish) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.dishes}/$id'),
      headers: _headers(token),
      body: jsonEncode(dish.toJson()),
    );
    _checkResponse(response);
    return Dish.fromJson(jsonDecode(response.body));
  }

  Future<void> deleteDish(String token, int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.dishes}/$id'),
      headers: _headers(token),
    );
    _checkResponse(response);
  }

  // ==================== ORDERS (/orders) ====================

  Future<List<Order>> getOrders(String token) async {
    final response = await http.get(
      Uri.parse(ApiConstants.orders),
      headers: _headers(token),
    );
    _checkResponse(response);
    final List<dynamic> list = jsonDecode(response.body);
    return list.map((e) => Order.fromJson(e)).toList();
  }

  Future<Order> getOrderById(String token, int id) async {
    final response = await http.get(
      Uri.parse('${ApiConstants.orders}/$id'),
      headers: _headers(token),
    );
    _checkResponse(response);
    return Order.fromJson(jsonDecode(response.body));
  }

  Future<Order> createOrder(String token, Order order) async {
    final response = await http.post(
      Uri.parse(ApiConstants.orders),
      headers: _headers(token),
      body: jsonEncode(order.toRequestJson()),
    );
    _checkResponse(response);
    return Order.fromJson(jsonDecode(response.body));
  }

  Future<Order> updateOrderStatus(
    String token,
    int id,
    String state,
    String paymentMethod,
  ) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.orders}/$id/status'),
      headers: _headers(token),
      body: jsonEncode({'state': state, 'paymentMethod': paymentMethod}),
    );
    _checkResponse(response);
    return Order.fromJson(jsonDecode(response.body));
  }

  Future<void> deleteOrder(String token, int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.orders}/$id'),
      headers: _headers(token),
    );
    _checkResponse(response);
  }
}