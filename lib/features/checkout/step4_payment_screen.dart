// lib/features/checkout/step4_payment_screen.dart
import 'package:flutter/material.dart';
import '../../core/cart.dart';
import 'shared/checkout_state.dart';

class CheckoutStep4PaymentScreen extends StatelessWidget {
  const CheckoutStep4PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CheckoutStateScope.of(context);
    final courier = state.deliveryMode == DeliveryMode.courier;

    final subtotal = Cart.instance.subtotal.toInt();
    final delivery = state.deliveryPrice.toInt();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EF),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Оплата',
          style: TextStyle(
            color: Color(0xFF134D60),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: const [_StepBadge(step: '4/5')],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          const Text(
            'Способ оплаты',
            style: TextStyle(
              color: Color(0xFF134D60),
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _PayTile(
                  title: 'Картой онлайн',
                  icon: Icons.credit_card,
                  selected: state.paymentMethod == PaymentMethod.cardOnline,
                  onTap: () => state.setPayment(PaymentMethod.cardOnline),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PayTile(
                  title: 'При получении',
                  icon: Icons.payments_outlined,
                  selected: state.paymentMethod == PaymentMethod.cashOnPickup,
                  disabled: courier, // курьер — только картой
                  onTap: () {
                    if (!courier) {
                      state.setPayment(PaymentMethod.cashOnPickup);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 12),
          const Text(
            'Ваш заказ',
            style: TextStyle(
              color: Color(0xFF134D60),
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          _OrderMiniPreview(subtotal: subtotal, delivery: delivery),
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
                  onPressed: () {
                    Navigator.of(context).pushNamed('/checkout/step5');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8920),
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  ),
                  child: const Text(
                    'Продолжить',
                    style: TextStyle(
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
}

class _PayTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final bool disabled;
  final VoidCallback onTap;

  const _PayTile({
    required this.title,
    required this.icon,
    required this.selected,
    this.disabled = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor =
        selected ? const Color(0xFFFF8920) : const Color(0xFFE5E7EB);
    final bg = disabled ? const Color(0xFFF0F2F4) : Colors.white;

    return InkWell(
      onTap: disabled ? null : onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF134D60)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: disabled
                      ? const Color(0xFF9BB6C6)
                      : const Color(0xFF134D60),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderMiniPreview extends StatelessWidget {
  final int subtotal;
  final int delivery;
  const _OrderMiniPreview({required this.subtotal, required this.delivery});

  @override
  Widget build(BuildContext context) {
    final total = subtotal + delivery;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Товары',
                style: TextStyle(color: Color(0xFF568196), fontSize: 14)),
            const Spacer(),
            Text('$subtotal₽',
                style: const TextStyle(color: Color(0xFF134D60), fontSize: 14)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Text('Доставка',
                style: TextStyle(color: Color(0xFF568196), fontSize: 14)),
            const Spacer(),
            Text('$delivery₽',
                style: const TextStyle(color: Color(0xFF134D60), fontSize: 14)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('ИТОГО:',
                style: TextStyle(
                    color: Color(0xFF134D60),
                    fontWeight: FontWeight.w700,
                    fontSize: 16)),
            const Spacer(),
            Text('$total₽',
                style: const TextStyle(
                    color: Color(0xFF134D60),
                    fontWeight: FontWeight.w700,
                    fontSize: 16)),
          ],
        ),
      ],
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
        child: Text(
          step,
          style: const TextStyle(
            color: Color(0xFFFF8920),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}