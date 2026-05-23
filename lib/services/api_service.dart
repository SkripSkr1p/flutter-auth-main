import 'package:dio/dio.dart';
import 'package:ithub_auth/models/post.dart';

/// Исключение с понятным сообщением для UI при ошибках сети/API.
class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Сервис для HTTP-запросов к внешнему API через Dio.
class ApiService {
  ApiService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://jsonplaceholder.typicode.com',
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
                headers: {'Accept': 'application/json'},
              ),
            );

  final Dio _dio;

  /// GET /posts — список постов с сервера.
  Future<List<Post>> fetchPosts() async {
    try {
      final response = await _dio.get<List<dynamic>>('/posts');

      final data = response.data;
      if (data == null) {
        throw ApiException('Сервер вернул пустой ответ.');
      }

      return data
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(_mapDioError(e));
    } on TypeError {
      throw ApiException('Не удалось разобрать ответ сервера.');
    }
  }

  /// Преобразует типичные ошибки Dio в сообщения для пользователя.
  String _mapDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Превышено время ожидания. Проверьте соединение.';
      case DioExceptionType.connectionError:
        return 'Нет подключения к интернету.';
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        return 'Ошибка сервера${status != null ? ' ($status)' : ''}.';
      case DioExceptionType.cancel:
        return 'Запрос был отменён.';
      case DioExceptionType.badCertificate:
        return 'Ошибка сертификата безопасности.';
      case DioExceptionType.unknown:
        return error.message ?? 'Неизвестная ошибка сети.';
    }
  }
}
