import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:dashboard/features/orders/ui/orders_page.dart';
import 'package:dashboard/features/overview/ui/orders_by_status_card.dart';
import 'package:dashboard/features/overview/ui/overview_page.dart';
import 'package:dashboard/features/shell/dashboard_sections.dart';
import 'package:dashboard/features/shell/navigation_cubit.dart';
import 'package:dashboard/features/shell/sideBar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

class DashboardShell extends StatelessWidget {
  const DashboardShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Sidebar(),
          const VerticalDivider(width: 1),
          Expanded(
            child: BlocBuilder<NavigationCubit, DashboardSection>(
              builder: (context, section) {
                return Container(
                  decoration: BoxDecoration(gradient: AppColors.pageGradient),
                  child: switch (section) {
                    DashboardSection.overview => const OverviewPage(),
                    DashboardSection.orders => const OrdersPage(),
                    DashboardSection.addBook => const Center(
                      child: Text('Add Book'),
                    ),
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
