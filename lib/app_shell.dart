// lib/app_shell.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'core/app_nav.dart';

import 'features/home/home_screen.dart';
import 'features/home/home_repository.dart';

import 'features/search/search_screen.dart';
import 'features/product/product_detail_screen.dart';

import 'features/cart/cart_screen.dart';
import 'features/orders/orders_screen.dart';
import 'features/profile/guest_profile_screen.dart'; // если нет — можешь вернуть заглушку

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final repo = HomeRepository();
  late final Future<List<Product>> _allProducts;

  @override
  void initState() {
    super.initState();
    _allProducts = repo.fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: AppNav.handleWillPop,
      child: ValueListenableBuilder<int>(
        valueListenable: AppNav.tab,
        builder: (context, index, _) {
          return Scaffold(
            backgroundColor: const Color(0xFFF9FAFB),
            body: IndexedStack(
              index: index,
              children: [
                // ТАБ 0: Главная — со своим Navigator, чтобы пушить карточку товара
                Navigator(
                  key: AppNav.homeNav,
                  onGenerateRoute: (settings) {
                    if (settings.name == '/product') {
                      final p = settings.arguments as Product;
                      return MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: p),
                      );
                    }
                    return MaterialPageRoute(
                      builder: (_) => const HomeScreen(),
                    );
                  },
                ),

                // ТАБ 1: Поиск — свой Navigator + загрузка товаров
                Navigator(
                  key: AppNav.searchNav,
                  onGenerateRoute: (settings) {
                    if (settings.name == '/product') {
                      final p = settings.arguments as Product;
                      return MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: p),
                      );
                    }
                    return MaterialPageRoute(
                      builder: (_) => FutureBuilder<List<Product>>(
                        future: _allProducts,
                        builder: (context, snap) {
                          if (!snap.hasData) {
                            return const Scaffold(
                              body: Center(child: CircularProgressIndicator()),
                            );
                          }
                          return SearchScreen(allProducts: snap.data!);
                        },
                      ),
                    );
                  },
                ),

                // ТАБ 2: Корзина (экран уже сверстан с пустым/заполненным состоянием)
                const CartScreen(),

                // ТАБ 3: Мои заказы (пустой/список)
                const OrdersScreen(),

                // ТАБ 4: Профиль (для неавторизованного — экран гостя)
                const GuestProfileScreen(),
              ],
            ),
            bottomNavigationBar: _BottomNavBar(currentIndex: index),
          );
        },
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final int currentIndex;
  const _BottomNavBar({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (i) => AppNav.toTab(i),
      type: BottomNavigationBarType.fixed,
      backgroundColor: const Color(0xFF071E23),
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      showSelectedLabels: true,
      showUnselectedLabels: false, // подпись только у активной вкладки
      items: [
        _item('assets/icons/house.svg', 'Главная'),
        _item('assets/icons/search.svg', 'Поиск'),
        _item('assets/icons/basket.svg', 'Корзина'),
        _item('assets/icons/order.svg', 'Мои заказы'),
        _item('assets/icons/profile.svg', 'Профиль'),
      ],
    );
  }

  BottomNavigationBarItem _item(String asset, String label) {
    return BottomNavigationBarItem(
      icon: SvgPicture.asset(
        asset,
        width: 22,
        height: 22,
        colorFilter: const ColorFilter.mode(Colors.white70, BlendMode.srcIn),
      ),
      activeIcon: SvgPicture.asset(
        asset,
        width: 22,
        height: 22,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      ),
      label: label,
    );
  }
}