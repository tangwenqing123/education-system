import 'package:dio/dio.dart';
import '../auth/auth_service.dart';

/// 网络请求服务
class NetworkService {
  late final Dio _dio;
  final AuthService _auth;

  // 离线队列
  final List<_OfflineRequest> _offlineQueue = [];

  NetworkService({required AuthService auth}) : _auth = auth {
    _dio = Dio(BaseOptions(
      baseUrl: 'https://api.english-learning.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    // 请求拦截器：自动添加 Token
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _auth.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          _auth.logout();
        }
        handler.next(error);
      },
    ));
  }

  Future<T> get<T>(String path, {Map<String, dynamic>? params}) async {
    final response = await _dio.get<T>(path, queryParameters: params);
    return response.data!;
  }

  Future<T> post<T>(String path, {dynamic data}) async {
    final response = await _dio.post<T>(path, data: data);
    return response.data!;
  }

  Future<T> put<T>(String path, {dynamic data}) async {
    final response = await _dio.put<T>(path, data: data);
    return response.data!;
  }

  Future<T> delete<T>(String path) async {
    final response = await _dio.delete<T>(path);
    return response.data!;
  }

  Future<T> uploadFile<T>(String path, String filePath, {String fieldName = 'file'}) async {
    final formData = FormData.fromMap({
      fieldName: await MultipartFile.fromFile(filePath),
    });
    final response = await _dio.post<T>(path, data: formData);
    return response.data!;
  }

  /// 离线请求入队
  void enqueueOffline(String method, String path, {dynamic data}) {
    _offlineQueue.add(_OfflineRequest(method: method, path: path, data: data));
  }

  /// 同步离线队列
  Future<void> syncOfflineQueue() async {
    while (_offlineQueue.isNotEmpty) {
      final req = _offlineQueue.first;
      try {
        if (req.method == 'POST') {
          await post(req.path, data: req.data);
        }
        _offlineQueue.removeAt(0);
      } catch (_) {
        break; // 网络仍未恢复，下次再试
      }
    }
  }
}

class _OfflineRequest {
  final String method;
  final String path;
  final dynamic data;

  _OfflineRequest({required this.method, required this.path, this.data});
}
