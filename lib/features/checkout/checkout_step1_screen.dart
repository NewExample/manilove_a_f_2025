// lib/features/checkout/checkout_step1_screen.dart
import 'package:flutter/material.dart';

import '../../core/cart.dart';
import 'shared/checkout_state.dart';

class CheckoutStep1Screen extends StatefulWidget {
  const CheckoutStep1Screen({super.key});

  @override
  State<CheckoutStep1Screen> createState() => _CheckoutStep1ScreenState();
}

class _CheckoutStep1ScreenState extends State<CheckoutStep1Screen> {
  final _formKey = GlobalKey<FormState>();

  final _senderName = TextEditingController();
  final _senderPhone = TextEditingController();

  final _receiverName = TextEditingController();
  final _receiverPhone = TextEditingController();
  final _note = TextEditingController();

  bool _sameAsSender = false;
  bool _hydratedFromState = false;

  @override
  void initState() {
    super.initState();
    _senderName.addListener(_onSenderChanged);
    _senderPhone.addListener(_onSenderChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hydratedFromState) return;
    final state = CheckoutStateScope.of(context);
    _senderName.text = state.senderName;
    _senderPhone.text = state.senderPhone;
    _receiverName.text = state.receiverName;
    _receiverPhone.text = state.receiverPhone;
    _note.text = state.note ?? '';
    _hydratedFromState = true;
  }

  @override
  void dispose() {
    _senderName.dispose();
    _senderPhone.dispose();
    _receiverName.dispose();
    _receiverPhone.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _reqName(String? v) {
    if (v == null || v.trim().isEmpty) return 'Введите фамилию и имя';
    if (v.trim().length < 3) return 'Слишком короткое имя';
    return null;
  }

  String? _reqPhone(String? v) {
    final phone = v?.replaceAll(RegExp(r'\s|-|\(|\)'), '') ?? '';
    final ok = RegExp(r'^\+?[0-9]{11,}$').hasMatch(phone);
    if (!ok) return 'Введите корректный номер телефона';
    return null;
  }

  void _toggleSame(bool? val) {
    setState(() {
      _sameAsSender = val ?? false;
      if (_sameAsSender) {
        _receiverName.text = _senderName.text;
        _receiverPhone.text = _senderPhone.text;
      }
    });
  }

  void _onSenderChanged() {
    if (_sameAsSender) {
      _receiverName.text = _senderName.text;
      _receiverPhone.text = _senderPhone.text;
    }
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFF7F3EF);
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
          'Ваши данные',
          style: TextStyle(color: Color(0xFF134D60), fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: const [
          _StepBadge(current: 1, total: 5),
          SizedBox(width: 12),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            const Text(
              'Далее: Способ получения',
              style: TextStyle(color: Color(0xFF568196), fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),

            const _SectionTitle('Данные отправителя *'),
            _Field(
              controller: _senderName,
              hint: 'Имя и фамилия',
              validator: _reqName,
              textInputAction: TextInputAction.next,
            ),
            _PhoneField(
              controller: _senderPhone,
              validator: _reqPhone,
            ),

            const SizedBox(height: 12),
            Row(
              children: [
                const _SectionTitle('Данные получателя *'),
                const SizedBox(width: 8),
                Row(
                  children: [
                    Checkbox(
                      value: _sameAsSender,
                      onChanged: _toggleSame,
                      activeColor: const Color(0xFFFF8920),
                      side: const BorderSide(color: Color(0xFF9BB6C6)),
                    ),
                    const Text(
                      'Совпадают с данными отправителя',
                      style: TextStyle(color: Color(0xFF568196), fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),

            _Field(
              controller: _receiverName,
              hint: 'Имя и фамилия',
              validator: _reqName,
              enabled: !_sameAsSender,
              textInputAction: TextInputAction.next,
            ),
            _PhoneField(
              controller: _receiverPhone,
              validator: _reqPhone,
              enabled: !_sameAsSender,
            ),
            _Field(
              controller: _note,
              hint: 'Текст записки (необязательно)',
              validator: (_) => null,
              maxLines: 2,
            ),

            const SizedBox(height: 16),
            const _SectionTitle('Ваш заказ'),
            const SizedBox(height: 8),
            const _OrderPreview(),

            const SizedBox(height: 16),
            const _Totals(),

            const SizedBox(height: 12),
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
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        foregroundColor: const Color(0xFF134D60),
                      ),
                      child: const Text('Назад', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final state = CheckoutStateScope.of(context);
                          state.senderName = _senderName.text.trim();
                          state.senderPhone = _senderPhone.text.trim();
                          state.receiverName = _receiverName.text.trim();
                          state.receiverPhone = _receiverPhone.text.trim();
                          final note = _note.text.trim();
                          state.note = note.isEmpty ? null : note;

                          // Переход во вложенном Navigator’е шелла по именованному маршруту
                          Navigator.of(context).pushNamed('/checkout/step2');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8920),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                      ),
                      child: const Text('Продолжить',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.only(bottom: 8, top: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF134D60),
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? Function(String?)? validator;
  final bool enabled;
  final int maxLines;
  final TextInputAction? textInputAction;

  const _Field({
    required this.controller,
    required this.hint,
    this.validator,
    this.enabled = true,
    this.maxLines = 1,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        maxLines: maxLines,
        textInputAction: textInputAction,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: _border(),
          enabledBorder: _border(),
          disabledBorder: _border(color: const Color(0xFFEDEDED)),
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

class _PhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool enabled;

  const _PhoneField({required this.controller, this.validator, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return _Field(
      controller: controller,
      hint: '+7 999 999-99-99',
      validator: validator,
      enabled: enabled,
      textInputAction: TextInputAction.next,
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
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final it = items[i];
          final img = it.product.images.isNotEmpty ? it.product.images.first : null;
          return Container(
            width: 86,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: img != null
                      ? Image.asset(img, fit: BoxFit.cover)
                      : Container(color: const Color(0xFFE5E7EB)),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF071E23).withOpacity(0.7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'x${it.qty}',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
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

class _Totals extends StatelessWidget {
  const _Totals();

  @override
  Widget build(BuildContext context) {
    final subtotal = Cart.instance.subtotal.toInt();
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          _row('Товары', '${subtotal}₽'),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Доставка', style: TextStyle(color: Color(0xFF134D60))),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'Выберите район',
                  style: TextStyle(color: Color(0xFF1FAA5E), fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const Divider(),
          _row('ИТОГО:', '${subtotal}₽', bold: true),
        ],
      ),
    );
  }

  Widget _row(String l, String r, {bool bold = false}) {
    return Row(
      children: [
        Text(
          l,
          style: TextStyle(
            color: const Color(0xFF134D60),
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          r,
          style: TextStyle(
            color: const Color(0xFF134D60),
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _StepBadge extends StatelessWidget {
  final int current;
  final int total;
  const _StepBadge({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: const Color(0xFFEFE6DE),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFF8920), width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        '$current/$total',
        style: const TextStyle(color: Color(0xFF134D60), fontWeight: FontWeight.w600),
      ),
    );
  }
}