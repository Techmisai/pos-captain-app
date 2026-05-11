import 'package:captain_app/data/dto/kitchen_summary_dto.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';

class KitchenApi {
  final ApiClient _client = ApiClient();

  Future<ApiResponse<void>> sendToKitchen(String orderId) {
    return _client.post("/kitchen/send/$orderId");
  }

  Future<ApiResponse<KitchenSummaryDTO>> getSummary(String orderId) {
    return _client.get(
      "/kitchen/order/$orderId/summary",
      parser: (json) => KitchenSummaryDTO.fromJson(json),
    );
  }
}