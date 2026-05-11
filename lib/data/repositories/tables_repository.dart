import '../../core/network/api_response.dart';
import '../api/tables_api.dart';
import '../dto/table_dto.dart';

class TablesRepository {
  final TablesApi _api = TablesApi();

  Future<ApiResponse<List<TableDTO>>> fetchTables() {
    return _api.getTables();
  }
}