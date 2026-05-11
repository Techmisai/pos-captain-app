import '../../core/storage/local_storage.dart';
import '../../core/network/api_response.dart';
import '../api/auth_api.dart';
import '../dto/user_dto.dart';

class AuthRepository {
  final AuthApi _api = AuthApi();

  Future<ApiResponse<UserDTO>> login(
    String name,
    String password,
  ) async {
    final res = await _api.login(name, password);

    if (res.success && res.data != null) {
      final u = res.data!;
      await LocalStorage.saveUser(
        id: u.id,
        name: u.name,
        role: u.role,
      );
    }

    return res;
  }
}