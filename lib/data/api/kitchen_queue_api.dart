import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../dto/kitchen_ticket_dto.dart';

class KitchenQueueApi {
  final _client = ApiClient();

  Future<ApiResponse<List<KitchenTicketDTO>>> getTickets() {
    return _client.get(
      "/kitchen/orders",
      parser: (json) {
        final list = json is List ? json : json['data'];
        return (list as List)
            .map((e) => KitchenTicketDTO.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      },
    );
  }

  Future<void> updateItemStatus(String itemId, String status) async {
    await _client.patch(
      "/kitchen/items/$itemId/status",
      body: {"status": status},
    );
  }

  Future<void> completeTicket(String ticketId) async {
    await _client.post("/kitchen/ticket/$ticketId/complete");
  }

  Future<void> cancelTicket(String ticketId, String reason) async {
    await _client.post(
      "/kitchen/ticket/$ticketId/cancel",
      body: {"reason": reason},
    );
  }
}