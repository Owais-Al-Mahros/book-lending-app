import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/cart/bloc/cart_cubit.dart';
import 'package:mobile/features/cart/ui/checkout_page.dart';
import 'package:mobile/features/pages/colors.dart';

// أيقونة السلة مع عدد الكتب، للـ navbar
class CartBadgeIcon extends StatelessWidget {
  const CartBadgeIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CartCubit>().count;
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      backgroundColor: MyColors.color1,
      textColor: Colors.black87,
      child: const Icon(Icons.shopping_cart_outlined),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>();
    final items = cart.state;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.transparent,
        foregroundColor: MyColors.basicColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(
                  color: MyColors.basicColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final book = item.book;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            // ---------- الغلاف ----------
                            Container(
                              width: 76,
                              height: 104,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: MyColors.color4,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child:
                                  (book.coverUrl != null &&
                                      book.coverUrl!.trim().isNotEmpty)
                                  ? Image.network(
                                      book.coverUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(
                                                Icons.menu_book_rounded,
                                                size: 36,
                                                color: MyColors.basicColor,
                                              ),
                                    )
                                  : const Icon(
                                      Icons.menu_book_rounded,
                                      size: 36,
                                      color: MyColors.basicColor,
                                    ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // ---------- الاسم وزر الحذف ----------
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          book.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: MyColors.basicColor,
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => cart.remove(book.id),
                                        child: const Padding(
                                          padding: EdgeInsets.all(7),
                                          child: Icon(
                                            Icons.delete_outline,
                                            size: 22,
                                            color: Color(0xFFC0605E),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '\$${(item.totalCents / 100).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: MyColors.hintColor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      // ---------- الأيام ----------
                                      PopupMenuButton<int>(
                                        initialValue: item.days,
                                        color: Colors.white,
                                        constraints: const BoxConstraints(
                                          maxHeight: 300,
                                        ),
                                        onSelected: (days) =>
                                            cart.changeDays(book.id, days),
                                        itemBuilder: (context) => List.generate(
                                          CartCubit.maxDays,
                                          (i) => PopupMenuItem(
                                            value: i + 1,
                                            child: Text('${i + 1} days'),
                                          ),
                                        ),
                                        child: Container(
                                          height: 36,
                                          padding: const EdgeInsets.only(
                                            left: 12,
                                            right: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: MyColors.color3,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: MyColors.color4,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Text(
                                                '${item.days} days',
                                                style: const TextStyle(
                                                  color: MyColors.basicColor,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const Icon(
                                                Icons.arrow_drop_down,
                                                size: 20,
                                                color: MyColors.basicColor,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      // ---------- الكمية ----------
                                      Container(
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: MyColors.color3,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: MyColors.color4,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            InkWell(
                                              onTap: () => cart.changeQuantity(
                                                book.id,
                                                item.quantity - 1,
                                              ),
                                              child: const Padding(
                                                padding: EdgeInsets.all(8),
                                                child: Icon(
                                                  Icons.remove,
                                                  size: 16,
                                                  color: MyColors.basicColor,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '${item.quantity}',
                                              style: const TextStyle(
                                                color: MyColors.basicColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () => cart.changeQuantity(
                                                book.id,
                                                item.quantity + 1,
                                              ),
                                              child: const Padding(
                                                padding: EdgeInsets.all(8),
                                                child: Icon(
                                                  Icons.add,
                                                  size: 16,
                                                  color: MyColors.basicColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // ---------- المجموع وزر الطلب ----------
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              color: MyColors.hintColor,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '\$${(cart.totalCents / 100).toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: MyColors.basicColor,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CheckoutPage(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: MyColors.basicColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Text(
                              'Checkout',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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
