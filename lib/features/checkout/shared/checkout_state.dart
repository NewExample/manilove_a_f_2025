// lib/features/checkout/shared/checkout_state.dart
import 'package:flutter/material.dart';

enum DeliveryMode { pickup, courier }
enum PaymentMethod { cardOnline, cashOnPickup }

class DeliveryArea {
  final String name;
  final double price;
  const DeliveryArea({required this.name, required this.price});
}

class CheckoutState extends ChangeNotifier {
  // Шаг 1 — данные
  String senderName = '';
  String senderPhone = '';
  String receiverName = '';
  String receiverPhone = '';
  String? note;

  // Шаг 2 — способ получения
  DeliveryMode deliveryMode = DeliveryMode.pickup;
  String? pickupPoint; // выбранный магазин
  String? addressLine; // адрес курьером
  DeliveryArea? deliveryArea; // район
  double deliveryPrice = 0;

  // Шаг 3 — дата/время
  DateTime? date;
  String? dateLabel;
  String? timeLabel;

  // Шаг 4 — оплата
  PaymentMethod paymentMethod = PaymentMethod.cardOnline;

  // Подсуммы
  int itemsSubtotal = 0;

  void setDeliveryMode(DeliveryMode m) {
    deliveryMode = m;
    // автопереключение способа оплаты
    if (deliveryMode == DeliveryMode.courier) {
      paymentMethod = PaymentMethod.cardOnline;
    }
    notifyListeners();
  }

  void setPickupPoint(String point) {
    pickupPoint = point;
    notifyListeners();
  }

  void setAddress(String address) {
    addressLine = address;
    notifyListeners();
  }

  void setArea(DeliveryArea area) {
    deliveryArea = area;
    deliveryPrice = area.price;
    notifyListeners();
  }

  void setDateTime({
    required DateTime date,
    required String dateLabelText,
    required String timeLabelText,
  }) {
    this.date = date;
    dateLabel = dateLabelText;
    timeLabel = timeLabelText;
    notifyListeners();
  }

  void setPayment(PaymentMethod method) {
    paymentMethod = method;
    notifyListeners();
  }
}

/// Доступ к состоянию через InheritedNotifier
class CheckoutStateScope extends InheritedNotifier<CheckoutState> {
  const CheckoutStateScope({
    super.key,
    required CheckoutState state,
    required super.child,
  }) : super(notifier: state);

  static CheckoutState of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<CheckoutStateScope>();
    assert(scope != null, 'CheckoutStateScope not found in context');
    return scope!.notifier!;
  }

  @override
  bool updateShouldNotify(covariant InheritedNotifier oldWidget) => true;
}