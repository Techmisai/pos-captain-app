import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';

class SettingsApi {
  final _client = ApiClient();

  Future<ApiResponse<bool>> getBool(String key) {
    return _client.get(
      "/settings/$key",
      parser: (json) => json == true || json == "true",
    );
  }
}