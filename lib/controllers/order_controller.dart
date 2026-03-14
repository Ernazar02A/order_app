import 'package:flutter/foundation.dart';
import '../exceptions/api_exception.dart';
import '../models/order.dart';
import '../services/order_service.dart';

enum OrderState { initial, loading, success, error }

class OrderController extends ChangeNotifier {
  final _service = OrderService();

  OrderState state = OrderState.initial;
  Order? order;
  String? errorMessage;

  Future<void> submitOrder({
    required int userId,
    required int serviceId,
  }) async {
    state = OrderState.loading;
    errorMessage = null;
    notifyListeners();

    try {
      order = await _service.createOrder(userId: userId, serviceId: serviceId);
      state = OrderState.success;
    } on ApiException catch (e) {
      errorMessage = e.message;
      state = OrderState.error;
    } catch (_) {
      errorMessage = 'Неизвестная ошибка';
      state = OrderState.error;
    } finally {
      notifyListeners();
    }
  }

  void reset() {
    state = OrderState.initial;
    order = null;
    errorMessage = null;
    notifyListeners();
  }
}
