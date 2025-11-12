// lib/features/checkout/shared/order_service.dart
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../../core/cart.dart';
import 'checkout_state.dart';

/// Сервис оформления заказа — пока заглушка.
/// Позже здесь будет реальный HTTP-запрос на сервер.
class OrderService {
  OrderService._();
  static final instance = OrderService._();

  /// Создаёт заказ, возвращает номер заказа.
  Future<int> placeOrder(CheckoutState state) async {
    // Собираем данные для проверки
    if (kDebugMode) {
      final items = Cart.instance.items
          .map((e) => {
                'id': e.product.id,
                'title': e.product.title,
                'qty': e.qty,
                'price': e.product.price,
              })
          .toList();

      debugPrint('==============================');
      debugPrint('🧾  ОФОРМЛЕНИЕ ЗАКАЗА');
      debugPrint('------------------------------');
      debugPrint('Отправитель: ${state.senderName} | ${state.senderPhone}');
      debugPrint('Получатель: ${state.receiverName} | ${state.receiverPhone}');
      debugPrint('Примечание: ${state.note}');
      debugPrint('Способ получения: ${state.deliveryMode}');
      debugPrint('Точка самовывоза: ${state.pickupPoint}');
      debugPrint('Адрес доставки: ${state.addressLine}');
      debugPrint('Район доставки: ${state.deliveryArea?.name}');
      debugPrint('Стоимость доставки: ${state.deliveryArea?.price}');
      debugPrint('Дата: ${state.dateLabel}');
      debugPrint('Время: ${state.timeLabel}');
      debugPrint('Способ оплаты: ${state.paymentMethod}');
      debugPrint('------------------------------');
      debugPrint('Товары: $items');
      debugPrint('Subtotal: ${Cart.instance.subtotal}');
      debugPrint('Delivery: ${state.deliveryPrice}');
      debugPrint('==============================');
    }

    // имитация сетевого запроса
    await Future.delayed(const Duration(milliseconds: 800));

    // Генерация псевдослучайного ID заказа
    final orderId = 10000 + Random().nextInt(90000);

    // Можно будет отправить POST-запрос сюда:
    // await http.post('https://api.amelia.ru/orders', body: {...});

    return orderId;
  }
}