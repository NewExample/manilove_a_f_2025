// lib/features/checkout/step6_online_payment_screen.dart
import 'package:flutter/material.dart';
import '../../core/cart.dart';
import 'shared/checkout_state.dart';
import 'shared/order_service.dart';

class CheckoutStep6OnlinePaymentScreen extends StatelessWidget {
  const CheckoutStep6OnlinePaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EF),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Онлайн оплата',
          style: TextStyle(
            color: Color(0xFF134D60),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: const Center(
        child: Text(
          'Здесь будет экран платёжного провайдера.\nСейчас — заглушка.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF134D60)),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: () async {
              // Здесь должен срабатывать success-callback провайдера
              final state = CheckoutStateScope.of(context);
              final orderId = await OrderService.instance.placeOrder(state);
              if (!context.mounted) return;

              Cart.instance.clear();
              Navigator.of(context).pushNamed('/checkout/step7', arguments: orderId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF8920),
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            ),
            child: const Text(
              'Далее',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}