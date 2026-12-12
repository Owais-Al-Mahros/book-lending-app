import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/utils/categories_filter.dart';
import 'package:mobile/core/utils/error_view.dart';
import 'package:mobile/features/orders/bloc/order_bloc.dart';
import 'package:mobile/features/orders/bloc/order_event.dart';
import 'package:mobile/features/orders/bloc/order_state.dart';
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
  final categories = ["All", "Pending", "Shipped", "Received"];
  final _filterStatuses = [
    null,
    OrderStatus.pending,
    OrderStatus.shipped,
    OrderStatus.received,
  ];

  @override
  void initState() {
    super.initState();
    context.read<OrdersBloc>().add(const OrdersRequested());
  }

  List<OrderModel> _applyFilter(List<OrderModel> orders) {
    final status = _filterStatuses[selectedCategories];
    if (status == null) return orders;
    return orders.where((o) => o.status == status).toList();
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
                        return ListView.separated(
                          itemCount: orders.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) => OrderCard(order: orders[i]),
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
