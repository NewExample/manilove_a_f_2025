// lib/features/checkout/checkout_flow_shell.dart
import 'package:flutter/material.dart';
import 'shared/checkout_state.dart';
import 'checkout_step1_screen.dart';
import 'checkout_step2_screen.dart';
import 'checkout_step3_datetime.dart';
import 'step4_payment_screen.dart';
import 'step5_review_screen.dart';
import 'step6_online_payment_screen.dart';
import 'step7_order_success_screen.dart';

class CheckoutFlowShell extends StatefulWidget {
  const CheckoutFlowShell({super.key});

  @override
  State<CheckoutFlowShell> createState() => _CheckoutFlowShellState();
}

class _CheckoutFlowShellState extends State<CheckoutFlowShell> {
  final _state = CheckoutState();

  @override
  Widget build(BuildContext context) {
    return CheckoutStateScope(
      state: _state,
      child: Navigator(
        initialRoute: '/checkout/step1',
        onGenerateRoute: (settings) {
          Widget page;
          switch (settings.name) {
            case '/checkout/step1':
              page = const CheckoutStep1Screen();
              break;
            case '/checkout/step2':
              page = const CheckoutStep2Screen();
              break;
            case '/checkout/step3':
              page = const CheckoutStep3DateTimeScreen();
              break;
            case '/checkout/step4':
              page = const CheckoutStep4PaymentScreen();
              break;
            case '/checkout/step5':
              page = const CheckoutStep5ReviewScreen();
              break;
            case '/checkout/step6':
              page = const CheckoutStep6OnlinePaymentScreen();
              break;
            case '/checkout/step7':
              final args = settings.arguments as int? ?? 0;
              page = CheckoutStep7SuccessScreen(orderId: args);
              break;
            default:
              page = const CheckoutStep1Screen();
          }
          return MaterialPageRoute(builder: (_) => page, settings: settings);
        },
      ),
    );
  }
}