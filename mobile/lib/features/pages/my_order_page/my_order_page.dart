import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/core/utils/categories_filter.dart';
import 'package:mobile/core/utils/error_view.dart';
import 'package:mobile/features/cart/data/checkout_repository.dart';
import 'package:mobile/features/cart/ui/payment_page.dart';
import 'package:mobile/features/orders/bloc/order_bloc.dart';
import 'package:mobile/features/orders/bloc/order_event.dart';
import 'package:mobile/features/orders/bloc/order_state.dart';
import 'package:mobile/features/orders/data/order_repository.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/pages/my_order_page/order_card.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/models/order.dart';

class MyOrderPage extends StatefulWidget {
  const MyOrderPage({super.key});

  @override
  State<MyOrderPage> createState() => _MyOrderPageState();
}

class _MyOrderPageState extends State<MyOrderPage> {
  List<BookModel> books = [];
  int selectedCategories = 0;
  final categories = ["All", "Pending", "Shipped", "Received","Cancelled"];
  final _filterStatuses = [
    null,
    OrderStatus.pending,
    OrderStatus.shipped,
    OrderStatus.received,
    OrderStatus.cancelled,
  ];

  @override
  void initState() {
    super.initState();
    context.read<OrdersBloc>().add(const OrdersRequested());
  }

  List<OrderModel> _applyFilter(List<OrderModel> orders) {
    final status = _filterStatuses[selectedCategories];
    if (status == null) return orders;
    return orders.where((o) {
      // فلتر Pending بيعرض كمان الطلبات اللي لسا ما اندفعت
      if (status == OrderStatus.pending && o.status == OrderStatus.unpaid) {
        return true;
      }
      return o.status == status;
    }).toList();
  }

  // بيفتح نفس صفحة الدفع، وبيحدّث القائمة لما يرجع
  Future<void> _payOrder(OrderModel order) async {
    final bloc = context.read<OrdersBloc>();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          order: PlacedOrder(id: order.orderId, totalPrice: order.totalPrice),
          items: order.unpaidItems,
          address: order.address,
        ),
      ),
    );
    if (mounted) bloc.add(const OrdersRequested());
  }

  Future<void> _cancelOrder(OrderModel order) => _confirmAndRun(
        title: 'Cancel order #${order.orderId}?',
        content: order.status == OrderStatus.unpaid
            ? 'Your reserved books will be released.'
            : 'Your books will be released and your payment refunded.',
        button: 'Cancel order',
        success: 'Order cancelled.',
        action: (repository) => repository.cancelOrder(order.orderId),
      );

  Future<void> _returnOrder(OrderModel order) => _confirmAndRun(
        title: 'Return order #${order.orderId}?',
        content: 'All the books in this order will be marked as returned.',
        button: 'Return books',
        success: 'Books returned.',
        action: (repository) => repository.returnOrder(order),
      );

  // بيسأل المستخدم، بينفذ الطلب عالباك إند، وبيحدّث القائمة
  Future<void> _confirmAndRun({
    required String title,
    required String content,
    required String button,
    required String success,
    required Future<void> Function(OrderRepository) action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(title),
        content: Text(content),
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
            child: Text(button, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final bloc = context.read<OrdersBloc>();
    String message = success;
    try {
      await action(context.read<OrderRepository>());
    } on ApiException catch (e) {
      message = e.message;
    } catch (_) {
      message = 'Unexpected error occurred. Please try again.';
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    if (mounted) bloc.add(const OrdersRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('My Orders'),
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
          child: Padding(
            padding: EdgeInsets.all(10),
            child: Column(
              children: [
                CategoryFilter(
                  categories: categories,
                  selectedIndex: selectedCategories,
                  onSelected: (i) => setState(() => selectedCategories = i),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: BlocBuilder<OrdersBloc, OrderState>(
                    builder: (context, state) {
                      if (state is OrdersLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: MyColors.basicColor,
                          ),
                        );
                      }
                      if (state is OrdersFailure) {
                        return ErrorView(
                          message: state.message,
                          onRetry: () => context.read<OrdersBloc>().add(
                                const OrdersRequested(),
                              ),
                        );
                      }
                      if (state is OrdersSuccess) {
                        final orders = _applyFilter(state.orders);
                        if (orders.isEmpty) {
                          return const Center(child: Text('No Orders Here.'));
                        }
                        return RefreshIndicator(
                          color: MyColors.basicColor,
                          onRefresh: ()async=>context.read<OrdersBloc>().add(const OrdersRequested()),
                          child: orders.isEmpty? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: 200,),
                              Center(child: Text("No Order Here"),)
                            ],
                          ) :ListView.separated(
                            itemCount: orders.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => OrderCard(
                              order: orders[i],
                              onPay: orders[i].canPay
                                  ? () => _payOrder(orders[i])
                                  : null,
                              onCancel: orders[i].canCancel
                                  ? () => _cancelOrder(orders[i])
                                  : null,
                              onReturn: orders[i].canReturn
                                  ? () => _returnOrder(orders[i])
                                  : null,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
