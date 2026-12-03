class OrderItem {
  final int dishId;
  final int quantity;
  final double? subtotal;
  final String? notes;

  OrderItem({
    required this.dishId,
    required this.quantity,
    this.subtotal,
    this.notes,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      dishId: json['dishId'] ?? 0,
      quantity: json['quantity'] ?? 1,
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dishId': dishId,
      'quantity': quantity,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }
}

class Order {
  final int? orderId;
  final int tableId;
  final String userId;
  final String? date;
  final String paymentMethod;
  final String? comments;
  final String state;
  final double? total;
  final List<OrderItem> items;

  Order({
    this.orderId,
    required this.tableId,
    required this.userId,
    this.date,
    required this.paymentMethod,
    this.comments,
    this.state = 'ABIERTO',
    this.total,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return Order(
      orderId: json['orderId'],
      tableId: json['tableId'] ?? 0,
      userId: json['userId'] ?? '',
      date: json['date'],
      paymentMethod: json['paymentMethod'] ?? 'EFECTIVO',
      comments: json['comments'],
      state: json['state'] ?? 'ABIERTO',
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      items: rawItems.map((e) => OrderItem.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toRequestJson() {
    return {
      'tableId': tableId,
      'userId': userId,
      'paymentMethod': paymentMethod,
      'comments': comments ?? '',
      'items': items.map((i) => i.toJson()).toList(),
    };
  }
}