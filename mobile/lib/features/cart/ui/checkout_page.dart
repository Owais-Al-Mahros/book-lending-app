import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/cart/ui/map_picker_page.dart';
import 'package:mobile/features/cart/bloc/cart_cubit.dart';
import 'package:mobile/features/cart/data/checkout_repository.dart';
import 'package:mobile/features/cart/ui/payment_page.dart';
import 'package:mobile/features/pages/colors.dart';

String _money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  bool _isLoading = false;

  // بيفتح الخريطة، وبيحط العنوان المختار بنفس الحقل
  Future<void> _pickLocation() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const MapPickerPage()),
    );
    if (result != null && mounted) _addressController.text = result;
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;

    final cart = context.read<CartCubit>();
    final repository = context.read<CheckoutRepository>();
    final items = cart.state;
    final address = _addressController.text.trim();
    setState(() => _isLoading = true);

    try {
      final order = await repository.createOrder(
        deliveryAddress: address,
        items: items,
      );
      // الطلب انعمل: منفضي السلة ومننتقل لصفحة الدفع
      cart.clear();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              PaymentPage(order: order, items: items, address: address),
        ),
      );
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Unexpected error occurred. Please try again.');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.transparent,
        foregroundColor: MyColors.basicColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      // مكانه هون حتى تطلع رسائل الخطأ فوق الزر وما تغطيه
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading || cart.state.isEmpty ? null : _placeOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: MyColors.basicColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor: MyColors.color2,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: MyColors.basicColor,
                      ),
                    )
                  : const Text(
                      'Place order',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const _SectionTitle('Delivery address'),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _addressController,
                readOnly: true, // ما في كتابة، الضغط بيفتح الخريطة
                onTap: _pickLocation,
                enabled: !_isLoading,
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: 'Choose your location on the map',
                  hintStyle: const TextStyle(color: MyColors.hintColor),
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: IconButton(
                    onPressed: _pickLocation,
                    icon: const Icon(
                      Icons.map_outlined,
                      color: MyColors.basicColor,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Choose your location on the map'
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            const _SectionTitle('Order summary'),
            _SummaryCard(items: cart.state, totalCents: cart.totalCents),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: const TextStyle(
        color: MyColors.basicColor,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  final List<CartItem> items;
  final int totalCents;
  const _SummaryCard({required this.items, required this.totalCents});

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(
      color: MyColors.basicColor,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.book.title} · ${item.days} days × ${item.quantity}',
                      style: const TextStyle(color: MyColors.hintColor),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _money(item.totalCents),
                    style: const TextStyle(color: MyColors.basicColor),
                  ),
                ],
              ),
            ),
          const Divider(color: MyColors.color4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: bold),
              Text(_money(totalCents), style: bold),
            ],
          ),
        ],
      ),
    );
  }
}
