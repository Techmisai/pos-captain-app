class KitchenItemDTO {
  final String id;
  final int qty;
  final String status;
  final String name;

  KitchenItemDTO({
    required this.id,
    required this.qty,
    required this.status,
    required this.name,
  });

  factory KitchenItemDTO.fromJson(Map<String, dynamic> json) {
    return KitchenItemDTO(
      id: json['id'].toString(),
      qty: _toInt(json['qty']),
      status: json['status'].toString(),
      name: json['orderItem']?['menuItem']?['name']?.toString() ?? 'Item',
    );
  }

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }
}

class KitchenTicketDTO {
  final String id;
  final String orderId;
  final String status;
  final String? tableNo;
  final List<KitchenItemDTO> items;

  KitchenTicketDTO({
    required this.id,
    required this.orderId,
    required this.status,
    required this.tableNo,
    required this.items,
  });

  factory KitchenTicketDTO.fromJson(Map<String, dynamic> json) {
    final safe = Map<String, dynamic>.from(json);

    safe['id'] = safe['id'].toString();
    safe['orderId'] = safe['orderId'].toString();
    safe['status'] = (safe['status'] ?? "OPEN").toString();

    return KitchenTicketDTO(
      id: safe['id'],
      orderId: safe['orderId'],
      status: safe['status'],
      tableNo: safe['order']?['tableNo']?.toString(),
      items: (safe['items'] as List? ?? [])
          .map((e) => KitchenItemDTO.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}