import 'package:captain_app/data/api/kitchen_api.dart';
import 'package:captain_app/data/dto/kitchen_summary_dto.dart';
import 'package:captain_app/data/dto/order_item_dto.dart';
import '../api/orders_api.dart';
import '../dto/order_dto.dart';

class OrderRepository {
  final OrdersApi _api = OrdersApi();
  final KitchenApi _kitchenApi = KitchenApi();

  Future<OrderDTO?> resolveOrder(String tableNo) async {
    try {
      final res = await _api.getOrderByTable(tableNo);

      if (res.success && res.data != null) {

        final order = res.data!;

        if (order.status == "COMPLETED" ||
            order.status == "CANCELLED") {

          final create = await _api.createOrder(tableNo);

          if (create.success && create.data != null) {
            return create.data;
          }

          return null;
        }

        return order;
      }

      final create = await _api.createOrder(tableNo);

      if (create.success && create.data != null) {
        return create.data;
      }

      return null;

    } catch (_) {
      return null;
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    final res = await _api.cancelOrder(orderId);
    return res.success;
  }

  Future<List<OrderItemDTO>> loadItems(String orderId) async {
    final res = await _api.getOrderWithBill(orderId);
    return res.data ?? [];
  }

  Future<OrderItemDTO?> addItem(
    String orderId,
    String menuItemId,
    bool isParcel,
  ) async {
    final res = await _api.addItem(orderId, menuItemId, isParcel);
    return res.data;
  }

  Future<void> changeItemQty(
    String orderId,
    String orderItemId,
    int delta,
  ) async {
    await _api.changeQty(orderItemId, delta);
  }

  Future<bool> fireOrder(String orderId) async {
    final res = await _kitchenApi.sendToKitchen(orderId);
    return res.success;
  }

  Future<KitchenSummaryDTO?> fetchKitchenSummary(String orderId) async {
    final res = await _kitchenApi.getSummary(orderId);
    return res.data;
  }

  Future<bool> generateBill(String orderId) async {
    final res = await _api.generateBill(orderId);
    return res.success;
  }

  Future<OrderDTO?> openParcelOrder(String dineInOrderId) async {
    final res = await _api.openParcel(dineInOrderId);
    return res.data;
  }
}