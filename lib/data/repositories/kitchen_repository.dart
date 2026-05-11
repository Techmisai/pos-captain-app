import '../api/kitchen_queue_api.dart';
import '../dto/kitchen_ticket_dto.dart';

class KitchenRepository {
  final _api = KitchenQueueApi();

  Future<List<KitchenTicketDTO>> loadTickets() async {
    final res = await _api.getTickets();
    return res.data ?? [];
  }

  Future<void> setPreparing(String itemId) =>
      _api.updateItemStatus(itemId, "PREPARING");

  Future<void> setDone(String itemId) =>
      _api.updateItemStatus(itemId, "DONE");

  Future<void> complete(String ticketId) =>
      _api.completeTicket(ticketId);

  Future<void> cancel(String ticketId, String reason) =>
      _api.cancelTicket(ticketId, reason);
}