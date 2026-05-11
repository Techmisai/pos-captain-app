import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../dto/table_dto.dart';

class TablesApi {
  final ApiClient _client = ApiClient();

  Future<ApiResponse<List<TableDTO>>> getTables() {
    return _client.get(
      "/tables",
      parser: (json) => (json as List)
          .map((e) => TableDTO.fromJson(e))
          .toList(),
    );
  }
}