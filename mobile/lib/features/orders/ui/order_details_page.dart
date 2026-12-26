import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/utils/error_view.dart';
import 'package:mobile/features/orders/bloc/order_details_cubit.dart';
import 'package:mobile/features/orders/bloc/order_details_state.dart';
import 'package:mobile/features/orders/data/order_details_model.dart';
import 'package:mobile/features/orders/data/order_details_repository.dart';
import 'package:mobile/features/orders/data/order_repository.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/models/order.dart';

/// بترجّع true إذا انلغى الطلب، مشان القائمة تتحدّث.
class OrderDetailsPage extends StatelessWidget {
  final int orderId;
  const OrderDetailsPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OrderDetailsCubit(OrderDetailsRepository(ApiClient()))..load(orderId),
      child: _OrderDetailsView(orderId: orderId),
    );
  }
}

class _OrderDetailsView extends StatefulWidget {
  final int orderId;
  const _OrderDetailsView({required this.orderId});

  @override
  State<_OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<_OrderDetailsView> {
  bool _cancelling = false;

  Future<void> _cancel(OrderDetails order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Cancel order #${order.id}?'),
        content: Text(
          order.status == OrderStatus.unpaid
              ? 'Your reserved books will be released.'
              : 'Your books will be released and your payment refunded.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Keep it',
              style: TextStyle(color: MyColors.basicColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Cancel order',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repository = context.read<OrderRepository>();
    final cubit = context.read<OrderDetailsCubit>();

    setState(() => _cancelling = true);
    String? error;
    try {
      await repository.cancelOrder(order.id);
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Unexpected error occurred. Please try again.';
    }
    if (!mounted) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error ?? 'Order cancelled.')));

    if (error == null) {
      navigator.pop(true);
    } else {
      setState(() => _cancelling = false);
      cubit.load(order.id); // يمكن الحالة تغيّرت بالسيرفر
    }
  }

  @override
  Widget build(BuildContext context) {
    // ممنوع الرجوع أثناء الإلغاء، مشان ما تضيع النتيجة
    return PopScope(
      canPop: !_cancelling,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text('Order #${widget.orderId}'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: MyColors.backgroundColor),
          child: SafeArea(
            child: BlocBuilder<OrderDetailsCubit, OrderDetailsState>(
              builder: (context, state) {
                if (state is OrderDetailsFailure) {
                  return ErrorView(
                    message: state.message,
                    onRetry: () =>
                        context.read<OrderDetailsCubit>().load(widget.orderId),
                  );
                }
                if (state is OrderDetailsSuccess) {
                  return _content(state.order);
                }
                return const Center(
                  child: CircularProgressIndicator(color: MyColors.basicColor),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(OrderDetails order) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _statusCard(order),
        const SizedBox(height: 10),
        _card([
          _infoRow(
            Icons.date_range_outlined,
            'Placed on',
            _formatDate(order.createdAt),
          ),
          _infoRow(Icons.location_on_outlined, 'Address', order.address),
          _infoRow(Icons.payment, 'Payment', order.paymentLabel),
        ]),
        const SizedBox(height: 10),
        _card([
          const Text(
            'Books',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          for (final item in order.items) ...[const Divider(), _itemTile(item)],
          const Divider(thickness: 1.5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontSize: 16)),
              Text(
                '\$${order.totalPrice}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ]),
        if (order.canCancel) ...[
          const SizedBox(height: 16),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _cancelling ? null : () => _cancel(order),
            child: _cancelling
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Cancel order'),
          ),
        ],
      ],
    );
  }

  Widget _statusCard(OrderDetails order) {
    const steps = [
      OrderStatus.pending,
      OrderStatus.shipped,
      OrderStatus.received,
      OrderStatus.returned,
    ];
    final current = steps.indexOf(order.status); // -1 إذا برا المراحل

    return _card([
      Text(
        order.status.label,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: order.status == OrderStatus.cancelled
              ? Colors.red
              : MyColors.basicColor,
        ),
      ),
      if (order.status == OrderStatus.cancelled &&
          order.cancellationReason != null)
        Text(
          order.cancellationReason!,
          style: const TextStyle(color: MyColors.hintColor),
        ),
      if (order.status == OrderStatus.unpaid)
        const Text(
          'Waiting for payment.',
          style: TextStyle(color: MyColors.hintColor),
        ),
      if (current >= 0) ...[
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < steps.length; i++)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: i <= current
                            ? MyColors.basicColor
                            : MyColors.color1,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(steps[i].label, style: const TextStyle(fontSize: 10)),
                  ],
                ),
              ),
          ],
        ),
      ],
    ]);
  }

  Widget _itemTile(OrderDetailsItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '${item.title} × ${item.quantity}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Text('\$${item.lineTotal.toStringAsFixed(2)}'),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${item.borrowingDays} days · Return by ${_formatDate(item.returnDate)}'
          '${item.returnedQuantity > 0 ? ' · Returned ${item.returnedQuantity}/${item.quantity}' : ''}',
          style: const TextStyle(color: MyColors.hintColor, fontSize: 12),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: MyColors.basicColor),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: MyColors.hintColor)),
          const SizedBox(width: 12),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MyColors.color3,
        border: Border.all(color: MyColors.basicColor, width: 0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  String _formatDate(DateTime? date) =>
      date == null ? '—' : DateFormat('d MMM yyyy').format(date);
}
