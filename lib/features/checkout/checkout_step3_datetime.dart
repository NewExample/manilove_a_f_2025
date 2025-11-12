// lib/features/checkout/checkout_step3_datetime.dart
import 'package:flutter/material.dart';
import '../../core/cart.dart';
import 'shared/checkout_state.dart';

class CheckoutStep3DateTimeScreen extends StatefulWidget {
  const CheckoutStep3DateTimeScreen({super.key});

  @override
  State<CheckoutStep3DateTimeScreen> createState() => _CheckoutStep3DateTimeScreenState();
}

class _CheckoutStep3DateTimeScreenState extends State<CheckoutStep3DateTimeScreen> {
  static const _prepMinutes = 60; // буфер на подготовку
  static const _nightSurcharge = 500; // ₽ только для доставки
  static const _dayStartHour = 9; // дневные интервалы
  static const _dayEndHour = 23;

  DateTime _selectedDate = _stripTime(DateTime.now());
  TimeOfDay? _slotStart; // начало выбранного интервала
  bool _showTimeError = false;

  bool get _isCourier =>
      CheckoutStateScope.of(context).deliveryMode == DeliveryMode.courier;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // при входе на экран пересобираем автослот с учётом текущего времени
    _autoselectNearestSlot();
  }

  void _quickPick(int offsetDays) {
    setState(() {
      _selectedDate = _stripTime(DateTime.now()).add(Duration(days: offsetDays));
      _slotStart = null;
      _showTimeError = false;
      _autoselectNearestSlot();
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDate: _selectedDate,
      helpText: _isCourier ? 'Выберите день доставки' : 'Выберите день получения',
      confirmText: 'Выбрать',
      cancelText: 'Отмена',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: const Color(0xFF134D60)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = _stripTime(picked);
        _slotStart = null;
        _showTimeError = false;
        _autoselectNearestSlot();
      });
    }
  }

  void _autoselectNearestSlot() {
    final now = DateTime.now();
    final isToday = _isSameDay(now, _selectedDate);
    final minStart = isToday ? now.add(const Duration(minutes: _prepMinutes)) : _selectedDate;

    final slots = _generateSlotsForDay(_selectedDate);
    TimeOfDay? pick;
    for (final s in slots) {
      final slotDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        s.hour,
        s.minute,
      );
      if (slotDateTime.isAfter(minStart)) {
        pick = s;
        break;
      }
    }
    if (pick == null && isToday) {
      final tomorrow = _stripTime(now).add(const Duration(days: 1));
      final tSlots = _generateSlotsForDay(tomorrow);
      if (tSlots.isNotEmpty) {
        _selectedDate = tomorrow;
        pick = tSlots.first;
      }
    }
    _slotStart = pick;
  }

  List<TimeOfDay> _generateSlotsForDay(DateTime day) {
    final list = <TimeOfDay>[];
    for (int h = _dayStartHour; h < _dayEndHour; h++) {
      list.add(TimeOfDay(hour: h, minute: 0));
    }
    // ночные: 23:00 текущего и 00–06 следующего
    list.add(const TimeOfDay(hour: 23, minute: 0));
    for (int h = 0; h < 7; h++) {
      list.add(TimeOfDay(hour: h, minute: 0));
    }
    return list;
  }

  bool _isNightSlot(TimeOfDay start) {
    final h = start.hour;
    return (h == 23) || (h >= 0 && h < 7);
  }

  String _formatDate(DateTime d) {
    const months = [
      'января','февраля','марта','апреля','мая','июня',
      'июля','августа','сентября','октября','ноября','декабря'
    ];
    const weekdays = ['понедельник','вторник','среда','четверг','пятница','суббота','воскресенье'];
    final wd = weekdays[d.weekday - 1];
    final mm = months[d.month - 1];
    return '${d.day} $mm, $wd';
  }

  String _slotLabel(TimeOfDay start) {
    final endH = (start.hour + 1) % 24;
    final end = TimeOfDay(hour: endH, minute: start.minute);
    String pad(int v) => v.toString().padLeft(2, '0');
    final base = '${pad(start.hour)}:${pad(start.minute)}–${pad(end.hour)}:${pad(end.minute)}';
    if (_isCourier && _isNightSlot(start)) return '$base, +$_nightSurcharge₽';
    return base;
  }

  int get _deliverySurcharge {
    if (!_isCourier) return 0;
    return (_slotStart != null && _isNightSlot(_slotStart!)) ? _nightSurcharge : 0;
  }

  @override
  Widget build(BuildContext context) {
    final bg = const Color(0xFFF7F3EF);
    final subtotal = Cart.instance.subtotal.toInt();
    final total = subtotal + _deliverySurcharge;

    final slots = _generateSlotsForDay(_selectedDate);

    final title = _isCourier ? 'Дата и время доставки' : 'Дата и время получения';
    final headerDate = _isCourier ? 'Дата доставки' : 'Дата получения';
    final headerTime = _isCourier ? 'Время доставки' : 'Время получения';
    final nextHint = 'Далее: Оплата';

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF134D60)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          title,
          style: const TextStyle(color: Color(0xFF134D60), fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: _StepBadge(current: 3, total: 5),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nextHint, style: const TextStyle(color: Color(0xFF9BB6C6), fontSize: 14)),
                  const SizedBox(height: 12),
                  Text(headerDate,
                      style: const TextStyle(color: Color(0xFF134D60), fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      _ChoiceChip(
                        label: 'сегодня',
                        selected: _isSameDay(_selectedDate, _stripTime(DateTime.now())),
                        onTap: () => _quickPick(0),
                      ),
                      const SizedBox(width: 8),
                      _ChoiceChip(
                        label: 'завтра',
                        selected: _isSameDay(_selectedDate, _stripTime(DateTime.now().add(const Duration(days: 1)))),
                        onTap: () => _quickPick(1),
                        filled: false,
                      ),
                      const SizedBox(width: 8),
                      _ChoiceChip(
                        label: 'послезавтра',
                        selected: _isSameDay(_selectedDate, _stripTime(DateTime.now().add(const Duration(days: 2)))),
                        onTap: () => _quickPick(2),
                        filled: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: _pickDate,
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event, color: Color(0xFF134D60)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_formatDate(_selectedDate),
                                style: const TextStyle(color: Color(0xFF134D60), fontSize: 15)),
                          ),
                          const Icon(Icons.keyboard_arrow_right, color: Color(0xFF568196)),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),
                  Text(headerTime,
                      style: const TextStyle(color: Color(0xFF134D60), fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in slots)
                        _TimeChip(
                          label: _slotLabel(s),
                          selected: _slotStart == s,
                          onTap: () {
                            setState(() {
                              _slotStart = s;
                              _showTimeError = false;
                            });
                          },
                          warn: _isCourier && _isNightSlot(s),
                        ),
                    ],
                  ),

                  if (_showTimeError) ...[
                    const SizedBox(height: 6),
                    Text(
                      _isCourier ? 'Укажите время доставки' : 'Укажите время получения',
                      style: const TextStyle(color: Color(0xFFD9534F), fontSize: 12),
                    ),
                  ],

                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 10),

                  const Text('Ваш заказ',
                      style: TextStyle(color: Color(0xFF134D60), fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  _MiniCartPreview(),

                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Товары', style: TextStyle(color: Color(0xFF568196), fontSize: 15)),
                      const Spacer(),
                      Text('${Cart.instance.subtotal.toInt()}₽',
                          style: const TextStyle(color: Color(0xFF134D60), fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(_isCourier ? 'Наценка (ночная доставка)' : 'Доплата',
                          style: const TextStyle(color: Color(0xFF568196), fontSize: 15)),
                      const Spacer(),
                      Text('$_deliverySurcharge₽',
                          style: const TextStyle(color: Color(0xFF134D60), fontSize: 15)),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 56,
                    color: const Color(0xFFF1E9E1),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.centerLeft,
                    child: Text('ИТОГО: $total₽',
                        style: const TextStyle(color: Color(0xFF134D60), fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_slotStart == null) {
                          setState(() => _showTimeError = true);
                          return;
                        }
                        final state = CheckoutStateScope.of(context);
                        final dateLabel = _formatDate(_selectedDate);
                        final timeLabel = _timeIntervalLabel(_slotStart!);
                        state.setDateTime(
                          date: _selectedDate,
                          dateLabelText: dateLabel,
                          timeLabelText: timeLabel,
                        );
                        Navigator.of(context).pushNamed('/checkout/step4');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8920),
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                      ),
                      child: const Text('Продолжить',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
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

  String _timeIntervalLabel(TimeOfDay start) {
    String pad(int v) => v.toString().padLeft(2, '0');
    final endH = (start.hour + 1) % 24;
    return '${pad(start.hour)}:${pad(start.minute)}–${pad(endH)}:${pad(start.minute)}';
  }

  static DateTime _stripTime(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _StepBadge extends StatelessWidget {
  final int current;
  final int total;
  const _StepBadge({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 46,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: current / total,
            strokeWidth: 4,
            color: const Color(0xFFFF8920),
            backgroundColor: const Color(0xFFF1E9E1),
          ),
          Text('$current/$total',
              style: const TextStyle(color: Color(0xFF134D60), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool filled;
  final VoidCallback onTap;
  const _ChoiceChip({required this.label, required this.selected, this.filled = true, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bg = filled ? (selected ? const Color(0xFFFFF2E8) : Colors.white) : Colors.white;
    final border = Border.all(color: selected ? const Color(0xFFFF8920) : const Color(0xFFE5E7EB));
    final color = const Color(0xFF134D60);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8), border: border),
        child: Text(label, style: TextStyle(color: color, fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool warn;
  final VoidCallback onTap;
  const _TimeChip({required this.label, required this.selected, required this.onTap, this.warn = false});

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? const Color(0xFFFF8920) : const Color(0xFFE5E7EB);
    final bg = selected ? const Color(0xFFFFF2E8) : Colors.white;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(border: Border.all(color: borderColor), color: bg, borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF134D60))),
            if (warn) const SizedBox(width: 6),
            if (warn) const Icon(Icons.nights_stay, size: 16, color: Color(0xFF9BB6C6)),
          ],
        ),
      ),
    );
  }
}

class _MiniCartPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = Cart.instance.items.take(8).toList();
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final it = items[i];
          final img = it.product.images.isNotEmpty ? it.product.images.first : null;
          return Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 96,
                  height: 96,
                  color: const Color(0xFFE5E7EB),
                  child: img == null
                      ? const Icon(Icons.image, color: Color(0xFF9BB6C6))
                      : Image.asset(img, fit: BoxFit.cover),
                ),
              ),
              Positioned(
                right: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F3EF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('x${it.qty}', style: const TextStyle(color: Color(0xFF134D60), fontSize: 12)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}