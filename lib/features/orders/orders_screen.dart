import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // пока список заказов пуст
    final hasOrders = false;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EF),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Мои заказы',
          style: TextStyle(
            color: Color(0xFF134D60),
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: hasOrders ? _OrdersList() : const _EmptyOrders(),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/no_orders.svg',
              width: 120,
              height: 120,
            ),
            const SizedBox(height: 20),
            const Text(
              'Вы пока не сделали ни одного заказа',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF134D60),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Здесь будут отображаться текущие, выполненные и отменённые заказы',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF9BB6C6),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Заглушка — можно позже подключить API заказов
class _OrdersList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Здесь будет список заказов'),
    );
  }
}