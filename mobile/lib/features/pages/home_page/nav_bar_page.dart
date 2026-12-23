import 'package:flutter/material.dart';
import 'package:mobile/features/cart/ui/cart_page.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/pages/home_page/home_tab_page.dart';
import 'package:mobile/features/pages/home_page/profile_tab_page.dart';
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
    ProfileTabPage(user: widget.user),
    CartPage(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[index],
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: MyColors.color3,
          surfaceTintColor: Colors.transparent,
          indicatorColor: Colors.transparent, // شيل التحديد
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
