class OrderItemDTO {
  final String id;
  final String menuItemId;
  final String? name;
  final int qty;
  final int price;
  final bool isParcelOrigin;

  OrderItemDTO({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.qty,
    required this.price,
    required this.isParcelOrigin,
  });

  factory OrderItemDTO.fromJson(Map<String, dynamic> json) {
    return OrderItemDTO(
      id: json['id']?.toString() ?? "",
      menuItemId: json['menuItemId']?.toString() ?? "",
      name: json['name']?.toString(),
      qty: _toInt(json['qty']),
      price: _toInt(json['price']),
      isParcelOrigin: json['isParcelOrigin'] ?? false,
    );
  }

  factory OrderItemDTO.temp(
    String menuItemId,
    int price, {
    String? name,
  }) {
    return OrderItemDTO(
      id: "temp_${DateTime.now().microsecondsSinceEpoch}",
      menuItemId: menuItemId,
      name: name ?? "Loading...",
      qty: 1,
      price: price,
      isParcelOrigin: false,
    );
  }

  OrderItemDTO copyWith({
    String? id,
    String? menuItemId,
    String? name,
    int? qty,
    int? price,
    bool? isParcelOrigin,
  }) {
    return OrderItemDTO(
      id: id ?? this.id,
      menuItemId: menuItemId ?? this.menuItemId,
      name: name ?? this.name,
      qty: qty ?? this.qty,
      price: price ?? this.price,
      isParcelOrigin: isParcelOrigin ?? this.isParcelOrigin,
    );
  }

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }
}