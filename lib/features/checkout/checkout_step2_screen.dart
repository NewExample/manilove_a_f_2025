// lib/features/checkout/checkout_step2_screen.dart
import 'package:flutter/material.dart';
import '../../core/cart.dart';
import 'shared/checkout_state.dart';

class CheckoutStep2Screen extends StatefulWidget {
  const CheckoutStep2Screen({super.key});

  @override
  State<CheckoutStep2Screen> createState() => _CheckoutStep2ScreenState();
}

class _CheckoutStep2ScreenState extends State<CheckoutStep2Screen> {
  // Локальный визуальный переключатель; данные — в CheckoutState
  String _deliveryType = 'pickup'; // 'pickup' | 'courier'
  bool _error = false;

  String? get _selectedPickup => CheckoutStateScope.of(context).pickupPoint;
  String? get _selectedRegion => CheckoutStateScope.of(context).deliveryArea?.name;
  double get _deliveryCost => CheckoutStateScope.of(context).deliveryPrice;
  String? get _addressLine => CheckoutStateScope.of(context).addressLine;

  final _pickupPoints = const [
    'Магазин «Амелия»\nВеликий Новгород, ул. Зелинского 27',
    'Магазин «Амелия»\nВеликий Новгород, ул. Б. Московская 64/11',
    'Магазин «Амелия»\nВеликий Новгород, ул. Московская, 7',
    'Магазин «Амелия»\nВеликий Новгород, ул. Псковская, 28',
    'Магазин «Амелия»\nВеликий Новгород, ул. Людогоща, 8',
    'Магазин «Амелия»\nВеликий Новгород, ул. Б.Московская 63 к1',
    'Магазин «Амелия»\nВеликий Новгород, ул. Великая 22, ТЦ "Лента"',
    'Магазин «Амелия»\nВеликий Новгород, ул. А.Корсунова 14а, "Славянский"',
    'Магазин «Амелия»\nВеликий Новгород, ул. Кочетова, 4',
    'Магазин «Амелия»\nВеликий Новгород, ул. Щусева, 7',
    'Магазин «Амелия»\nВеликий Новгород, ул. Б.Московская, 124',
  ];

  final Map<String, double> _regions = const {
    'Великий Новгород': 300,
    'Сырково': 400,
    'Божонка': 1200,
    'Новая Мельница': 400,
    'Старое Ракомо': 800,
    'Юрьево': 400,
    'Трубичино 1': 400,
    'Деревяницы': 400,
    'Шолохово': 400,
    'Плетниха': 400,
    'Борки': 950,
    'Ермолино': 600,
    'Хутынь': 600,
    'Трубичино 2': 600,
    'Савино': 600,
    'Кречевицы': 600,
    'Губарево': 750,
    'Новоселицы': 1300,
    'Горные Морины': 800,
    'Ильмень': 800,
    'Батецкий район': 2800,
    'Броница': 1400,
    'Мясной бор': 1500,
    'д. Лесная': 1400,
    'п. Пролетарий': 1400,
    'п. Подберезье': 1000,
    'п. Шимск': 2000,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = CheckoutStateScope.of(context);
    _deliveryType = state.deliveryMode == DeliveryMode.pickup ? 'pickup' : 'courier';
  }

  Future<void> _selectPickup() async {
    final res = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => _SelectListScreen(
          title: 'Место получения заказа',
          options: _pickupPoints,
        ),
      ),
    );
    if (res != null) {
      CheckoutStateScope.of(context).setPickupPoint(res);
      setState(() => _error = false);
    }
  }

  Future<void> _selectRegion() async {
    final res = await Navigator.of(context).push<MapEntry<String, double>>(
      MaterialPageRoute(
        builder: (_) => _SelectRegionScreen(regions: _regions),
      ),
    );
    if (res != null) {
      CheckoutStateScope.of(context).setArea(
        DeliveryArea(name: res.key, price: res.value),
      );
      setState(() => _error = false);
    }
  }

  Future<void> _editAddress() async {
    final state = CheckoutStateScope.of(context);
    final res = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressBottomSheet(initialAddress: state.addressLine),
    );
    if (res != null && res.trim().isNotEmpty) {
      state.setAddress(res.trim());
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFF7F3EF);
    final subtotal = Cart.instance.subtotal.toInt();
    final total = subtotal + _deliveryCost.toInt();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF134D60)),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        centerTitle: true,
        title: const Text(
          'Способ получения',
          style: TextStyle(color: Color(0xFF134D60), fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: const [_StepBadge(current: 2, total: 5), SizedBox(width: 12)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          const Text('Далее: Дата и время получения',
              style: TextStyle(color: Color(0xFF568196), fontSize: 14)),
          const SizedBox(height: 16),

          const _SectionTitle('Способ получения'),
          Row(
            children: [
              _DeliveryButton(
                title: 'Курьер',
                selected: _deliveryType == 'courier',
                onTap: () {
                  setState(() => _deliveryType = 'courier');
                  final st = CheckoutStateScope.of(context);
                  st.setDeliveryMode(DeliveryMode.courier);
                  st.setPickupPoint('');
                },
              ),
              const SizedBox(width: 10),
              _DeliveryButton(
                title: 'Самовывоз',
                selected: _deliveryType == 'pickup',
                onTap: () {
                  setState(() => _deliveryType = 'pickup');
                  final st = CheckoutStateScope.of(context);
                  st.setDeliveryMode(DeliveryMode.pickup);
                  st.setArea(const DeliveryArea(name: '', price: 0));
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_deliveryType == 'pickup') ...[
            const _SectionTitle('Место получения'),
            InkWell(
              onTap: _selectPickup,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _error && (_selectedPickup == null || _selectedPickup!.isEmpty)
                        ? Colors.red
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.store, color: Color(0xFF134D60)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _selectedPickup == null || _selectedPickup!.isEmpty
                          ? const Text(
                              'Нажмите, чтобы выбрать место получения',
                              style: TextStyle(color: Color(0xFF9BB6C6)),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedPickup!,
                                  style: const TextStyle(
                                      color: Color(0xFF134D60), fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: _selectPickup,
                                  child: const Text('Изменить',
                                      style: TextStyle(
                                          color: Color(0xFF568196), fontSize: 12)),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
            if (_error && (_selectedPickup == null || _selectedPickup!.isEmpty))
              const Padding(
                padding: EdgeInsets.only(top: 4, left: 4),
                child: Text(
                  'Укажите место получения товаров',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ] else ...[
            const _SectionTitle('Адрес доставки'),
            InkWell(
              onTap: _editAddress,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _error && (_addressLine == null || _addressLine!.isEmpty)
                        ? Colors.red
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: Color(0xFF134D60)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: (_addressLine == null || _addressLine!.isEmpty)
                          ? const Text('Нажмите, чтобы уточнить адрес',
                              style: TextStyle(color: Color(0xFF9BB6C6)))
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_addressLine!,
                                    style: const TextStyle(
                                        color: Color(0xFF134D60), fontSize: 13)),
                                TextButton(
                                  onPressed: _editAddress,
                                  child: const Text('Изменить',
                                      style: TextStyle(
                                          color: Color(0xFF568196), fontSize: 12)),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const _SectionTitle('Район доставки'),
            InkWell(
              onTap: _selectRegion,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _error && _selectedRegion == null
                        ? Colors.red
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.map_outlined, color: Color(0xFF134D60)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _selectedRegion == null
                          ? const Text('Нажмите, чтобы выбрать район доставки',
                              style: TextStyle(color: Color(0xFF9BB6C6)))
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$_selectedRegion - ${_deliveryCost.toInt()}₽',
                                  style: const TextStyle(
                                      color: Color(0xFF134D60), fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: _selectRegion,
                                  child: const Text('Изменить',
                                      style: TextStyle(
                                          color: Color(0xFF568196), fontSize: 12)),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          const _SectionTitle('Ваш заказ'),
          const _OrderPreview(),

          const SizedBox(height: 20),
          _TotalRow(subtotal: subtotal, total: (subtotal + _deliveryCost).toDouble()),

          const SizedBox(height: 10),
          SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFF9BB6C6)),
                      foregroundColor: const Color(0xFF134D60),
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                    ),
                    child: const Text('Назад',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final isPickup = _deliveryType == 'pickup';
                      final pickupInvalid = isPickup && (_selectedPickup == null || _selectedPickup!.isEmpty);
                      final courierInvalid = !isPickup &&
                          ((_addressLine == null || _addressLine!.isEmpty) || _selectedRegion == null);

                      if (pickupInvalid || courierInvalid) {
                        setState(() => _error = true);
                        return;
                      }
                      // именованный маршрут шага 3 во вложенном Navigator’е
                      Navigator.of(context).pushNamed('/checkout/step3');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8920),
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Продолжить',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryButton extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;
  const _DeliveryButton({required this.title, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? const Color(0xFFFF8920) : Colors.white,
          foregroundColor: selected ? Colors.white : const Color(0xFF9BB6C6),
          side: BorderSide(
            color: selected ? const Color(0xFFFF8920) : const Color(0xFFE5E7EB),
            width: 1,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 10),
        ),
        child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _OrderPreview extends StatelessWidget {
  const _OrderPreview();

  @override
  Widget build(BuildContext context) {
    final items = Cart.instance.items;
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final it = items[i];
          final img = it.product.images.isNotEmpty ? it.product.images.first : '';
          return Container(
            width: 86,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(child: Image.asset(img, fit: BoxFit.cover)),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF071E23).withOpacity(0.7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('x${it.qty}',
                        style: const TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final int subtotal;
  final double total;
  const _TotalRow({required this.subtotal, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          _row('Товары', '${subtotal}₽'),
          const Divider(),
          _row('ИТОГО:', '${total.toInt()}₽', bold: true),
        ],
      ),
    );
  }

  Widget _row(String left, String right, {bool bold = false}) {
    return Row(
      children: [
        Text(left,
            style: TextStyle(
              color: const Color(0xFF134D60),
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            )),
        const Spacer(),
        Text(right,
            style: TextStyle(
              color: const Color(0xFF134D60),
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            )),
      ],
    );
  }
}

class _SelectListScreen extends StatefulWidget {
  final String title;
  final List<String> options;
  const _SelectListScreen({required this.title, required this.options});

  @override
  State<_SelectListScreen> createState() => _SelectListScreenState();
}

class _SelectListScreenState extends State<_SelectListScreen> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF134D60)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          widget.title,
          style: const TextStyle(color: Color(0xFF134D60), fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: widget.options.length,
              itemBuilder: (_, i) => RadioListTile<int>(
                activeColor: const Color(0xFFFF8920),
                title: Text(widget.options[i],
                    style: const TextStyle(color: Color(0xFF134D60), fontSize: 14)),
                value: i,
                groupValue: _selected,
                onChanged: (v) => setState(() => _selected = v),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: ElevatedButton(
              onPressed: _selected != null
                  ? () => Navigator.pop(context, widget.options[_selected!])
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8920),
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('Выбрать', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectRegionScreen extends StatefulWidget {
  final Map<String, double> regions;
  const _SelectRegionScreen({required this.regions});

  @override
  State<_SelectRegionScreen> createState() => _SelectRegionScreenState();
}

class _SelectRegionScreenState extends State<_SelectRegionScreen> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final entries = widget.regions.entries.toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF134D60)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Район получения заказа',
          style: TextStyle(color: Color(0xFF134D60), fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: entries.length,
              itemBuilder: (_, i) {
                final e = entries[i];
                return RadioListTile<String>(
                  activeColor: const Color(0xFFFF8920),
                  title: Text('${e.key} - ${e.value.toInt()}₽',
                      style: const TextStyle(color: Color(0xFF134D60))),
                  value: e.key,
                  groupValue: _selected,
                  onChanged: (v) => setState(() => _selected = v),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: ElevatedButton(
              onPressed: _selected != null
                  ? () => Navigator.pop(
                        context,
                        MapEntry(
                          _selected!,
                          entries.firstWhere((e) => e.key == _selected!).value,
                        ),
                      )
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8920),
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text('Выбрать', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Text(text,
          style: const TextStyle(
              color: Color(0xFF134D60), fontSize: 16, fontWeight: FontWeight.w600)),
    );
  }
}

class _StepBadge extends StatelessWidget {
  final int current;
  final int total;
  const _StepBadge({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 44,
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFFF8920), width: 2),
        ),
        child: Center(
          child: Text(
            '$current/$total',
            style: const TextStyle(
              color: Color(0xFF134D60),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// ───────────────────────────── ADDRESS BOTTOM SHEET ─────────────────────────

class _AddressBottomSheet extends StatefulWidget {
  final String? initialAddress;
  const _AddressBottomSheet({this.initialAddress});

  @override
  State<_AddressBottomSheet> createState() => _AddressBottomSheetState();
}

class _AddressBottomSheetState extends State<_AddressBottomSheet> {
  final _base = TextEditingController();
  final _entrance = TextEditingController();
  final _floor = TextEditingController();
  final _apt = TextEditingController();
  final _comment = TextEditingController();
  bool _private = false;

  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _base.dispose();
    _entrance.dispose();
    _floor.dispose();
    _apt.dispose();
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      padding: EdgeInsets.only(bottom: inset),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: Material(
            color: const Color(0xFFF7F3EF),
            child: SafeArea(
              top: false,
              child: Form(
                key: _form,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back, color: Color(0xFF134D60)),
                          ),
                          const Expanded(
                            child: Text(
                              'Укажите адрес',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF134D60),
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _field(_base, 'Страна, индекс, город, улица, дом', required: true),
                      Row(
                        children: [
                          Expanded(child: _field(_entrance, 'Подъезд')),
                          const SizedBox(width: 8),
                          Expanded(child: _field(_floor, 'Этаж')),
                          const SizedBox(width: 8),
                          Expanded(child: _field(_apt, 'Квартира/офис')),
                        ],
                      ),
                      _field(_comment, 'Комментарий курьеру (необязательно)'),
                      Row(
                        children: [
                          Checkbox(
                            value: _private,
                            onChanged: (v) => setState(() => _private = v ?? false),
                            activeColor: const Color(0xFFFF8920),
                            side: const BorderSide(color: Color(0xFF9BB6C6)),
                          ),
                          const Expanded(
                            child: Text(
                              'Частный дом, организация и т.п.',
                              style: TextStyle(color: Color(0xFF134D60)),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (!_form.currentState!.validate()) return;
                            final parts = <String>[];
                            parts.add(_base.text.trim());
                            final extra = <String>[];
                            if (_entrance.text.trim().isNotEmpty) {
                              extra.add('подъезд ${_entrance.text.trim()}');
                            }
                            if (_floor.text.trim().isNotEmpty) {
                              extra.add('этаж ${_floor.text.trim()}');
                            }
                            if (_apt.text.trim().isNotEmpty) {
                              extra.add('кв./офис ${_apt.text.trim()}');
                            }
                            if (extra.isNotEmpty) parts.add(extra.join(', '));
                            if (_private) parts.add('(частный дом/организация)');
                            if (_comment.text.trim().isNotEmpty) {
                              parts.add('комментарий: ${_comment.text.trim()}');
                            }
                            Navigator.pop(context, parts.join(', '));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF8920),
                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                          ),
                          child: const Text(
                            'Сохранить изменения',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: c,
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Заполните поле' : null
            : null,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: _border(),
          enabledBorder: _border(),
          focusedBorder: _border(color: const Color(0xFFFF8920)),
          errorBorder: _border(color: const Color(0xFFE74C3C)),
          focusedErrorBorder: _border(color: const Color(0xFFE74C3C)),
        ),
        style: const TextStyle(color: Color(0xFF134D60)),
      ),
    );
  }

  OutlineInputBorder _border({Color color = const Color(0xFFE5E7EB)}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: 1),
    );
  }
}