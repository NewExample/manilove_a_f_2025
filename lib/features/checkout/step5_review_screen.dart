// lib/features/checkout/step5_review_screen.dart
import 'package:flutter/material.dart';
import '../../core/cart.dart';
import 'shared/checkout_state.dart';
import 'shared/order_service.dart';

class CheckoutStep5ReviewScreen extends StatelessWidget {
  const CheckoutStep5ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CheckoutStateScope.of(context);
    final cart = Cart.instance;
    final payOnline = state.paymentMethod == PaymentMethod.cardOnline;

    final subtotal = cart.subtotal.toInt();
    final delivery = state.deliveryPrice.toInt();
    final total = subtotal + delivery;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EF),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Обзор',
          style: TextStyle(
            color: Color(0xFF134D60),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: const [
          _StepBadge(step: '5/5'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          _Block(
            title: 'Мои данные',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _kv('Отправитель', state.senderName),
                _kv('Номер телефона', state.senderPhone),
                _kv('Получатель', state.receiverName),
                _kv('Номер телефона', state.receiverPhone),
                if ((state.note ?? '').isNotEmpty) _kv('Текст записки', state.note!),
              ],
            ),
          ),
          _Block(
            title: 'Способ получения и адрес',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _kv('Способ получения',
                    state.deliveryMode == DeliveryMode.pickup ? 'Самовывоз' : 'Доставка'),
                if (state.deliveryMode == DeliveryMode.pickup && (state.pickupPoint ?? '').isNotEmpty)
                  _kv('Адрес', state.pickupPoint!)
                else if (state.deliveryMode == DeliveryMode.courier)
                  _kv('Адрес', state.addressLine?.isNotEmpty == true ? state.addressLine! : '--'),
                if (state.deliveryMode == DeliveryMode.courier && state.deliveryArea != null)
                  _kv('Район', '${state.deliveryArea!.name} (${state.deliveryArea!.price.toInt()}₽)'),
              ],
            ),
          ),
          _Block(
            title: state.deliveryMode == DeliveryMode.courier
                ? 'Дата и время доставки'
                : 'Дата и время получения',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _kv('Дата', state.dateLabel ?? '--'),
                _kv('Время', state.timeLabel ?? '--'),
              ],
            ),
          ),
          _Block(
            title: 'Способ оплаты',
            child: _kv('Способ оплаты', payOnline ? 'Картой онлайн' : 'При получении'),
          ),
          _Block(
            title: 'Ваш заказ',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Thumbnails(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Товары', style: TextStyle(color: Color(0xFF568196), fontSize: 14)),
                    const Spacer(),
                    Text('$subtotal₽', style: const TextStyle(color: Color(0xFF134D60), fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text('Доставка', style: TextStyle(color: Color(0xFF568196), fontSize: 14)),
                    const Spacer(),
                    Text('$delivery₽', style: const TextStyle(color: Color(0xFF134D60), fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('ИТОГО:',
                        style: TextStyle(color: Color(0xFF134D60), fontWeight: FontWeight.w700, fontSize: 16)),
                    const Spacer(),
                    Text('$total₽',
                        style: const TextStyle(color: Color(0xFF134D60), fontWeight: FontWeight.w700, fontSize: 16)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 56,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF1E9E1),
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  ),
                  child: const Text(
                    'Назад',
                    style: TextStyle(
                      color: Color(0xFF134D60),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    if (payOnline) {
                      // На экран платёжного провайдера (шаг 6)
                      Navigator.of(context).pushNamed('/checkout/step6');
                      return;
                    }
                    // Оплата при получении: сразу создаём заказ и идём на успех (шаг 7)
                    final orderId = await OrderService.instance.placeOrder(state);
                    if (!context.mounted) return;
                    Cart.instance.clear();
                    Navigator.of(context).pushNamed('/checkout/step7', arguments: orderId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8920),
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  ),
                  child: Text(
                    payOnline ? 'Оплатить заказ' : 'Оформить заказ',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$k: ',
              style: const TextStyle(
                color: Color(0xFF134D60),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(
              text: v,
              style: const TextStyle(
                color: Color(0xFF134D60),
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepBadge extends StatelessWidget {
  final String step;
  const _StepBadge({required this.step});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFF8920)),
        ),
        child: Text(step,
            style: const TextStyle(
              color: Color(0xFFFF8920),
              fontWeight: FontWeight.w700,
            )),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  final String title;
  final Widget child;
  const _Block({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          title,
          style: const TextStyle(
              color: Color(0xFF134D60), fontWeight: FontWeight.w700, fontSize: 16),
        ),
        const SizedBox(height: 10),
        child,
      ]),
    );
  }
}

class _Thumbnails extends StatelessWidget {
  const _Thumbnails();

  @override
  Widget build(BuildContext context) {
    final items = Cart.instance.items;
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final it = items[i];
          final img = it.product.images.isNotEmpty ? it.product.images.first : '';
          return Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(img, width: 100, height: 84, fit: BoxFit.cover),
              ),
              Positioned(
                right: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('x${it.qty}',
                      style: const TextStyle(
                        color: Color(0xFF134D60),
                        fontWeight: FontWeight.w700,
                      )),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}