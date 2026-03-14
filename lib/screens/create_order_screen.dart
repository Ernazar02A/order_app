import 'package:flutter/material.dart';
import '../controllers/order_controller.dart';
import '../models/order.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  late final OrderController _controller;

  @override
  void initState() {
    super.initState();
    _controller = OrderController();
    _controller.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onStateChanged() => setState(() {});

  Future<void> _submit() async {
    await _controller.submitOrder(userId: 1, serviceId: 42);
  }

  @override
  Widget build(BuildContext context) {
    final state = _controller.state;
    final isLoading = state == OrderState.loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Создать заказ')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state == OrderState.success && _controller.order != null) ...[
              _SuccessCard(order: _controller.order!),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: _controller.reset,
                child: const Text('Создать ещё'),
              ),
            ] else ...[
              if (state == OrderState.error) ...[
                _ErrorBanner(message: _controller.errorMessage!),
                const SizedBox(height: 24),
              ],
              ElevatedButton(
                onPressed: isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        state == OrderState.error
                            ? 'Повторить попытку'
                            : 'Создать заказ',
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  final Order order;

  const _SuccessCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Заказ #${order.orderId}',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Статус: ${order.status}'),
            if (order.paymentUrl != null) ...[
              const SizedBox(height: 8),
              Text('Оплата: ${order.paymentUrl}',
                  style: const TextStyle(color: Colors.blue)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
