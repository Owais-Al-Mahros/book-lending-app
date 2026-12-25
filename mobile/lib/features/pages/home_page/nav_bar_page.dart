import 'package:flutter/material.dart';
import 'package:mobile/features/cart/ui/cart_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/orders/bloc/order_bloc.dart';
import 'package:mobile/features/orders/data/order_repository.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/pages/home_page/home_tab_page.dart';
import 'package:mobile/features/pages/my_order_page/my_order_page.dart';
import 'package:mobile/features/pages/profile_page/ui/profile_page.dart';
import 'package:mobile/features/pages/search_page.dart';
import 'package:mobile/models/user.dart';

class NavBarPage extends StatefulWidget {
  final User user;
  const NavBarPage({super.key, required this.user});

  @override
  State<NavBarPage> createState() => _NavBarPageState();
}

class _NavBarPageState extends State<NavBarPage> {
  int index = 0;
  late final _pages = [
    HomeTabPage(user: widget.user),
    Search(),
    CartPage(),
    BlocProvider(
      create: (context) => OrdersBloc(context.read<OrderRepository>()),
      child: const MyOrderPage(),
    ),
    ProfilePage(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _pages[index],
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          indicatorColor: Colors.transparent, // شيل التحديد
          elevation: 0,
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? MyColors.basicColor : MyColors.hintColor,
            );
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? MyColors.basicColor : MyColors.hintColor,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
            NavigationDestination(icon: CartBadgeIcon(), label: 'Cart'),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              label: 'My Orders',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
