import 'package:dio/dio.dart';
// import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
// import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:logger/logger.dart';
// import 'package:path_provider/path_provider.dart';
import '../../config/app_config.dart';
import '../data/models/api_response.dart';
import 'storage_service.dart';

class ApiService extends GetxService {
  late Dio _dio;
  final _logger = Logger();
  final _storageService = Get.find<StorageService>();
  bool _isRefreshing = false;

  Future<ApiService> init() async {
    // Setup Dio
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: AppConfig.connectionTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) => status! < 500, // Accept all status codes < 500
    ));

    // Setup cache (disabled for web compatibility)
    // final cacheDir = await getTemporaryDirectory();
    // final cacheStore = HiveCacheStore(cacheDir.path);
    // final cacheOptions = CacheOptions(
    //   store: cacheStore,
    //   maxStale: AppConfig.cacheMaxAge,
    //   priority: CachePriority.normal,
    // );

    // Add interceptors
    _dio.interceptors.addAll([
      // DioCacheInterceptor(options: cacheOptions),
      _AuthInterceptor(_storageService, this),
      _LoggingInterceptor(_logger),
    ]);

    return this;
  }

  // GET Request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
      );
      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    }
  }

  // POST Request
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    dynamic data,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.post(endpoint, data: data);
      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    }
  }

  // PUT Request
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    dynamic data,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.put(endpoint, data: data);
      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    }
  }

  // DELETE Request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.delete(endpoint);
      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    }
  }

  // Handle successful response
  ApiResponse<T> _handleResponse<T>(
    Response response,
    T Function(dynamic)? fromJson,
  ) {
    if (response.statusCode! >= 200 && response.statusCode! < 300) {
      return ApiResponse.fromJson(response.data, fromJson);
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Request failed with status: ${response.statusCode}',
      );
    }
  }

  // Handle errors
  ApiResponse<T> _handleError<T>(DioException error) {
    String message = 'An error occurred';

    if (error.response != null) {
      final data = error.response!.data;
      if (data is Map<String, dynamic> && data.containsKey('message')) {
        message = data['message'];
      } else {
        message = 'Server error: ${error.response!.statusCode}';
      }
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      message = 'Connection timeout. Please check your internet connection.';
    } else if (error.type == DioExceptionType.connectionError) {
      message = 'No internet connection';
    }

    _logger.e('API Error: $message', error: error);

    return ApiResponse<T>(
      success: false,
      message: message,
      data: null,
    );
  }

  // Refresh token
  Future<bool> refreshToken() async {
    if (_isRefreshing) return false;

    try {
      _isRefreshing = true;
      final refreshToken = await _storageService.getRefreshToken();

      if (refreshToken == null) {
        return false;
      }

      final response = await _dio.post(
        '/Auth/refresh-token',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        await _storageService.saveAccessToken(data['accessToken']);
        await _storageService.saveRefreshToken(data['refreshToken']);
        return true;
      }

      return false;
    } catch (e) {
      _logger.e('Token refresh failed', error: e);
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  Dio get dio => _dio;
}

// Auth Interceptor (Auto token refresh on 401)
class _AuthInterceptor extends Interceptor {
  final StorageService _storageService;
  final ApiService _apiService;

  _AuthInterceptor(this._storageService, this._apiService);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add access token to headers
    final token = await _storageService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Handle 401 - Unauthorized (token expired)
    if (err.response?.statusCode == 401) {
      final refreshSuccess = await _apiService.refreshToken();

      if (refreshSuccess) {
        // Retry the original request
        try {
          final token = await _storageService.getAccessToken();
          err.requestOptions.headers['Authorization'] = 'Bearer $token';
          final response = await _apiService.dio.fetch(err.requestOptions);
          return handler.resolve(response);
        } catch (e) {
          return handler.next(err);
        }
      } else {
        // Refresh failed - logout user
        await _storageService.clearAuthData();
        Get.offAllNamed('/login');
      }
    }

    handler.next(err);
  }
}

// Logging Interceptor
class _LoggingInterceptor extends Interceptor {
  final Logger _logger;

  _LoggingInterceptor(this._logger);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.d('REQUEST[${options.method}] => ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.i(
      'RESPONSE[${response.statusCode}] => ${response.requestOptions.uri}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e(
      'ERROR[${err.response?.statusCode}] => ${err.requestOptions.uri}',
      error: err,
    );
    handler.next(err);
  }
}
