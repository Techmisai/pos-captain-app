class TableDTO {
  final String id;
  final String name;
  final String status;
  final bool isActive;
  final bool isPremium;
  final String? categoryName;
  final bool hasReadyOrder;
  final bool hasParcel;

  TableDTO({
    required this.id,
    required this.name,
    required this.status,
    required this.isActive,
    required this.isPremium,
    required this.categoryName,
    required this.hasReadyOrder,
    required this.hasParcel,
  });

  factory TableDTO.fromJson(Map<String, dynamic> json) {
    return TableDTO(
      id: json['id']?.toString() ?? "",
      name: json['name']?.toString() ?? "",
      status: json['status']?.toString() ?? "FREE",
      isActive: json['isActive'] ?? true,
      isPremium: json['isPremium'] ?? false,
      categoryName: json['category']?['name']?.toString(),
      hasReadyOrder: json['hasReadyOrder'] ?? false,
      hasParcel: json['hasParcel'] ?? false,
    );
  }
}