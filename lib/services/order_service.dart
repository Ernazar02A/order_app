import 'package:dio/dio.dart';
import '../exceptions/api_exception.dart';
import '../models/order.dart';

class OrderService {
  final _dio = Dio(
    BaseOptions(
      baseUrl: 'https://base_api.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<Order> createOrder({
    required int userId,
    required int serviceId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/orders',
        data: {'userId': userId, 'serviceId': serviceId},
      );

      return Order.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.unknown) {
        throw const ApiException('Нет подключения к интернету');
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw const ApiException('Превышено время ожидания');
      }

      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        final message =
            e.response!.data?['message'] as String? ?? 'Ошибка сервера';
        throw ApiException(message, statusCode: statusCode);
      }

      throw const ApiException('Что-то пошло не так');
    }
  }
}
