// lib/features/checkout/step7_order_success_screen.dart
import 'package:flutter/material.dart';

class CheckoutStep7SuccessScreen extends StatelessWidget {
  /// Можно передать orderId напрямую (для прямых вызовов),
  /// либо получить его из ModalRoute.settings.arguments (для pushNamed).
  final int? orderId;
  const CheckoutStep7SuccessScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    final argId = orderId ?? (ModalRoute.of(context)?.settings.arguments as int?);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EF),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Подтверждение заказа',
          style: TextStyle(
            color: Color(0xFF134D60),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Иконки без SVG, чтобы не зависеть от ассетов
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 148,
                    height: 148,
                    decoration: BoxDecoration(
                      color: const Color(0xFF134D60).withValues(alpha: 0.06),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Icon(Icons.shopping_bag_outlined,
                      size: 64, color: Color(0xFFFF8920)),
                  const Positioned(
                    right: 42,
                    bottom: 42,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Color(0xFF22C55E),
                      child: Icon(Icons.check, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Заказ принят!',
                style: TextStyle(
                  color: Color(0xFF134D60),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                argId != null ? 'Номер заказа: #$argId' : 'Номер заказа будет доступен позже',
                style: const TextStyle(
                  color: Color(0xFF568196),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                width: 200,
                child: ElevatedButton(
                  onPressed: () {
                    // Вернуться к корню вложенного Navigator’а (например, к «Мои заказы»/главной вкладке).
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8920),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'К заказам',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                icon: const Icon(Icons.arrow_back, color: Color(0xFF134D60)),
                label: const Text(
                  'На главную',
                  style: TextStyle(
                      color: Color(0xFF134D60),
                      fontSize: 15,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}