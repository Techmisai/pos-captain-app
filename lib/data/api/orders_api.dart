import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../dto/order_dto.dart';
import '../dto/order_item_dto.dart';

class OrdersApi {
  final ApiClient _client = ApiClient();

  Future<ApiResponse<OrderDTO>> getOrderByTable(String tableNo) {
    return _client.get(
      "/orders/by-table/$tableNo",
      parser: (json) => OrderDTO.fromJson(json),
    );
  }

  Future<ApiResponse<List<OrderItemDTO>>> getOrderWithBill(String orderId) {
    return _client.get(
      "/orders/$orderId/with-bill",
      parser: (json) {
        final items = json['items'] as List? ?? [];
        return items
            .map((e) =>
                OrderItemDTO.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      },
    );
  }

  Future<ApiResponse<OrderDTO>> createOrder(String tableNo) {
    return _client.post(
      "/orders",
      body: {
        "orderType": "DINE_IN",
        "tableNo": tableNo,
      },
      parser: (json) => OrderDTO.fromJson(json),
    );
  }

  Future<ApiResponse<void>> cancelOrder(String orderId) {
    return _client.post("/orders/$orderId/cancel");
  }

  Future<ApiResponse<OrderItemDTO>> addItem(
    String orderId,
    String menuItemId,
    bool isParcel,
  ) {
    return _client.post(
      "/orders/$orderId/items",
      body: {
        "menuItemId": menuItemId,
        "qty": 1,
        "isParcelOrigin": isParcel,
      },
      parser: (json) => OrderItemDTO.fromJson(json),
    );
  }

  Future<ApiResponse<void>> changeQty(
    String orderItemId,
    int delta,
  ) {
    return _client.patch(
      "/orders/items/$orderItemId/qty",
      body: {"delta": delta},
    );
  }

  Future<ApiResponse<void>> generateBill(String orderId) {
    return _client.post("/orders/$orderId/bill");
  }

  Future<ApiResponse<OrderDTO>> openParcel(String orderId) {
    return _client.post(
      "/orders/$orderId/parcel",
      parser: (json) => OrderDTO.fromJson(json),
    );
  }
}