import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../dto/menu_item_dto.dart';

class MenuApi {
  final ApiClient _client = ApiClient();

  Future<ApiResponse<List<MenuItemDTO>>> getMenu() {
    return _client.get(
      "/menu/items",
      parser: (json) =>
          (json as List).map((e) => MenuItemDTO.fromJson(e)).toList(),
    );
  }
}