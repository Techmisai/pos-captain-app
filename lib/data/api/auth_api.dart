import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../dto/user_dto.dart';

class AuthApi {
  final ApiClient _client = ApiClient();

  Future<ApiResponse<UserDTO>> login(
    String name,
    String password,
  ) {
    return _client.post(
      "/users/login",
      body: {
        "name": name,
        "password": password,
      },
      parser: (json) => UserDTO.fromJson(json),
    );
  }
}