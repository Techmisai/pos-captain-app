class KitchenSummaryDTO {
  final bool hasTicket;
  final int totalItems;
  final int doneItems;
  final int pendingItems;
  final bool isReady;
  final bool isCapNotified;

  KitchenSummaryDTO({
    required this.hasTicket,
    required this.totalItems,
    required this.doneItems,
    required this.pendingItems,
    required this.isReady,
    required this.isCapNotified,
  });

  factory KitchenSummaryDTO.fromJson(Map<String, dynamic> json) {
    return KitchenSummaryDTO(
      hasTicket: json['hasTicket'] ?? false,
      totalItems: json['totalItems'] ?? 0,
      doneItems: json['doneItems'] ?? 0,
      pendingItems: json['pendingItems'] ?? 0,
      isReady: json['isReady'] ?? false,
      isCapNotified: json['isCapNotified'] ?? false,
    );
  }
}