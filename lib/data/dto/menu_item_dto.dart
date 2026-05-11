class MenuItemDTO {
  final String id;
  final String name;
  final int price;
  final int? parcelPrice;
  final int? premiumPrice;
  final bool isEnabled;

  MenuItemDTO({
    required this.id,
    required this.name,
    required this.price,
    this.parcelPrice,
    this.premiumPrice,
    required this.isEnabled,
  });

  factory MenuItemDTO.fromJson(Map<String, dynamic> json) {
    return MenuItemDTO(
      id: json['id']?.toString() ?? "",
      name: json['name']?.toString() ?? "",
      price: _toInt(json['price']),
      parcelPrice: _toNullableInt(json['parcelPrice']),
      premiumPrice: _toNullableInt(json['premiumPrice']),
      isEnabled: json['isEnabled'] ?? true,
    );
  }

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  static int? _toNullableInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString());
  }
}