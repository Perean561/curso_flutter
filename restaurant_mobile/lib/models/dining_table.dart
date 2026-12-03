class DiningTable {
  final int? tableId;
  final int tableNumber;
  final int capacity;
  final String location;
  final bool available;

  DiningTable({
    this.tableId,
    required this.tableNumber,
    required this.capacity,
    required this.location,
    required this.available,
  });

  factory DiningTable.fromJson(Map<String, dynamic> json) {
    return DiningTable(
      tableId: json['tableId'],
      tableNumber: json['tableNumber'] ?? 0,
      capacity: json['capacity'] ?? 1,
      location: json['location'] ?? '',
      available: json['available'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (tableId != null) 'tableId': tableId,
      'tableNumber': tableNumber,
      'capacity': capacity,
      'location': location,
      'available': available,
    };
  }
}