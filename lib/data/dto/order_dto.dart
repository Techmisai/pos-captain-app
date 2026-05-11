class OrderDTO {
  final String id;
  final String status;
  final String? tableNo;

  OrderDTO({
    required this.id,
    required this.status,
    required this.tableNo,
  });

  factory OrderDTO.fromJson(Map<String, dynamic> json) {
    return OrderDTO(
      id: json['id']?.toString() ?? "",
      status: json['status']?.toString() ?? "OPEN",
      tableNo: json['tableNo']?.toString(),
    );
  }
}