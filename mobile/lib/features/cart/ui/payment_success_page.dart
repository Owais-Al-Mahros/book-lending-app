import 'package:flutter/material.dart';
import 'package:mobile/features/cart/bloc/cart_cubit.dart';
import 'package:mobile/features/cart/data/checkout_repository.dart';
import 'package:mobile/features/pages/colors.dart';

class PaymentSuccessPage extends StatelessWidget {
  final PlacedOrder order;
  final List<CartItem> items;

  const PaymentSuccessPage({
    super.key,
    required this.order,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final booksCount = items.fold(0, (sum, item) => sum + item.quantity);

    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              // بيرجع للصفحة الأساسية تبع الـ nav bar
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              style: ElevatedButton.styleFrom(
                backgroundColor: MyColors.basicColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: MyColors.basicColor,
                  child: Icon(Icons.check, size: 52, color: Colors.white),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Payment successful',
                  style: TextStyle(
                    color: MyColors.basicColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your books are being prepared',
                  style: TextStyle(color: MyColors.hintColor, fontSize: 15),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      _row('Order', '#${order.id}'),
                      _row('Books', '$booksCount'),
                      const Divider(color: MyColors.color4),
                      _row('Paid', '\$${order.totalPrice}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: MyColors.hintColor)),
        Text(
          value,
          style: const TextStyle(
            color: MyColors.basicColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}
