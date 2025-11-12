// lib/features/cart/cart_screen.dart
import 'package:flutter/material.dart';

import '../../core/cart.dart';
// Шелл чек-аута с единым состоянием и вложенным Navigator
import '../checkout/checkout_flow_shell.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  int _deliveryMode = 0; // 0 - самовывоз, 1 - доставка

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Cart.instance,
      builder: (context, _) {
        final items = Cart.instance.items;
        if (items.isEmpty) return const _CartEmpty();

        final subtotal = Cart.instance.subtotal;
        final deliveryCost = _deliveryMode == 0 ? 0.0 : 300.0;
        final total = subtotal + deliveryCost;

        return Scaffold(
          backgroundColor: const Color(0xFFF7F3EF),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF7F3EF),
            elevation: 0,
            centerTitle: true,
            title: const Text(
              'Корзина',
              style: TextStyle(
                color: Color(0xFF134D60),
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: Cart.instance.clear,
                icon: const Icon(Icons.delete_outline, color: Color(0xFFD9534F), size: 18),
                label: const Text(
                  'Очистить корзину',
                  style: TextStyle(color: Color(0xFFD9534F), fontSize: 12),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${Cart.instance.totalCount} товара',
                    style: const TextStyle(
                      color: Color(0xFF134D60),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _CartRow(item: items[i]),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: _DeliverySelector(
                  mode: _deliveryMode,
                  onChanged: (m) => setState(() => _deliveryMode = m),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    const Text(
                      'Итого:',
                      style: TextStyle(
                        color: Color(0xFF134D60),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${total.toInt()}₽',
                      style: const TextStyle(
                        color: Color(0xFF134D60),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        color: const Color(0xFFF1E9E1),
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        child: Text(
                          'Итого:  ${total.toInt()}₽',
                          style: const TextStyle(
                            color: Color(0xFF134D60),
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            // Старт воронки: заходим в Shell с единым состоянием
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const CheckoutFlowShell()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF8920),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                          ),
                          child: const Text(
                            'К оформлению',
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
            ],
          ),
        );
      },
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartItem item;
  const _CartRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    final img = p.images.isNotEmpty ? p.images.first : '';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              bottomLeft: Radius.circular(10),
            ),
            child: Image.asset(
              img,
              width: 104,
              height: 88,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF134D60),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Цветы',
                    style: TextStyle(color: Color(0xFF9BB6C6), fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '${p.price.toInt()}₽',
                        style: const TextStyle(color: Color(0xFF134D60), fontSize: 14),
                      ),
                      const Spacer(),
                      _QtyButton(
                        icon: Icons.remove,
                        onTap: () => Cart.instance.decrement(p),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '${item.qty}',
                          style: const TextStyle(
                            color: Color(0xFF134D60),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      _QtyButton(
                        icon: Icons.add,
                        onTap: () => Cart.instance.increment(p),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () => Cart.instance.remove(p),
            icon: const Icon(Icons.close, color: Color(0xFF9BB6C6)),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: const BorderSide(color: Color(0xFF9BB6C6)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF134D60)),
      ),
    );
  }
}

class _DeliverySelector extends StatelessWidget {
  final int mode; // 0 pickup, 1 courier
  final ValueChanged<int> onChanged;
  const _DeliverySelector({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget tile({
      required bool selected,
      required String title,
      required String subtitle,
      required IconData icon,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 72,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? const Color(0xFFFF8920) : const Color(0xFFE5E7EB),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 28, color: const Color(0xFF134D60)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF134D60),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Color(0xFF9BB6C6), fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        tile(
          selected: mode == 0,
          title: 'Самовывоз',
          subtitle: 'Бесплатно',
          icon: Icons.store_mall_directory,
          onTap: () => onChanged(0),
        ),
        const SizedBox(width: 12),
        tile(
          selected: mode == 1,
          title: 'Доставка',
          subtitle: 'от 300₽',
          icon: Icons.local_shipping_outlined,
          onTap: () => onChanged(1),
        ),
      ],
    );
  }
}

class _CartEmpty extends StatelessWidget {
  const _CartEmpty();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EF),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Корзина',
          style: TextStyle(color: Color(0xFF134D60), fontSize: 18, fontWeight: FontWeight.w500),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shopping_bag_outlined, size: 120, color: Color(0xFF9BB6C6)),
              const SizedBox(height: 20),
              const Text(
                'В вашей корзине ничего нет',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF134D60), fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              const Text(
                'Здесь будут добавленные вами товары',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9BB6C6), fontSize: 14),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8920),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                ),
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
                label: const Text(
                  'На главную',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}