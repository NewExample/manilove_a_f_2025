// lib/features/checkout/step7_order_success_screen.dart
import 'package:flutter/material.dart';
import '../../core/cart.dart';
import '../../core/app_nav.dart';

class CheckoutStep7SuccessScreen extends StatelessWidget {
  final int orderId;
  const CheckoutStep7SuccessScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EF),
        elevation: 0,
        centerTitle: true,
        title: const Text('Подтверждение заказа',
            style: TextStyle(color: Color(0xFF134D60), fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: const [
                  // заменишь на свою svg: 'assets/icons/no_orders.svg' с зелёной галкой поверх
                  Icon(Icons.shopping_bag_outlined, size: 64, color: Color(0xFFFF8920)),
                  Positioned(
                    right: 42,
                    bottom: 42,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Color(0xFF2FB36D),
                      child: Icon(Icons.check, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Заказ принят!',
                style: TextStyle(color: Color(0xFF134D60), fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Номер заказа: #$orderId',
                style: const TextStyle(color: Color(0xFF2E7BA5), fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 24),
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: () {
                  AppNav.toTab(3); // “Мои заказы”
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8920),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('К заказам',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.bottomLeft,
              child: TextButton.icon(
                onPressed: () {
                  AppNav.toTab(0); // “Главная”
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: Color(0xFF134D60)),
                label: const Text('На главную',
                    style: TextStyle(color: Color(0xFF134D60), fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}