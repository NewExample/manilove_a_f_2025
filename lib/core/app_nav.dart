// lib/core/app_nav.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AppNav {
  static final tab = ValueNotifier<int>(0);

  // Navigator'ы для вкладок (чтобы пушить внутрь таба и не терять нижний бар)
  static final homeNav = GlobalKey<NavigatorState>();
  static final searchNav = GlobalKey<NavigatorState>();

  static void toTab(int index) => tab.value = index;

  // Аппаратная "назад": сначала выходим из вложенного стека текущего таба
  static Future<bool> handleWillPop() async {
    final currentKey = switch (tab.value) {
      0 => homeNav,
      1 => searchNav,
      _ => null,
    };
    if (currentKey != null && (currentKey.currentState?.canPop() ?? false)) {
      currentKey.currentState!.pop();
      return false; // не закрывать приложение
    }
    return true; // можно выйти
  }
}