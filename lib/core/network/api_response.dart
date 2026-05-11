class ApiResponse<T> {
  final T? data;
  final String? message;
  final bool success;

  const ApiResponse.success(this.data)
      : success = true,
        message = null;

  const ApiResponse.error(this.message)
      : success = false,
        data = null;
}