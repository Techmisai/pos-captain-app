class DisplayOrderItem {
  final String id;
  final String menuItemId;
  final int price;
  final String name;
  final int qty;

  const DisplayOrderItem({
    required this.id,
    required this.menuItemId,
    required this.price,
    required this.name,
    required this.qty,
  });

  DisplayOrderItem copyWith({
    String? id,
    String? menuItemId,
    int? price,
    String? name,
    int? qty,
  }) {
    return DisplayOrderItem(
      id: id ?? this.id,
      menuItemId: menuItemId ?? this.menuItemId,
      price: price ?? this.price,
      name: name ?? this.name,
      qty: qty ?? this.qty,
    );
  }
}