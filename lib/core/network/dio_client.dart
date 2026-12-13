import 'package:dio/dio.dart';

import '../config/api_config.dart';

class DioClient {
  const DioClient._();

  static Dio create() {
    if (ApiConfig.baseUrl.isEmpty) {
      throw StateError('Set API_BASE_URL when USE_MOCK_DATA is false.');
    }

    return Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: const {'Accept': 'application/json'},
        contentType: Headers.jsonContentType,
      ),
    );
  }
}
