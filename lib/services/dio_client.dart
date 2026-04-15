import 'package:dio/dio.dart';

class DioClient{
  static const String baseUrl = "https://rickandmortyapi.com/api";
  static final Dio _dio = _createDio();
  static Dio _createDio() {
    Dio dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        responseType: ResponseType.json,
      ),
    );


    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print(
            "--> [DIO] REQUEST[${options.method}] => PATH: ${options.path}",
          );
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print(
            "<-- [DIO] RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}",
          );
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          print(
            "<-- [DIO] ERROR[${e.response?.statusCode}] => MESSAGE: ${e.message}",
          );
          return handler.next(e);
        },
      ),
    );
    return dio;
  }

  static Dio get instance => _dio;
  static Dio getDio() => _dio;

}
