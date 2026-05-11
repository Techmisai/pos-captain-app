import 'package:dio/dio.dart';
import '../storage/local_storage.dart';
import 'api_response.dart';

class ApiClient {
  late final Dio _dio;

  Future<void> _initializeBaseUrl() async {
    final ip = await LocalStorage.getServerIp();

    if (ip != null && ip.isNotEmpty) {
      _dio.options.baseUrl = "http://$ip:3000";
    }

  }

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'http://localhost:3000',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );

    _initializeBaseUrl();

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final userId = await LocalStorage.getUserId();
          if (userId != null) {
            options.headers['x-user-id'] = userId;
          }
          handler.next(options);
        },
      ),
    );
  }

  // ================= SAFE PARSER =================
  T? _safeParse<T>(
    Response res,
    T Function(dynamic json)? parser,
  ) {
    if (parser == null) return res.data;

    if (res.data == null) {
      return null;
    }

    try {
      return parser(res.data);
    } catch (e) {
      print("PARSER ERROR: $e");
      return null;
    }
  }

  // ---------- GET ----------
  Future<ApiResponse<T>> get<T>(
    String path, {
    T Function(dynamic json)? parser,
  }) async {
    try {
      final res = await _dio.get(path);
      final data = _safeParse(res, parser);
      return ApiResponse.success(data);
    } on DioException catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  // ---------- POST ----------
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic body,
    T Function(dynamic json)? parser,
  }) async {
    try {
      final res = await _dio.post(path, data: body);
      final data = _safeParse(res, parser);
      return ApiResponse.success(data);
    } on DioException catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  // ---------- PATCH ----------
  Future<ApiResponse<T>> patch<T>(
    String path, {
    dynamic body,
    T Function(dynamic json)? parser,
  }) async {
    try {
      final res = await _dio.patch(path, data: body);
      final data = _safeParse(res, parser);
      return ApiResponse.success(data);
    } on DioException catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  // ---------- DELETE ----------
  Future<ApiResponse<T>> delete<T>(
    String path,
  ) async {
    try {
      final res = await _dio.delete(path);
      final data = _safeParse(res, null);
      return ApiResponse.success(data);
    } on DioException catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  // ---------- ERROR PARSER ----------
  String _handleError(DioException e) {
    if (e.response == null) {
      return "Server unreachable";
    }

    final status = e.response?.statusCode;
    final data = e.response?.data;

    if (data is Map && data['message'] != null) {
      return data['message'];
    }

    switch (status) {
      case 400:
        return "Bad request";
      case 401:
        return "Unauthorized";
      case 403:
        return "Access denied";
      case 404:
        return "Not found";
      case 500:
        return "Server error";
      default:
        return "Unexpected error";
    }
  }
}