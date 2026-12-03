class Dish {
  final int? dishId;
  final String name;
  final String category;
  final double price;
  final bool available;
  final String? imageUrl;

  Dish({
    this.dishId,
    required this.name,
    required this.category,
    required this.price,
    required this.available,
    this.imageUrl,
  });

  factory Dish.fromJson(Map<String, dynamic> json) {
    return Dish(
      dishId: json['dishId'],
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      available: json['available'] ?? true,
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (dishId != null) 'dishId': dishId,
      'name': name,
      'category': category,
      'price': price,
      'available': available,
      if (imageUrl != null) 'imageUrl': imageUrl,
    };
  }
}