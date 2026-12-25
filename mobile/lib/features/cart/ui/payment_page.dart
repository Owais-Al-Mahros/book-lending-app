import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/cart/bloc/cart_cubit.dart';
import 'package:mobile/features/cart/data/checkout_repository.dart';
import 'package:mobile/features/cart/ui/payment_success_page.dart';
import 'package:mobile/features/pages/colors.dart';

class PaymentPage extends StatefulWidget {
  final PlacedOrder order;
  final List<CartItem> items;
  final String address;

  const PaymentPage({
    super.key,
    required this.order,
    required this.items,
    required this.address,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  bool _isLoading = false;
  bool _cardDone = false; // خلص من شاشة Stripe، وناطرين تأكيد الباك إند

  Future<void> _pay() async {
    final repository = context.read<CheckoutRepository>();
    setState(() => _isLoading = true);

    try {
      if (!_cardDone) {
        _cardDone = await repository.payOrder(widget.order.id);
        if (!_cardDone) {
          _showMessage('Payment was cancelled.');
          return;
        }
      }

      final paid = await repository.waitUntilPaid(widget.order.id);
      if (!mounted) return;
      if (!paid) {
        _showMessage('Payment is not confirmed yet. Check again in a moment.');
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              PaymentSuccessPage(order: widget.order, items: widget.items),
        ),
      );
    } on ApiException catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage('Unexpected error occurred. Please try again.');
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    const grey = TextStyle(color: MyColors.hintColor);
    const bold = TextStyle(
      color: MyColors.basicColor,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Payment'),
        backgroundColor: Colors.transparent,
        foregroundColor: MyColors.basicColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Books are reserved for 15 minutes', style: grey),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _pay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyColors.basicColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    _isLoading
                        ? 'Please wait...'
                        : _cardDone
                        ? 'Check payment'
                        : 'Pay \$${widget.order.totalPrice}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            // المبلغ
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text('Total to pay', style: grey),
                  const SizedBox(height: 6),
                  Text(
                    '\$${widget.order.totalPrice}',
                    style: const TextStyle(
                      color: MyColors.basicColor,
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Order #${widget.order.id}', style: grey),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text('Order summary', style: bold),
            const SizedBox(height: 10),
            // الكتب
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  for (final item in widget.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.book.title} · ${item.days} days × ${item.quantity}',
                              style: grey,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '\$${(item.totalCents / 100).toStringAsFixed(2)}',
                            style: const TextStyle(color: MyColors.basicColor),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // العنوان
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Deliver to', style: grey),
                  const SizedBox(height: 4),
                  Text(widget.address, style: bold),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
