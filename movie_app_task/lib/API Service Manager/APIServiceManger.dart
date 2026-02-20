import 'package:dio/dio.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal() {
    _dio = Dio(_options);
    _initializeInterceptors();
  }

  late Dio _dio;

  /// NO BASE URL HERE
  final BaseOptions _options = BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {"Content-Type": "application/json", "Accept": "application/json"},
  );

  void _initializeInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          /// attach token automatically
          String? token = await _getToken();
          if (token != null && token.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          }

          print("\n➡️ REQUEST: ${options.method}");
          print("URL: ${options.uri}");
          print("HEADERS: ${options.headers}");
          print("BODY: ${options.data}\n");

          return handler.next(options);
        },
        onResponse: (response, handler) {
          print("✅ RESPONSE[${response.statusCode}] => ${response.data}\n");
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          print("❌ ERROR[${e.response?.statusCode}] => ${e.message}\n");
          return handler.next(e);
        },
      ),
    );
  }

  Future<String?> _getToken() async {
    // TODO: get from storage
    return null;
  }

  Future<Response> get(
    String url, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.get(
        url,
        queryParameters: query,
        options: Options(headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> post(
    String url, {
    dynamic body,
    Map<String, dynamic>? query,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.post(
        url,
        data: body,
        queryParameters: query,
        options: Options(headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    if (error.response != null) {
      return error.response?.data["message"] ??
          "Server error (${error.response?.statusCode})";
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return "Connection timeout";
      case DioExceptionType.receiveTimeout:
        return "Server not responding";
      case DioExceptionType.badCertificate:
        return "Bad certificate";
      case DioExceptionType.cancel:
        return "Request cancelled";
      default:
        return "Unexpected error occurred";
    }
  }
}
