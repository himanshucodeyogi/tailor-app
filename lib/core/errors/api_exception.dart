class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';

  factory ApiException.fromStatus(int statusCode, String body) {
    switch (statusCode) {
      case 400:
        return ApiException(body, statusCode: 400);
      case 401:
        return const ApiException('Session expired. Please log in again.',
            statusCode: 401);
      case 403:
        return const ApiException('Access denied.', statusCode: 403);
      case 404:
        return ApiException(body, statusCode: 404);
      case 409:
        return ApiException(body, statusCode: 409);
      case 500:
        return const ApiException('Server error. Please try again.', statusCode: 500);
      default:
        return ApiException('Unexpected error ($statusCode).',
            statusCode: statusCode);
    }
  }
}
